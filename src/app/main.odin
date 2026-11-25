package main

import "core:fmt"
import "core:os"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import r "../sim/random"
import save "../sim/save"
import season "../sim/season"

// Stage 7+ Raylib presentation layer over the headless CM 01/02 simulation.
// Architecture rule (PLAN.md): src/app/ reads model state and dispatches user
// commands; frame rate / rendering never drives simulation RNG or outcomes.

View_Mode :: enum {
	New_Game,
	Table,
	Inbox,
	Squad,
	Tactics,
	Transfers,
	Cup,
	Europe,
	Fixtures,
	Match_Day,
}

App_State :: struct {
	database:           db.Database,
	random_table:       []i32,
	engine_assets:      season.Full_Engine_Assets,
	media:              Media_State,
	playable_leagues:   []season.Playable_League_Entry,
	new_game_world_tab: bool,
	mw:                 season.Multi_League_World,
	mw_loaded:          bool,
	view:               View_Mode,
	view_div:           int, // 0=Premier Division, 1=First Division
	selected_div:       int,
	selected_team:      int,
	user_tactic:        season.Team_Tactic,
	transfer_pos_filt:  int, // 0=ALL, 1=GK, 2=DEF, 3=MID, 4=FWD
	scout_wonderkids:   bool,
	scout_bosman:       bool,
	list_scroll:        int,
	// Live match UI state
	has_live_match:     bool,
	live_match_div:     int,
	live_match:         season.Live_Match_State,
	last_sfx_ev_count:  int,
	match_playing:     bool,
	match_speed_idx:   int, // 0=Slow (0.35s/min), 1=Normal (0.14s/min), 2=Fast (0.04s/min)
	match_accum:       f32,
	sub_out_slot:      int, // -1 if none selected
	status_msg:        string,
	save_path:         string,
	name_map:          map[i32]string,
}

managed_world :: proc(app: ^App_State) -> ^season.Season_World {
	return &app.mw.divisions[app.mw.managed_div]
}

build_name_map :: proc(database: ^db.Database, mw: ^season.Multi_League_World) -> map[i32]string {
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	total := 0
	for d in 0..<n_div {total += len(mw.divisions[d].profiles)}
	m := make(map[i32]string, total)
	needed := make(map[i32]bool, total, context.temp_allocator)
	for d in 0..<n_div {
		for pr in mw.divisions[d].profiles {needed[pr.staff_id] = true}
	}
	for i in 0..<db.staff_count(database) {
		st, ok := db.staff_at(database, i)
		if !ok || !needed[st.id] {continue}
		fn, _ := db.first_name(database, st.first_name_id)
		sn, _ := db.second_name(database, st.second_name_id)
		m[st.id] = fmt.aprintf("%s %s", fn, sn)
	}
	return m
}

player_name :: proc(app: ^App_State, staff_id: i32) -> string {
	if s, ok := app.name_map[staff_id]; ok && len(s) > 0 {return s}
	if staff_id >= 900_000 {return fmt.tprintf("Youth #%d", staff_id - 900_000 + 1)}
	return fmt.tprintf("Player#%d", staff_id)
}

fmt_money :: proc(amount: i64) -> string {
	if amount >= 1_000_000 || amount <= -1_000_000 {
		return fmt.tprintf("£%.2fM", f64(amount)/1_000_000.0)
	}
	return fmt.tprintf("£%dk", amount/1000)
}

cstr :: proc(s: string) -> cstring {
	return strings.clone_to_cstring(s, context.temp_allocator)
}

draw_button :: proc(rect: rl.Rectangle, label: string, active := false, accent := false) -> bool {
	mouse := rl.GetMousePosition()
	hover := rl.CheckCollisionPointRec(mouse, rect)
	bg := rl.Color{38, 48, 64, 255}
	if accent {
		bg = hover ? rl.Color{54, 138, 86, 255} : rl.Color{42, 112, 68, 255}
	} else if active {
		bg = rl.Color{46, 114, 72, 255}
	} else if hover {
		bg = rl.Color{58, 72, 92, 255}
	}
	rl.DrawRectangleRec(rect, bg)
	rl.DrawRectangleLinesEx(rect, 1, rl.Color{110, 130, 155, 255})
	rl.DrawText(cstr(label), i32(rect.x)+8, i32(rect.y)+8, 15, rl.RAYWHITE)
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

enter_live_match_if_today :: proc(app: ^App_State) -> bool {
	if app.has_live_match {
		app.view = .Match_Day
		return true
	}
	w := managed_world(app)
	f_idx, found := season.find_team_fixture_today(w, app.mw.managed_team)
	if !found {return false}
	f := w.fixtures[f_idx]
	ai_tac := season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal}
	h_tac := f.home_idx == app.mw.managed_team ? app.user_tactic : ai_tac
	a_tac := f.away_idx == app.mw.managed_team ? app.user_tactic : ai_tac
	lm, ok := season.start_live_match_full_engine(w, &app.engine_assets, f_idx, h_tac, a_tac)
	if !ok {return false}
	app.live_match = lm
	app.live_match_div = app.mw.managed_div
	app.has_live_match = true
	app.last_sfx_ev_count = 0
	app.match_playing = false
	app.match_accum = 0
	app.sub_out_slot = -1
	app.view = .Match_Day
	app.status_msg = fmt.tprintf("Match Day: %s vs %s — Press SPACE or Kick Off!",
		w.teams[lm.home_idx].name, w.teams[lm.away_idx].name)
	return true
}

format_event_line :: proc(app: ^App_State, ev: season.Match_Event) -> (text: string, col: rl.Color) {
	col = rl.Color{210, 222, 235, 255}
	w := &app.mw.divisions[app.live_match_div]
	club := ev.side == 0 ? w.teams[app.live_match.home_idx].name : (ev.side == 1 ? w.teams[app.live_match.away_idx].name : "")
	p1 := player_name(app, ev.player_staff_id)
	p2 := player_name(app, ev.other_staff_id)
	switch ev.kind {
	case .Kick_Off:
		return " 0'  KICK OFF! The match is underway.", rl.Color{150, 225, 175, 255}
	case .Goal:
		return fmt.tprintf("%2d'  GOAL! %s scores for %s!", ev.minute, p1, club), rl.Color{255, 215, 70, 255}
	case .Shot_Saved:
		return fmt.tprintf("%2d'  Shot by %s (%s) saved by %s.", ev.minute, p1, club, p2), rl.Color{170, 205, 240, 255}
	case .Shot_Wide:
		return fmt.tprintf("%2d'  %s (%s) fires wide of the post.", ev.minute, p1, club), rl.Color{165, 178, 195, 255}
	case .Corner:
		return fmt.tprintf("%2d'  Corner kick to %s.", ev.minute, club), rl.Color{175, 195, 215, 255}
	case .Foul:
		return fmt.tprintf("%2d'  Foul committed by %s (%s).", ev.minute, p1, club), rl.Color{180, 185, 195, 255}
	case .Yellow_Card:
		return fmt.tprintf("%2d'  YELLOW CARD: %s (%s) is booked.", ev.minute, p1, club), rl.Color{250, 230, 95, 255}
	case .Injury:
		return fmt.tprintf("%2d'  INJURY: %s (%s) has picked up a knock!", ev.minute, p1, club), rl.Color{245, 105, 105, 255}
	case .Substitution:
		return fmt.tprintf("%2d'  SUB (%s): %s replaces %s.", ev.minute, club, p1, p2), rl.Color{120, 200, 255, 255}
	case .Half_Time:
		return "45'  HALF TIME! Make tactical tweaks or substitutions.", rl.Color{150, 225, 175, 255}
	case .Full_Time:
		return "90'  FULL TIME! Click Finish & Continue to update the league.", rl.Color{150, 235, 175, 255}
	}
	return "", col
}

main :: proc() {
	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	exe_or_tbl := len(os.args) >= 3 ? os.args[2] : "game/cm0102.exe"

	app := App_State{
		view            = .New_Game,
		save_path       = "opencm0102-save.cmsv",
		status_msg      = "Select a club from any of the 4 English divisions (92 clubs) or Load Saved Career",
		match_speed_idx = 1,
		sub_out_slot    = -1,
		user_tactic     = season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal},
	}

	ok: bool
	app.database, ok = db.load(data_dir)
	if !ok {
		fmt.eprintfln("failed to load CM 01/02 database from %s", data_dir)
		os.exit(1)
	}
	defer db.destroy(&app.database)

	app.random_table, _, ok = r.load_cm0102_table(exe_or_tbl, exe_or_tbl)
	if !ok {
		fmt.eprintfln("failed to initialize CM 01/02 random table")
		os.exit(1)
	}
	defer delete(app.random_table)

	app.engine_assets, _ = season.load_standalone_engine_assets()
	defer season.destroy_full_engine_assets(&app.engine_assets)

	app.playable_leagues = season.list_playable_leagues(&app.database)
	defer delete(app.playable_leagues)

	start, _ := date.from_ymd(2001, 8, 18)
	app.mw, ok = season.init_english_pyramid_world(&app.database, start, 20010818, 7023)
	if !ok {
		fmt.eprintfln("failed to initialize 4-tier English Pyramid world")
		os.exit(1)
	}
	defer {
		if app.has_live_match {season.destroy_live_match(&app.live_match)}
		if app.mw_loaded {
			save.destroy_loaded_multi_league_world(&app.mw)
		} else {
			season.destroy_multi_league_world(&app.mw)
		}
	}

	app.view_div = app.mw.managed_div
	app.selected_div = app.mw.managed_div
	app.selected_team = app.mw.managed_team

	app.name_map = build_name_map(&app.database, &app.mw)
	defer {
		for _, v in app.name_map {delete(v)}
		delete(app.name_map)
	}

	rl.SetConfigFlags({.WINDOW_RESIZABLE})
	rl.InitWindow(1260, 820, "OpenCM 01/02 — All 176 Leagues, 1:1 Engine, Sounds & Skins")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	app.media = init_media()
	defer destroy_media(&app.media)

	for !rl.WindowShouldClose() {
		free_all(context.temp_allocator)
		dt := rl.GetFrameTime()

		// Live match auto-stepping when playing
		if app.has_live_match && app.match_playing &&
		   (app.live_match.phase == .First_Half || app.live_match.phase == .Second_Half) {
			speeds := [3]f32{0.35, 0.14, 0.04}
			app.match_accum += dt
			step_dt := speeds[app.match_speed_idx]
			lw := &app.mw.divisions[app.live_match_div]
			for app.match_accum >= step_dt {
				app.match_accum -= step_dt
				if !season.step_live_match_minute(lw, &app.live_match, app.random_table) {
					app.match_playing = false
					break
				}
				if app.live_match.phase == .Half_Time || app.live_match.phase == .Full_Time {
					app.match_playing = false
					break
				}
			}
		}

		// Trigger original CM 01/02 .wav sound effects when new live match events arrive
		if app.has_live_match && len(app.live_match.events) > app.last_sfx_ev_count {
			for ei in app.last_sfx_ev_count..<len(app.live_match.events) {
				play_match_event_sfx(&app.media, app.live_match.events[ei].kind)
			}
			app.last_sfx_ev_count = len(app.live_match.events)
		}

		// Keyboard shortcuts
		in_career := app.view != .New_Game && !app.has_live_match
		advance_one := in_career && rl.IsKeyPressed(.SPACE)
		advance_matchday := in_career && rl.IsKeyPressed(.M)
		sim_season := in_career && rl.IsKeyPressed(.F)
		do_save := in_career && rl.IsKeyPressed(.S)
		do_load := !app.has_live_match && rl.IsKeyPressed(.L)
		if rl.IsKeyPressed(.K) {cycle_skin(&app.media)}
		if rl.IsKeyPressed(.V) {app.media.sfx_enabled = !app.media.sfx_enabled}

		rl.BeginDrawing()
		draw_skin_background(&app.media)

		// Top bar
		th := current_theme(&app.media)
		rl.DrawRectangle(0, 0, rl.GetScreenWidth(), 56, th.bar)
		mw_div := managed_world(&app)
		y, m, dom, _ := date.to_ymd(mw_div.today)
		mt := mw_div.teams[app.mw.managed_team]
		header := fmt.tprintf("OpenCM 01/02 | %s (%s | Bal %s, Bud %s) | S%d | %04d-%02d-%02d | %d/%d",
			mt.name, mw_div.competition_name, fmt_money(mt.balance), fmt_money(mt.transfer_budget),
			app.mw.season_num, y, m, dom,
			mw_div.matches_played, len(mw_div.fixtures))
		rl.DrawText(cstr(header), 16, 18, 16, rl.Color{220, 232, 245, 255})
		if draw_button({f32(rl.GetScreenWidth()-196), 12, 92, 30}, "Skin (K)") {cycle_skin(&app.media)}
		sfx_lbl := app.media.sfx_enabled ? "SFX: ON" : "SFX: OFF"
		if draw_button({f32(rl.GetScreenWidth()-98), 12, 84, 30}, sfx_lbl, app.media.sfx_enabled) {
			app.media.sfx_enabled = !app.media.sfx_enabled
		}

		// Mouse wheel scroll for long lists (Inbox, Squad, Transfers)
		wheel := rl.GetMouseWheelMove()
		if wheel != 0 {
			app.list_scroll = max(0, app.list_scroll - int(wheel * 2))
		}

		// Navigation bar (hidden on New Game splash)
		if app.view != .New_Game {
			unread := season.unread_news_count(&app.mw)
			inbox_lbl := unread > 0 ? fmt.tprintf("Inbox (%d)", unread) : "Inbox"
			if draw_button({16, 66, 58, 32}, "Table", app.view == .Table) {app.view = .Table; app.list_scroll = 0}
			if draw_button({78, 66, 86, 32}, inbox_lbl, app.view == .Inbox, unread > 0 && app.view != .Inbox) {app.view = .Inbox; app.list_scroll = 0}
			if draw_button({168, 66, 60, 32}, "Squad", app.view == .Squad) {app.view = .Squad; app.list_scroll = 0}
			if draw_button({232, 66, 68, 32}, "Tactics", app.view == .Tactics) {app.view = .Tactics}
			if draw_button({304, 66, 76, 32}, "Scout", app.view == .Transfers) {app.view = .Transfers; app.list_scroll = 0}
			if draw_button({384, 66, 68, 32}, "FA Cup", app.view == .Cup) {app.view = .Cup}
			if draw_button({456, 66, 68, 32}, "Europe", app.view == .Europe) {app.view = .Europe}
			if draw_button({528, 66, 74, 32}, "Fixtures", app.view == .Fixtures) {app.view = .Fixtures}
			if app.has_live_match {
				if draw_button({608, 66, 108, 32}, "Match Day", app.view == .Match_Day, true) {app.view = .Match_Day}
			}
		}

		if app.view != .New_Game && !app.has_live_match {
			if draw_button({608, 66, 114, 32}, "Continue (+1)", false, true) || advance_one {
				if !season.is_multi_league_season_complete(&app.mw) {
					if !enter_live_match_if_today(&app) {
						if season.step_multi_league_day(&app.mw, app.random_table) {
							app.status_msg = fmt.tprintf("Day advanced — Prem %d/380, Div1 %d/552",
								app.mw.divisions[0].matches_played, app.mw.divisions[1].matches_played)
						}
					}
				} else {
					next_start, _ := date.from_ymd(u16(2001 + app.mw.season_num), 8, 17)
					if season.advance_multi_league_season(&app.mw, next_start, app.random_table) {
						app.view_div = app.mw.managed_div
						app.selected_div = app.mw.managed_div
						app.selected_team = app.mw.managed_team
						app.status_msg = fmt.tprintf("Season %d started! Promo/Releg (3 up / 3 down) & new Champions Cup drawn.", app.mw.season_num)
					}
				}
			}
			if draw_button({722, 66, 128, 32}, "Next Matchday") || advance_matchday {
				for _ in 0..<30 {
					if season.is_multi_league_season_complete(&app.mw) {break}
					if enter_live_match_if_today(&app) {break}
					if !season.step_multi_league_day(&app.mw, app.random_table) {break}
				}
			}
			if draw_button({856, 66, 108, 32}, "Sim Season") || sim_season {
				for _ in 0..<365 {
					if season.is_multi_league_season_complete(&app.mw) {break}
					if !season.step_multi_league_day(&app.mw, app.random_table) {break}
				}
				app.status_msg = fmt.tprintf("Season %d complete! Euro Cup: %s — Press SPACE to apply Promo/Releg & start S%d",
					app.mw.season_num, app.mw.euro_cup.winner_name, app.mw.season_num + 1)
			}
			if draw_button({970, 66, 92, 32}, "Save (S)") || do_save {
				err := save.save_multi_league_to_file(app.save_path, &app.mw)
				app.status_msg = err == .None ? fmt.tprintf("Saved %s (CMSV v3 — Full World)", app.save_path) : fmt.tprintf("Save error: %v", err)
			}
			if draw_button({1068, 66, 92, 32}, "Load (L)") || do_load {
				loaded, err := save.load_multi_league_from_file(app.save_path)
				if err == .None {
					if app.mw_loaded {
						save.destroy_loaded_multi_league_world(&app.mw)
					} else {
						season.destroy_multi_league_world(&app.mw)
					}
					app.mw = loaded
					app.mw_loaded = true
					app.view_div = app.mw.managed_div
					app.selected_div = app.mw.managed_div
					app.selected_team = app.mw.managed_team
					app.status_msg = fmt.tprintf("Loaded %s (CMSV v3 S%d: Prem %d/380, Div1 %d/552)",
						app.save_path, app.mw.season_num, app.mw.divisions[0].matches_played, app.mw.divisions[1].matches_played)
				} else {
					app.status_msg = fmt.tprintf("Load error: %v", err)
				}
			}
		}

		// Main view
		switch app.view {
		case .New_Game:
			rl.DrawText("OpenCM 01/02 — New Career (All 176 CM 01/02 Leagues | 3,564 Clubs | 1:1 Match Engine)", 24, 72, 21, rl.Color{140, 225, 175, 255})
			if draw_button({24, 104, 230, 30}, "Active Pyramid / Clubs", !app.new_game_world_tab) {
				app.new_game_world_tab = false
				app.list_scroll = 0
			}
			if draw_button({262, 104, 245, 30}, fmt.tprintf("All World Leagues (%d)", len(app.playable_leagues)), app.new_game_world_tab) {
				app.new_game_world_tab = true
				app.list_scroll = 0
			}
			if draw_button({940, 104, 280, 30}, "Load Saved Career (L)") || do_load {
				loaded, err := save.load_multi_league_from_file(app.save_path)
				if err == .None {
					if app.mw_loaded {save.destroy_loaded_multi_league_world(&app.mw)} else {season.destroy_multi_league_world(&app.mw)}
					app.mw = loaded
					app.mw_loaded = true
					app.view_div = app.mw.managed_div
					app.selected_div = app.mw.managed_div
					app.selected_team = app.mw.managed_team
					app.view = .Table
					app.status_msg = fmt.tprintf("Loaded %s (Season %d)", app.save_path, app.mw.season_num)
					break
				} else {
					app.status_msg = fmt.tprintf("No save at %s (%v)", app.save_path, err)
				}
			}

			if app.new_game_world_tab {
				rl.DrawText("Click any of the 176 original CM 01/02 leagues below (scroll wheel to browse):", 24, 144, 16, rl.Color{175, 198, 220, 255})
				max_l := max(0, len(app.playable_leagues) - 24)
				l_off := clamp(app.list_scroll, 0, max_l)
				for idx in 0..<min(24, len(app.playable_leagues) - l_off) {
					lg := app.playable_leagues[l_off + idx]
					col_i := idx / 12
					row_i := idx % 12
					bx := f32(24 + col_i*600)
					by := f32(174 + row_i*44)
					lbl := fmt.tprintf("%-38s (%2d clubs | Rep %2d)", lg.name, lg.club_count, lg.reputation)
					if draw_button({bx, by, 580, 38}, lbl) {
						cids := []i32{lg.comp_id}
						if lg.comp_id == 7 {cids = []i32{7, 8, 9, 10}}
						else if lg.comp_id == 24 {cids = []i32{24, 25}}
						else if lg.comp_id == 52 {cids = []i32{52, 53}}
						else if lg.comp_id == 16 {cids = []i32{16, 17}}
						else if lg.comp_id == 11 {cids = []i32{11, 12}}
						new_mw, ok_new := season.init_custom_leagues_world(&app.database, cids, start, 20010818)
						if ok_new {
							if app.mw_loaded {save.destroy_loaded_multi_league_world(&app.mw)} else {season.destroy_multi_league_world(&app.mw)}
							app.mw = new_mw
							app.mw_loaded = false
							for _, v in app.name_map {delete(v)}
							delete(app.name_map)
							app.name_map = build_name_map(&app.database, &app.mw)
							app.view_div = 0
							app.selected_div = 0
							app.selected_team = 0
							app.new_game_world_tab = false
							app.status_msg = fmt.tprintf("Loaded %s! Pick your club and click Start Career.", lg.name)
						}
					}
				}
			} else {
				for d in 0..<app.mw.active_divisions {
					lbl := fmt.tprintf("%s (%d)", app.mw.divisions[d].competition_name, len(app.mw.divisions[d].teams))
					if draw_button({f32(24 + d*295), 144, 286, 30}, lbl, app.view_div == d) {
						app.view_div = d
						app.selected_div = d
						app.selected_team = 0
					}
				}
				dw := &app.mw.divisions[app.view_div]
				for t, i in dw.teams {
					if i >= 24 {break}
					col_idx := i / 12
					row_idx := i % 12
					bx := f32(24 + col_idx*600)
					by := f32(186 + row_idx*42)
					sel := app.selected_div == app.view_div && app.selected_team == i
					lbl := fmt.tprintf("%-26s  Rep:%4d  Budget:%-7s  Squad:%2d", t.name, t.reputation, fmt_money(t.transfer_budget), t.player_count)
					if draw_button({bx, by, 580, 36}, lbl, sel) {
						app.selected_div = app.view_div
						app.selected_team = i
					}
				}
				chosen := app.mw.divisions[app.selected_div].teams[app.selected_team]
				if draw_button({24, 710, 440, 44}, fmt.tprintf("Start Career as %s", chosen.name), false, true) {
					app.mw.managed_club_id = chosen.club_id
					season.locate_managed_club(&app.mw)
					season.destroy_career_depth(&app.mw)
					season.init_career_depth(&app.mw)
					app.view_div = app.mw.managed_div
					app.view = .Table
					app.status_msg = fmt.tprintf("Career started with %s! SPACE (Continue), K (Skin), V (SFX)", chosen.name)
				}
			}

		case .Table:
			// Division switcher (all active divisions: Premier, Div 1, Div 2, Div 3)
			div_short := [4]string{"Premier (20)", "Div 1 (24)", "Div 2 (24)", "Div 3 (24)"}
			for d in 0..<app.mw.active_divisions {
				if draw_button({f32(20 + d*132), 108, 124, 28}, div_short[d], app.view_div == d) {app.view_div = d}
			}
			legend := app.view_div == 0 ? "Green: Champions Cup (Top 4) | Red: Relegation (18-20)" :
				(app.view_div == app.mw.active_divisions-1 ? "Green: Promotion (Top 3)" : "Green: Promotion (Top 3) | Red: Relegation (22-24)")
			rl.DrawText(cstr(legend), 560, 114, 15, rl.Color{160, 185, 210, 255})

			dw := &app.mw.divisions[app.view_div]
			rows := season.standings(dw, context.temp_allocator)
			rl.DrawText("Pos  Club                        P    W    D    L   GF   GA   GD   Pts", 24, 146, 17, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 168, 1220, 168, rl.Color{70, 90, 115, 255})
			row_h := app.view_div == 0 ? 28 : 24
			font_sz := app.view_div == 0 ? 17 : 15
			for row, i in rows {
				ry := i32(174 + i*row_h)
				row_rect := rl.Rectangle{20, f32(ry - 2), 1200, f32(row_h - 2)}
				is_managed := app.view_div == app.mw.managed_div && row.team_idx == app.mw.managed_team
				if is_managed {
					rl.DrawRectangleRec(row_rect, rl.Color{40, 82, 128, 220})
				} else if app.view_div == 0 && i < 4 {
					rl.DrawRectangleRec(row_rect, rl.Color{28, 60, 44, 180})
				} else if app.view_div > 0 && i < 3 {
					rl.DrawRectangleRec(row_rect, rl.Color{28, 68, 46, 190})
				} else if app.view_div < app.mw.active_divisions-1 && i >= len(rows)-3 {
					rl.DrawRectangleRec(row_rect, rl.Color{72, 30, 34, 180})
				} else if i%2 == 1 {
					rl.DrawRectangleRec(row_rect, rl.Color{24, 32, 44, 180})
				}
				if rl.CheckCollisionPointRec(rl.GetMousePosition(), row_rect) && rl.IsMouseButtonPressed(.LEFT) {
					app.selected_div = app.view_div
					app.selected_team = row.team_idx
					app.view = .Squad
				}
				line := fmt.tprintf("%2d.  %-25s  %2d   %2d   %2d   %2d   %2d   %2d  %+3d   %3d",
					row.position, row.name, row.played, row.won, row.drawn, row.lost,
					row.goals_for, row.goals_against, season.goal_difference(row), row.points)
				rl.DrawText(cstr(line), 24, ry, i32(font_sz), rl.RAYWHITE)
			}

		case .Inbox:
			b := &app.mw.board
			rl.DrawRectangle(20, 108, 1220, 84, rl.Color{24, 34, 48, 255})
			rl.DrawRectangleLinesEx({20, 108, 1220, 84}, 1, rl.Color{80, 110, 145, 255})
			conf_col := b.confidence >= 70 ? rl.Color{95, 225, 130, 255} : (b.confidence >= 45 ? rl.Color{245, 215, 90, 255} : rl.Color{240, 95, 95, 255})
			rl.DrawText(cstr(fmt.tprintf("Board Confidence: %d%%   |   Expectation: %s   |   Seasons: %d   |   Trophies: %d",
				b.confidence, season.board_expectation_name(b.expectation), b.seasons_managed, b.trophies_won)), 34, 120, 18, conf_col)
			// Confidence bar
			rl.DrawRectangle(34, 150, 320, 16, rl.Color{40, 48, 60, 255})
			rl.DrawRectangle(34, 150, i32(clamp(int(b.confidence), 0, 100) * 320 / 100), 16, conf_col)
			rl.DrawRectangleLinesEx({34, 150, 320, 16}, 1, rl.Color{110, 130, 155, 255})
			if draw_button({1070, 116, 150, 30}, "Mark All Read") {
				season.mark_all_news_read(&app.mw)
			}
			if b.job_offer_club_id >= 0 && !app.has_live_match {
				rl.DrawText(cstr(fmt.tprintf("Active Job Offer: %s", b.job_offer_club_name)), 380, 150, 17, rl.Color{255, 225, 95, 255})
				if draw_button({720, 144, 170, 30}, "Accept Job Offer", false, true) {
					if season.accept_job_offer(&app.mw) {
						app.view_div = app.mw.managed_div
						app.selected_div = app.mw.managed_div
						app.selected_team = app.mw.managed_team
						app.status_msg = fmt.tprintf("Accepted manager role at %s!", managed_world(&app).teams[app.mw.managed_team].name)
					}
				}
			}
			rl.DrawText(cstr(fmt.tprintf("Manager Inbox (%d messages — scroll wheel)", len(app.mw.inbox))), 24, 206, 18, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 230, 1220, 230, rl.Color{70, 90, 115, 255})
			total_n := len(app.mw.inbox)
			max_off := max(0, total_n - 11)
			off := clamp(app.list_scroll, 0, max_off)
			shown_n := 0
			for idx := total_n - 1 - off; idx >= 0 && shown_n < 11; idx -= 1 {
				item := app.mw.inbox[idx]
				ny, nm, nd, _ := date.to_ymd(item.item_date)
				ry := i32(238 + shown_n*48)
				bg := item.read ? rl.Color{22, 29, 40, 220} : rl.Color{30, 44, 62, 240}
				rl.DrawRectangle(20, ry, 1200, 44, bg)
				tcol := rl.RAYWHITE
				switch item.kind {
				case .Welcome, .Transfer_News: tcol = rl.Color{135, 230, 170, 255}
				case .Board_Update, .Contract_Expiring: tcol = rl.Color{250, 220, 100, 255}
				case .Injury_Report: tcol = rl.Color{245, 110, 110, 255}
				case .Job_Offer: tcol = rl.Color{255, 210, 60, 255}
				case .Cup_Update, .Season_Summary: tcol = rl.Color{130, 205, 255, 255}
				}
				tag := item.read ? " " : "*"
				rl.DrawText(cstr(fmt.tprintf("%s [%04d-%02d-%02d] %s", tag, ny, nm, nd, item.title)), 30, ry+4, 16, tcol)
				rl.DrawText(cstr(item.body), 46, ry+24, 14, rl.Color{185, 205, 225, 255})
				shown_n += 1
			}

		case .Squad:
			sw := &app.mw.divisions[app.selected_div]
			t := sw.teams[app.selected_team]
			is_my_club := app.selected_div == app.mw.managed_div && app.selected_team == app.mw.managed_team
			title := fmt.tprintf("Squad: %s (%s | %d players | Bal: %s | Wage/wk: %s)",
				t.name, sw.competition_name, season.count_active_squad(sw, app.selected_team), fmt_money(t.balance), fmt_money(t.weekly_wage_bill))
			rl.DrawText(cstr(title), 24, 118, 18, rl.Color{140, 210, 165, 255})
			if !app.has_live_match && !is_my_club {
				if draw_button({960, 112, 180, 30}, "Manage This Club", false, true) {
					app.mw.managed_club_id = t.club_id
					season.locate_managed_club(&app.mw)
					app.status_msg = fmt.tprintf("Now managing %s!", t.name)
				}
			}
			rl.DrawText("Player                     Pos Age  CA  Cond  Apps  Gls   Value     Wage   Ctr  Status", 24, 152, 16, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 174, 1220, 174, rl.Color{70, 90, 115, 255})
			skipped := 0
			shown := 0
			for pr, g in sw.profiles {
				if pr.retired || pr.team_idx != app.selected_team {continue}
				if skipped < app.list_scroll {skipped += 1; continue}
				if shown >= 21 {break}
				ps := sw.players[g]
				pos := pr.gk >= 15 ? "GK" : (pr.defender >= 15 ? "DEF" : (pr.midfielder >= 15 ? "MID" : "FWD"))
				age := season.player_age(pr, sw.today)
				val := season.estimate_player_value(pr, sw.today)
				ctr := pr.contract_years_left <= 0 ? "FREE" : fmt.tprintf("%dy", pr.contract_years_left)
				stat := ps.injury_idx >= 0 ? "INJ" : "Fit"
				ry := i32(182 + shown*26)
				line := fmt.tprintf("%-25s  %-3s  %2d %3d  %3d%%   %3d  %3d  %-8s  %-6s %-4s %s",
					player_name(&app, pr.staff_id), pos, age, pr.current_ability, int(ps.condition)/100,
					pr.appearances, pr.goals, fmt_money(val), fmt_money(pr.weekly_wage), ctr, stat)
				col := ps.injury_idx >= 0 ? rl.Color{235, 110, 110, 255} : (pr.contract_years_left <= 1 ? rl.Color{250, 220, 100, 255} : (pr.is_regen ? rl.Color{145, 230, 185, 255} : rl.RAYWHITE))
				rl.DrawText(cstr(line), 24, ry+2, 15, col)
				if is_my_club && !app.has_live_match && pr.contract_years_left <= 2 {
					if draw_button({1080, f32(ry-2), 96, 22}, "Renew +3y", false, pr.contract_years_left <= 1) {
						if season.renew_managed_player_contract(&app.mw, g, 3) {
							app.status_msg = fmt.tprintf("Renewed contract for %s!", player_name(&app, pr.staff_id))
						}
					}
				}
				shown += 1
			}

		case .Transfers:
			tw := managed_world(&app)
			mt_info := tw.teams[app.mw.managed_team]
			rl.DrawText(cstr(fmt.tprintf("Scouting & Transfers (Prem + Div1) — %s | Budget: %s | Balance: %s",
				mt_info.name, fmt_money(mt_info.transfer_budget), fmt_money(mt_info.balance))), 24, 116, 18, rl.Color{140, 210, 165, 255})
			for fl, fidx in ([5]string{"ALL", "GK", "DEF", "MID", "FWD"}) {
				if draw_button({f32(24 + fidx*72), 148, 66, 28}, fl, app.transfer_pos_filt == fidx) {
					app.transfer_pos_filt = fidx
					app.list_scroll = 0
				}
			}
			if draw_button({400, 148, 155, 28}, "Wonderkids (<=21)", app.scout_wonderkids) {
				app.scout_wonderkids = !app.scout_wonderkids
				app.list_scroll = 0
			}
			if draw_button({564, 148, 145, 28}, "Bosman (<=1y)", app.scout_bosman) {
				app.scout_bosman = !app.scout_bosman
				app.list_scroll = 0
			}
			rl.DrawText("Player                     Club                  Pos Age CA  Ctr   Fee", 24, 186, 16, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 206, 825, 206, rl.Color{70, 90, 115, 255})
			hits := season.search_players(&app.mw, season.Scout_Query{
				pos_filter   = app.transfer_pos_filt,
				max_age      = app.scout_wonderkids ? 21 : 0,
				min_ca       = app.scout_bosman ? i16(90) : (app.scout_wonderkids ? i16(100) : i16(125)),
				bosman_only  = app.scout_bosman,
				exclude_div  = app.mw.managed_div,
				exclude_team = app.mw.managed_team,
				limit        = 120,
			}, context.temp_allocator)
			max_sc := max(0, len(hits) - 18)
			sc_off := clamp(app.list_scroll, 0, max_sc)
			shown_t := 0
			for i in sc_off..<len(hits) {
				if shown_t >= 18 {break}
				h := hits[i]
				pos := h.pos_id == 1 ? "GK" : (h.pos_id == 2 ? "DEF" : (h.pos_id == 3 ? "MID" : "FWD"))
				ctr := h.contract_years_left <= 0 ? "FREE" : fmt.tprintf("%dy", h.contract_years_left)
				fee_s := h.asking_fee == 0 ? "FREE" : fmt_money(h.asking_fee)
				ry := i32(214 + shown_t*28)
				line := fmt.tprintf("%-25s  %-20s  %-3s  %2d %3d %-4s %s",
					player_name(&app, h.staff_id), h.club_name, pos, h.age, h.ca, ctr, fee_s)
				col := h.asking_fee == 0 ? rl.Color{140, 235, 175, 255} : rl.RAYWHITE
				rl.DrawText(cstr(line), 24, ry+4, 15, col)
				can_afford := h.asking_fee <= mt_info.transfer_budget && !app.has_live_match
				btn_lbl := h.asking_fee == 0 ? "Sign Free" : "Buy"
				if draw_button({725, f32(ry), 92, 24}, btn_lbl, false, can_afford) {
					res := season.attempt_multi_league_transfer(&app.mw, app.mw.managed_div, app.mw.managed_team, h.div_idx, h.player_g, h.asking_fee)
					if res == .Accepted {
						app.status_msg = fmt.tprintf("Signed %s (%s)!", player_name(&app, h.staff_id), fee_s)
					} else {
						app.status_msg = fmt.tprintf("Transfer failed: %v", res)
					}
				}
				shown_t += 1
			}
			rl.DrawText("Recent Division Transfers", 845, 186, 17, rl.Color{160, 185, 210, 255})
			rl.DrawLine(840, 206, 1220, 206, rl.Color{70, 90, 115, 255})
			tr_start := max(0, len(tw.transfers) - 18)
			for i in tr_start..<len(tw.transfers) {
				tr := tw.transfers[i]
				tline := fmt.tprintf("%s -> %s (%s)",
					player_name(&app, tr.staff_id), tw.teams[tr.to_team_idx].name, fmt_money(tr.fee))
				rl.DrawText(cstr(tline), 845, i32(216 + (i - tr_start)*28), 14, rl.Color{195, 215, 235, 255})
			}

		case .Cup:
			prem := &app.mw.divisions[0]
			cup := &prem.cup
			win_txt := cup.winner_team_idx >= 0 ? prem.teams[cup.winner_team_idx].name : "In Progress"
			rl.DrawText(cstr(fmt.tprintf("FA Cup — Round %d/5 | Holder/Winner: %s", min(5, cup.current_round), win_txt)),
				24, 116, 20, rl.Color{255, 220, 100, 255})
			rl.DrawLine(20, 144, 1220, 144, rl.Color{70, 90, 115, 255})
			for tie, i in cup.ties {
				if i >= 23 {break}
				ty, tm, td, _ := date.to_ymd(tie.match_date)
				hn := prem.teams[tie.home_idx].name
				an := prem.teams[tie.away_idx].name
				res_str := "  vs "
				if tie.played {
					if tie.penalties {
						res_str = fmt.tprintf("%d-%d (p %d-%d)", tie.home_goals, tie.away_goals, tie.home_pen, tie.away_pen)
					} else if tie.extra_time {
						res_str = fmt.tprintf("%d-%d (aet)", tie.home_goals, tie.away_goals)
					} else {
						res_str = fmt.tprintf("%d - %d", tie.home_goals, tie.away_goals)
					}
				}
				line := fmt.tprintf("%-17s %04d-%02d-%02d  %-22s %-14s %s",
					season.cup_round_name(tie.round), ty, tm, td, hn, res_str, an)
				col := tie.round == 5 ? rl.Color{255, 215, 70, 255} : (tie.played ? rl.RAYWHITE : rl.Color{160, 175, 195, 255})
				rl.DrawText(cstr(line), 24, i32(154 + i*26), 16, col)
			}

		case .Europe:
			ec := &app.mw.euro_cup
			ewin := len(ec.winner_name) > 0 ? ec.winner_name : "In Progress"
			rl.DrawText(cstr(fmt.tprintf("European Champions Cup (S%d) — Round %d/4 | Winner: %s",
				app.mw.season_num, min(4, ec.current_round), ewin)), 24, 116, 20, rl.Color{120, 205, 255, 255})
			rl.DrawLine(20, 144, 1220, 144, rl.Color{70, 90, 115, 255})
			for tie, i in ec.ties {
				if i >= 16 {break}
				ty, tm, td, _ := date.to_ymd(tie.match_date)
				hc := ec.clubs[tie.home_idx]
				ac := ec.clubs[tie.away_idx]
				res_str := "  vs "
				if tie.played {
					if tie.penalties {
						res_str = fmt.tprintf("%d-%d (p %d-%d)", tie.home_goals, tie.away_goals, tie.home_pen, tie.away_pen)
					} else if tie.extra_time {
						res_str = fmt.tprintf("%d-%d (aet)", tie.home_goals, tie.away_goals)
					} else {
						res_str = fmt.tprintf("%d - %d", tie.home_goals, tie.away_goals)
					}
				}
				line := fmt.tprintf("%-15s %04d-%02d-%02d  %-24s %-14s %s",
					season.euro_round_name(tie.round), ty, tm, td, hc.name, res_str, ac.name)
				col := tie.round == 4 ? rl.Color{255, 215, 70, 255} :
					((hc.is_english || ac.is_english) ? rl.Color{150, 235, 185, 255} : rl.RAYWHITE)
				rl.DrawText(cstr(line), 24, i32(154 + i*26), 16, col)
			}

			// Past seasons honours & promotion/relegation log
			rl.DrawText("Past Seasons: Honours & Promotion / Relegation", 24, 578, 18, rl.Color{255, 220, 100, 255})
			rl.DrawLine(20, 602, 1220, 602, rl.Color{70, 90, 115, 255})
			if len(app.mw.history) == 0 {
				rl.DrawText("Complete Season 1 to record champions, European winners, and promotion/relegation swaps.", 24, 612, 15, rl.Color{160, 175, 195, 255})
			} else {
				h_start := max(0, len(app.mw.history) - 4)
				for i in h_start..<len(app.mw.history) {
					hon := app.mw.history[i]
					ry := i32(612 + (i - h_start)*42)
					l1 := fmt.tprintf("S%d  Premier: %-20s  Div1: %-20s  FA: %-18s  Euro: %s",
						hon.season_num, hon.premier_champion, hon.first_div_champion, hon.fa_cup_winner, hon.euro_cup_winner)
					l2 := fmt.tprintf("    Up: %s, %s, %s   |   Down: %s, %s, %s",
						hon.promoted_names[0], hon.promoted_names[1], hon.promoted_names[2],
						hon.relegated_names[0], hon.relegated_names[1], hon.relegated_names[2])
					rl.DrawText(cstr(l1), 24, ry, 14, rl.RAYWHITE)
					rl.DrawText(cstr(l2), 24, ry+18, 13, rl.Color{170, 195, 220, 255})
				}
			}

		case .Tactics:
			tw := managed_world(&app)
			t := tw.teams[app.mw.managed_team]
			rl.DrawText(cstr(fmt.tprintf("Tactics & Starting XI — %s", t.name)), 24, 116, 20, rl.Color{140, 210, 165, 255})
			rl.DrawText("Formation:", 24, 154, 17, rl.Color{170, 195, 220, 255})
			for f, idx in ([5]season.Formation_Kind{.F_442, .F_433, .F_352, .F_451, .F_532}) {
				if draw_button({f32(130 + idx*95), 148, 86, 30}, season.formation_name(f), app.user_tactic.formation == f) {
					app.user_tactic.formation = f
				}
			}
			rl.DrawText("Mentality:", 24, 194, 17, rl.Color{170, 195, 220, 255})
			for mn, idx in ([3]season.Mentality_Kind{.Defensive, .Normal, .Attacking}) {
				if draw_button({f32(130 + idx*118), 188, 110, 30}, season.mentality_name(mn), app.user_tactic.mentality == mn) {
					app.user_tactic.mentality = mn
				}
			}
			rl.DrawText("Tackling:", 520, 194, 17, rl.Color{170, 195, 220, 255})
			if draw_button({610, 188, 95, 30}, "Normal", app.user_tactic.tackling == .Normal) {app.user_tactic.tackling = .Normal}
			if draw_button({712, 188, 95, 30}, "Hard", app.user_tactic.tackling == .Hard) {app.user_tactic.tackling = .Hard}

			sq := season.select_matchday_squad(tw, app.mw.managed_team, app.user_tactic)
			rl.DrawText("Projected Starting XI", 24, 240, 18, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 264, 560, 264, rl.Color{70, 90, 115, 255})
			for s in 0..<sq.starter_n {
				g := sq.starters[s]
				ps := tw.players[g]
				pr := tw.profiles[g]
				line := fmt.tprintf("%2d. %-26s  CA:%3d  Cond:%3d%%", s+1, player_name(&app, pr.staff_id), pr.current_ability, int(ps.condition)/100)
				rl.DrawText(cstr(line), 24, i32(274 + s*28), 16, rl.RAYWHITE)
			}
			rl.DrawText("Substitutes Bench (5)", 610, 240, 18, rl.Color{160, 185, 210, 255})
			rl.DrawLine(606, 264, 1150, 264, rl.Color{70, 90, 115, 255})
			for s in 0..<sq.bench_n {
				g := sq.bench[s]
				ps := tw.players[g]
				pr := tw.profiles[g]
				line := fmt.tprintf("S%d. %-26s  CA:%3d  Cond:%3d%%", s+1, player_name(&app, pr.staff_id), pr.current_ability, int(ps.condition)/100)
				rl.DrawText(cstr(line), 610, i32(274 + s*28), 16, rl.Color{185, 200, 220, 255})
			}

		case .Fixtures:
			fw := &app.mw.divisions[app.view_div]
			rl.DrawText(cstr(fmt.tprintf("Recent / Upcoming %s Fixtures", fw.competition_name)), 24, 116, 20, rl.Color{160, 185, 210, 255})
			start_idx := max(0, fw.matches_played - 10)
			shown := min(22, len(fw.fixtures) - start_idx)
			for i in 0..<shown {
				f := fw.fixtures[start_idx + i]
				fy, fm, fd, _ := date.to_ymd(f.match_date)
				hn := fw.teams[f.home_idx].name
				an := fw.teams[f.away_idx].name
				score := f.played ? fmt.tprintf("%d - %d", f.home_goals, f.away_goals) : "  vs "
				line := fmt.tprintf("R%02d %04d-%02d-%02d  %-24s %s  %s", f.round, fy, fm, fd, hn, score, an)
				is_user := app.view_div == app.mw.managed_div && (f.home_idx == app.mw.managed_team || f.away_idx == app.mw.managed_team)
				col := is_user ? rl.Color{255, 220, 100, 255} : (f.played ? rl.RAYWHITE : rl.Color{160, 175, 195, 255})
				rl.DrawText(cstr(line), 24, i32(148 + i*26), 17, col)
			}

		case .Match_Day:
			if !app.has_live_match {
				app.view = .Table
				break
			}
			lw := &app.mw.divisions[app.live_match_div]
			lm := &app.live_match
			user_side := lm.home_idx == app.mw.managed_team ? 0 : 1
			hn := lw.teams[lm.home_idx].name
			an := lw.teams[lm.away_idx].name

			rl.DrawRectangle(20, 110, 1220, 74, rl.Color{26, 38, 54, 255})
			rl.DrawRectangleLinesEx({20, 110, 1220, 74}, 1, rl.Color{90, 120, 155, 255})
			phase_txt := "PRE-MATCH"
			switch lm.phase {
			case .Pre_Match:   phase_txt = "PRE-MATCH"
			case .First_Half:  phase_txt = "1ST HALF"
			case .Half_Time:   phase_txt = "HALF TIME"
			case .Second_Half: phase_txt = "2ND HALF"
			case .Full_Time:   phase_txt = "FULL TIME"
			}
			score_txt := fmt.tprintf("%s  %d - %d  %s", hn, lm.goals[0], lm.goals[1], an)
			rl.DrawText(cstr(score_txt), 40, 122, 28, rl.Color{255, 230, 120, 255})
			rl.DrawText(cstr(fmt.tprintf("%d'  [%s]", lm.minute, phase_txt)), 960, 128, 22, rl.Color{150, 230, 175, 255})

			tot_poss := max(1, lm.possession_ticks[0] + lm.possession_ticks[1])
			h_poss := lm.possession_ticks[0] * 100 / tot_poss
			stats := fmt.tprintf("Shots: %d-%d   On Target: %d-%d   Possession: %d%%-%d%%   Corners: %d-%d   Yellows: %d-%d",
				lm.shots[0], lm.shots[1], lm.shots_on_target[0], lm.shots_on_target[1],
				h_poss, 100 - h_poss, lm.corners[0], lm.corners[1], lm.yellows[0], lm.yellows[1])
			rl.DrawText(cstr(stats), 40, 158, 16, rl.Color{175, 200, 225, 255})

			space_pressed := rl.IsKeyPressed(.SPACE)
			if lm.phase == .Pre_Match {
				if draw_button({20, 194, 150, 32}, "Kick Off (SPACE)", false, true) || space_pressed {
					_ = season.step_live_match_minute(lw, lm, app.random_table)
					app.match_playing = true
				}
			} else if lm.phase == .Half_Time {
				if draw_button({20, 194, 175, 32}, "Start 2nd Half (SPACE)", false, true) || space_pressed {
					_ = season.step_live_match_minute(lw, lm, app.random_table)
					app.match_playing = true
				}
			} else if lm.phase == .Full_Time {
				if draw_button({20, 194, 210, 32}, "Finish & Continue (SPACE)", false, true) || space_pressed {
					_ = season.commit_live_match(lw, lm)
					season.destroy_live_match(lm)
					app.has_live_match = false
					// Finish remaining fixtures across both divisions & Europe + daily recovery
					_ = season.step_multi_league_day(&app.mw, app.random_table)
					app.view = .Table
					app.status_msg = fmt.tprintf("Matchday complete — Prem %d/380, Div1 %d/552",
						app.mw.divisions[0].matches_played, app.mw.divisions[1].matches_played)
					break
				}
			} else {
				lbl := app.match_playing ? "Pause (SPACE)" : "Resume (SPACE)"
				if draw_button({20, 194, 150, 32}, lbl, app.match_playing) || space_pressed {
					app.match_playing = !app.match_playing
				}
			}

			for sp_lbl, sidx in ([3]string{"Slow", "Normal", "Fast"}) {
				if draw_button({f32(240 + sidx*82), 194, 76, 32}, sp_lbl, app.match_speed_idx == sidx) {
					app.match_speed_idx = sidx
				}
			}
			if lm.phase != .Full_Time {
				if draw_button({494, 194, 110, 32}, "Instant FT") {
					for lm.phase != .Full_Time {
						if !season.step_live_match_minute(lw, lm, app.random_table) {break}
					}
					app.match_playing = false
				}
			}

			rl.DrawText("Mentality:", 630, 202, 16, rl.Color{170, 195, 220, 255})
			for mn, midx in ([3]season.Mentality_Kind{.Defensive, .Normal, .Attacking}) {
				if draw_button({f32(718 + midx*108), 194, 100, 32}, season.mentality_name(mn), lm.squads[user_side].tactic.mentality == mn) {
					lm.squads[user_side].tactic.mentality = mn
					season.apply_tactic_to_arena(lm.full_engine, user_side, lm.squads[user_side].tactic)
				}
			}

			// Left panel: Live 2D Pitch (driven by 1:1 CM 01/02 1 MiB arena) + Commentary feed
			if lm.pitch.active {
				eng_tag := lm.pitch.engine_fallback ? "CM 01/02 1:1 Engine (hybrid finish)" : "CM 01/02 1:1 Engine (006B6BD0)"
				rl.DrawText(cstr(fmt.tprintf("%s | Roots: %d | Ball: (%d,%d)",
					eng_tag, lm.pitch.roots_executed, lm.pitch.ball_x, lm.pitch.ball_y)),
					24, 236, 16, rl.Color{140, 225, 175, 255})
				px, py, pw, ph := i32(20), i32(258), i32(650), i32(226)
				rl.DrawRectangle(px, py, pw, ph, rl.Color{28, 92, 46, 255})
				rl.DrawRectangleLinesEx({f32(px), f32(py), f32(pw), f32(ph)}, 2, rl.Color{210, 235, 215, 255})
				// Halfway line & center circle
				rl.DrawLine(px + pw/2, py, px + pw/2, py + ph, rl.Color{180, 220, 190, 200})
				rl.DrawCircleLines(px + pw/2, py + ph/2, 28, rl.Color{180, 220, 190, 200})
				// Penalty boxes
				rl.DrawRectangleLinesEx({f32(px), f32(py + 52), 78, f32(ph - 104)}, 1, rl.Color{180, 220, 190, 200})
				rl.DrawRectangleLinesEx({f32(px + pw - 78), f32(py + 52), 78, f32(ph - 104)}, 1, rl.Color{180, 220, 190, 200})
				// 22 players from real 9x12 arena coordinates (y: 0..11 left->right, x: 0..8 top->bottom)
				for side in 0..<2 {
					pcol := side == 0 ? rl.Color{65, 160, 255, 255} : rl.Color{235, 75, 75, 255}
					for slot in 0..<11 {
						pp := lm.pitch.players[side][slot]
						if !pp.active {continue}
						sx := px + 26 + i32(clamp(int(pp.y), 0, 11)) * (pw - 52) / 11
						sy := py + 18 + i32(clamp(int(pp.x), 0, 8)) * (ph - 36) / 8
						if pp.has_ball {
							rl.DrawCircle(sx, sy, 10, rl.Color{255, 225, 70, 255})
						}
						rl.DrawCircle(sx, sy, 7, pcol)
						rl.DrawCircleLines(sx, sy, 7, rl.RAYWHITE)
					}
				}
				// Ball position from arena[0x8EA7/0x8EA8]
				bx := px + 26 + i32(clamp(int(lm.pitch.ball_y), 0, 11)) * (pw - 52) / 11
				by := py + 18 + i32(clamp(int(lm.pitch.ball_x), 0, 8)) * (ph - 36) / 8
				rl.DrawCircle(bx, by, 5, rl.RAYWHITE)
				rl.DrawCircleLines(bx, by, 5, rl.BLACK)

				rl.DrawText("Live Commentary", 24, 492, 17, rl.Color{160, 185, 210, 255})
				rl.DrawRectangle(20, 514, 650, 240, rl.Color{22, 30, 42, 255})
				rl.DrawRectangleLinesEx({20, 514, 650, 240}, 1, rl.Color{65, 85, 110, 255})
				max_lines := 9
				ev_start := max(0, len(lm.events) - max_lines)
				for i in ev_start..<len(lm.events) {
					line, col := format_event_line(&app, lm.events[i])
					rl.DrawText(cstr(line), 32, i32(522 + (i - ev_start)*25), 15, col)
				}
			} else {
				rl.DrawText("Live Commentary", 24, 240, 18, rl.Color{160, 185, 210, 255})
				rl.DrawRectangle(20, 264, 650, 490, rl.Color{22, 30, 42, 255})
				rl.DrawRectangleLinesEx({20, 264, 650, 490}, 1, rl.Color{65, 85, 110, 255})
				max_lines := 18
				ev_start := max(0, len(lm.events) - max_lines)
				for i in ev_start..<len(lm.events) {
					line, col := format_event_line(&app, lm.events[i])
					rl.DrawText(cstr(line), 32, i32(274 + (i - ev_start)*26), 16, col)
				}
			}

			sq := &lm.squads[user_side]
			rl.DrawText(cstr(fmt.tprintf("Your XI (Subs %d/3 — click player then sub)", sq.subs_made)), 690, 240, 17, rl.Color{140, 210, 165, 255})
			for s in 0..<sq.starter_n {
				g := sq.starters[s]
				ps := lw.players[g]
				pr := lw.profiles[g]
				r_rect := rl.Rectangle{690, f32(266 + s*25), 520, 23}
				if app.sub_out_slot == s {
					rl.DrawRectangleRec(r_rect, rl.Color{52, 96, 142, 220})
				} else if s%2 == 1 {
					rl.DrawRectangleRec(r_rect, rl.Color{24, 34, 48, 180})
				}
				if rl.CheckCollisionPointRec(rl.GetMousePosition(), r_rect) && rl.IsMouseButtonPressed(.LEFT) && lm.phase != .Full_Time {
					app.sub_out_slot = app.sub_out_slot == s ? -1 : s
				}
				st_txt := ps.injury_idx >= 0 ? "INJ" : fmt.tprintf("%3d%%", int(ps.condition)/100)
				line := fmt.tprintf("%2d. %-25s CA:%3d  %s", s+1, player_name(&app, pr.staff_id), pr.current_ability, st_txt)
				col := ps.injury_idx >= 0 ? rl.Color{245, 110, 110, 255} : rl.RAYWHITE
				rl.DrawText(cstr(line), 696, i32(269 + s*25), 15, col)
			}

			rl.DrawText("Bench:", 690, 554, 17, rl.Color{160, 185, 210, 255})
			for b in 0..<sq.bench_n {
				g := sq.bench[b]
				ps := lw.players[g]
				pr := lw.profiles[g]
				b_rect := rl.Rectangle{690, f32(578 + b*28), 520, 25}
				can_sub := !sq.bench_used[b] && sq.subs_made < 3 && app.sub_out_slot >= 0 && lm.phase != .Full_Time
				bg := sq.bench_used[b] ? rl.Color{32, 34, 38, 180} : (can_sub ? rl.Color{34, 72, 54, 220} : rl.Color{28, 38, 52, 180})
				rl.DrawRectangleRec(b_rect, bg)
				if can_sub && rl.CheckCollisionPointRec(rl.GetMousePosition(), b_rect) && rl.IsMouseButtonPressed(.LEFT) {
					if season.make_substitution(lw, lm, user_side, app.sub_out_slot, b) {
						app.sub_out_slot = -1
					}
				}
				tag := sq.bench_used[b] ? "(USED)" : fmt.tprintf("%3d%%", int(ps.condition)/100)
				line := fmt.tprintf("S%d. %-25s CA:%3d  %s", b+1, player_name(&app, pr.staff_id), pr.current_ability, tag)
				rl.DrawText(cstr(line), 696, i32(582 + b*28), 15, sq.bench_used[b] ? rl.GRAY : rl.RAYWHITE)
			}
		}

		// Status bar
		h := rl.GetScreenHeight()
		rl.DrawRectangle(0, h-32, rl.GetScreenWidth(), 32, rl.Color{26, 35, 49, 255})
		rl.DrawText(cstr(app.status_msg), 16, h-24, 15, rl.Color{190, 215, 235, 255})
		rl.EndDrawing()
	}
}
