package main

import "core:fmt"
import "core:os"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import save "../sim/save"
import season "../sim/season"

// Stage 7+ Raylib presentation layer over the headless CM 01/02 simulation.
// Architecture rule (PLAN.md): src/app/ reads model state and dispatches user
// commands; frame rate / rendering never drives simulation RNG or outcomes.

View_Mode :: enum {
	Table,
	Squad,
	Tactics,
	Fixtures,
	Match_Day,
}

App_State :: struct {
	database:          db.Database,
	random_table:      []i32,
	world:             season.Season_World,
	world_loaded:      bool,
	view:              View_Mode,
	managed_team:      int,
	selected_team:     int,
	user_tactic:       season.Team_Tactic,
	// Live match UI state
	has_live_match:    bool,
	live_match:        season.Live_Match_State,
	match_playing:     bool,
	match_speed_idx:   int, // 0=Slow (0.35s/min), 1=Normal (0.14s/min), 2=Fast (0.04s/min)
	match_accum:       f32,
	sub_out_slot:      int, // -1 if none selected
	status_msg:        string,
	save_path:         string,
	season_num:        int,
	name_map:          map[i32]string,
}

load_random_table :: proc(path: string) -> ([]i32, bool) {
	bytes, err := os.read_entire_file(path, context.allocator)
	if err != nil || len(bytes) < 4 {return nil, false}
	defer delete(bytes)
	table := make([]i32, len(bytes)/4)
	for i in 0..<len(table) {
		b := bytes[i*4 : i*4+4]
		table[i] = i32(u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24)
	}
	return table, true
}

build_name_map :: proc(database: ^db.Database, w: ^season.Season_World) -> map[i32]string {
	m := make(map[i32]string, len(w.profiles))
	needed := make(map[i32]bool, len(w.profiles), context.temp_allocator)
	for pr in w.profiles {needed[pr.staff_id] = true}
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
	return fmt.tprintf("Player#%d", staff_id)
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
	rl.DrawText(cstr(label), i32(rect.x)+10, i32(rect.y)+8, 16, rl.RAYWHITE)
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

enter_live_match_if_today :: proc(app: ^App_State) -> bool {
	if app.has_live_match {
		app.view = .Match_Day
		return true
	}
	f_idx, found := season.find_team_fixture_today(&app.world, app.managed_team)
	if !found {return false}
	f := app.world.fixtures[f_idx]
	ai_tac := season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal}
	h_tac := f.home_idx == app.managed_team ? app.user_tactic : ai_tac
	a_tac := f.away_idx == app.managed_team ? app.user_tactic : ai_tac
	lm, ok := season.start_live_match(&app.world, f_idx, h_tac, a_tac)
	if !ok {return false}
	app.live_match = lm
	app.has_live_match = true
	app.match_playing = false
	app.match_accum = 0
	app.sub_out_slot = -1
	app.view = .Match_Day
	app.status_msg = fmt.tprintf("Match Day: %s vs %s — Press SPACE or Kick Off!",
		app.world.teams[lm.home_idx].name, app.world.teams[lm.away_idx].name)
	return true
}

format_event_line :: proc(app: ^App_State, ev: season.Match_Event) -> (text: string, col: rl.Color) {
	col = rl.Color{210, 222, 235, 255}
	club := ev.side == 0 ? app.world.teams[app.live_match.home_idx].name : (ev.side == 1 ? app.world.teams[app.live_match.away_idx].name : "")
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
	table_path := len(os.args) >= 3 ? os.args[2] : "build/random-table.bin"

	app := App_State{
		view            = .Table,
		save_path       = "build/opencm0102-save.cmsv",
		status_msg      = "Ready — Press SPACE (Continue), M (Next Matchday), S (Save), L (Load)",
		season_num      = 1,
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

	app.random_table, ok = load_random_table(table_path)
	if !ok {
		fmt.eprintfln("failed to load random table from %s", table_path)
		os.exit(1)
	}
	defer delete(app.random_table)

	start, _ := date.from_ymd(2001, 8, 18)
	app.world, ok = season.init_league_world(&app.database, 7, start, 20010818)
	if !ok {
		fmt.eprintfln("failed to initialize Premier Division world")
		os.exit(1)
	}
	defer {
		if app.has_live_match {season.destroy_live_match(&app.live_match)}
		if app.world_loaded {
			save.destroy_loaded_world(&app.world)
		} else {
			season.destroy_world(&app.world)
		}
	}

	// Default managed club: Manchester United (id 7023)
	for t, i in app.world.teams {
		if t.club_id == 7023 {
			app.managed_team = i
			app.selected_team = i
			break
		}
	}

	app.name_map = build_name_map(&app.database, &app.world)
	defer {
		for _, v in app.name_map {delete(v)}
		delete(app.name_map)
	}

	rl.SetConfigFlags({.WINDOW_RESIZABLE})
	rl.InitWindow(1220, 780, "OpenCM 01/02 — Stage 7 (Live Match & Season)")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	for !rl.WindowShouldClose() {
		free_all(context.temp_allocator)
		dt := rl.GetFrameTime()

		// Live match auto-stepping when playing
		if app.has_live_match && app.match_playing &&
		   (app.live_match.phase == .First_Half || app.live_match.phase == .Second_Half) {
			speeds := [3]f32{0.35, 0.14, 0.04}
			app.match_accum += dt
			step_dt := speeds[app.match_speed_idx]
			for app.match_accum >= step_dt {
				app.match_accum -= step_dt
				if !season.step_live_match_minute(&app.world, &app.live_match, app.random_table) {
					app.match_playing = false
					break
				}
				if app.live_match.phase == .Half_Time || app.live_match.phase == .Full_Time {
					app.match_playing = false
					break
				}
			}
		}

		// Keyboard shortcuts (disabled during live match except SPACE for play/pause)
		advance_one := !app.has_live_match && rl.IsKeyPressed(.SPACE)
		advance_matchday := !app.has_live_match && rl.IsKeyPressed(.M)
		sim_season := !app.has_live_match && rl.IsKeyPressed(.F)
		do_save := !app.has_live_match && rl.IsKeyPressed(.S)
		do_load := !app.has_live_match && rl.IsKeyPressed(.L)

		rl.BeginDrawing()
		rl.ClearBackground(rl.Color{18, 24, 34, 255})

		// Top bar
		rl.DrawRectangle(0, 0, rl.GetScreenWidth(), 56, rl.Color{26, 35, 49, 255})
		y, m, dom, _ := date.to_ymd(app.world.today)
		header := fmt.tprintf("OpenCM 01/02 | Managing: %s | Season %d | %04d-%02d-%02d | %d/380",
			app.world.teams[app.managed_team].name, app.season_num, y, m, dom, app.world.matches_played)
		rl.DrawText(cstr(header), 16, 18, 19, rl.Color{220, 232, 245, 255})

		// Navigation bar
		if draw_button({16, 66, 95, 32}, "Table", app.view == .Table) {app.view = .Table}
		if draw_button({118, 66, 95, 32}, "Squad", app.view == .Squad) {app.view = .Squad}
		if draw_button({220, 66, 105, 32}, "Tactics", app.view == .Tactics) {app.view = .Tactics}
		if draw_button({332, 66, 105, 32}, "Fixtures", app.view == .Fixtures) {app.view = .Fixtures}
		if app.has_live_match {
			if draw_button({444, 66, 120, 32}, "Match Day", app.view == .Match_Day, true) {app.view = .Match_Day}
		}

		if !app.has_live_match {
			if draw_button({460, 66, 130, 32}, "Continue (+1d)", false, true) || advance_one {
				if app.world.matches_played < 380 {
					if !enter_live_match_if_today(&app) {
						sum, s_ok := season.step_day(&app.world, app.random_table)
						if s_ok {
							app.status_msg = fmt.tprintf("Day advanced: %d matches, %d goals, %d expired injuries",
								sum.matches_played, sum.goals_scored, sum.injuries_expired)
						}
					}
				} else {
					next_start, _ := date.from_ymd(u16(2001 + app.season_num), 8, 17)
					if season.start_next_season(&app.world, next_start) {
						app.season_num += 1
						app.status_msg = fmt.tprintf("Started Season %d", app.season_num)
					}
				}
			}
			if draw_button({598, 66, 150, 32}, "Next Matchday") || advance_matchday {
				for _ in 0..<30 {
					if app.world.matches_played >= 380 {break}
					if enter_live_match_if_today(&app) {break}
					if _, s_ok := season.step_day(&app.world, app.random_table); !s_ok {break}
				}
			}
			if draw_button({756, 66, 125, 32}, "Sim Season") || sim_season {
				for _ in 0..<365 {
					if app.world.matches_played >= 380 {break}
					if _, s_ok := season.step_day(&app.world, app.random_table); !s_ok {break}
				}
				app.status_msg = fmt.tprintf("Season %d complete: %d goals (%.2f/match)",
					app.season_num, app.world.total_goals, f64(app.world.total_goals)/f64(max(1, app.world.matches_played)))
			}
			if draw_button({892, 66, 105, 32}, "Save (S)") || do_save {
				err := save.save_to_file(app.save_path, &app.world)
				app.status_msg = err == .None ? fmt.tprintf("Saved %s (CMSV v1)", app.save_path) : fmt.tprintf("Save error: %v", err)
			}
			if draw_button({1004, 66, 105, 32}, "Load (L)") || do_load {
				loaded, err := save.load_from_file(app.save_path)
				if err == .None {
					if app.world_loaded {save.destroy_loaded_world(&app.world)} else {season.destroy_world(&app.world)}
					app.world = loaded
					app.world_loaded = true
					app.status_msg = fmt.tprintf("Loaded %s (%d/380 matches)", app.save_path, app.world.matches_played)
				} else {
					app.status_msg = fmt.tprintf("Load error: %v", err)
				}
			}
		}

		// Main view
		switch app.view {
		case .Table:
			rows := season.standings(&app.world, context.temp_allocator)
			rl.DrawText("Pos  Club                        P    W    D    L   GF   GA   GD   Pts", 24, 116, 18, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 140, 1180, 140, rl.Color{70, 90, 115, 255})
			for row, i in rows {
				ry := i32(148 + i*27)
				row_rect := rl.Rectangle{20, f32(ry - 2), 1160, 25}
				if row.team_idx == app.managed_team {
					rl.DrawRectangleRec(row_rect, rl.Color{40, 82, 128, 220})
				} else if i < 4 {
					rl.DrawRectangleRec(row_rect, rl.Color{28, 60, 44, 180})
				} else if i >= 17 {
					rl.DrawRectangleRec(row_rect, rl.Color{72, 30, 34, 180})
				} else if i%2 == 1 {
					rl.DrawRectangleRec(row_rect, rl.Color{24, 32, 44, 180})
				}
				if rl.CheckCollisionPointRec(rl.GetMousePosition(), row_rect) && rl.IsMouseButtonPressed(.LEFT) {
					app.selected_team = row.team_idx
					app.view = .Squad
				}
				line := fmt.tprintf("%2d.  %-25s  %2d   %2d   %2d   %2d   %2d   %2d  %+3d   %3d",
					row.position, row.name, row.played, row.won, row.drawn, row.lost,
					row.goals_for, row.goals_against, season.goal_difference(row), row.points)
				rl.DrawText(cstr(line), 24, ry, 17, rl.RAYWHITE)
			}

		case .Squad:
			t := app.world.teams[app.selected_team]
			title := fmt.tprintf("Squad: %s (%d players)", t.name, t.player_count)
			rl.DrawText(cstr(title), 24, 118, 20, rl.Color{140, 210, 165, 255})
			if !app.has_live_match && app.selected_team != app.managed_team {
				if draw_button({460, 112, 180, 30}, "Manage This Club", false, true) {
					app.managed_team = app.selected_team
					app.status_msg = fmt.tprintf("Now managing %s!", t.name)
				}
			}
			rl.DrawText("Player                       Pos   CA  Cond%  Apps  Goals  YC  Status", 24, 152, 17, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 174, 1180, 174, rl.Color{70, 90, 115, 255})
			shown := min(20, t.player_count)
			for i in 0..<shown {
				g := t.player_start + i
				ps := app.world.players[g]
				pr := app.world.profiles[g]
				pos := pr.gk >= 15 ? "GK" : (pr.defender >= 15 ? "DEF" : (pr.midfielder >= 15 ? "MID" : "FWD"))
				stat := ps.injury_idx >= 0 ? "INJURED" : "Fit"
				line := fmt.tprintf("%-27s  %-3s  %3d   %3d%%   %3d    %3d  %2d  %s",
					player_name(&app, pr.staff_id), pos, pr.current_ability, int(ps.condition)/100, pr.appearances, pr.goals, pr.yellow_cards, stat)
				col := ps.injury_idx >= 0 ? rl.Color{235, 110, 110, 255} : rl.RAYWHITE
				rl.DrawText(cstr(line), 24, i32(182 + i*25), 16, col)
			}

		case .Tactics:
			t := app.world.teams[app.managed_team]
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

			// Preview selected XI and bench
			sq := season.select_matchday_squad(&app.world, app.managed_team, app.user_tactic)
			rl.DrawText("Projected Starting XI", 24, 240, 18, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 264, 560, 264, rl.Color{70, 90, 115, 255})
			for s in 0..<sq.starter_n {
				g := sq.starters[s]
				ps := app.world.players[g]
				pr := app.world.profiles[g]
				line := fmt.tprintf("%2d. %-26s  CA:%3d  Cond:%3d%%", s+1, player_name(&app, pr.staff_id), pr.current_ability, int(ps.condition)/100)
				rl.DrawText(cstr(line), 24, i32(274 + s*28), 16, rl.RAYWHITE)
			}
			rl.DrawText("Substitutes Bench (5)", 610, 240, 18, rl.Color{160, 185, 210, 255})
			rl.DrawLine(606, 264, 1150, 264, rl.Color{70, 90, 115, 255})
			for s in 0..<sq.bench_n {
				g := sq.bench[s]
				ps := app.world.players[g]
				pr := app.world.profiles[g]
				line := fmt.tprintf("S%d. %-26s  CA:%3d  Cond:%3d%%", s+1, player_name(&app, pr.staff_id), pr.current_ability, int(ps.condition)/100)
				rl.DrawText(cstr(line), 610, i32(274 + s*28), 16, rl.Color{185, 200, 220, 255})
			}

		case .Fixtures:
			rl.DrawText("Recent / Upcoming Premier Division Fixtures", 24, 116, 20, rl.Color{160, 185, 210, 255})
			start_idx := max(0, app.world.matches_played - 10)
			shown := min(20, len(app.world.fixtures) - start_idx)
			for i in 0..<shown {
				f := app.world.fixtures[start_idx + i]
				fy, fm, fd, _ := date.to_ymd(f.match_date)
				hn := app.world.teams[f.home_idx].name
				an := app.world.teams[f.away_idx].name
				score := f.played ? fmt.tprintf("%d - %d", f.home_goals, f.away_goals) : "  vs "
				line := fmt.tprintf("R%02d %04d-%02d-%02d  %-24s %s  %s", f.round, fy, fm, fd, hn, score, an)
				col := (f.home_idx == app.managed_team || f.away_idx == app.managed_team) ? rl.Color{255, 220, 100, 255} : (f.played ? rl.RAYWHITE : rl.Color{160, 175, 195, 255})
				rl.DrawText(cstr(line), 24, i32(148 + i*26), 17, col)
			}

		case .Match_Day:
			if !app.has_live_match {
				app.view = .Table
				break
			}
			lm := &app.live_match
			user_side := lm.home_idx == app.managed_team ? 0 : 1
			hn := app.world.teams[lm.home_idx].name
			an := app.world.teams[lm.away_idx].name

			// Scoreboard banner
			rl.DrawRectangle(20, 110, 1180, 74, rl.Color{26, 38, 54, 255})
			rl.DrawRectangleLinesEx({20, 110, 1180, 74}, 1, rl.Color{90, 120, 155, 255})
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
			rl.DrawText(cstr(fmt.tprintf("%d'  [%s]", lm.minute, phase_txt)), 940, 128, 22, rl.Color{150, 230, 175, 255})

			// Live stats strip
			tot_poss := max(1, lm.possession_ticks[0] + lm.possession_ticks[1])
			h_poss := lm.possession_ticks[0] * 100 / tot_poss
			stats := fmt.tprintf("Shots: %d-%d   On Target: %d-%d   Possession: %d%%-%d%%   Corners: %d-%d   Yellows: %d-%d",
				lm.shots[0], lm.shots[1], lm.shots_on_target[0], lm.shots_on_target[1],
				h_poss, 100 - h_poss, lm.corners[0], lm.corners[1], lm.yellows[0], lm.yellows[1])
			rl.DrawText(cstr(stats), 40, 158, 16, rl.Color{175, 200, 225, 255})

			// Match controls
			space_pressed := rl.IsKeyPressed(.SPACE)
			if lm.phase == .Pre_Match {
				if draw_button({20, 194, 150, 32}, "Kick Off (SPACE)", false, true) || space_pressed {
					_ = season.step_live_match_minute(&app.world, lm, app.random_table)
					app.match_playing = true
				}
			} else if lm.phase == .Half_Time {
				if draw_button({20, 194, 175, 32}, "Start 2nd Half (SPACE)", false, true) || space_pressed {
					_ = season.step_live_match_minute(&app.world, lm, app.random_table)
					app.match_playing = true
				}
			} else if lm.phase == .Full_Time {
				if draw_button({20, 194, 210, 32}, "Finish & Continue (SPACE)", false, true) || space_pressed {
					_ = season.commit_live_match(&app.world, lm)
					season.destroy_live_match(lm)
					app.has_live_match = false
					// Finish remaining 9 fixtures of the day + daily recovery
					_, _ = season.step_day(&app.world, app.random_table)
					app.view = .Table
					app.status_msg = fmt.tprintf("Matchday complete (%d/380 matches played)", app.world.matches_played)
					break
				}
			} else {
				lbl := app.match_playing ? "Pause (SPACE)" : "Resume (SPACE)"
				if draw_button({20, 194, 150, 32}, lbl, app.match_playing) || space_pressed {
					app.match_playing = !app.match_playing
				}
			}

			// Speed buttons & Instant FT
			for sp_lbl, sidx in ([3]string{"Slow", "Normal", "Fast"}) {
				if draw_button({f32(240 + sidx*82), 194, 76, 32}, sp_lbl, app.match_speed_idx == sidx) {
					app.match_speed_idx = sidx
				}
			}
			if lm.phase != .Full_Time {
				if draw_button({494, 194, 110, 32}, "Instant FT") {
					for lm.phase != .Full_Time {
						if !season.step_live_match_minute(&app.world, lm, app.random_table) {break}
					}
					app.match_playing = false
				}
			}

			// Live mentality tweak for user's side
			rl.DrawText("Mentality:", 630, 202, 16, rl.Color{170, 195, 220, 255})
			for mn, midx in ([3]season.Mentality_Kind{.Defensive, .Normal, .Attacking}) {
				if draw_button({f32(718 + midx*108), 194, 100, 32}, season.mentality_name(mn), lm.squads[user_side].tactic.mentality == mn) {
					lm.squads[user_side].tactic.mentality = mn
				}
			}

			// Left panel: Live Commentary feed
			rl.DrawText("Live Commentary", 24, 240, 18, rl.Color{160, 185, 210, 255})
			rl.DrawRectangle(20, 264, 650, 470, rl.Color{22, 30, 42, 255})
			rl.DrawRectangleLinesEx({20, 264, 650, 470}, 1, rl.Color{65, 85, 110, 255})
			max_lines := 17
			ev_start := max(0, len(lm.events) - max_lines)
			for i in ev_start..<len(lm.events) {
				line, col := format_event_line(&app, lm.events[i])
				rl.DrawText(cstr(line), 32, i32(274 + (i - ev_start)*26), 16, col)
			}

			// Right panel: User XI + Bench (click starter then bench to substitute)
			sq := &lm.squads[user_side]
			rl.DrawText(cstr(fmt.tprintf("Your XI (Subs %d/3 — click player then sub)", sq.subs_made)), 690, 240, 17, rl.Color{140, 210, 165, 255})
			for s in 0..<sq.starter_n {
				g := sq.starters[s]
				ps := app.world.players[g]
				pr := app.world.profiles[g]
				r_rect := rl.Rectangle{690, f32(266 + s*25), 500, 23}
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
				ps := app.world.players[g]
				pr := app.world.profiles[g]
				b_rect := rl.Rectangle{690, f32(578 + b*28), 500, 25}
				can_sub := !sq.bench_used[b] && sq.subs_made < 3 && app.sub_out_slot >= 0 && lm.phase != .Full_Time
				bg := sq.bench_used[b] ? rl.Color{32, 34, 38, 180} : (can_sub ? rl.Color{34, 72, 54, 220} : rl.Color{28, 38, 52, 180})
				rl.DrawRectangleRec(b_rect, bg)
				if can_sub && rl.CheckCollisionPointRec(rl.GetMousePosition(), b_rect) && rl.IsMouseButtonPressed(.LEFT) {
					if season.make_substitution(&app.world, lm, user_side, app.sub_out_slot, b) {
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
