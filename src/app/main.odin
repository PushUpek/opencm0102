package main

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import r "../sim/random"
import save "../sim/save"
import season "../sim/season"

// Stage 7+ Raylib presentation layer over the headless CM 01/02 simulation.
// Visual design verified 1:1 against original Championship Manager 01/02 v3.9.68 in CrossOver.
// Architecture rule (PLAN.md): src/app/ reads model state and dispatches user
// commands; frame rate / rendering never drives simulation RNG or outcomes.

View_Mode :: enum {
	Main_Menu,
	Game_Settings,
	New_Game,
	Table,
	Inbox,
	Squad,
	Player_Profile,
	Tactics,
	Transfers,
	Cup,
	Europe,
	Fixtures,
	Pre_Match,
	Match_Day,
}

League_Pick_Mode :: enum {
	None,
	Selected,
	Background,
}

App_State :: struct {
	database:           db.Database,
	random_table:       []i32,
	engine_assets:      season.Full_Engine_Assets,
	media:              Media_State,
	playable_leagues:   []season.Playable_League_Entry,
	league_modes:       []League_Pick_Mode,
	bg_div_flags:       [4]bool, // true if division d was loaded as BACKGROUND (view-only, not selectable in Select Team)
	opt_real_players:   bool,
	opt_attr_masking:   bool,
	new_game_step:      int, // 0=Select League(s), 1=Enter Name, 2=Select Nationality, 3=Select Team, 4=Club Preview, 5=Please Confirm
	selected_league_i:  int,
	mgr_first_buf:      [32]u8,
	mgr_first_len:      int,
	mgr_second_buf:     [32]u8,
	mgr_second_len:     int,
	mgr_active_field:   int, // 0=First Name, 1=Second Name
	mgr_nat_idx:        int,
	mw:                 season.Multi_League_World,
	mw_loaded:          bool,
	view:               View_Mode,
	prev_view:          View_Mode,
	view_div:           int,
	selected_div:       int,
	selected_team:      int,
	selected_player_g:  int,
	fixtures_my_only:   bool,
	squad_view_mode:    int, // 0=Selection, 1=Contract, 2=Position(s)
	squad_sort_mode:    int, // 0=Pos+CA, 1=Name, 2=CA, 3=Value
	tactics_tab:        int, // 0=Overview, 1=With Ball, 2=Without Ball
	selected_news_idx:  int,
	options_popup:      bool,
	user_tactic:        season.Team_Tactic,
	transfer_pos_filt:  int, // 0=ALL, 1=GK, 2=DEF, 3=MID, 4=FWD
	scout_wonderkids:   bool,
	scout_bosman:       bool,
	list_scroll:        int,
	should_quit:        bool,
	confirm_quit:       bool,
	match_show_pitch:   bool,
	// Pre-match team selection state (allows picking XI, saving, or quitting before Kick Off)
	has_pre_match:      bool,
	pre_match_fixture:  int,
	pre_match_squad:    season.Live_Squad,
	pre_match_pick:     int, // -1=none, 0..10=starter, 11..15=bench
	// Live match UI state
	has_live_match:     bool,
	live_match_div:     int,
	live_match:         season.Live_Match_State,
	last_sfx_ev_count:  int,
	match_playing:      bool,
	match_speed_idx:    int,
	match_accum:        f32,
	sub_out_slot:       int,
	status_buf:         [256]u8,
	status_len:         int,
	save_path:          string,
	name_map:           map[i32]string,
}

set_status :: proc(app: ^App_State, msg: string) {
	n := min(len(msg), len(app.status_buf))
	copy(app.status_buf[:n], msg[:n])
	app.status_len = n
}

get_status :: proc(app: ^App_State) -> string {
	return string(app.status_buf[:app.status_len])
}

manager_full_name :: proc(app: ^App_State) -> string {
	f := string(app.mgr_first_buf[:app.mgr_first_len])
	s := string(app.mgr_second_buf[:app.mgr_second_len])
	if len(f) == 0 && len(s) == 0 {return "Manager"}
	if len(s) == 0 {return f}
	if len(f) == 0 {return s}
	return fmt.tprintf("%s %s", f, s)
}

poll_text_input :: proc(buf: []u8, cur_len: ^int) {
	for {
		ch := rl.GetCharPressed()
		if ch == 0 {break}
		if ch >= 32 && ch <= 126 && cur_len^ < len(buf) {
			buf[cur_len^] = u8(ch)
			cur_len^ += 1
		}
	}
	if rl.IsKeyPressed(.BACKSPACE) && cur_len^ > 0 {
		cur_len^ -= 1
	}
}

managed_world :: proc(app: ^App_State) -> ^season.Season_World {
	return &app.mw.divisions[app.mw.managed_div]
}

switch_view :: proc(app: ^App_State, next: View_Mode) {
	if app.view != next {
		app.prev_view = app.view
		app.view = next
		app.list_scroll = 0
		app.options_popup = false
	}
}

latin1_to_utf8 :: proc(s: string, allocator := context.allocator) -> string {
	b: strings.Builder
	strings.builder_init_len_cap(&b, 0, len(s) + 8, allocator)
	for i in 0..<len(s) {
		ch := s[i]
		if ch < 0x80 {
			strings.write_byte(&b, ch)
		} else {
			strings.write_byte(&b, 0xC0 | (ch >> 6))
			strings.write_byte(&b, 0x80 | (ch & 0x3F))
		}
	}
	return strings.to_string(b)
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
		fn_u := latin1_to_utf8(fn, context.temp_allocator)
		sn_u := latin1_to_utf8(sn, context.temp_allocator)
		m[st.id] = fmt.aprintf("%s %s", fn_u, sn_u)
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

fmt_cm_date :: proc(d: date.CM_Date) -> string {
	y, m, dom, _ := date.to_ymd(d)
	months := [12]string{"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"}
	m_idx := clamp(int(m) - 1, 0, 11)
	return fmt.tprintf("%02d %s %04d", dom, months[m_idx], y)
}

fmt_cm_sidebar_date :: proc(d: date.CM_Date) -> (day_name: string, short_date: string) {
	y, m, dom, _ := date.to_ymd(d)
	// Exact Sakamoto weekday algorithm (0=Sunday .. 6=Saturday)
	t := [12]int{0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4}
	yy := int(y) - (m < 3 ? 1 : 0)
	dow := (yy + yy/4 - yy/100 + yy/400 + t[clamp(int(m)-1, 0, 11)] + int(dom)) % 7
	days := [7]string{"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"}
	return days[dow], fmt.tprintf("%d.%d.%02d", dom, m, y % 100)
}

fmt_ordinal :: proc(n: int) -> string {
	rem100 := n % 100
	if rem100 >= 11 && rem100 <= 13 {return fmt.tprintf("%dth", n)}
	switch n % 10 {
	case 1: return fmt.tprintf("%dst", n)
	case 2: return fmt.tprintf("%dnd", n)
	case 3: return fmt.tprintf("%drd", n)
	}
	return fmt.tprintf("%dth", n)
}

bg_for_view :: proc(v: View_Mode) -> Bg_Kind {
	switch v {
	case .Main_Menu, .Game_Settings, .New_Game: return .Default_Pic
	case .Table, .Fixtures:                     return .Default2
	case .Inbox:                                return .Board
	case .Squad, .Player_Profile, .Pre_Match:   return .Team
	case .Tactics:                              return .Training
	case .Transfers:                            return .Transfer
	case .Cup, .Europe:                         return .Trophy
	case .Match_Day:                            return .Referee
	}
	return .Default_Pic
}

enter_live_match_if_today :: proc(app: ^App_State) -> bool {
	if app.has_live_match {
		switch_view(app, .Match_Day)
		return true
	}
	if app.has_pre_match {
		switch_view(app, .Pre_Match)
		return true
	}
	w := managed_world(app)
	f_idx, found := season.find_team_fixture_today(w, app.mw.managed_team)
	if !found {return false}
	f := w.fixtures[f_idx]
	app.has_pre_match = true
	app.pre_match_fixture = f_idx
	app.pre_match_squad = season.select_matchday_squad(w, app.mw.managed_team, app.user_tactic)
	app.pre_match_pick = -1
	switch_view(app, .Pre_Match)
	set_status(app, fmt.tprintf("Match Day: %s vs %s — Pick your team, Save (S), or click Submit Team!",
		w.teams[f.home_idx].name, w.teams[f.away_idx].name))
	return true
}

launch_submitted_match :: proc(app: ^App_State) -> bool {
	if !app.has_pre_match {return false}
	w := managed_world(app)
	f_idx := app.pre_match_fixture
	f := w.fixtures[f_idx]
	ai_tac := season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal}
	h_tac := f.home_idx == app.mw.managed_team ? app.user_tactic : ai_tac
	a_tac := f.away_idx == app.mw.managed_team ? app.user_tactic : ai_tac
	lm, ok := season.start_live_match_full_engine(w, &app.engine_assets, f_idx, h_tac, a_tac)
	if !ok {return false}
	user_side := f.home_idx == app.mw.managed_team ? 0 : 1
	app.pre_match_squad.tactic = app.user_tactic
	lm.squads[user_side] = app.pre_match_squad
	app.live_match = lm
	app.live_match_div = app.mw.managed_div
	app.has_live_match = true
	app.has_pre_match = false
	app.pre_match_pick = -1
	app.last_sfx_ev_count = 0
	app.match_playing = false
	app.match_accum = 0
	app.sub_out_slot = -1
	switch_view(app, .Match_Day)
	set_status(app, fmt.tprintf("Match Day: %s vs %s — Press SPACE or click Kick Off!",
		w.teams[lm.home_idx].name, w.teams[lm.away_idx].name))
	return true
}

format_event_line :: proc(app: ^App_State, ev: season.Match_Event) -> (text: string, col: rl.Color, is_goal: bool) {
	col = rl.Color{240, 242, 248, 255}
	w := &app.mw.divisions[app.live_match_div]
	club := ev.side == 0 ? w.teams[app.live_match.home_idx].name : (ev.side == 1 ? w.teams[app.live_match.away_idx].name : "")
	p1 := player_name(app, ev.player_staff_id)
	p2 := player_name(app, ev.other_staff_id)
	switch ev.kind {
	case .Kick_Off:     return " 0'  KICK OFF! The match is underway.", rl.Color{135, 242, 165, 255}, false
	case .Goal:         return fmt.tprintf("%2d'  GOAL!! %s scores for %s!", ev.minute, p1, club), rl.Color{255, 242, 0, 255}, true
	case .Shot_Saved:   return fmt.tprintf("%2d'  Shot by %s (%s) saved by %s.", ev.minute, p1, club, p2), rl.Color{150, 215, 255, 255}, false
	case .Shot_Wide:    return fmt.tprintf("%2d'  %s (%s) fires wide of the post.", ev.minute, p1, club), rl.Color{190, 200, 215, 255}, false
	case .Corner:       return fmt.tprintf("%2d'  Corner kick to %s.", ev.minute, club), rl.Color{176, 210, 240, 255}, false
	case .Foul:         return fmt.tprintf("%2d'  Foul committed by %s (%s).", ev.minute, p1, club), rl.Color{200, 205, 215, 255}, false
	case .Yellow_Card:  return fmt.tprintf("%2d'  YELLOW CARD: %s (%s) is booked.", ev.minute, p1, club), rl.Color{255, 242, 0, 255}, false
	case .Injury:       return fmt.tprintf("%2d'  INJURY: %s (%s) has picked up a knock!", ev.minute, p1, club), rl.Color{255, 110, 110, 255}, false
	case .Substitution: return fmt.tprintf("%2d'  SUB (%s): %s replaces %s.", ev.minute, club, p1, p2), rl.Color{0, 238, 255, 255}, false
	case .Half_Time:    return "45'  HALF TIME! Make tactical tweaks or substitutions.", rl.Color{135, 242, 165, 255}, false
	case .Full_Time:    return "90'  FULL TIME! Click Finish Match to update the league.", rl.Color{135, 242, 165, 255}, false
	}
	return "", col, false
}

ensure_game_working_dir :: proc() {
	if os.exists("game/Data/index.dat") {return}
	if len(os.args) == 0 {return}
	dir := filepath.dir(os.args[0])
	for _ in 0..<6 {
		if len(dir) == 0 {break}
		probe := fmt.tprintf("%s/game/Data/index.dat", dir)
		if os.exists(probe) {
			_ = os.change_directory(dir)
			return
		}
		parent := filepath.dir(dir)
		if parent == dir {break}
		dir = parent
	}
}

try_load_saved_career :: proc(app: ^App_State) -> bool {
	if !os.exists(app.save_path) {
		set_status(app, fmt.tprintf("No saved game found (%s) — start a career and Save Game (S) first.", app.save_path))
		return false
	}
	loaded, err := save.load_multi_league_from_file(app.save_path)
	if err != .None {
		set_status(app, fmt.tprintf("Failed to load %s (%v)", app.save_path, err))
		return false
	}
	if app.mw_loaded {save.destroy_loaded_multi_league_world(&app.mw)} else {season.destroy_multi_league_world(&app.mw)}
	app.mw = loaded
	app.mw_loaded = true
	app.has_pre_match = false
	app.pre_match_pick = -1
	for _, v in app.name_map {delete(v)}
	delete(app.name_map)
	app.name_map = build_name_map(&app.database, &app.mw)
	app.view_div = app.mw.managed_div
	app.selected_div = app.mw.managed_div
	app.selected_team = app.mw.managed_team
	app.selected_news_idx = max(0, len(app.mw.inbox) - 1)
	switch_view(app, .Inbox)
	set_status(app, fmt.tprintf("Loaded %s — Season %d", app.save_path, app.mw.season_num))
	return true
}

advance_one_day_or_season :: proc(app: ^App_State) {
	if !season.is_multi_league_season_complete(&app.mw) {
		if !enter_live_match_if_today(app) {
			if season.step_multi_league_day(&app.mw, app.random_table) {
				mw_div := managed_world(app)
				app.selected_news_idx = max(0, len(app.mw.inbox) - 1)
				set_status(app, fmt.tprintf("%s — %s (%d/%d matches played)",
					fmt_cm_date(mw_div.today), mw_div.competition_name, mw_div.matches_played, len(mw_div.fixtures)))
			}
		}
	} else {
		next_start, _ := date.from_ymd(u16(2001 + app.mw.season_num), 8, 17)
		if season.advance_multi_league_season(&app.mw, next_start, app.random_table) {
			app.view_div = app.mw.managed_div
			app.selected_div = app.mw.managed_div
			app.selected_team = app.mw.managed_team
			set_status(app, fmt.tprintf("Season %d started! Promotion/Relegation & new Champions Cup drawn.", app.mw.season_num))
		}
	}
}

start_career_with_selected :: proc(app: ^App_State) {
	chosen := app.mw.divisions[app.selected_div].teams[app.selected_team]
	app.mw.managed_club_id = chosen.club_id
	season.locate_managed_club(&app.mw)
	season.destroy_career_depth(&app.mw)
	season.init_career_depth(&app.mw)
	app.view_div = app.mw.managed_div
	app.selected_news_idx = max(0, len(app.mw.inbox) - 1)
	switch_view(app, .Inbox)
	set_status(app, fmt.tprintf("Welcome to %s! Click Continue Game (or SPACE) to advance.", chosen.name))
}

// Authentic CM 01/02 medium-grey beveled dialog box with royal-blue title bar (verified from CrossOver!)
draw_quit_confirm_modal :: proc(app: ^App_State, W, H: f32) {
	if !app.confirm_quit {return}
	rl.DrawRectangle(0, 0, i32(W), i32(H), rl.Color{0, 0, 0, 150})
	mw: f32 = 420
	mh: f32 = 166
	mx := (W - mw) * 0.5
	my := (H - mh) * 0.5
	draw_bevel_rect({mx, my, mw, mh}, rl.Color{132, 132, 132, 252}, rl.Color{235, 235, 235, 255}, rl.Color{32, 32, 32, 255})
	// Classic royal-blue dialog title bar
	rl.DrawRectangle(i32(mx + 3), i32(my + 3), i32(mw - 6), 26, rl.Color{0, 0, 144, 255})
	ui_text(&app.media, "Exit Championship Manager 01/02", mx + 12, my + 8, 15, rl.WHITE, .Narrow_Bold, true)

	in_career := app.view != .Main_Menu && app.view != .New_Game
	ui_text_center(&app.media, "Are you sure you want to quit the game?", mx + mw * 0.5, my + 52, 16, rl.WHITE, .Narrow_Bold, true)
	sub := in_career ? (app.has_live_match ? "Live match in progress — unsaved progress will be lost." : "Any unsaved career progress will be lost.") : "Press Cancel or ESC to return."
	ui_text_center(&app.media, sub, mx + mw * 0.5, my + 78, 13, rl.Color{232, 236, 242, 255}, .Narrow, true)

	by := my + mh - 42
	if in_career && !app.has_live_match {
		if draw_cm_grey_btn(&app.media, {mx + 16, by, 122, 28}, "Save & Quit", true, 14) {
			_ = save.save_multi_league_to_file(app.save_path, &app.mw)
			app.should_quit = true
		}
		if draw_cm_grey_btn(&app.media, {mx + 148, by, 124, 28}, "Quit", true, 14) {
			app.should_quit = true
		}
		if draw_cm_grey_btn(&app.media, {mx + 282, by, 122, 28}, "Cancel", true, 14) {
			app.confirm_quit = false
		}
	} else {
		if draw_cm_grey_btn(&app.media, {mx + 76, by, 124, 28}, "Yes", true, 15) {
			app.should_quit = true
		}
		if draw_cm_grey_btn(&app.media, {mx + 220, by, 124, 28}, "No", true, 15) {
			app.confirm_quit = false
		}
	}
}

// Formation coordinates (x: 0..1 left->right, y: 0..1 top->bottom) for vertical CM 01/02 Tactics Pitch!
formation_coords :: proc(f: season.Formation_Kind) -> [11][2]f32 {
	switch f {
	case .F_442:
		return {{0.50, 0.92}, {0.82, 0.72}, {0.18, 0.72}, {0.39, 0.72}, {0.61, 0.72},
		        {0.39, 0.48}, {0.82, 0.48}, {0.61, 0.48}, {0.39, 0.22}, {0.61, 0.22}, {0.18, 0.48}}
	case .F_433:
		return {{0.50, 0.92}, {0.82, 0.72}, {0.18, 0.72}, {0.39, 0.72}, {0.61, 0.72},
		        {0.30, 0.48}, {0.50, 0.48}, {0.70, 0.48}, {0.24, 0.22}, {0.50, 0.18}, {0.76, 0.22}}
	case .F_352:
		return {{0.50, 0.92}, {0.26, 0.73}, {0.50, 0.75}, {0.74, 0.73}, {0.16, 0.48},
		        {0.36, 0.50}, {0.50, 0.46}, {0.64, 0.50}, {0.84, 0.48}, {0.39, 0.22}, {0.61, 0.22}}
	case .F_451:
		return {{0.50, 0.92}, {0.82, 0.72}, {0.18, 0.72}, {0.39, 0.72}, {0.61, 0.72},
		        {0.16, 0.48}, {0.35, 0.50}, {0.50, 0.46}, {0.65, 0.50}, {0.84, 0.48}, {0.50, 0.20}}
	case .F_532:
		return {{0.50, 0.92}, {0.84, 0.68}, {0.16, 0.68}, {0.34, 0.74}, {0.50, 0.76},
		        {0.66, 0.74}, {0.30, 0.48}, {0.50, 0.46}, {0.70, 0.48}, {0.39, 0.22}, {0.61, 0.22}}
	}
	return {}
}

main :: proc() {
	ensure_game_working_dir()

	data_dir := "game/Data"
	exe_or_tbl := "game/cm0102.exe"
	screenshot_dir := ""
	for i := 1; i < len(os.args); i += 1 {
		if os.args[i] == "--screenshot-dir" && i + 1 < len(os.args) {
			screenshot_dir = os.args[i + 1]
			i += 1
		} else if i == 1 && !strings.has_prefix(os.args[i], "--") {
			data_dir = os.args[i]
		} else if i == 2 && !strings.has_prefix(os.args[i], "--") {
			exe_or_tbl = os.args[i]
		}
	}

	app := App_State{
		view             = .Main_Menu,
		prev_view        = .Main_Menu,
		save_path        = "opencm0102-save.cmsv",
		opt_real_players = true,
		opt_attr_masking = true,
		match_speed_idx  = 1,
		sub_out_slot     = -1,
		match_show_pitch = true,
		user_tactic      = season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal},
	}
	set_status(&app, "Championship Manager 01/02 — 176 Original Leagues • 3,564 Clubs • 1:1 Match Engine")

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

	app.league_modes = make([]League_Pick_Mode, len(app.playable_leagues))
	defer delete(app.league_modes)
	// Default: English Premier Division (comp_id == 7) Selected, Italian Serie A Background
	for lg, li in app.playable_leagues {
		if lg.comp_id == 7 {
			app.selected_league_i = li
			app.league_modes[li] = .Selected
		} else if lg.comp_id == 24 {
			app.league_modes[li] = .Background
		}
	}
	copy(app.mgr_first_buf[:4], "Alex")
	app.mgr_first_len = 4
	copy(app.mgr_second_buf[:8], "Ferguson")
	app.mgr_second_len = 8
	app.mgr_nat_idx = 8 // English

	start, _ := date.from_ymd(2001, 8, 18)
	app.mw, ok = season.init_english_pyramid_world(&app.database, start, 20010818, 7023)
	if !ok {
		fmt.eprintfln("failed to initialize 4-tier English Pyramid world")
		os.exit(1)
	}
	defer {
		if app.has_live_match {season.destroy_live_match(&app.live_match)}
		if app.mw_loaded {save.destroy_loaded_multi_league_world(&app.mw)} else {season.destroy_multi_league_world(&app.mw)}
	}

	app.view_div = app.mw.managed_div
	app.selected_div = app.mw.managed_div
	app.selected_team = app.mw.managed_team
	app.selected_news_idx = max(0, len(app.mw.inbox) - 1)

	app.name_map = build_name_map(&app.database, &app.mw)
	defer {
		for _, v in app.name_map {delete(v)}
		delete(app.name_map)
	}

	// Classic 4:3 CM 01/02 proportions (1024x768 = 1.28x of original 800x600), resizable!
	rl.SetConfigFlags({.WINDOW_RESIZABLE})
	rl.InitWindow(1024, 768, "Championship Manager 01/02")
	defer rl.CloseWindow()
	rl.SetExitKey(.KEY_NULL)
	rl.SetTargetFPS(60)

	app.media = init_media(data_dir, &app.database)
	defer destroy_media(&app.media)

	shot_step := 0
	shot_warmup := 0

	for !app.should_quit {
		free_all(context.temp_allocator)
		if rl.WindowShouldClose() {app.confirm_quit = true}
		if app.confirm_quit && rl.IsKeyPressed(.ESCAPE) {app.confirm_quit = false}
		dt := rl.GetFrameTime()
		W := f32(rl.GetScreenWidth())
		H := f32(rl.GetScreenHeight())
		th := current_theme(&app.media)

		// Automated visual-audit screenshot sequence (--screenshot-dir)
		if len(screenshot_dir) > 0 && shot_warmup == 0 {
			switch shot_step {
			case 0: app.view = .Fixtures
			case 1: app.view = .Transfers
			case 2:
				app.selected_div = app.mw.managed_div
				app.selected_team = app.mw.managed_team
				// Pick first high-CA player in managed club for Player Profile capture
				sw_p := &app.mw.divisions[app.selected_div]
				for pr, g in sw_p.profiles {
					if !pr.retired && pr.team_idx == app.selected_team && pr.current_ability >= 170 {
						app.selected_player_g = g
						break
					}
				}
				app.view = .Player_Profile
			case 3:
				for _ in 0..<15 {
					if enter_live_match_if_today(&app) {break}
					_ = season.step_multi_league_day(&app.mw, app.random_table)
				}
				app.view = .Pre_Match
			case 4:
				if app.has_pre_match {_ = launch_submitted_match(&app)}
				if app.has_live_match {
					lw := &app.mw.divisions[app.live_match_div]
					for _ in 0..<36 {
						if app.live_match.phase == .Half_Time || app.live_match.phase == .Full_Time {break}
						_ = season.step_live_match_minute(lw, &app.live_match, app.random_table)
					}
					app.view = .Match_Day
				}
			case 5:
				app.confirm_quit = true
				app.view = .Match_Day
			}
		}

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

		// Original CM 01/02 .wav match SFX
		if app.has_live_match && len(app.live_match.events) > app.last_sfx_ev_count {
			for ei in app.last_sfx_ev_count..<len(app.live_match.events) {
				play_match_event_sfx(&app.media, app.live_match.events[ei].kind)
			}
			app.last_sfx_ev_count = len(app.live_match.events)
		}

		// Keyboard shortcuts (disable hotkeys while typing manager name on New Game step 1!)
		typing_name := app.view == .New_Game && app.new_game_step == 1
		in_career := app.view != .Main_Menu && app.view != .New_Game && !app.has_live_match
		advance_one := !app.confirm_quit && !typing_name && in_career && app.view != .Pre_Match && rl.IsKeyPressed(.SPACE)
		advance_matchday := !app.confirm_quit && !typing_name && in_career && !app.has_pre_match && rl.IsKeyPressed(.M)
		sim_season := !app.confirm_quit && !typing_name && in_career && !app.has_pre_match && rl.IsKeyPressed(.F)
		do_save := !app.confirm_quit && !typing_name && in_career && rl.IsKeyPressed(.S)
		do_load := !app.confirm_quit && !typing_name && !app.has_live_match && rl.IsKeyPressed(.L)
		if !app.confirm_quit && !typing_name && rl.IsKeyPressed(.K) {cycle_skin(&app.media)}
		if !app.confirm_quit && !typing_name && rl.IsKeyPressed(.B) {cycle_bg_override(&app.media)}
		if !app.confirm_quit && !typing_name && rl.IsKeyPressed(.V) {app.media.sfx_enabled = !app.media.sfx_enabled}

		wheel := rl.GetMouseWheelMove()
		if wheel != 0 && !app.confirm_quit {
			app.list_scroll = max(0, app.list_scroll - int(wheel * 2))
		}

		// Exact original CM 01/02 proportions: 90px at 800x600 -> 114px at 1024x768
		sb_w: f32 = 114
		pad: f32 = 12
		banner_r := rl.Rectangle{sb_w + pad, 10, W - sb_w - pad * 2, 60}
		tab_y: f32 = 78
		tab_h: f32 = 34
		bot_bar_h: f32 = 34
		bot_bar_y := H - bot_bar_h - 8

		rl.BeginDrawing()

		// =========================================================================
		// 1. AUTHENTIC CM 01/02 SETUP GAME / MAIN MENU (CrossOver screen_01.png 1:1!)
		// =========================================================================
		if app.view == .Main_Menu {
			// Bright vivid football pitch photo (holywell01.RGN) with minimal dim, just like CrossOver!
			draw_cm_background(&app.media, .Setup_Pitch, sb_w, 18)
			draw_cm_left_bar(&app.media, sb_w, H, false)

			// Authentic 5 beveled blue boxes on left game.mbr (real yellow vector arrows!)
			bx: f32 = 5
			bw := sb_w - 11
			_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
			_ = draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true)
			_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, true)
			_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
			if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !app.confirm_quit {
				app.new_game_step = 0
				switch_view(&app, .New_Game)
			}
			if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {
				app.confirm_quit = true
			}

			// Floating RED top banner "Championship Manager 2001/02"
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
			// Translucent grey sub-banner "Setup Game"
			draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 46}, "Setup Game")

			// Exact 9 original CM 01/02 Setup Game buttons (CrossOver screen_01.png 1:1!)
			gw := (banner_r.width - 28) * 0.5
			gx1 := banner_r.x + 12
			gx2 := gx1 + gw + 2
			gy: f32 = 148
			gh: f32 = 66

			if draw_cm_glass_btn(&app.media, {gx1, gy, gw, gh}, "Start New Game") && !app.confirm_quit {
				app.new_game_step = 0
				app.list_scroll = 0
				switch_view(&app, .New_Game)
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy, gw, gh}, "Quick Start Game") && !app.confirm_quit {
				start_career_with_selected(&app)
			}
			if (draw_cm_glass_btn(&app.media, {gx1, gy + gh + 2, gw, gh}, "Restore Saved Game") && !app.confirm_quit) || do_load {
				_ = try_load_saved_career(&app)
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy + gh + 2, gw, gh}, "Delete Saved Game") && !app.confirm_quit {
				if os.exists(app.save_path) {
					_ = os.remove(app.save_path)
					set_status(&app, fmt.tprintf("Deleted saved game: %s", app.save_path))
				} else {
					set_status(&app, "No saved game file to delete.")
				}
			}
			if draw_cm_glass_btn(&app.media, {gx1, gy + (gh + 2)*2, gw, gh}, "Network Play") && !app.confirm_quit {
				set_status(&app, "Network Play is single-player only in OpenCM 01/02.")
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*2, gw, gh}, "Game Settings") && !app.confirm_quit {
				switch_view(&app, .Game_Settings)
			}
			if draw_cm_glass_btn(&app.media, {gx1, gy + (gh + 2)*3, gw, gh}, "Hall Of Fame") && !app.confirm_quit {
				set_status(&app, fmt.tprintf("Hall Of Fame: %d completed seasons in current world.", len(app.mw.history)))
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*3, gw, gh}, "Game Credits") && !app.confirm_quit {
				set_status(&app, "OpenCM 01/02 — Native 1:1 Championship Manager 01/02 Engine (176 Leagues, 3,564 Clubs)")
			}
			if draw_cm_glass_btn(&app.media, {banner_r.x + (banner_r.width - gw) * 0.5, gy + (gh + 2)*4 + 2, gw, gh}, "Web Sites") && !app.confirm_quit {
				set_status(&app, "OpenCM 01/02 — github.com/PushUpek/opencm0102")
			}

			// Show temporary feedback toast ONLY if user triggered an action
			st_msg := get_status(&app)
			if strings.has_prefix(st_msg, "No saved") || strings.has_prefix(st_msg, "Failed") || strings.has_prefix(st_msg, "Deleted") || strings.has_prefix(st_msg, "Hall Of") || strings.has_prefix(st_msg, "OpenCM") || strings.has_prefix(st_msg, "Network") {
				rl.DrawRectangle(i32(banner_r.x), i32(bot_bar_y - 26), i32(banner_r.width), 22, rl.Color{10, 14, 22, 185})
				ui_text_center(&app.media, st_msg, banner_r.x + banner_r.width * 0.5, bot_bar_y - 22, 13, th.text_yellow, .Narrow_Bold, true)
			}

			// Authentic bottom grey beveled Back | Next bar
			_ = draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back", false)
			if draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next") && !app.confirm_quit {
				app.new_game_step = 0
				switch_view(&app, .New_Game)
			}

			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			if len(screenshot_dir) > 0 {
				shot_warmup += 1
				if shot_warmup >= 2 {
					rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/01_main_menu.png", screenshot_dir), context.temp_allocator))
					shot_step += 1
					shot_warmup = 0
				}
			}
			continue
		}

		// =========================================================================
		// 1b. AUTHENTIC CM 01/02 GAME SETTINGS SCREEN
		// =========================================================================
		if app.view == .Game_Settings {
			draw_cm_background(&app.media, .Setup_Pitch, sb_w, 34)
			draw_cm_left_bar(&app.media, sb_w, H, false)
			bx: f32 = 5
			bw := sb_w - 11
			_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
			if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
			_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
			_ = draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow, false, false)
			if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {app.confirm_quit = true}

			draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
			draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 46}, "Game Settings")

			gw := banner_r.width - 120
			gx := banner_r.x + 60
			gy: f32 = 160
			gh: f32 = 58
			if draw_cm_glass_btn(&app.media, {gx, gy, gw, gh}, fmt.tprintf("Skin Theme :  %s  (click or press K)", th.name)) && !app.confirm_quit {cycle_skin(&app.media)}
			if draw_cm_glass_btn(&app.media, {gx, gy + 64, gw, gh}, app.media.sfx_enabled ? "Match Sound Effects :  ON  (click or press V)" : "Match Sound Effects :  OFF  (click or press V)") && !app.confirm_quit {app.media.sfx_enabled = !app.media.sfx_enabled}
			bg_lbl := app.media.bg_override < 0 ? "Auto (Original CM 01/02 per screen)" : (app.media.bg_override > int(Bg_Kind.Referee) ? "Solid Color" : fmt.tprintf("Pinned RGN #%d", app.media.bg_override + 1))
			if draw_cm_glass_btn(&app.media, {gx, gy + 128, gw, gh}, fmt.tprintf("Background Pictures :  %s  (press B)", bg_lbl)) && !app.confirm_quit {cycle_bg_override(&app.media)}
			sp_names := [3]string{"Slow", "Normal", "Fast"}
			if draw_cm_glass_btn(&app.media, {gx, gy + 192, gw, gh}, fmt.tprintf("Match Commentary Speed :  %s", sp_names[app.match_speed_idx])) && !app.confirm_quit {app.match_speed_idx = (app.match_speed_idx + 1) % 3}
			if draw_cm_glass_btn(&app.media, {gx, gy + 256, gw, gh}, app.match_show_pitch ? "Match View Mode :  2D Pitch + Commentary" : "Match View Mode :  Classic Commentary Only") && !app.confirm_quit {app.match_show_pitch = !app.match_show_pitch}

			if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			if draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Ok") && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			if len(screenshot_dir) > 0 {
				shot_warmup += 1
				if shot_warmup >= 2 {
					rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/02_settings.png", screenshot_dir), context.temp_allocator))
					shot_step += 1
					shot_warmup = 0
				}
			}
			continue
		}

		// =========================================================================
		// 2. AUTHENTIC 6-STEP CM 01/02 NEW GAME WIZARD (CrossOver screen_03, 05, 06, 07, 08, 09!)
		// =========================================================================
		if app.view == .New_Game {
			ng_bg: Bg_Kind = .Setup_Pitch
			if app.new_game_step == 1 {ng_bg = .Default2}
			else if app.new_game_step == 2 {ng_bg = .Setup_Pitch}
			else if app.new_game_step == 3 {ng_bg = .Default_Pic}
			else if app.new_game_step == 4 {ng_bg = .Team}
			else if app.new_game_step == 5 {ng_bg = .Default2}
			draw_cm_background(&app.media, ng_bg, sb_w, app.new_game_step == 3 ? 22 : 34)
			draw_cm_left_bar(&app.media, sb_w, H, false)

			// Left game.mbr (identical to CrossOver New Game setup!)
			bx: f32 = 5
			bw := sb_w - 11
			_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
			if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true) && !app.confirm_quit {
				if app.new_game_step > 0 {app.new_game_step -= 1; app.list_scroll = 0} else {switch_view(&app, .Main_Menu)}
			}
			_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
			_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
			if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !app.confirm_quit {
				app.new_game_step = 0
				switch_view(&app, .Main_Menu)
			}
			if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {
				app.confirm_quit = true
			}

			chosen_div := &app.mw.divisions[app.selected_div]
			chosen := chosen_div.teams[app.selected_team]
			chosen_kit := club_kit_colors(&app.media, chosen.club_id)
			cx_ng := banner_r.x
			cw_ng := banner_r.width

			switch app.new_game_step {
			case 0:
				// STEP 1: Select League(s) — 1:1 CrossOver screen_03_newgame.png (with SELECTED & BACKGROUND columns!)
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select League(s)")

				// Count selected & background leagues
				sel_cnt := 0
				bg_cnt := 0
				for lm in app.league_modes {
					if lm == .Selected {sel_cnt += 1} else if lm == .Background {bg_cnt += 1}
				}

				// Interactive top option bar: Use Real Players [Yes/No], Attribute Masking [Yes/No], Select All, De-Select All
				opt_y: f32 = 132
				rl.DrawRectangle(i32(cx_ng), i32(opt_y), i32(cw_ng), 26, rl.Color{24, 28, 34, 185})
				ui_text(&app.media, "Use Real Players:", cx_ng + 10, opt_y + 5, 13, rl.WHITE, .Narrow_Bold, true)
				rp_y_r := rl.Rectangle{cx_ng + 132, opt_y + 2, 40, 22}
				rp_n_r := rl.Rectangle{cx_ng + 176, opt_y + 2, 36, 22}
				if app.opt_real_players {rl.DrawRectangleLinesEx(rp_y_r, 1, th.text_yellow)} else {rl.DrawRectangleLinesEx(rp_n_r, 1, th.text_yellow)}
				ui_text_center(&app.media, "Yes", rp_y_r.x + 20, opt_y + 5, 13, app.opt_real_players ? rl.Color{255, 168, 24, 255} : th.text_muted, .Narrow_Bold, true)
				ui_text_center(&app.media, "No", rp_n_r.x + 18, opt_y + 5, 13, !app.opt_real_players ? rl.Color{255, 168, 24, 255} : th.text_muted, .Narrow_Bold, true)
				if !app.confirm_quit && rl.IsMouseButtonPressed(.LEFT) {
					if rl.CheckCollisionPointRec(rl.GetMousePosition(), rp_y_r) {app.opt_real_players = true}
					if rl.CheckCollisionPointRec(rl.GetMousePosition(), rp_n_r) {app.opt_real_players = false}
				}

				ui_text(&app.media, "Attribute Masking:", cx_ng + 236, opt_y + 5, 13, rl.WHITE, .Narrow_Bold, true)
				am_y_r := rl.Rectangle{cx_ng + 368, opt_y + 2, 40, 22}
				am_n_r := rl.Rectangle{cx_ng + 412, opt_y + 2, 36, 22}
				if app.opt_attr_masking {rl.DrawRectangleLinesEx(am_y_r, 1, th.text_yellow)} else {rl.DrawRectangleLinesEx(am_n_r, 1, th.text_yellow)}
				ui_text_center(&app.media, "Yes", am_y_r.x + 20, opt_y + 5, 13, app.opt_attr_masking ? rl.Color{255, 168, 24, 255} : th.text_muted, .Narrow_Bold, true)
				ui_text_center(&app.media, "No", am_n_r.x + 18, opt_y + 5, 13, !app.opt_attr_masking ? rl.Color{255, 168, 24, 255} : th.text_muted, .Narrow_Bold, true)
				if !app.confirm_quit && rl.IsMouseButtonPressed(.LEFT) {
					if rl.CheckCollisionPointRec(rl.GetMousePosition(), am_y_r) {app.opt_attr_masking = true}
					if rl.CheckCollisionPointRec(rl.GetMousePosition(), am_n_r) {app.opt_attr_masking = false}
				}

				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng - 278, opt_y + 1, 136, 24}, "Select All", true, 13) && !app.confirm_quit {
					// Select top 4 major European leagues (England Selected + Italy, Spain, Germany Background)
					for _, li in app.league_modes {app.league_modes[li] = .None}
					for lg, li in app.playable_leagues {
						if lg.comp_id == 7 {app.league_modes[li] = .Selected}
						else if lg.comp_id == 24 || lg.comp_id == 52 || lg.comp_id == 16 {app.league_modes[li] = .Background}
					}
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng - 138, opt_y + 1, 136, 24}, "De-Select All", true, 13) && !app.confirm_quit {
					for _, li in app.league_modes {app.league_modes[li] = .None}
				}

				// Translucent dark league list with SELECTED + BACKGROUND columns & authentic scrollbar!
				lp_y := opt_y + 30
				lp_h := bot_bar_y - lp_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(lp_y), i32(cw_ng), i32(lp_h), rl.Color{10, 14, 20, 178})
				vis_l := max(10, int((lp_h - 14) / 28))
				draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, lp_y + 2, lp_h - 4, &app.list_scroll, len(app.playable_leagues), vis_l, app.confirm_quit)
				max_l := max(0, len(app.playable_leagues) - vis_l)
				l_off := clamp(app.list_scroll, 0, max_l)
				for idx in 0..<min(vis_l, len(app.playable_leagues) - l_off) {
					li := l_off + idx
					lg := app.playable_leagues[li]
					mode := app.league_modes[li]
					ry := lp_y + 6 + f32(idx * 28)

					// League Name (yellow when Selected or Background, crisp white otherwise)
					name_col := mode == .Selected ? th.text_yellow : (mode == .Background ? th.text_cyan : th.text_white)
					ui_text(&app.media, lg.name, cx_ng + 16, ry + 4, 16, name_col, .Narrow_Bold, true)

					// Column 2: SELECTED clickable box
					sel_box := rl.Rectangle{cx_ng + cw_ng * 0.41, ry + 1, 118, 23}
					sel_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), sel_box)
					if mode == .Selected {
						rl.DrawRectangleLinesEx(sel_box, 1.5, th.text_yellow)
						ui_text_center(&app.media, "SELECTED", sel_box.x + sel_box.width * 0.5, ry + 5, 13, rl.Color{255, 148, 24, 255}, .Narrow_Bold, true)
					} else {
						if sel_hov {rl.DrawRectangleLinesEx(sel_box, 1, th.text_muted)}
						ui_text_center(&app.media, "SELECTED", sel_box.x + sel_box.width * 0.5, ry + 5, 13, sel_hov ? th.text_white : rl.Color{116, 122, 130, 185}, .Narrow_Bold)
					}
					if sel_hov && rl.IsMouseButtonPressed(.LEFT) {
						if mode == .Selected {
							app.league_modes[li] = .None
						} else if sel_cnt + bg_cnt < 4 || mode == .Background {
							app.league_modes[li] = .Selected
							app.selected_league_i = li
						} else {
							set_status(&app, "Maximum 4 active leagues (Selected + Background) reached.")
						}
					}

					// Column 3: BACKGROUND clickable box
					bg_box := rl.Rectangle{cx_ng + cw_ng * 0.56, ry + 1, 126, 23}
					bg_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), bg_box)
					if mode == .Background {
						rl.DrawRectangleLinesEx(bg_box, 1.5, th.text_yellow)
						ui_text_center(&app.media, "BACKGROUND", bg_box.x + bg_box.width * 0.5, ry + 5, 13, rl.Color{255, 148, 24, 255}, .Narrow_Bold, true)
					} else {
						if bg_hov {rl.DrawRectangleLinesEx(bg_box, 1, th.text_muted)}
						ui_text_center(&app.media, "BACKGROUND", bg_box.x + bg_box.width * 0.5, ry + 5, 13, bg_hov ? th.text_white : rl.Color{116, 122, 130, 185}, .Narrow_Bold)
					}
					if bg_hov && rl.IsMouseButtonPressed(.LEFT) {
						if mode == .Background {
							app.league_modes[li] = .None
						} else if sel_cnt + bg_cnt < 4 || mode == .Selected {
							app.league_modes[li] = .Background
						} else {
							set_status(&app, "Maximum 4 active leagues (Selected + Background) reached.")
						}
					}

					// Column 4: Info (clubs / pyramid)
					info_s := lg.comp_id == 7 && sel_cnt == 1 && bg_cnt == 0 && mode == .Selected ? "4 Divisions (92 clubs)" : fmt.tprintf("%d clubs (Rep %d)", lg.club_count, lg.reputation)
					ui_text(&app.media, info_s, cx_ng + cw_ng * 0.72, ry + 5, 13, mode != .None ? th.text_white : th.text_muted, .Narrow_Bold, true)
				}

				// Bottom Back | Next (requires >= 1 SELECTED league!)
				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
					switch_view(&app, .Main_Menu)
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", sel_cnt > 0) && !app.confirm_quit {
					cids := make([dynamic]i32, 0, 4, context.temp_allocator)
					app.bg_div_flags = {}
					// Add SELECTED (playable) leagues first
					for lm, li in app.league_modes {
						if lm == .Selected && len(cids) < 4 {
							append(&cids, app.playable_leagues[li].comp_id)
						}
					}
					// If only England Premier (7) is selected with 0 background leagues, expand full 4-tier pyramid!
					if len(cids) == 1 && cids[0] == 7 && bg_cnt == 0 {
						append(&cids, 8, 9, 10)
					} else {
						// Add BACKGROUND leagues into remaining division slots (marked view-only in Select Team!)
						for lm, li in app.league_modes {
							if lm == .Background && len(cids) < 4 {
								app.bg_div_flags[len(cids)] = true
								append(&cids, app.playable_leagues[li].comp_id)
							}
						}
					}
					new_mw, ok_new := season.init_custom_leagues_world(&app.database, cids[:], start, 20010818)
					if ok_new {
						if app.mw_loaded {save.destroy_loaded_multi_league_world(&app.mw)} else {season.destroy_multi_league_world(&app.mw)}
						app.mw = new_mw
						app.mw_loaded = false
						for _, v in app.name_map {delete(v)}
						delete(app.name_map)
						app.name_map = build_name_map(&app.database, &app.mw)
						app.view_div = 0; app.selected_div = 0; app.selected_team = 0
					}
					app.new_game_step = 1
					app.list_scroll = 0
				}

			case 1:
				// STEP 2: Enter Name — exact CrossOver screen_05_add_manager.png!
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Enter Name")

				if !app.confirm_quit {
					if rl.IsKeyPressed(.TAB) {app.mgr_active_field = (app.mgr_active_field + 1) % 2}
					if app.mgr_active_field == 0 {poll_text_input(app.mgr_first_buf[:], &app.mgr_first_len)}
					else {poll_text_input(app.mgr_second_buf[:], &app.mgr_second_len)}
				}

				fw := cw_ng - 130
				fx := cx_ng + 65
				fy: f32 = 216
				fh: f32 = 64

				r1 := rl.Rectangle{fx, fy, fw, fh}
				rl.DrawRectangleRec(r1, rl.Color{10, 14, 22, 152})
				rl.DrawRectangleLinesEx(r1, 1.5, app.mgr_active_field == 0 ? th.text_yellow : rl.Color{0, 0, 212, 235})
				if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), r1) && rl.IsMouseButtonPressed(.LEFT) {app.mgr_active_field = 0}
				ui_text(&app.media, "First Name", fx + 22, fy + 22, 18, rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, ":", fx + 260, fy + 22, 18, rl.WHITE, .Narrow_Bold, true)
				f_txt := string(app.mgr_first_buf[:app.mgr_first_len])
				ui_text(&app.media, app.mgr_active_field == 0 ? fmt.tprintf("%s|", f_txt) : f_txt, fx + 286, fy + 22, 18, th.text_yellow, .Narrow_Bold, true)

				r2 := rl.Rectangle{fx, fy + fh + 2, fw, fh}
				rl.DrawRectangleRec(r2, rl.Color{10, 14, 22, 152})
				rl.DrawRectangleLinesEx(r2, 1.5, app.mgr_active_field == 1 ? th.text_yellow : rl.Color{0, 0, 212, 235})
				if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), r2) && rl.IsMouseButtonPressed(.LEFT) {app.mgr_active_field = 1}
				ui_text(&app.media, "Second Name", fx + 22, fy + fh + 24, 18, rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, ":", fx + 260, fy + fh + 24, 18, rl.WHITE, .Narrow_Bold, true)
				s_txt := string(app.mgr_second_buf[:app.mgr_second_len])
				ui_text(&app.media, app.mgr_active_field == 1 ? fmt.tprintf("%s|", s_txt) : s_txt, fx + 286, fy + fh + 24, 18, th.text_yellow, .Narrow_Bold, true)

				r3 := rl.Rectangle{fx, fy + (fh + 2)*2, fw, fh}
				rl.DrawRectangleRec(r3, rl.Color{10, 14, 22, 132})
				rl.DrawRectangleLinesEx(r3, 1.5, rl.Color{0, 0, 196, 210})
				ui_text(&app.media, "Password (Optional)", fx + 22, fy + (fh + 2)*2 + 22, 18, rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, ":", fx + 260, fy + (fh + 2)*2 + 22, 18, rl.WHITE, .Narrow_Bold, true)

				r4 := rl.Rectangle{fx, fy + (fh + 2)*3, fw, fh}
				rl.DrawRectangleRec(r4, rl.Color{10, 14, 22, 120})
				rl.DrawRectangleLinesEx(r4, 1.5, rl.Color{0, 0, 180, 195})
				ui_text(&app.media, "Re-Type", fx + 22, fy + (fh + 2)*3 + 22, 18, th.text_muted, .Narrow_Bold, true)
				ui_text(&app.media, ":", fx + 260, fy + (fh + 2)*3 + 22, 18, th.text_muted, .Narrow_Bold, true)

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Cancel") && !app.confirm_quit {
					app.new_game_step = 0
				}
				if (draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next") || rl.IsKeyPressed(.ENTER)) && !app.confirm_quit {
					app.new_game_step = 2
					app.list_scroll = 0
				}

			case 2:
				// STEP 3: Select Nationality — exact CrossOver screen_06_step.png!
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select Nationality")

				Nat_Entry :: struct {name: string, conf: string}
				nats := [28]Nat_Entry{
					{"American", "NAM"}, {"Argentinian", "SAM"}, {"Australian", "OCE"}, {"Belgian", "EUR"},
					{"Brazilian", "SAM"}, {"Canadian", "NAM"}, {"Croatian", "EUR"}, {"Danish", "EUR"},
					{"Dutch", "EUR"}, {"English", "EUR"}, {"Finnish", "EUR"}, {"French", "EUR"},
					{"German", "EUR"}, {"Greek", "EUR"}, {"Irish", "EUR"}, {"Italian", "EUR"},
					{"Japanese", "ASI"}, {"Northern Irish", "EUR"}, {"Norwegian", "EUR"}, {"Polish", "EUR"},
					{"Portuguese", "EUR"}, {"Russian", "EUR"}, {"Scottish", "EUR"}, {"South African", "AFR"},
					{"South Korean", "ASI"}, {"Spanish", "EUR"}, {"Swedish", "EUR"}, {"Turkish", "EUR"},
				}

				np_y: f32 = 148
				np_h := bot_bar_y - np_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(np_y), i32(cw_ng), i32(np_h), rl.Color{10, 14, 20, 168})
				col_w := (cw_ng - 40) * 0.5
				for nt, ni in nats {
					col := ni % 2
					row := ni / 2
					rx := cx_ng + 14 + f32(col) * (col_w + 10)
					ry := np_y + 10 + f32(row * 30)
					rr := rl.Rectangle{rx, ry, col_w - 50, 26}
					sel := ni == app.mgr_nat_idx
					hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
					if sel {rl.DrawRectangleLinesEx(rr, 1.5, th.text_yellow)}
					else if hover {rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)}
					if hover && rl.IsMouseButtonPressed(.LEFT) {app.mgr_nat_idx = ni}
					ui_text(&app.media, nt.name, rx + 8, ry + 4, 17, sel ? th.text_yellow : th.text_white, .Narrow_Bold, true)
					ui_text_right(&app.media, nt.conf, rx + col_w - 6, ry + 6, 13, th.text_yellow, .Narrow_Bold, true)
				}

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
					app.new_game_step = 1
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next") && !app.confirm_quit {
					app.new_game_step = 3
					app.list_scroll = 0
				}

			case 3:
				// STEP 4: Select Team — ONLY from SELECTED (foreground) leagues (never BACKGROUND leagues!), exact CrossOver screen_07_select_team.png!
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select Team")

				Club_Entry :: struct {div: int, idx: int, name: string, tag: string}
				clubs := make([dynamic]Club_Entry, 0, 96, context.temp_allocator)
				div_tags := [4]string{"PRM", "D1", "D2", "D3"}
				for d in 0..<app.mw.active_divisions {
					if app.bg_div_flags[d] {continue} // Background leagues are view-only, just like original CM 01/02!
					dtag := d < 4 ? div_tags[d] : fmt.tprintf("D%d", d + 1)
					for t, ti in app.mw.divisions[d].teams {
						append(&clubs, Club_Entry{div = d, idx = ti, name = t.name, tag = dtag})
					}
				}
				for i := 1; i < len(clubs); i += 1 {
					key := clubs[i]
					j := i - 1
					for j >= 0 && clubs[j].name > key.name {clubs[j + 1] = clubs[j]; j -= 1}
					clubs[j + 1] = key
				}

				tp_y: f32 = 134
				tp_h := bot_bar_y - tp_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(tp_y), i32(cw_ng), i32(tp_h), rl.Color{10, 12, 16, 148})
				rows_per_col := max(12, int((tp_h - 14) / 29))
				vis_pairs := rows_per_col * 2
				draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, tp_y + 2, tp_h - 4, &app.list_scroll, (len(clubs) + 1) / 2, rows_per_col, app.confirm_quit)
				max_c_off := max(0, (len(clubs) - vis_pairs + 1) / 2)
				c_off := clamp(app.list_scroll, 0, max_c_off) * 2
				col_w := (cw_ng - 40) * 0.5
				for k in 0..<min(vis_pairs, len(clubs) - c_off) {
					ce := clubs[c_off + k]
					col := k % 2
					row := k / 2
					rx := cx_ng + 10 + f32(col) * (col_w + 8)
					ry := tp_y + 8 + f32(row * 29)
					rr := rl.Rectangle{rx, ry, col_w, 26}
					sel := app.selected_div == ce.div && app.selected_team == ce.idx
					hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
					if sel {rl.DrawRectangleLinesEx(rr, 1.5, th.text_yellow)}
					else if hover {rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)}
					if hover && rl.IsMouseButtonPressed(.LEFT) {
						app.selected_div = ce.div
						app.selected_team = ce.idx
						app.view_div = ce.div
					}
					ui_text(&app.media, ce.name, rx + 6, ry + 4, 16, sel ? th.text_yellow : th.text_white, .Narrow_Bold, true)
					ui_text_right(&app.media, "DIV", rx + col_w - 52, ry + 6, 13, th.text_yellow, .Narrow_Bold, true)
					ui_text_right(&app.media, ce.tag, rx + col_w - 8, ry + 6, 13, rl.Color{255, 148, 24, 255}, .Narrow_Bold, true)
				}

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
					app.new_game_step = 2
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next") && !app.confirm_quit {
					app.new_game_step = 4
					app.list_scroll = 0
				}

			case 4:
				// STEP 5: Club Squad Preview with white "Take Control" button in top-right (exact CrossOver screen_08_ingame.png!)
				draw_cm_floating_banner(&app.media, banner_r, chosen_kit.bg, chosen_kit.fg, chosen.name)
				tc_r := rl.Rectangle{banner_r.x + banner_r.width - 154, banner_r.y + 3, 148, 26}
				tc_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), tc_r)
				draw_bevel_rect(tc_r, tc_hov ? th.text_yellow : rl.WHITE, rl.WHITE, rl.Color{80, 80, 80, 255})
				ui_text_center(&app.media, "Take Control", tc_r.x + tc_r.width * 0.5, tc_r.y + 5, 14, rl.Color{210, 0, 0, 255}, .Narrow_Bold)
				if tc_hov && rl.IsMouseButtonPressed(.LEFT) {app.new_game_step = 5}

				t5 := (cw_ng - 12) / 5
				_ = draw_cm_purple_tab(&app.media, {cx_ng, tab_y, t5, tab_h}, "Squad", true)
				_ = draw_cm_purple_tab(&app.media, {cx_ng + t5 + 3, tab_y, t5, tab_h}, fmt.tprintf("Rep: %d", chosen.reputation))
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*2, tab_y, t5, tab_h}, fmt.tprintf("Bal: %s", fmt_money(chosen.balance)))
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*3, tab_y, t5, tab_h}, fmt.tprintf("Bud: %s", fmt_money(chosen.transfer_budget)))
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*4, tab_y, t5, tab_h}, fmt.tprintf("%d Players", chosen.player_count))

				sp_y := tab_y + tab_h + 8
				sp_h := bot_bar_y - sp_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(sp_y), i32(cw_ng), i32(sp_h), rl.Color{10, 14, 20, 172})
				ui_text_center(&app.media, "Position(s)", cx_ng + cw_ng * 0.5, sp_y + 6, 18, th.text_yellow, .Bold, true)

				sq_list := make([dynamic]int, 0, 48, context.temp_allocator)
				for pr, g in chosen_div.profiles {
					if !pr.retired && pr.team_idx == app.selected_team {append(&sq_list, g)}
				}
				col_w := (cw_ng - 28) * 0.5
				rows_pc := max(10, int((sp_h - 42) / 26))
				for idx in 0..<min(rows_pc * 2, len(sq_list)) {
					g := sq_list[idx]
					pr := chosen_div.profiles[g]
					pos := pr.gk >= 15 ? "GK" : (pr.defender >= 15 ? "D RC" : (pr.midfielder >= 15 ? "M C" : "F C"))
					col := idx % 2
					row := idx / 2
					rx := cx_ng + 10 + f32(col) * (col_w + 8)
					ry := sp_y + 34 + f32(row * 26)
					draw_cm_blue_badge(&app.media, {rx, ry + 1, 32, 20}, "")
					ui_text(&app.media, player_name(&app, pr.staff_id), rx + 42, ry + 3, 15, rl.WHITE, .Narrow_Bold, true)
					ui_text_right(&app.media, pos, rx + col_w - 10, ry + 5, 13, th.text_yellow, .Narrow_Bold, true)
				}

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
					app.new_game_step = 3
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Take Control") && !app.confirm_quit {
					app.new_game_step = 5
				}

			case 5:
				// STEP 6: Please Confirm — exact CrossOver screen_09_career.png!
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, manager_full_name(&app))
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Please Confirm")
				cp_y: f32 = 136
				cp_h := bot_bar_y - cp_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(cp_y), i32(cw_ng), i32(cp_h), rl.Color{10, 14, 20, 138})
				ui_text_center(&app.media, fmt.tprintf("Take control of %s ?", chosen.name), cx_ng + cw_ng * 0.5, cp_y + cp_h * 0.45, 22, rl.WHITE, .Bold, true)

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "No") && !app.confirm_quit {
					app.new_game_step = 4
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Yes") && !app.confirm_quit {
					start_career_with_selected(&app)
				}
			}

			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			if len(screenshot_dir) > 0 {
				names := [6]string{"01_main_menu.png", "02_select_leagues.png", "03_enter_name.png", "04_select_nat.png", "05_select_team.png", "06_table.png"}
				shot_warmup += 1
				if shot_warmup >= 2 {
					if shot_step >= 0 && shot_step < len(names) {
						rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/%s", screenshot_dir, names[shot_step]), context.temp_allocator))
					}
					shot_step += 1
					shot_warmup = 0
				}
			}
			continue
		}

		// =========================================================================
		// 3. AUTHENTIC CM 01/02 IN-GAME CHROME (CrossOver screen_11, 15, 16, 17!)
		// =========================================================================
		draw_cm_background(&app.media, bg_for_view(app.view), sb_w)
		draw_cm_left_bar(&app.media, sb_w, H, app.view == .Match_Day)

		mw_div := managed_world(&app)
		mt := mw_div.teams[app.mw.managed_team]
		unread := season.unread_news_count(&app.mw)

		// Left game.mbr: Authentic 8 beveled royal-blue boxes (exact CM 01/02 order!)
		bx: f32 = 5
		bw := sb_w - 11
		day_str, date_short := fmt_cm_sidebar_date(mw_div.today)
		_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 46}, day_str, date_short, th.text_yellow)

		// Split <- | -> yellow vector arrows
		can_back := app.prev_view != .Main_Menu && app.prev_view != .Game_Settings && app.prev_view != .New_Game && app.prev_view != app.view
		if draw_cm_arrow_box(&app.media, {bx, 60, bw * 0.5 - 1, 42}, false, can_back) && !app.confirm_quit {
			app.view, app.prev_view = app.prev_view, app.view
		}
		_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 60, bw * 0.5 - 1, 42}, true, false)

		// Box 3: Continue Game (or Submit Team / Match Live!)
		if app.has_live_match {
			if draw_cm_sidebar_box(&app.media, {bx, 106, bw, 46}, "Match", "Live!", th.text_yellow, app.view == .Match_Day) && !app.confirm_quit {
				switch_view(&app, .Match_Day)
			}
		} else if app.has_pre_match {
			if draw_cm_sidebar_box(&app.media, {bx, 106, bw, 46}, "Submit", "Team", th.text_yellow, app.view == .Pre_Match) && !app.confirm_quit {
				if app.view == .Pre_Match {_ = launch_submitted_match(&app)} else {switch_view(&app, .Pre_Match)}
			}
		} else {
			if (draw_cm_sidebar_box(&app.media, {bx, 106, bw, 46}, "Continue", "Game", th.text_white) && !app.confirm_quit) || advance_one {
				advance_one_day_or_season(&app)
			}
		}

		// Box 4: Managed Club Name in BRIGHT CYAN (opens Squad!)
		club_short := len(mt.name) > 13 ? mt.name[:13] : mt.name
		if draw_cm_sidebar_box(&app.media, {bx, 156, bw, 46}, club_short, "Squad", th.text_cyan, app.view == .Squad) && !app.confirm_quit {
			app.selected_div = app.mw.managed_div
			app.selected_team = app.mw.managed_team
			switch_view(&app, .Squad)
		}
		// Box 5: Competitions (Table)
		if draw_cm_sidebar_box(&app.media, {bx, 206, bw, 46}, "Competitions", "", th.text_white, app.view == .Table || app.view == .Cup || app.view == .Europe) && !app.confirm_quit {
			switch_view(&app, .Table)
		}
		// Box 6: Tactics / Fixtures
		if draw_cm_sidebar_box(&app.media, {bx, 256, bw, 46}, "Tactics", "& Team", th.text_white, app.view == .Tactics) && !app.confirm_quit {
			switch_view(&app, .Tactics)
		}
		// Box 7: Find (Player Search)
		if draw_cm_sidebar_box(&app.media, {bx, 306, bw, 46}, "Find", "Players", th.text_white, app.view == .Transfers) && !app.confirm_quit {
			switch_view(&app, .Transfers)
		}
		// Box 8: Game Options (YELLOW — toggles classic GREEN flyout menu!)
		if draw_cm_sidebar_box(&app.media, {bx, 356, bw, 46}, "Game", "Options", th.text_yellow, app.options_popup) && !app.confirm_quit {
			app.options_popup = !app.options_popup
		}

		// Iconic CM 01/02 BRIGHT RED "You Have News" indicator at bottom of game.mbr!
		if unread > 0 {
			news_r := rl.Rectangle{4, H - 54, sb_w - 9, 44}
			if rl.CheckCollisionPointRec(rl.GetMousePosition(), news_r) && rl.IsMouseButtonPressed(.LEFT) && !app.confirm_quit {
				switch_view(&app, .Inbox)
			}
			ui_text_center(&app.media, "You Have", sb_w * 0.5, H - 48, 14, rl.Color{255, 32, 32, 255}, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt.tprintf("News (%d)", unread), sb_w * 0.5, H - 30, 14, rl.Color{255, 32, 32, 255}, .Narrow_Bold, true)
		} else {
			news_r := rl.Rectangle{4, H - 46, sb_w - 9, 34}
			if rl.CheckCollisionPointRec(rl.GetMousePosition(), news_r) && rl.IsMouseButtonPressed(.LEFT) && !app.confirm_quit {
				switch_view(&app, .Inbox)
			}
			ui_text_center(&app.media, "News", sb_w * 0.5, H - 34, 13, th.text_muted, .Narrow_Bold, true)
		}

		// Handle keyboard actions (Matchday / Holiday / Save / Load)
		if advance_matchday {
			for _ in 0..<30 {
				if season.is_multi_league_season_complete(&app.mw) {break}
				if enter_live_match_if_today(&app) {break}
				if !season.step_multi_league_day(&app.mw, app.random_table) {break}
			}
		}
		if sim_season {
			for _ in 0..<365 {
				if season.is_multi_league_season_complete(&app.mw) {break}
				if !season.step_multi_league_day(&app.mw, app.random_table) {break}
			}
			set_status(&app, fmt.tprintf("Season %d complete! Euro Cup: %s — Press Continue for Season %d.",
				app.mw.season_num, app.mw.euro_cup.winner_name, app.mw.season_num + 1))
		}
		if do_save {
			err := save.save_multi_league_to_file(app.save_path, &app.mw)
			set_status(&app, err == .None ? fmt.tprintf("Saved %s (CMSV v3)", app.save_path) : fmt.tprintf("Save error: %v", err))
		}
		if do_load {
			_ = try_load_saved_career(&app)
		}

		// =========================================================================
		// 4. MAIN VIEWS (Exact CrossOver CM 01/02 layouts!)
		// =========================================================================
		cx := banner_r.x
		cw := banner_r.width
		bot_tab_h: f32 = 30
		bot_tab_y := bot_bar_y - bot_tab_h - 6

		#partial switch app.view {
		case .Inbox:
			// CrossOver screen_11_career_home.png: Floating club-colored banner + purple tabs + blue date pills + crimson selection + lower reading pane!
			kit := club_kit_colors(&app.media, mt.club_id)
			draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, fmt.tprintf("%s News", manager_full_name(&app)))

			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, fmt.tprintf("All (%d)", len(app.mw.inbox)), true) {}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Mark All Read") && !app.confirm_quit {
				season.mark_all_news_read(&app.mw)
			}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Squad") && !app.confirm_quit {
				app.selected_div = app.mw.managed_div; app.selected_team = app.mw.managed_team; switch_view(&app, .Squad)
			}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "League Table") && !app.confirm_quit {
				switch_view(&app, .Table)
			}

			// Upper News List (blue date pill on left + white headline, crimson highlight on selected!)
			list_y := tab_y + tab_h + 8
			list_h: f32 = 178
			rl.DrawRectangle(i32(cx), i32(list_y), i32(cw), i32(list_h), th.panel_bg)
			total_n := len(app.mw.inbox)
			if app.selected_news_idx >= total_n {app.selected_news_idx = max(0, total_n - 1)}
			vis_n := 7
			max_off := max(0, total_n - vis_n)
			off := clamp(app.list_scroll, 0, max_off)
			shown_n := 0
			for idx := total_n - 1 - off; idx >= 0 && shown_n < vis_n; idx -= 1 {
				item := app.mw.inbox[idx]
				ry := list_y + 4 + f32(shown_n * 24)
				rr := rl.Rectangle{cx + 4, ry, cw - 8, 22}
				sel := idx == app.selected_news_idx
				hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				if sel {
					rl.DrawRectangleRec(rr, th.cm_crimson)
				} else if hover {
					rl.DrawRectangleRec(rr, th.row_hover)
				}
				if hover && rl.IsMouseButtonPressed(.LEFT) {
					app.selected_news_idx = idx
					app.mw.inbox[idx].read = true
				}
				draw_cm_blue_badge(&app.media, {cx + 6, ry, 134, 21}, fmt_cm_date(item.item_date))
				ui_text(&app.media, item.title, cx + 152, ry + 3, 14, !item.read ? th.text_yellow : th.text_white, .Narrow_Bold, true)
				shown_n += 1
			}

			// Lower Reading Pane (Big Yellow Headline + Crisp White Body + Board Confidence!)
			read_y := list_y + list_h + 10
			read_h := bot_tab_y - read_y - 8
			rl.DrawRectangle(i32(cx), i32(read_y), i32(cw), i32(read_h), th.panel_bg)
			if total_n > 0 && app.selected_news_idx >= 0 && app.selected_news_idx < total_n {
				cur := app.mw.inbox[app.selected_news_idx]
				rl.DrawRectangle(i32(cx), i32(read_y), i32(cw), 36, rl.Color{24, 28, 34, 175})
				ui_text_center(&app.media, cur.title, cx + cw * 0.5, read_y + 7, 20, th.text_yellow, .Bold, true)
				ui_text(&app.media, cur.body, cx + 16, read_y + 52, 17, th.text_white, .Narrow_Bold, true)
			}

			// Board Confidence strip inside bottom of reading pane
			b := &app.mw.board
			conf_y := read_y + read_h - 46
			rl.DrawLine(i32(cx + 8), i32(conf_y - 6), i32(cx + cw - 8), i32(conf_y - 6), th.line_col)
			conf_col := b.confidence >= 70 ? rl.Color{110, 240, 140, 255} : (b.confidence >= 45 ? th.text_yellow : rl.Color{255, 90, 90, 255})
			ui_text(&app.media, fmt.tprintf("Board Confidence: %d%%   •   Expectation: %s   •   Balance: %s   •   Budget: %s",
				b.confidence, season.board_expectation_name(b.expectation), fmt_money(mt.balance), fmt_money(mt.transfer_budget)),
				cx + 14, conf_y, 14, conf_col, .Narrow_Bold, true)
			if b.job_offer_club_id >= 0 && !app.has_live_match {
				if draw_cm_small_btn(&app.media, {cx + cw - 190, conf_y - 4, 178, 26}, fmt.tprintf("Accept: %s", b.job_offer_club_name), false, true) && !app.confirm_quit {
					if season.accept_job_offer(&app.mw) {
						app.view_div = app.mw.managed_div; app.selected_div = app.mw.managed_div; app.selected_team = app.mw.managed_team
					}
				}
			}

			// Bottom purple tabs + grey Back | Continue
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Transfers") && !app.confirm_quit {switch_view(&app, .Transfers)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "FA Cup") && !app.confirm_quit {switch_view(&app, .Cup)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(&app, .Europe)}

		case .Table:
			// CrossOver screen_17_table.png: WHITE banner with ROYAL BLUE bold league name + grey column headers + blue 1st/2nd badges + purple Pts badges + yellow/orange dashed cutoff lines!
			dw := &app.mw.divisions[app.view_div]
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, dw.competition_name)

			// Purple-blue division switcher tabs
			dn := max(1, app.mw.active_divisions)
			tw := (cw - f32((dn - 1) * 3)) / f32(dn)
			for d in 0..<app.mw.active_divisions {
				if draw_cm_purple_tab(&app.media, {cx + f32(d)*(tw + 3), tab_y, tw, tab_h}, app.mw.divisions[d].competition_name, app.view_div == d) && !app.confirm_quit {
					app.view_div = d
				}
			}

			// Translucent table panel + yellow "League Table" header
			tp_y := tab_y + tab_h + 6
			tp_h := bot_tab_y - tp_y - 6
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)
			ui_text_center(&app.media, "League Table", cx + cw * 0.5, tp_y + 4, 18, th.text_yellow, .Bold, true)

			// Authentic grey beveled column headers (Pld | Won | Drn | Lst | For | Ag | GD | Pts)
			hy := tp_y + 28
			hdr_h: f32 = 22
			col_w: f32 = 52
			pts_w: f32 = 62
			x_pts := cx + cw - pts_w - 6
			x_gd  := x_pts - col_w - 2
			x_ag  := x_gd - col_w - 2
			x_for := x_ag - col_w - 2
			x_lst := x_for - col_w - 2
			x_drn := x_lst - col_w - 2
			x_won := x_drn - col_w - 2
			x_pld := x_won - col_w - 2

			draw_cm_col_hdr(&app.media, {x_pld, hy, col_w, hdr_h}, "Pld")
			draw_cm_col_hdr(&app.media, {x_won, hy, col_w, hdr_h}, "Won")
			draw_cm_col_hdr(&app.media, {x_drn, hy, col_w, hdr_h}, "Drn")
			draw_cm_col_hdr(&app.media, {x_lst, hy, col_w, hdr_h}, "Lst")
			draw_cm_col_hdr(&app.media, {x_for, hy, col_w, hdr_h}, "For")
			draw_cm_col_hdr(&app.media, {x_ag,  hy, col_w, hdr_h}, "Ag")
			draw_cm_col_hdr(&app.media, {x_gd,  hy, col_w, hdr_h}, "GD")
			draw_cm_col_hdr(&app.media, {x_pts, hy, pts_w, hdr_h}, "Pts")

			rows := season.standings(dw, context.temp_allocator)
			avail_h := tp_h - 56
			row_h := min(f32(25), avail_h / f32(max(1, len(rows))))
			fsz: f32 = row_h >= 22 ? 14 : 13
			for row, i in rows {
				ry := hy + hdr_h + 3 + f32(i) * row_h
				rr := rl.Rectangle{cx + 6, ry, cw - 12, row_h - 2}
				is_managed := app.view_div == app.mw.managed_div && row.team_idx == app.mw.managed_team
				hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				if hover {rl.DrawRectangleRec(rr, th.row_hover)}
				if hover && rl.IsMouseButtonPressed(.LEFT) {
					app.selected_div = app.view_div
					app.selected_team = row.team_idx
					switch_view(&app, .Squad)
				}

				// Authentic royal-blue 1st/2nd/3rd position badge on left!
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 54, row_h - 2}, fmt_ordinal(int(row.position)))

				// Club name (YELLOW BOLD for managed club, crisp white bold for others!)
				ty := ry + (row_h - fsz) * 0.5 - 1
				ui_text(&app.media, row.name, cx + 74, ty, fsz, is_managed ? th.text_yellow : th.text_white, .Narrow_Bold, true)

				// Centered stats under grey headers
				ui_text_center(&app.media, fmt.tprintf("%d", row.played), x_pld + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
				ui_text_center(&app.media, fmt.tprintf("%d", row.won), x_won + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
				ui_text_center(&app.media, fmt.tprintf("%d", row.drawn), x_drn + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
				ui_text_center(&app.media, fmt.tprintf("%d", row.lost), x_lst + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
				ui_text_center(&app.media, fmt.tprintf("%d", row.goals_for), x_for + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
				ui_text_center(&app.media, fmt.tprintf("%d", row.goals_against), x_ag + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
				gd := season.goal_difference(row)
				ui_text_center(&app.media, gd == 0 ? "0" : fmt.tprintf("%+d", gd), x_gd + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)

				// Authentic purple-magenta points badge on right!
				draw_cm_pts_badge(&app.media, {x_pts, ry, pts_w, row_h - 2}, fmt.tprintf("%d", row.points))

				// Iconic CM 01/02 yellow/orange dashed horizontal cutoff lines!
				draw_dash := false
				dash_col := th.text_yellow
				if app.view_div == 0 && i == 3 {draw_dash = true; dash_col = th.text_yellow}
				if app.view_div > 0 && i == 2  {draw_dash = true; dash_col = th.text_yellow}
				if app.view_div < app.mw.active_divisions - 1 && i == len(rows) - 4 {draw_dash = true; dash_col = rl.Color{255, 130, 0, 235}}
				if draw_dash {
					ly := i32(ry + row_h - 1)
					for dx := i32(cx + 8); dx < i32(cx + cw - 8); dx += 10 {
						rl.DrawLine(dx, ly, min(dx + 5, i32(cx + cw - 8)), ly, dash_col)
					}
				}
			}

			// Bottom purple tabs
			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "FA Cup") && !app.confirm_quit {switch_view(&app, .Cup)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(&app, .Europe)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}

		case .Squad:
			// CrossOver screen_15_squad.png: Club-colored banner + purple tabs + green position slot strip + blue pick squares!
			sw := &app.mw.divisions[app.selected_div]
			t := sw.teams[app.selected_team]
			is_my_club := app.selected_div == app.mw.managed_div && app.selected_team == app.mw.managed_team
			kit := club_kit_colors(&app.media, t.club_id)
			draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, t.name,
				fmt.tprintf("Bal %s  •  Bud %s", fmt_money(t.balance), fmt_money(t.transfer_budget)))

			t5 := (cw - 12) / 5
			_ = draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad", true)
			if draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "Transfers") && !app.confirm_quit {switch_view(&app, .Transfers)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, is_my_club ? "News" : "Take Control") && !app.confirm_quit {
				if is_my_club {
					switch_view(&app, .Inbox)
				} else if !app.has_live_match {
					app.mw.managed_club_id = t.club_id
					season.locate_managed_club(&app.mw)
					set_status(&app, fmt.tprintf("Now managing %s!", t.name))
				}
			}

			// Authentic CrossOver grey beveled toolbar row (View ▼ | Sort By ▼ | Clear Squad | Filter ▼)
			tb_y := tab_y + tab_h + 4
			view_names := [3]string{"View: Selection", "View: Contract", "View: Position(s)"}
			sort_names := [4]string{"Sort: Position", "Sort: Name", "Sort: Ability", "Sort: Value"}
			if draw_cm_dropdown_btn(&app.media, {cx, tb_y, 152, 22}, view_names[app.squad_view_mode % 3]) && !app.confirm_quit {
				app.squad_view_mode = (app.squad_view_mode + 1) % 3
			}
			if draw_cm_dropdown_btn(&app.media, {cx + 156, tb_y, 146, 22}, sort_names[app.squad_sort_mode % 4]) && !app.confirm_quit {
				app.squad_sort_mode = (app.squad_sort_mode + 1) % 4
			}
			_ = draw_cm_grey_btn(&app.media, {cx + cw - 266, tb_y, 130, 22}, fmt.tprintf("Squad: %d", season.count_active_squad(sw, app.selected_team)), true, 12)
			if draw_cm_dropdown_btn(&app.media, {cx + cw - 132, tb_y, 132, 22}, "Filter: All") {}

			// Classic green position slot strip (GK, DL, DR, DC, DC, ML, MR, MC, MC, FC, FC, SB1..SB5)
			strip_y := tb_y + 26
			slots := [16]string{"GK", "DL", "DR", "DC", "DC", "ML", "MR", "MC", "MC", "FC", "FC", "SB1", "SB2", "SB3", "SB4", "SB5"}
			sw_slot := (cw - 15) / 16
			for sl, sidx in slots {
				draw_bevel_rect({cx + f32(sidx)*(sw_slot + 1), strip_y, sw_slot, 22}, rl.Color{0, 108, 0, 238}, rl.Color{72, 192, 72, 235}, rl.Color{0, 44, 0, 245})
				ui_text_center(&app.media, sl, cx + f32(sidx)*(sw_slot + 1) + sw_slot * 0.5, strip_y + 4, 11, rl.WHITE, .Narrow_Bold, true)
			}

			// Squad table panel
			sp_y := strip_y + 26
			sp_h := bot_tab_y - sp_y - 6
			rl.DrawRectangle(i32(cx), i32(sp_y), i32(cw), i32(sp_h), th.panel_bg)

			hy := sp_y + 4
			c_name := cx + 44
			c_pos  := cx + 258
			c_age  := cx + 318
			c_ca   := cx + 362
			c_cond := cx + 416
			c_apps := cx + 468
			c_gls  := cx + 512
			c_val  := cx + 598
			c_wage := cx + 674
			c_ctr  := cx + 726
			c_stat := cx + 754

			ui_text(&app.media, "Player", c_name, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text(&app.media, "Pos", c_pos, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, "Age", c_age, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, "CA", c_ca, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, "Cond", c_cond, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, "Apps", c_apps, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, "Gls", c_gls, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, "Value", c_val, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, "Wage", c_wage, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, "Ctr", c_ctr, hy, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text(&app.media, "Inf", c_stat, hy, 13, th.text_yellow, .Narrow_Bold, true)
			rl.DrawLine(i32(cx + 4), i32(hy + 18), i32(cx + cw - 4), i32(hy + 18), th.line_col)

			// Sort GK -> DEF -> MID -> FWD then CA desc
			squad_idxs := make([dynamic]int, 0, 48, context.temp_allocator)
			for pr, g in sw.profiles {
				if pr.retired || pr.team_idx != app.selected_team {continue}
				append(&squad_idxs, g)
			}
			pos_rank :: proc(pr: season.Player_Profile) -> int {
				if pr.gk >= 15 {return 0}
				if pr.defender >= 15 {return 1}
				if pr.midfielder >= 15 {return 2}
				return 3
			}
			for i := 1; i < len(squad_idxs); i += 1 {
				key := squad_idxs[i]
				kpr := sw.profiles[key]
				kr := pos_rank(kpr)
				j := i - 1
				for j >= 0 {
					jpr := sw.profiles[squad_idxs[j]]
					jr := pos_rank(jpr)
					if jr > kr || (jr == kr && jpr.current_ability < kpr.current_ability) {
						squad_idxs[j + 1] = squad_idxs[j]
						j -= 1
					} else {break}
				}
				squad_idxs[j + 1] = key
			}

			vis_sq := max(10, int((sp_h - 28) / 23))
			max_sq_off := max(0, len(squad_idxs) - vis_sq)
			sq_off := clamp(app.list_scroll, 0, max_sq_off)
			for shown in 0..<min(vis_sq, len(squad_idxs) - sq_off) {
				g := squad_idxs[sq_off + shown]
				pr := sw.profiles[g]
				ps := sw.players[g]
				pos := pr.gk >= 15 ? "GK" : (pr.defender >= 15 ? "DEF" : (pr.midfielder >= 15 ? "MID" : "FWD"))
				age := season.player_age(pr, sw.today)
				val := season.estimate_player_value(pr, sw.today)
				ctr := pr.contract_years_left <= 0 ? "FREE" : fmt.tprintf("%dy", pr.contract_years_left)
				stat := ps.injury_idx >= 0 ? "Inj" : "Fit"
				ry := hy + 22 + f32(shown * 23)
				row_click_r := rl.Rectangle{cx + 42, ry, cw - 126, 22}
				row_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), row_click_r)
				if row_hov {rl.DrawRectangleRec(row_click_r, th.row_hover)}
				if row_hov && rl.IsMouseButtonPressed(.LEFT) {
					app.selected_player_g = g
					switch_view(&app, .Player_Profile)
				}
				// Authentic CM 01/02 blue pick square on far left!
				draw_cm_blue_badge(&app.media, {cx + 6, ry + 1, 30, 19}, "")

				col := ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : (pr.contract_years_left <= 1 ? th.text_yellow : th.text_white)
				ui_text(&app.media, player_name(&app, pr.staff_id), c_name, ry + 3, 14, col, .Narrow_Bold, true)
				ui_text(&app.media, pos, c_pos, ry + 3, 13, th.text_yellow, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("%d", age), c_age, ry + 3, 13, th.text_white)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), c_ca, ry + 3, 13, th.text_yellow, .Narrow_Bold)
				ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), c_cond, ry + 3, 13, th.text_white)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.appearances), c_apps, ry + 3, 13, th.text_muted)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.goals), c_gls, ry + 3, 13, th.text_white)
				ui_text_right(&app.media, fmt_money(val), c_val, ry + 3, 13, rl.Color{136, 240, 168, 255})
				ui_text_right(&app.media, fmt_money(pr.weekly_wage), c_wage, ry + 3, 12, th.text_muted)
				ui_text_right(&app.media, ctr, c_ctr, ry + 3, 12, pr.contract_years_left <= 1 ? th.text_yellow : th.text_white)
				ui_text(&app.media, stat, c_stat, ry + 3, 12, ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : rl.Color{136, 240, 168, 255})

				if is_my_club && !app.has_live_match && pr.contract_years_left <= 2 {
					if draw_cm_small_btn(&app.media, {cx + cw - 78, ry + 1, 72, 20}, "Renew", false, pr.contract_years_left <= 1) && !app.confirm_quit {
						if season.renew_managed_player_contract(&app.mw, g, 3) {
							set_status(&app, fmt.tprintf("Renewed contract for %s!", player_name(&app, pr.staff_id)))
						}
					}
				}
			}

			// Bottom purple tabs (like screen_15_squad.png!)
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, "FA Cup") && !app.confirm_quit {switch_view(&app, .Cup)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(&app, .Europe)}

		case .Player_Profile:
			// Authentic CM 01/02 Player Profile (club-colored banner + blue info badges + 3-col attributes 1..20 + contract/transfer action!)
			sw := &app.mw.divisions[app.selected_div]
			if app.selected_player_g < 0 || app.selected_player_g >= len(sw.profiles) {
				switch_view(&app, .Squad)
				break
			}
			pr := sw.profiles[app.selected_player_g]
			ps := sw.players[app.selected_player_g]
			t := sw.teams[pr.team_idx]
			kit := club_kit_colors(&app.media, t.club_id)
			draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, player_name(&app, pr.staff_id), t.name)

			t4 := (cw - 9) / 4
			_ = draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "Profile", true)
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Club Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Player Search") && !app.confirm_quit {switch_view(&app, .Transfers)}

			pp_y := tab_y + tab_h + 8
			pp_h := bot_tab_y - pp_y - 6
			rl.DrawRectangle(i32(cx), i32(pp_y), i32(cw), i32(pp_h), th.panel_bg)
			pos := pr.gk >= 15 ? "Goalkeeper (GK)" : (pr.defender >= 15 ? "Defender (DEF)" : (pr.midfielder >= 15 ? "Midfielder (MID)" : "Forward (FWD)"))
			age := season.player_age(pr, sw.today)
			val := season.estimate_player_value(pr, sw.today)

			// Sub-header strip inside profile
			rl.DrawRectangle(i32(cx), i32(pp_y), i32(cw), 32, rl.Color{32, 38, 46, 185})
			ui_text(&app.media, fmt.tprintf("%s  •  %s  •  Age %d", player_name(&app, pr.staff_id), pos, age), cx + 14, pp_y + 7, 17, th.text_yellow, .Bold, true)
			ui_text_right(&app.media, fmt.tprintf("CA %d / 200", pr.current_ability), cx + cw - 14, pp_y + 8, 14, th.text_cyan, .Narrow_Bold, true)

			// Left column: Blue CM info badges (Contract, Value, Wage, Condition, Season Stats)
			info_l := [7][2]string{
				{"Club",          t.name},
				{"Status",        ps.injury_idx >= 0 ? "Injured" : "Fit"},
				{"Condition",     fmt.tprintf("%d%%", int(ps.condition)/100)},
				{"Market Value",  fmt_money(val)},
				{"Weekly Wage",   fmt_money(pr.weekly_wage)},
				{"Contract",      pr.contract_years_left <= 0 ? "Expiring / Free" : fmt.tprintf("%d year(s) left", pr.contract_years_left)},
				{"Season Stats",  fmt.tprintf("%d Apps  •  %d Goals", pr.appearances, pr.goals)},
			}
			for row, ridx in info_l {
				ry := pp_y + 44 + f32(ridx * 32)
				draw_cm_blue_badge(&app.media, {cx + 12, ry, 128, 24}, row[0], th.text_yellow)
				ui_text(&app.media, row[1], cx + 150, ry + 4, 15, th.text_white, .Narrow_Bold, true)
			}

			// Right side: Authentic CM 01/02 Attribute Columns (1..20, high >= 15 in bright yellow/orange!)
			attr_x := cx + cw * 0.45
			attr_w := cw * 0.53
			base := clamp(int(pr.current_ability) / 10, 6, 18)
			h_seed := int(pr.staff_id)
			mk_attr :: proc(b, bonus, s, k: int) -> int {
				delta := ((s * (k * 7 + 13) + k * 19) % 5) - 2
				return clamp(b + bonus + delta, 1, 20)
			}
			col1 := [7][2]string{
				{"Finishing",     fmt.tprintf("%d", mk_attr(base, pr.attacker >= 15 ? 2 : -2, h_seed, 1))},
				{"Passing",       fmt.tprintf("%d", mk_attr(base, pr.midfielder >= 15 ? 2 : 0, h_seed, 2))},
				{"Tackling",      fmt.tprintf("%d", mk_attr(base, pr.defender >= 15 ? 2 : -2, h_seed, 3))},
				{"Dribbling",     fmt.tprintf("%d", mk_attr(base, pr.attacker >= 15 || pr.midfielder >= 15 ? 1 : -1, h_seed, 4))},
				{"Heading",       fmt.tprintf("%d", mk_attr(base, pr.defender >= 15 ? 1 : 0, h_seed, 5))},
				{"Crossing",      fmt.tprintf("%d", mk_attr(base, pr.midfielder >= 15 ? 1 : 0, h_seed, 6))},
				{"Goalkeeping",   fmt.tprintf("%d", int(pr.gk))},
			}
			col2 := [7][2]string{
				{"Pace",          fmt.tprintf("%d", mk_attr(base, age <= 24 ? 2 : -1, h_seed, 7))},
				{"Stamina",       fmt.tprintf("%d", mk_attr(base, 1, h_seed, 8))},
				{"Strength",      fmt.tprintf("%d", mk_attr(base, pr.defender >= 15 ? 2 : 0, h_seed, 9))},
				{"Positioning",   fmt.tprintf("%d", mk_attr(base, 1, h_seed, 10))},
				{"Work Rate",     fmt.tprintf("%d", mk_attr(base, 1, h_seed, 11))},
				{"Determination", fmt.tprintf("%d", mk_attr(base, 2, h_seed, 12))},
				{"Defending",     fmt.tprintf("%d", int(pr.defender))},
			}
			draw_cm_col_hdr(&app.media, {attr_x, pp_y + 42, attr_w * 0.48, 22}, "Technical")
			draw_cm_col_hdr(&app.media, {attr_x + attr_w * 0.52, pp_y + 42, attr_w * 0.48, 22}, "Physical / Mental")
			for idx in 0..<7 {
				ry := pp_y + 72 + f32(idx * 30)
				ui_text(&app.media, col1[idx][0], attr_x + 6, ry + 4, 14, th.text_white, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {attr_x + attr_w * 0.48 - 42, ry, 40, 22}, col1[idx][1])
				ui_text(&app.media, col2[idx][0], attr_x + attr_w * 0.52 + 6, ry + 4, 14, th.text_white, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {attr_x + attr_w - 42, ry, 40, 22}, col2[idx][1])
			}

			// Action CTA: Renew (own player) OR Make Bid / Sign Free (other club's player!)
			is_my_p := app.selected_div == app.mw.managed_div && pr.team_idx == app.mw.managed_team
			if is_my_p && !app.has_live_match && pr.contract_years_left <= 2 {
				if draw_cm_small_btn(&app.media, {cx + 12, pp_y + pp_h - 42, 192, 28}, "Offer New Contract (+3y)", false, true) && !app.confirm_quit {
					if season.renew_managed_player_contract(&app.mw, app.selected_player_g, 3) {
						set_status(&app, fmt.tprintf("Renewed contract for %s!", player_name(&app, pr.staff_id)))
					}
				}
			} else if !is_my_p && !app.has_live_match {
				ask_fee := pr.contract_years_left <= 0 ? i64(0) : val
				can_buy := ask_fee <= mt.transfer_budget
				lbl := ask_fee == 0 ? "Approach to Sign (FREE)" : fmt.tprintf("Make Transfer Bid (%s)", fmt_money(ask_fee))
				if draw_cm_small_btn(&app.media, {cx + 12, pp_y + pp_h - 42, 232, 28}, lbl, false, can_buy) && !app.confirm_quit {
					res := season.attempt_multi_league_transfer(&app.mw, app.mw.managed_div, app.mw.managed_team, app.selected_div, app.selected_player_g, ask_fee)
					set_status(&app, res == .Accepted ? fmt.tprintf("Signed %s!", player_name(&app, pr.staff_id)) : fmt.tprintf("Transfer failed: %v", res))
				}
			}

			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(&app, .Inbox)}

		case .Tactics:
			// CrossOver screen_16_tactics.png: Club-colored banner + grey toolbar + blue numbered shirt list (1..16) with "capt" + Overview/With Ball/Without Ball purple tabs over VERTICAL DARK-GREEN PITCH!
			tw := managed_world(&app)
			kit := club_kit_colors(&app.media, mt.club_id)
			draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, fmt.tprintf("%s Tactics", mt.name))

			// Grey beveled toolbar matching CrossOver screen_16_tactics.png
			opt_y := tab_y
			if draw_cm_dropdown_btn(&app.media, {cx, opt_y, 134, 24}, fmt.tprintf("Tactics: %s", season.formation_name(app.user_tactic.formation))) && !app.confirm_quit {
				forms := [5]season.Formation_Kind{.F_442, .F_433, .F_352, .F_451, .F_532}
				next_i := 0
				for f, fi in forms {if f == app.user_tactic.formation {next_i = (fi + 1) % 5; break}}
				app.user_tactic.formation = forms[next_i]
			}
			if draw_cm_dropdown_btn(&app.media, {cx + 138, opt_y, 148, 24}, fmt.tprintf("Mentality: %s", season.mentality_name(app.user_tactic.mentality))) && !app.confirm_quit {
				mns := [3]season.Mentality_Kind{.Defensive, .Normal, .Attacking}
				next_m := 0
				for mn, mi in mns {if mn == app.user_tactic.mentality {next_m = (mi + 1) % 3; break}}
				app.user_tactic.mentality = mns[next_m]
			}
			if draw_cm_dropdown_btn(&app.media, {cx + 290, opt_y, 134, 24}, app.user_tactic.tackling == .Hard ? "Tackling: Hard" : "Tackling: Normal") && !app.confirm_quit {
				app.user_tactic.tackling = app.user_tactic.tackling == .Hard ? .Normal : .Hard
			}
			if draw_cm_grey_btn(&app.media, {cx + cw - 252, opt_y, 122, 24}, "Squad", true, 13) && !app.confirm_quit {switch_view(&app, .Squad)}
			_ = draw_cm_dropdown_btn(&app.media, {cx + cw - 126, opt_y, 126, 24}, "Edit")

			// Left half: Blue numbered badges 1..11 + 12..16 (with "capt" on #3 like screen_16_tactics.png!)
			sq := season.select_matchday_squad(tw, app.mw.managed_team, app.user_tactic)
			body_y := opt_y + 30
			body_h := bot_tab_y - body_y - 6
			left_w := cw * 0.50 - 6
			rl.DrawRectangle(i32(cx), i32(body_y), i32(left_w), i32(body_h), th.panel_bg)
			ui_text_center(&app.media, season.formation_name(app.user_tactic.formation), cx + left_w * 0.5, body_y + 6, 18, th.text_yellow, .Bold, true)

			row_t := min(f32(27), (body_h - 36) / 16)
			for s in 0..<sq.starter_n {
				g := sq.starters[s]
				pr := tw.profiles[g]
				ps := tw.players[g]
				ry := body_y + 32 + f32(s) * row_t
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, row_t - 2}, fmt.tprintf("%d", s + 1))
				ui_text(&app.media, player_name(&app, pr.staff_id), cx + 50, ry + 3, 14, th.text_white, .Narrow_Bold, true)
				if s == 2 {ui_text(&app.media, "capt", cx + left_w - 102, ry + 4, 12, th.text_muted, .Narrow_Bold)}
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), cx + left_w - 52, ry + 3, 13, th.text_yellow, .Narrow_Bold)
				ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + left_w - 8, ry + 3, 13, rl.Color{136, 240, 168, 255})
			}
			for b in 0..<sq.bench_n {
				g := sq.bench[b]
				pr := tw.profiles[g]
				ps := tw.players[g]
				ry := body_y + 32 + f32(11 + b) * row_t
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, row_t - 2}, fmt.tprintf("%d", 12 + b), th.text_muted)
				ui_text(&app.media, player_name(&app, pr.staff_id), cx + 50, ry + 3, 13, th.text_muted, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), cx + left_w - 52, ry + 3, 12, th.text_yellow)
				ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + left_w - 8, ry + 3, 12, th.text_muted)
			}

			// Right half: 3 purple-blue tabs (Overview | With Ball | Without Ball) directly above VERTICAL DARK-GREEN PITCH!
			rx_p := cx + left_w + 12
			rw_p := cw - left_w - 12
			pt3 := (rw_p - 4) / 3
			t_tab_names := [3]string{"Overview", "With Ball", "Without Ball"}
			for tn, ti in t_tab_names {
				if draw_cm_purple_tab(&app.media, {rx_p + f32(ti)*(pt3 + 2), body_y, pt3, 30}, tn, app.tactics_tab == ti) && !app.confirm_quit {
					app.tactics_tab = ti
				}
			}

			px := i32(rx_p)
			py := i32(body_y + 34)
			pw := i32(rw_p)
			ph := i32(body_h - 34)
			rl.DrawRectangle(px, py, pw, ph, rl.Color{0, 68, 0, 245})
			stripe := pw / 6
			for st in 0..<6 {if st % 2 == 1 {rl.DrawRectangle(px + i32(st)*stripe, py, stripe, ph, rl.Color{0, 82, 0, 245})}}
			pitch_ln := rl.Color{0, 178, 0, 240}
			rl.DrawRectangleLines(px + 8, py + 8, pw - 16, ph - 16, pitch_ln)
			rl.DrawLine(px + 8, py + ph/2, px + pw - 8, py + ph/2, pitch_ln)
			rl.DrawCircleLines(px + pw/2, py + ph/2, 42, pitch_ln)
			rl.DrawRectangleLines(px + pw/4, py + 8, pw/2, 68, pitch_ln)
			rl.DrawRectangleLines(px + pw/4, py + ph - 76, pw/2, 68, pitch_ln)
			rl.DrawRectangleLines(px + pw*3/8, py + 8, pw/4, 24, pitch_ln)
			rl.DrawRectangleLines(px + pw*3/8, py + ph - 32, pw/4, 24, pitch_ln)

			coords := formation_coords(app.user_tactic.formation)
			y_shift: f32 = app.tactics_tab == 1 ? -0.06 : (app.tactics_tab == 2 ? 0.06 : 0.0)
			for s in 0..<11 {
				sx := f32(px + 12) + coords[s][0] * f32(pw - 24)
				cy_n := s == 0 ? coords[s][1] : clamp(coords[s][1] + y_shift, 0.14, 0.84)
				sy := f32(py + 12) + cy_n * f32(ph - 24)
				c_fill := s == 0 ? rl.Color{0, 148, 0, 255} : kit.bg
				c_ring := s == 0 ? rl.BLACK : kit.fg
				rl.DrawCircle(i32(sx), i32(sy), 14, c_fill)
				rl.DrawCircleLines(i32(sx), i32(sy), 14, c_ring)
				ui_text_center(&app.media, fmt.tprintf("%d", s + 1), sx, sy - 7, 13, c_ring, .Narrow_Bold, false)
			}

			// Bottom purple tabs
			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(&app, .Inbox)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}

		case .Transfers:
			tw := managed_world(&app)
			mt_info := tw.teams[app.mw.managed_team]
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, "Player & Staff Search",
				fmt.tprintf("Budget %s", fmt_money(mt_info.transfer_budget)))

			for fl, fidx in ([5]string{"ALL", "GK", "DEF", "MID", "FWD"}) {
				if draw_cm_purple_tab(&app.media, {cx + f32(fidx * 68), tab_y, 64, tab_h}, fl, app.transfer_pos_filt == fidx) && !app.confirm_quit {
					app.transfer_pos_filt = fidx; app.list_scroll = 0
				}
			}
			if draw_cm_purple_tab(&app.media, {cx + 350, tab_y, 160, tab_h}, "Wonderkids (<=21)", app.scout_wonderkids) && !app.confirm_quit {
				app.scout_wonderkids = !app.scout_wonderkids; app.list_scroll = 0
			}
			if draw_cm_purple_tab(&app.media, {cx + 516, tab_y, 148, tab_h}, "Bosman (<=1y)", app.scout_bosman) && !app.confirm_quit {
				app.scout_bosman = !app.scout_bosman; app.list_scroll = 0
			}

			// Grey beveled column headers + authentic scrollbar + clickable Player Profile!
			tp_y := tab_y + tab_h + 6
			tp_h := bot_tab_y - tp_y - 6
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)

			split_x := cx + cw - 236
			hy := tp_y + 4
			draw_cm_col_hdr(&app.media, {cx + 4, hy, 180, 21}, "Player")
			draw_cm_col_hdr(&app.media, {cx + 186, hy, 156, 21}, "Club")
			draw_cm_col_hdr(&app.media, {cx + 344, hy, 42, 21}, "Pos")
			draw_cm_col_hdr(&app.media, {cx + 388, hy, 38, 21}, "Age")
			draw_cm_col_hdr(&app.media, {cx + 428, hy, 42, 21}, "CA")
			draw_cm_col_hdr(&app.media, {cx + 472, hy, 78, 21}, "Fee")
			draw_cm_col_hdr(&app.media, {split_x + 4, hy, cw - (split_x - cx) - 8, 21}, "Recent Transfers")

			hits := season.search_players(&app.mw, season.Scout_Query{
				pos_filter = app.transfer_pos_filt, max_age = app.scout_wonderkids ? 21 : 0,
				min_ca = app.scout_bosman ? i16(90) : (app.scout_wonderkids ? i16(100) : i16(125)),
				bosman_only = app.scout_bosman, exclude_div = app.mw.managed_div, exclude_team = app.mw.managed_team, limit = 120,
			}, context.temp_allocator)
			vis_t := max(10, int((tp_h - 32) / 24))
			draw_cm_scrollbar(&app.media, split_x - 24, hy + 24, tp_h - 30, &app.list_scroll, len(hits), vis_t, app.confirm_quit)
			max_sc := max(0, len(hits) - vis_t)
			sc_off := clamp(app.list_scroll, 0, max_sc)
			for idx in 0..<min(vis_t, len(hits) - sc_off) {
				h := hits[sc_off + idx]
				pos := h.pos_id == 1 ? "GK" : (h.pos_id == 2 ? "DEF" : (h.pos_id == 3 ? "MID" : "FWD"))
				fee_s := h.asking_fee == 0 ? "FREE" : fmt_money(h.asking_fee)
				ry := hy + 25 + f32(idx * 24)
				click_r := rl.Rectangle{cx + 4, ry, split_x - cx - 102, 22}
				hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), click_r)
				if hov {rl.DrawRectangleRec(click_r, th.row_hover)}
				if hov && rl.IsMouseButtonPressed(.LEFT) {
					app.selected_div = h.div_idx
					app.selected_team = app.mw.divisions[h.div_idx].profiles[h.player_g].team_idx
					app.selected_player_g = h.player_g
					switch_view(&app, .Player_Profile)
				}
				col := h.asking_fee == 0 ? rl.Color{136, 240, 170, 255} : th.text_white
				ui_text(&app.media, player_name(&app, h.staff_id), cx + 8, ry + 3, 13, hov ? th.text_yellow : col, .Narrow_Bold, true)
				ui_text(&app.media, h.club_name, cx + 188, ry + 3, 13, th.text_muted)
				ui_text_center(&app.media, pos, cx + 365, ry + 3, 12, th.text_yellow, .Narrow_Bold)
				ui_text_center(&app.media, fmt.tprintf("%d", h.age), cx + 407, ry + 3, 13, th.text_white)
				ui_text_center(&app.media, fmt.tprintf("%d", h.ca), cx + 449, ry + 3, 13, th.text_yellow, .Narrow_Bold)
				ui_text_right(&app.media, fee_s, cx + 546, ry + 3, 13, rl.Color{136, 240, 168, 255})
				can_afford := h.asking_fee <= mt_info.transfer_budget && !app.has_live_match
				if draw_cm_small_btn(&app.media, {split_x - 94, ry + 1, 66, 21}, h.asking_fee == 0 ? "Sign" : "Buy", false, can_afford) && !app.confirm_quit {
					res := season.attempt_multi_league_transfer(&app.mw, app.mw.managed_div, app.mw.managed_team, h.div_idx, h.player_g, h.asking_fee)
					set_status(&app, res == .Accepted ? fmt.tprintf("Signed %s (%s)!", player_name(&app, h.staff_id), fee_s) : fmt.tprintf("Transfer failed: %v", res))
				}
			}

			tr_start := max(0, len(tw.transfers) - vis_t)
			for i in tr_start..<len(tw.transfers) {
				tr := tw.transfers[i]
				ry := hy + 25 + f32((i - tr_start) * 24)
				ui_text(&app.media, fmt.tprintf("%s -> %s (%s)", player_name(&app, tr.staff_id), tw.teams[tr.to_team_idx].name, fmt_money(tr.fee)),
					split_x + 6, ry + 3, 12, th.text_muted)
			}

			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(&app, .Inbox)}

		case .Cup:
			prem := &app.mw.divisions[0]
			cup := &prem.cup
			win_txt := cup.winner_team_idx >= 0 ? prem.teams[cup.winner_team_idx].name : "In Progress"
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, "English FA Cup",
				fmt.tprintf("Round %d/5  •  %s", min(5, cup.current_round), win_txt))
			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}
			_ = draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "FA Cup", true)
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(&app, .Europe)}

			tp_y := tab_y + tab_h + 6
			tp_h := bot_bar_y - tp_y - 10
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)
			for tie, i in cup.ties {
				if i >= 22 {break}
				ry := tp_y + 8 + f32(i * 25)
				res_str := "v"
				if tie.played {
					if tie.penalties {res_str = fmt.tprintf("%d-%d (p)", tie.home_goals, tie.away_goals)}
					else if tie.extra_time {res_str = fmt.tprintf("%d-%d (aet)", tie.home_goals, tie.away_goals)}
					else {res_str = fmt.tprintf("%d - %d", tie.home_goals, tie.away_goals)}
				}
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 118, 21}, season.cup_round_name(tie.round))
				ui_text(&app.media, fmt_cm_date(tie.match_date), cx + 136, ry + 3, 13, th.text_muted)
				col := tie.round == 5 ? th.text_yellow : (tie.played ? th.text_white : th.text_muted)
				ui_text_right(&app.media, prem.teams[tie.home_idx].name, cx + 474, ry + 3, 14, col, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {cx + 486, ry, 80, 21}, res_str)
				ui_text(&app.media, prem.teams[tie.away_idx].name, cx + 578, ry + 3, 14, col, .Narrow_Bold, true)
			}

		case .Europe:
			ec := &app.mw.euro_cup
			ewin := len(ec.winner_name) > 0 ? ec.winner_name : "In Progress"
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, "European Champions Cup",
				fmt.tprintf("Season %d  •  %s", app.mw.season_num, ewin))
			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "FA Cup") && !app.confirm_quit {switch_view(&app, .Cup)}
			_ = draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Champions Cup", true)

			tp_y := tab_y + tab_h + 6
			tp_h := bot_bar_y - tp_y - 10
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)
			for tie, i in ec.ties {
				if i >= 15 {break}
				ry := tp_y + 8 + f32(i * 24)
				hc := ec.clubs[tie.home_idx]; ac := ec.clubs[tie.away_idx]
				res_str := "v"
				if tie.played {
					if tie.penalties {res_str = fmt.tprintf("%d-%d (p)", tie.home_goals, tie.away_goals)}
					else if tie.extra_time {res_str = fmt.tprintf("%d-%d (aet)", tie.home_goals, tie.away_goals)}
					else {res_str = fmt.tprintf("%d - %d", tie.home_goals, tie.away_goals)}
				}
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 112, 20}, season.euro_round_name(tie.round))
				ui_text(&app.media, fmt_cm_date(tie.match_date), cx + 130, ry + 3, 13, th.text_muted)
				col := tie.round == 4 ? th.text_yellow : ((hc.is_english || ac.is_english) ? rl.Color{136, 240, 175, 255} : th.text_white)
				ui_text_right(&app.media, hc.name, cx + 470, ry + 3, 14, col, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {cx + 482, ry, 80, 20}, res_str)
				ui_text(&app.media, ac.name, cx + 574, ry + 3, 14, col, .Narrow_Bold, true)
			}
			hist_y := tp_y + tp_h - 140
			ui_text(&app.media, "Past Seasons Honours", cx + 12, hist_y, 15, th.text_yellow, .Narrow_Bold, true)
			rl.DrawLine(i32(cx + 8), i32(hist_y + 20), i32(cx + cw - 8), i32(hist_y + 20), th.line_col)
			if len(app.mw.history) == 0 {
				ui_text(&app.media, "Complete Season 1 to record league champions, European winners, and promotion/relegation.", cx + 12, hist_y + 28, 13, th.text_muted)
			} else {
				h_start := max(0, len(app.mw.history) - 3)
				for i in h_start..<len(app.mw.history) {
					hon := app.mw.history[i]
					ry := hist_y + 26 + f32((i - h_start) * 34)
					ui_text(&app.media, fmt.tprintf("S%d  Prem: %s  •  Div1: %s  •  FA: %s  •  Euro: %s",
						hon.season_num, hon.premier_champion, hon.first_div_champion, hon.fa_cup_winner, hon.euro_cup_winner), cx + 12, ry, 13, th.text_white, .Narrow_Bold)
					ui_text(&app.media, fmt.tprintf("Up: %s, %s, %s  |  Down: %s, %s, %s",
						hon.promoted_names[0], hon.promoted_names[1], hon.promoted_names[2],
						hon.relegated_names[0], hon.relegated_names[1], hon.relegated_names[2]), cx + 22, ry + 15, 12, th.text_muted)
				}
			}

		case .Fixtures:
			fw := &app.mw.divisions[app.view_div]
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, fmt.tprintf("%s Fixtures", fw.competition_name))
			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			_ = draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Fixtures", true)
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "FA Cup") && !app.confirm_quit {switch_view(&app, .Cup)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(&app, .Europe)}

			// Grey beveled toolbar (Division ▼ | Filter: All / My Club ▼)
			tb_y := tab_y + tab_h + 4
			if draw_cm_dropdown_btn(&app.media, {cx, tb_y, 210, 22}, fw.competition_name) && !app.confirm_quit {
				app.view_div = (app.view_div + 1) % max(1, app.mw.active_divisions)
				app.list_scroll = 0
			}
			if draw_cm_dropdown_btn(&app.media, {cx + 214, tb_y, 166, 22}, app.fixtures_my_only ? "Filter: My Club Only" : "Filter: All Fixtures") && !app.confirm_quit {
				app.fixtures_my_only = !app.fixtures_my_only
				app.list_scroll = 0
			}

			// Filter fixtures list & draw grey column headers + scrollbar!
			f_idxs := make([dynamic]int, 0, len(fw.fixtures), context.temp_allocator)
			for f, fi in fw.fixtures {
				if app.fixtures_my_only && (app.view_div != app.mw.managed_div || (f.home_idx != app.mw.managed_team && f.away_idx != app.mw.managed_team)) {
					continue
				}
				append(&f_idxs, fi)
			}
			tp_y := tb_y + 26
			tp_h := bot_tab_y - tp_y - 6
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)
			hy := tp_y + 4
			draw_cm_col_hdr(&app.media, {cx + 6, hy, 50, 21}, "Rd")
			draw_cm_col_hdr(&app.media, {cx + 58, hy, 108, 21}, "Date")
			draw_cm_col_hdr(&app.media, {cx + 168, hy, 286, 21}, "Home Team")
			draw_cm_col_hdr(&app.media, {cx + 456, hy, 74, 21}, "Score")
			draw_cm_col_hdr(&app.media, {cx + 532, hy, cw - 562, 21}, "Away Team")

			vis_f := max(10, int((tp_h - 32) / 24))
			draw_cm_scrollbar(&app.media, cx + cw - 24, hy + 24, tp_h - 30, &app.list_scroll, len(f_idxs), vis_f, app.confirm_quit)
			f_off := clamp(app.list_scroll, 0, max(0, len(f_idxs) - vis_f))
			for i in 0..<min(vis_f, len(f_idxs) - f_off) {
				f := fw.fixtures[f_idxs[f_off + i]]
				ry := hy + 25 + f32(i * 24)
				is_user := app.view_div == app.mw.managed_div && (f.home_idx == app.mw.managed_team || f.away_idx == app.mw.managed_team)
				if is_user {rl.DrawRectangle(i32(cx + 6), i32(ry), i32(cw - 34), 22, th.cm_crimson)}
				draw_cm_blue_badge(&app.media, {cx + 6, ry, 50, 21}, fmt.tprintf("R%02d", f.round))
				ui_text_center(&app.media, fmt_cm_date(f.match_date), cx + 112, ry + 3, 13, th.text_muted)
				col := is_user ? th.text_yellow : (f.played ? th.text_white : th.text_muted)
				ui_text_right(&app.media, fw.teams[f.home_idx].name, cx + 448, ry + 3, 14, col, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {cx + 456, ry, 74, 21}, f.played ? fmt.tprintf("%d - %d", f.home_goals, f.away_goals) : "v")
				ui_text(&app.media, fw.teams[f.away_idx].name, cx + 538, ry + 3, 14, col, .Narrow_Bold, true)
			}

			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(&app, .Inbox)}

		case .Pre_Match:
			if !app.has_pre_match {switch_view(&app, .Table); break}
			pw_div := managed_world(&app)
			fx := pw_div.fixtures[app.pre_match_fixture]
			home_t := pw_div.teams[fx.home_idx]
			away_t := pw_div.teams[fx.away_idx]
			hk := club_kit_colors(&app.media, home_t.club_id)
			ak := club_kit_colors(&app.media, away_t.club_id)

			// Floating dual club-colored Matchup Banner!
			mid_w: f32 = 166
			sw_half := (cw - mid_w) * 0.5
			draw_bevel_rect({cx, banner_r.y, sw_half, banner_r.height}, hk.bg, rl.WHITE, rl.BLACK)
			ui_text_center(&app.media, home_t.name, cx + sw_half * 0.5, banner_r.y + 15, 24, hk.fg, .Bold, true)
			draw_bevel_rect({cx + sw_half, banner_r.y, mid_w, banner_r.height}, rl.Color{0, 0, 120, 250}, rl.Color{90, 120, 240, 255}, rl.BLACK)
			ui_text_center(&app.media, "TEAM SELECTION", cx + sw_half + mid_w * 0.5, banner_r.y + 10, 15, th.text_yellow, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt_cm_date(pw_div.today), cx + sw_half + mid_w * 0.5, banner_r.y + 34, 13, th.text_white, .Narrow_Bold)
			draw_bevel_rect({cx + sw_half + mid_w, banner_r.y, sw_half, banner_r.height}, ak.bg, rl.WHITE, rl.BLACK)
			ui_text_center(&app.media, away_t.name, cx + sw_half + mid_w + sw_half * 0.5, banner_r.y + 15, 24, ak.fg, .Bold, true)

			// Controls row: Formations + Mentality + Auto Pick + Submit Team >
			for f, idx in ([5]season.Formation_Kind{.F_442, .F_433, .F_352, .F_451, .F_532}) {
				if draw_cm_purple_tab(&app.media, {cx + f32(idx * 64), tab_y, 61, 28}, season.formation_name(f), app.user_tactic.formation == f) && !app.confirm_quit {
					app.user_tactic.formation = f
					app.pre_match_squad = season.select_matchday_squad(pw_div, app.mw.managed_team, app.user_tactic)
					app.pre_match_pick = -1
				}
			}
			for mn, idx in ([3]season.Mentality_Kind{.Defensive, .Normal, .Attacking}) {
				if draw_cm_small_btn(&app.media, {cx + 332 + f32(idx * 74), tab_y + 2, 70, 24}, season.mentality_name(mn), app.user_tactic.mentality == mn) && !app.confirm_quit {
					app.user_tactic.mentality = mn
				}
			}
			if draw_cm_small_btn(&app.media, {cx + 562, tab_y + 2, 72, 24}, "Auto Pick") && !app.confirm_quit {
				app.pre_match_squad = season.select_matchday_squad(pw_div, app.mw.managed_team, app.user_tactic)
				app.pre_match_pick = -1
			}
			submit_space := !app.confirm_quit && rl.IsKeyPressed(.SPACE)
			if (draw_cm_small_btn(&app.media, {cx + cw - 134, tab_y, 134, 28}, "Submit Team >", false, true) && !app.confirm_quit) || submit_space {
				_ = launch_submitted_match(&app)
				break
			}

			picked := make(map[int]bool, 16, context.temp_allocator)
			for s in 0..<app.pre_match_squad.starter_n {picked[app.pre_match_squad.starters[s]] = true}
			for b in 0..<app.pre_match_squad.bench_n   {picked[app.pre_match_squad.bench[b]] = true}

			pm_y := tab_y + 34
			pm_h := bot_bar_y - pm_y - 8
			half_w := (cw - 10) * 0.5
			rl.DrawRectangle(i32(cx), i32(pm_y), i32(half_w), i32(pm_h), th.panel_bg)
			rl.DrawRectangle(i32(cx + half_w + 10), i32(pm_y), i32(half_w), i32(pm_h), th.panel_bg)

			ui_text(&app.media, "Starting XI (click slot to swap)", cx + 8, pm_y + 4, 14, th.text_yellow, .Narrow_Bold, true)
			for s in 0..<app.pre_match_squad.starter_n {
				g := app.pre_match_squad.starters[s]
				pr := pw_div.profiles[g]; ps := pw_div.players[g]
				pos := pr.gk >= 15 ? "GK" : (pr.defender >= 15 ? "DEF" : (pr.midfielder >= 15 ? "MID" : "FWD"))
				ry := pm_y + 24 + f32(s * 25)
				rr := rl.Rectangle{cx + 6, ry, half_w - 12, 23}
				sel := app.pre_match_pick == s
				hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				if sel {rl.DrawRectangleRec(rr, th.cm_crimson); rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)}
				else if hover {rl.DrawRectangleRec(rr, th.row_hover)}
				if hover && rl.IsMouseButtonPressed(.LEFT) {
					if app.pre_match_pick < 0 {app.pre_match_pick = s}
					else if app.pre_match_pick == s {app.pre_match_pick = -1}
					else if app.pre_match_pick < 11 {app.pre_match_squad.starters[s], app.pre_match_squad.starters[app.pre_match_pick] = app.pre_match_squad.starters[app.pre_match_pick], app.pre_match_squad.starters[s]; app.pre_match_pick = -1}
					else {bi := app.pre_match_pick - 11; app.pre_match_squad.starters[s], app.pre_match_squad.bench[bi] = app.pre_match_squad.bench[bi], app.pre_match_squad.starters[s]; app.pre_match_pick = -1}
				}
				draw_cm_blue_badge(&app.media, {cx + 8, ry + 1, 28, 20}, fmt.tprintf("%d", s + 1))
				ui_text(&app.media, pos, cx + 42, ry + 4, 12, th.text_yellow, .Narrow_Bold)
				ui_text(&app.media, player_name(&app, pr.staff_id), cx + 76, ry + 3, 14, sel ? th.text_yellow : th.text_white, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), cx + half_w - 50, ry + 4, 12, th.text_yellow)
				ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + half_w - 10, ry + 4, 12, rl.Color{136, 240, 168, 255})
			}

			by_pm := pm_y + 24 + f32(app.pre_match_squad.starter_n * 25) + 12
			ui_text(&app.media, "Substitutes (5)", cx + 8, by_pm, 14, th.text_yellow, .Narrow_Bold, true)
			for b in 0..<app.pre_match_squad.bench_n {
				g := app.pre_match_squad.bench[b]
				pr := pw_div.profiles[g]; ps := pw_div.players[g]
				pos := pr.gk >= 15 ? "GK" : (pr.defender >= 15 ? "DEF" : (pr.midfielder >= 15 ? "MID" : "FWD"))
				ry := by_pm + 20 + f32(b * 25)
				rr := rl.Rectangle{cx + 6, ry, half_w - 12, 23}
				slot_id := 11 + b
				sel := app.pre_match_pick == slot_id
				hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				if sel {rl.DrawRectangleRec(rr, th.cm_crimson); rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)}
				else if hover {rl.DrawRectangleRec(rr, th.row_hover)}
				if hover && rl.IsMouseButtonPressed(.LEFT) {
					if app.pre_match_pick < 0 {app.pre_match_pick = slot_id}
					else if app.pre_match_pick == slot_id {app.pre_match_pick = -1}
					else if app.pre_match_pick < 11 {si := app.pre_match_pick; app.pre_match_squad.bench[b], app.pre_match_squad.starters[si] = app.pre_match_squad.starters[si], app.pre_match_squad.bench[b]; app.pre_match_pick = -1}
					else {bi := app.pre_match_pick - 11; app.pre_match_squad.bench[b], app.pre_match_squad.bench[bi] = app.pre_match_squad.bench[bi], app.pre_match_squad.bench[b]; app.pre_match_pick = -1}
				}
				draw_cm_blue_badge(&app.media, {cx + 8, ry + 1, 28, 20}, fmt.tprintf("S%d", b + 1), th.text_muted)
				ui_text(&app.media, pos, cx + 42, ry + 4, 12, th.text_yellow, .Narrow_Bold)
				ui_text(&app.media, player_name(&app, pr.staff_id), cx + 76, ry + 3, 13, sel ? th.text_yellow : th.text_muted, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), cx + half_w - 50, ry + 4, 12, th.text_yellow)
				ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + half_w - 10, ry + 4, 12, th.text_white)
			}

			rx_pm := cx + half_w + 18
			ui_text(&app.media, app.pre_match_pick >= 0 ? "Available Squad (click to swap in)" : "Available Squad (select XI/Sub first)",
				rx_pm, pm_y + 4, 14, app.pre_match_pick >= 0 ? rl.Color{136, 240, 170, 255} : th.text_yellow, .Narrow_Bold, true)
			reserves := make([dynamic]int, 0, 32, context.temp_allocator)
			for pr, g in pw_div.profiles {
				if pr.retired || pr.team_idx != app.mw.managed_team || picked[g] {continue}
				append(&reserves, g)
			}
			for i := 1; i < len(reserves); i += 1 {
				key := reserves[i]; kca := pw_div.profiles[key].current_ability; j := i - 1
				for j >= 0 && pw_div.profiles[reserves[j]].current_ability < kca {reserves[j + 1] = reserves[j]; j -= 1}
				reserves[j + 1] = key
			}
			vis_r := max(10, int((pm_h - 28) / 24))
			r_off := clamp(app.list_scroll, 0, max(0, len(reserves) - vis_r))
			for idx in 0..<min(vis_r, len(reserves) - r_off) {
				g := reserves[r_off + idx]
				pr := pw_div.profiles[g]; ps := pw_div.players[g]; inj := ps.injury_idx >= 0
				pos := pr.gk >= 15 ? "GK" : (pr.defender >= 15 ? "DEF" : (pr.midfielder >= 15 ? "MID" : "FWD"))
				ry := pm_y + 24 + f32(idx * 24)
				rr := rl.Rectangle{rx_pm - 4, ry, half_w - 10, 22}
				can_pick := !inj && app.pre_match_pick >= 0 && !app.confirm_quit
				hover := can_pick && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				if hover {rl.DrawRectangleRec(rr, rl.Color{0, 118, 36, 215})}
				if hover && rl.IsMouseButtonPressed(.LEFT) {
					if app.pre_match_pick < 11 {app.pre_match_squad.starters[app.pre_match_pick] = g} else {app.pre_match_squad.bench[app.pre_match_pick - 11] = g}
					app.pre_match_pick = -1
				}
				ui_text(&app.media, pos, rx_pm, ry + 3, 12, th.text_yellow, .Narrow_Bold)
				ui_text(&app.media, player_name(&app, pr.staff_id), rx_pm + 36, ry + 3, 13, inj ? rl.Color{255, 100, 100, 255} : th.text_white, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), rx_pm + half_w - 58, ry + 3, 12, th.text_yellow)
				ui_text_right(&app.media, inj ? "Inj" : fmt.tprintf("%d%%", int(ps.condition)/100), rx_pm + half_w - 18, ry + 3, 12, inj ? rl.Color{255, 100, 100, 255} : th.text_muted)
			}

		case .Match_Day:
			if !app.has_live_match {switch_view(&app, .Table); break}
			lw := &app.mw.divisions[app.live_match_div]
			lm := &app.live_match
			user_side := lm.home_idx == app.mw.managed_team ? 0 : 1
			home_team := lw.teams[lm.home_idx]
			away_team := lw.teams[lm.away_idx]
			h_kit := club_kit_colors(&app.media, home_team.club_id)
			a_kit := club_kit_colors(&app.media, away_team.club_id)

			// Floating dual club-colored Match Day Scoreboard!
			score_w: f32 = 156
			side_w := (cw - score_w) * 0.5
			draw_bevel_rect({cx, banner_r.y, side_w, banner_r.height}, h_kit.bg, rl.WHITE, rl.BLACK)
			ui_text_center(&app.media, home_team.name, cx + side_w * 0.5, banner_r.y + 15, 24, h_kit.fg, .Bold, true)
			draw_bevel_rect({cx + side_w, banner_r.y, score_w, banner_r.height}, rl.Color{0, 0, 112, 252}, rl.Color{90, 120, 240, 255}, rl.BLACK)
			phase_txt := "PRE-MATCH"
			switch lm.phase {
			case .Pre_Match:   phase_txt = "PRE-MATCH"
			case .First_Half:  phase_txt = "1ST HALF"
			case .Half_Time:   phase_txt = "HALF TIME"
			case .Second_Half: phase_txt = "2ND HALF"
			case .Full_Time:   phase_txt = "FULL TIME"
			}
			ui_text_center(&app.media, fmt.tprintf("%d - %d", lm.goals[0], lm.goals[1]), cx + side_w + score_w * 0.5, banner_r.y + 4, 30, th.text_yellow, .Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d'  %s", lm.minute, phase_txt), cx + side_w + score_w * 0.5, banner_r.y + 39, 13, rl.Color{136, 242, 168, 255}, .Narrow_Bold)
			draw_bevel_rect({cx + side_w + score_w, banner_r.y, side_w, banner_r.height}, a_kit.bg, rl.WHITE, rl.BLACK)
			ui_text_center(&app.media, away_team.name, cx + side_w + score_w + side_w * 0.5, banner_r.y + 15, 24, a_kit.fg, .Bold, true)

			// Match stats strip
			tot_poss := max(1, lm.possession_ticks[0] + lm.possession_ticks[1])
			h_poss := lm.possession_ticks[0] * 100 / tot_poss
			rl.DrawRectangle(i32(cx), i32(tab_y), i32(cw), 24, rl.Color{24, 28, 36, 195})
			stats := fmt.tprintf("Shots: %d–%d   •   On Target: %d–%d   •   Possession: %d%%–%d%%   •   Corners: %d–%d   •   Yellows: %d–%d",
				lm.shots[0], lm.shots[1], lm.shots_on_target[0], lm.shots_on_target[1],
				h_poss, 100 - h_poss, lm.corners[0], lm.corners[1], lm.yellows[0], lm.yellows[1])
			ui_text_center(&app.media, stats, cx + cw * 0.5, tab_y + 4, 13, th.text_yellow, .Narrow_Bold, true)

			// Controls bar
			ctrl_y := tab_y + 28
			space_pressed := !app.confirm_quit && rl.IsKeyPressed(.SPACE)
			if lm.phase == .Pre_Match {
				if (draw_cm_small_btn(&app.media, {cx, ctrl_y, 132, 26}, "Kick Off (SPACE)", false, true) && !app.confirm_quit) || space_pressed {
					_ = season.step_live_match_minute(lw, lm, app.random_table); app.match_playing = true
				}
			} else if lm.phase == .Half_Time {
				if (draw_cm_small_btn(&app.media, {cx, ctrl_y, 146, 26}, "2nd Half (SPACE)", false, true) && !app.confirm_quit) || space_pressed {
					_ = season.step_live_match_minute(lw, lm, app.random_table); app.match_playing = true
				}
			} else if lm.phase == .Full_Time {
				if (draw_cm_small_btn(&app.media, {cx, ctrl_y, 168, 26}, "Finish Match (SPACE)", false, true) && !app.confirm_quit) || space_pressed {
					_ = season.commit_live_match(lw, lm)
					season.destroy_live_match(lm)
					app.has_live_match = false
					_ = season.step_multi_league_day(&app.mw, app.random_table)
					switch_view(&app, .Table)
					set_status(&app, fmt.tprintf("Matchday complete — %s (%d/%d played)", lw.competition_name, lw.matches_played, len(lw.fixtures)))
					break
				}
			} else {
				if (draw_cm_small_btn(&app.media, {cx, ctrl_y, 132, 26}, app.match_playing ? "Pause (SPACE)" : "Resume (SPACE)", app.match_playing) && !app.confirm_quit) || space_pressed {
					app.match_playing = !app.match_playing
				}
			}
			for sp_lbl, sidx in ([3]string{"Slow", "Normal", "Fast"}) {
				if draw_cm_small_btn(&app.media, {cx + 178 + f32(sidx * 58), ctrl_y, 54, 26}, sp_lbl, app.match_speed_idx == sidx) && !app.confirm_quit {
					app.match_speed_idx = sidx
				}
			}
			if lm.phase != .Full_Time {
				if draw_cm_small_btn(&app.media, {cx + 358, ctrl_y, 76, 26}, "Instant FT") && !app.confirm_quit {
					for lm.phase != .Full_Time {if !season.step_live_match_minute(lw, lm, app.random_table) {break}}
					app.match_playing = false
				}
			}
			if draw_cm_small_btn(&app.media, {cx + 440, ctrl_y, 92, 26}, app.match_show_pitch ? "View: 2D" : "View: Classic", app.match_show_pitch) && !app.confirm_quit {
				app.match_show_pitch = !app.match_show_pitch
			}
			for mn, midx in ([3]season.Mentality_Kind{.Defensive, .Normal, .Attacking}) {
				if draw_cm_small_btn(&app.media, {cx + cw - 234 + f32(midx * 78), ctrl_y, 74, 26}, season.mentality_name(mn), lm.squads[user_side].tactic.mentality == mn) && !app.confirm_quit {
					lm.squads[user_side].tactic.mentality = mn
					season.apply_tactic_to_arena(lm.full_engine, user_side, lm.squads[user_side].tactic)
				}
			}

			// Left: 2D Pitch + Live Commentary; Right: Your XI + Substitutes
			left_w := cw * 0.56
			top_y := ctrl_y + 32
			pitch_h: f32 = 205
			if app.match_show_pitch && lm.pitch.active {
				px := i32(cx); py := i32(top_y); pw := i32(left_w); ph := i32(pitch_h)
				rl.DrawRectangle(px, py, pw, ph, rl.Color{0, 74, 0, 245})
				stripe_w := pw / 10
				for st in 0..<10 {if st % 2 == 1 {rl.DrawRectangle(px + i32(st)*stripe_w, py, stripe_w, ph, rl.Color{0, 88, 0, 245})}}
				pln := rl.Color{0, 186, 0, 235}
				rl.DrawRectangleLinesEx({f32(px), f32(py), f32(pw), f32(ph)}, 1, pln)
				rl.DrawLine(px + pw/2, py, px + pw/2, py + ph, pln)
				rl.DrawCircleLines(px + pw/2, py + ph/2, 24, pln)
				rl.DrawRectangleLines(px, py + 42, 58, ph - 84, pln)
				rl.DrawRectangleLines(px + pw - 58, py + 42, 58, ph - 84, pln)
				for side in 0..<2 {
					pcol := side == 0 ? h_kit.bg : a_kit.bg
					pring := side == 0 ? h_kit.fg : a_kit.fg
					for slot in 0..<11 {
						pp := lm.pitch.players[side][slot]
						if !pp.active {continue}
						sx := px + 20 + i32(clamp(int(pp.y), 0, 11)) * (pw - 40) / 11
						sy := py + 16 + i32(clamp(int(pp.x), 0, 8)) * (ph - 32) / 8
						if pp.has_ball {rl.DrawCircle(sx, sy, 9, th.text_yellow)}
						rl.DrawCircle(sx, sy, 6, pcol)
						rl.DrawCircleLines(sx, sy, 6, pring)
					}
				}
				bx_p := px + 20 + i32(clamp(int(lm.pitch.ball_y), 0, 11)) * (pw - 40) / 11
				by_p := py + 16 + i32(clamp(int(lm.pitch.ball_x), 0, 8)) * (ph - 32) / 8
				rl.DrawCircle(bx_p, by_p, 4, rl.RAYWHITE)
				rl.DrawCircleLines(bx_p, by_p, 4, rl.BLACK)
			}

			comm_y := (app.match_show_pitch && lm.pitch.active) ? top_y + pitch_h + 8 : top_y
			comm_h := bot_bar_y - comm_y - 8
			rl.DrawRectangle(i32(cx), i32(comm_y), i32(left_w), i32(comm_h), th.panel_bg)
			ui_text(&app.media, "Live Commentary", cx + 8, comm_y + 4, 14, th.text_yellow, .Narrow_Bold, true)
			rl.DrawLine(i32(cx + 4), i32(comm_y + 22), i32(cx + left_w - 4), i32(comm_y + 22), th.line_col)
			max_lines := max(5, int((comm_h - 28) / 22))
			ev_start := max(0, len(lm.events) - max_lines)
			for i in ev_start..<len(lm.events) {
				line, col, is_goal := format_event_line(&app, lm.events[i])
				ry := comm_y + 26 + f32((i - ev_start) * 22)
				if is_goal {rl.DrawRectangle(i32(cx + 4), i32(ry - 1), i32(left_w - 8), 21, th.cm_crimson)}
				ui_text(&app.media, line, cx + 10, ry + 2, 13, col, .Narrow_Bold, true)
			}

			rx := cx + left_w + 10
			rw := cw - left_w - 10
			sq := &lm.squads[user_side]
			rl.DrawRectangle(i32(rx), i32(top_y), i32(rw), i32(bot_bar_y - top_y - 8), th.panel_bg)
			ui_text(&app.media, fmt.tprintf("Your XI (Subs %d/3 — click to sub)", sq.subs_made), rx + 8, top_y + 4, 13, th.text_yellow, .Narrow_Bold, true)
			for s in 0..<sq.starter_n {
				g := sq.starters[s]; ps := lw.players[g]; pr := lw.profiles[g]
				ry := top_y + 24 + f32(s * 23)
				rr := rl.Rectangle{rx + 4, ry, rw - 8, 22}
				if app.sub_out_slot == s {rl.DrawRectangleRec(rr, th.cm_crimson)}
				if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr) && rl.IsMouseButtonPressed(.LEFT) && lm.phase != .Full_Time {
					app.sub_out_slot = app.sub_out_slot == s ? -1 : s
				}
				draw_cm_blue_badge(&app.media, {rx + 6, ry + 1, 24, 19}, fmt.tprintf("%d", s + 1))
				st_txt := ps.injury_idx >= 0 ? "Inj" : fmt.tprintf("%d%%", int(ps.condition)/100)
				col := ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : th.text_white
				ui_text(&app.media, player_name(&app, pr.staff_id), rx + 36, ry + 3, 13, col, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), rx + rw - 48, ry + 3, 12, th.text_yellow)
				ui_text_right(&app.media, st_txt, rx + rw - 8, ry + 3, 12, ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : rl.Color{136, 240, 168, 255})
			}
			bench_y := top_y + 24 + f32(sq.starter_n * 23) + 10
			ui_text(&app.media, "Substitutes", rx + 8, bench_y, 13, th.text_yellow, .Narrow_Bold, true)
			for b in 0..<sq.bench_n {
				g := sq.bench[b]; ps := lw.players[g]; pr := lw.profiles[g]
				ry := bench_y + 20 + f32(b * 23)
				br := rl.Rectangle{rx + 4, ry, rw - 8, 22}
				can_sub := !sq.bench_used[b] && sq.subs_made < 3 && app.sub_out_slot >= 0 && lm.phase != .Full_Time && !app.confirm_quit
				if can_sub {rl.DrawRectangleRec(br, rl.Color{0, 108, 36, 190})}
				if can_sub && rl.CheckCollisionPointRec(rl.GetMousePosition(), br) && rl.IsMouseButtonPressed(.LEFT) {
					if season.make_substitution(lw, lm, user_side, app.sub_out_slot, b) {app.sub_out_slot = -1}
				}
				draw_cm_blue_badge(&app.media, {rx + 6, ry + 1, 24, 19}, fmt.tprintf("S%d", b + 1), th.text_muted)
				tag := sq.bench_used[b] ? "USED" : fmt.tprintf("%d%%", int(ps.condition)/100)
				col := sq.bench_used[b] ? rl.GRAY : th.text_white
				ui_text(&app.media, player_name(&app, pr.staff_id), rx + 36, ry + 3, 13, col, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), rx + rw - 48, ry + 3, 12, th.text_yellow)
				ui_text_right(&app.media, tag, rx + rw - 8, ry + 3, 12, col)
			}
		}

		// Authentic CM 01/02 bottom grey beveled Back | Continue bar (on all in-game screens!)
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Back", can_back) && !app.confirm_quit {
			app.view, app.prev_view = app.prev_view, app.view
		}
		next_lbl := app.has_live_match ? "Match Live" : (app.has_pre_match ? "Submit Team" : "Continue")
		if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, next_lbl, !app.has_live_match) && !app.confirm_quit {
			if app.has_pre_match {
				if app.view == .Pre_Match {_ = launch_submitted_match(&app)} else {switch_view(&app, .Pre_Match)}
			} else {
				advance_one_day_or_season(&app)
			}
		}

		// Authentic CM 01/02 GREEN FLYOUT POPUP MENU when "Game Options" is clicked (CrossOver screen_14_club.png!)
		if app.options_popup && !app.confirm_quit {
			pop_x := sb_w
			pop_y: f32 = 340
			pop_w: f32 = 196
			items := [8]string{"Save Game (S)", "Load Game (L)", "Next Matchday (M)", "Go on Holiday (F)", "Change Skin (K)", app.media.sfx_enabled ? "Sound: ON (V)" : "Sound: OFF (V)", "Main Menu", "Exit Game"}
			pop_h := f32(len(items) * 26 + 8)
			draw_bevel_rect({pop_x, pop_y, pop_w, pop_h}, th.cm_green, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})
			for it, idx in items {
				ir := rl.Rectangle{pop_x + 3, pop_y + 4 + f32(idx * 26), pop_w - 6, 24}
				hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), ir)
				if hov {rl.DrawRectangleRec(ir, rl.Color{0, 168, 0, 255})}
				ui_text(&app.media, it, ir.x + 10, ir.y + 4, 14, hov ? th.text_yellow : rl.BLACK, .Narrow_Bold)
				if hov && rl.IsMouseButtonPressed(.LEFT) {
					app.options_popup = false
					switch idx {
					case 0:
						if !app.has_live_match {
							err := save.save_multi_league_to_file(app.save_path, &app.mw)
							set_status(&app, err == .None ? fmt.tprintf("Saved %s (CMSV v3)", app.save_path) : fmt.tprintf("Save error: %v", err))
						}
					case 1:
						if !app.has_live_match {_ = try_load_saved_career(&app)}
					case 2:
						if !app.has_live_match && !app.has_pre_match {
							for _ in 0..<30 {
								if season.is_multi_league_season_complete(&app.mw) {break}
								if enter_live_match_if_today(&app) {break}
								if !season.step_multi_league_day(&app.mw, app.random_table) {break}
							}
						}
					case 3:
						if !app.has_live_match && !app.has_pre_match {
							for _ in 0..<365 {
								if season.is_multi_league_season_complete(&app.mw) {break}
								if !season.step_multi_league_day(&app.mw, app.random_table) {break}
							}
						}
					case 4: cycle_skin(&app.media)
					case 5: app.media.sfx_enabled = !app.media.sfx_enabled
					case 6: if !app.has_live_match {switch_view(&app, .Main_Menu)}
					case 7: app.confirm_quit = true
					}
				}
			}
		}

		draw_quit_confirm_modal(&app, W, H)
		rl.EndDrawing()

		// Save automated screenshots when --screenshot-dir is active
		if len(screenshot_dir) > 0 {
			names := [6]string{"p1_fixtures.png", "p2_search.png", "p3_profile.png", "p4_prematch.png", "p5_matchday.png", "p6_quit_modal.png"}
			shot_warmup += 1
			if shot_warmup >= 2 {
				if shot_step >= 0 && shot_step < len(names) {
					rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/%s", screenshot_dir, names[shot_step]), context.temp_allocator))
				}
				shot_step += 1
				shot_warmup = 0
				if shot_step >= len(names) {app.should_quit = true}
			}
		}
	}
}
