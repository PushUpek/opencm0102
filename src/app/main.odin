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
	Hall_Of_Fame,
	Credits,
	Websites,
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

Playable_Nation_Entry :: struct {
	nation_id:       i32,
	name:            string,
	comp_ids:        [dynamic]i32,
	total_clubs:     int,
	top_league_name: string,
}

Preseason_Friendly :: struct {
	match_date: date.CM_Date,
	opponent:   string,
	nation_tag: string,
	is_home:    bool,
	played:     bool,
	home_goals: i16,
	away_goals: i16,
}

App_State :: struct {
	database:           db.Database,
	random_table:       []i32,
	engine_assets:      season.Full_Engine_Assets,
	media:              Media_State,
	playable_leagues:   []season.Playable_League_Entry,
	playable_nations:   [dynamic]Playable_Nation_Entry,
	nation_modes:       []League_Pick_Mode,
	bg_div_flags:       [season.MAX_DIVISIONS]bool,
	div_nation_idx:     [season.MAX_DIVISIONS]int,
	div_tier_idx:       [season.MAX_DIVISIONS]int,
	team_pick_nation_i: int,
	// Authentic CM 01/02 Game Settings
	opt_real_players:   bool,
	opt_attr_masking:   bool,
	opt_currency_idx:   int, // 0=GBP (£), 1=EUR (€), 2=USD ($)
	opt_wages_idx:      int, // 0=Weekly, 1=Monthly, 2=Yearly
	opt_autosave_idx:   int, // 0=Off, 1=Monthly, 2=Season
	opt_flash_goals:     bool,
	opt_confirm_exit:    bool,
	opt_language_idx:    int, // 0=English, 1=Polish, 2=Spanish, 3=Italian, 4=French, 5=German
	opt_font_idx:        int, // 0=Futuristic, 1=Standard
	opt_fullscreen:      bool,
	opt_db_size_idx:     int, // 0=Normal, 1=Minimum, 2=Maximum
	opt_matches_idx:     int, // 0=10000, 1=5000, 2=20000
	opt_save_comp:       bool,
	opt_save_safe:       bool,
	opt_bg_matches_idx:  int, // 0=Normal, 1=Off, 2=High
	opt_print_to_idx:    int, // 0=Printer, 1=File, 2=Both
	hof_view_idx:        int, // 0=January - December, 1=All Time, 2=Current Career
	new_game_step:       int, // 0=Select League(s), 1=Select Start Date, 2=Creating Game, 3=Enter Name, 4=Nationality, 5=Select Team, 6=Club Preview, 7=Please Confirm, 8=Manager Status
	selected_nation_i:   int,
	start_date_nation_i: int,
	setup_progress:      int,
	setup_world_done:    bool,
	inbox_tab:           int, // 0=All, 1=Messages, 2=Competitions, 3=Injuries and Bans
	mgr_first_buf:       [32]u8,
	mgr_first_len:       int,
	mgr_second_buf:      [32]u8,
	mgr_second_len:      int,
	mgr_active_field:    int, // 0=First Name, 1=Second Name
	mgr_nat_idx:         int,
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
	friendlies:         [dynamic]Preseason_Friendly,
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

// Group all 176 playable CM 01/02 leagues by Country (club_comp.dat offset 93 -> nation.dat), sorted A-Z!
build_playable_nations :: proc(database: ^db.Database, leagues: []season.Playable_League_Entry) -> [dynamic]Playable_Nation_Entry {
	nat_names := make(map[i32]string, 256, context.temp_allocator)
	for off := 0; off + db.NATION_RECORD_SIZE <= len(database.nations_raw); off += db.NATION_RECORD_SIZE {
		rec := database.nations_raw[off : off + db.NATION_RECORD_SIZE]
		nid := i32(u32(rec[0]) | u32(rec[1])<<8 | u32(rec[2])<<16 | u32(rec[3])<<24)
		end := 4
		for end < 55 && rec[end] != 0 {end += 1}
		nat_names[nid] = string(rec[4:end])
	}
	comp_nat := make(map[i32]i32, 512, context.temp_allocator)
	for off := 0; off + db.CLUB_COMP_RECORD_SIZE <= len(database.club_comps_raw); off += db.CLUB_COMP_RECORD_SIZE {
		rec := database.club_comps_raw[off : off + db.CLUB_COMP_RECORD_SIZE]
		cid := i32(u32(rec[0]) | u32(rec[1])<<8 | u32(rec[2])<<16 | u32(rec[3])<<24)
		nid := i32(u32(rec[93]) | u32(rec[94])<<8 | u32(rec[95])<<16 | u32(rec[96])<<24)
		comp_nat[cid] = nid
	}

	idx_by_nat := make(map[i32]int, 64, context.temp_allocator)
	out := make([dynamic]Playable_Nation_Entry, 0, 48)
	for lg in leagues {
		nid, ok_n := comp_nat[lg.comp_id]
		if !ok_n {continue}
		nname, ok_name := nat_names[nid]
		if !ok_name || len(nname) == 0 {continue}
		if idx, exists := idx_by_nat[nid]; exists {
			append(&out[idx].comp_ids, lg.comp_id)
			out[idx].total_clubs += lg.club_count
		} else {
			idx_by_nat[nid] = len(out)
			entry := Playable_Nation_Entry{
				nation_id       = nid,
				name            = nname,
				comp_ids        = make([dynamic]i32, 0, 8),
				total_clubs     = lg.club_count,
				top_league_name = lg.name,
			}
			append(&entry.comp_ids, lg.comp_id)
			append(&out, entry)
		}
	}
	// Sort alphabetically by Country name (Argentina, Australia, Belgium, Brazil, ..., England, ..., Spain, ...)
	for i := 1; i < len(out); i += 1 {
		key := out[i]
		j := i - 1
		for j >= 0 && out[j].name > key.name {
			out[j + 1] = out[j]
			j -= 1
		}
		out[j + 1] = key
	}
	return out
}

g_currency_idx := 0
g_wages_idx := 0

fmt_money :: proc(amount: i64) -> string {
	sym := g_currency_idx == 1 ? "€" : (g_currency_idx == 2 ? "$" : "£")
	mult := g_currency_idx == 1 ? 1.60 : (g_currency_idx == 2 ? 1.45 : 1.0)
	v := f64(amount) * mult
	if v >= 1_000_000.0 || v <= -1_000_000.0 {
		return fmt.tprintf("%s%.2fM", sym, v/1_000_000.0)
	}
	return fmt.tprintf("%s%dk", sym, i64(v)/1000)
}

fmt_wage :: proc(weekly: i64) -> string {
	mult := g_wages_idx == 1 ? i64(4) : (g_wages_idx == 2 ? i64(52) : i64(1))
	return fmt_money(weekly * mult)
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
	return days[dow], fmt.tprintf("%d.%d.%02d AM", dom, m, y % 100)
}

fmt_cm_short_date :: proc(d: date.CM_Date) -> string {
	y, m, dom, _ := date.to_ymd(d)
	t := [12]int{0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4}
	yy := int(y) - (m < 3 ? 1 : 0)
	dow := (yy + yy/4 - yy/100 + yy/400 + t[clamp(int(m)-1, 0, 11)] + int(dom)) % 7
	days := [7]string{"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"}
	months := [12]string{"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"}
	return fmt.tprintf("%s %s %s", days[dow], fmt_ordinal(int(dom)), months[clamp(int(m)-1, 0, 11)])
}

nation_start_date :: proc(name: string) -> (pre_start: date.CM_Date, league_start: date.CM_Date, label: string) {
	switch name {
	case "Brazil", "Argentina", "Australia", "Colombia":
		pre_start, _ = date.from_ymd(2001, 1, 14)
		league_start, _ = date.from_ymd(2001, 2, 18)
		return pre_start, league_start, "January 2001"
	case "Japan", "South Korea", "China PR":
		pre_start, _ = date.from_ymd(2001, 2, 10)
		league_start, _ = date.from_ymd(2001, 3, 17)
		return pre_start, league_start, "February 2001"
	case "Norway", "Sweden", "Finland", "Russia", "Ireland", "USA":
		pre_start, _ = date.from_ymd(2001, 3, 10)
		league_start, _ = date.from_ymd(2001, 4, 14)
		return pre_start, league_start, "March 2001"
	}
	// Authentic CM 01/02 England / Europe: Game begins Sat 14 Jul 2001 (pre-season), League kicks off Sat 18 Aug 2001!
	pre_start, _ = date.from_ymd(2001, 7, 14)
	league_start, _ = date.from_ymd(2001, 8, 18)
	return pre_start, league_start, "July 2001"
}

init_preseason_friendlies :: proc(app: ^App_State) {
	clear(&app.friendlies)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	pre := mw_div.today

	Tour_Spec :: struct {tag: string, clubs: [3]string}
	tours := [4]Tour_Spec{
		{"FRA", {"Marseille", "Lyon", "Cannes"}},
		{"GER", {"FC Bayern", "M'gladbach", "Ahlen"}},
		{"ESP", {"Valencia", "Sevilla", "Malaga"}},
		{"ITA", {"AC Milan", "Fiorentina", "Bologna"}},
	}
	tour := tours[abs(int(mt.club_id)) % len(tours)]
	offsets := [3]i16{5, 7, 9} // e.g. Thu 19th Jul, Sat 21st Jul, Mon 23rd Jul
	for i in 0..<3 {
		append(&app.friendlies, Preseason_Friendly{
			match_date = date.add_days(pre, offsets[i]),
			opponent   = tour.clubs[i],
			nation_tag = tour.tag,
			is_home    = false,
		})
	}
}

player_short_pos :: proc(pr: season.Player_Profile) -> string {
	if pr.gk >= 15 {return "GK"}
	if pr.defender >= 15 && pr.midfielder >= 12 {return "D/M C"}
	if pr.defender >= 15 {return "D RC"}
	if pr.midfielder >= 15 && pr.defender >= 12 {return "DM C"}
	if pr.midfielder >= 15 && pr.attacker >= 12 {return "AM C"}
	if pr.midfielder >= 15 {return "M RC"}
	return "F C"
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
	case .Main_Menu, .Game_Settings, .Hall_Of_Fame, .Credits, .Websites, .New_Game: return .Default_Pic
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
		// Check if today is a scheduled Pre-Season Friendly for the managed club
		mw_div0 := managed_world(app)
		mt0 := mw_div0.teams[app.mw.managed_team]
		for &fr in app.friendlies {
			if !fr.played && fr.match_date == mw_div0.today {
				hg := i16((u32(mt0.club_id) + u32(mw_div0.days_simulated * 7) + 1) % 3)
				ag := i16((u32(mt0.club_id) + u32(mw_div0.days_simulated * 13) + 2) % 4)
				fr.home_goals = fr.is_home ? ag : hg
				fr.away_goals = fr.is_home ? hg : ag
				fr.played = true
				append(&app.mw.inbox, season.News_Item{
					item_date = mw_div0.today,
					kind      = .Welcome,
					read      = false,
					title     = fmt.aprintf("Friendly: %s %d - %d %s", fr.opponent, fr.home_goals, fr.away_goals, mt0.name),
					body      = fmt.aprintf("%s played a pre-season friendly away to %s (%s). Final score: %s %d - %d %s.",
						mt0.name, fr.opponent, fr.nation_tag, fr.opponent, fr.home_goals, fr.away_goals, mt0.name),
				})
			}
		}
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
			init_preseason_friendlies(app)
			set_status(app, fmt.tprintf("Season %d started! Promotion/Relegation & new Champions Cup drawn.", app.mw.season_num))
		}
	}
}

start_career_with_selected :: proc(app: ^App_State) {
	chosen_div := &app.mw.divisions[app.selected_div]
	chosen := chosen_div.teams[app.selected_team]
	app.mw.managed_club_id = chosen.club_id
	season.locate_managed_club(&app.mw)
	season.destroy_career_depth(&app.mw)
	season.init_career_depth(&app.mw)

	// Add authentic CM 01/02 Day-1 news items (matching CrossOver Screen 2!)
	today := app.mw.divisions[app.mw.managed_div].today
	mgr := manager_full_name(app)
	exp_txt := season.board_expectation_name(app.mw.board.expectation)
	append(&app.mw.inbox, season.News_Item{
		item_date = today,
		kind      = .Welcome,
		read      = false,
		title     = fmt.aprintf("%s appoint %s as manager", chosen.name, mgr),
		body      = fmt.aprintf("%s have announced the appointment of %s as their new manager ahead of the 2001/02 season.", chosen.name, mgr),
	})
	append(&app.mw.inbox, season.News_Item{
		item_date = today,
		kind      = .Board_Update,
		read      = false,
		title     = strings.clone("Board hope for successful season"),
		body      = fmt.aprintf("The %s directors expect: %s.", chosen.name, exp_txt),
	})
	append(&app.mw.inbox, season.News_Item{
		item_date = today,
		kind      = .Cup_Update,
		read      = false,
		title     = fmt.aprintf("2001/02 %s fixture list decided", chosen_div.competition_name),
		body      = fmt.aprintf("The fixtures for the 2001/02 %s season have been announced (%d league matches scheduled).", chosen_div.competition_name, len(chosen_div.fixtures)),
	})

	app.view_div = app.mw.managed_div
	app.inbox_tab = 0
	app.fixtures_my_only = true
	init_preseason_friendlies(app)
	// Select "Board hope for successful season" (second from top, just like Screen 2!)
	app.selected_news_idx = max(0, len(app.mw.inbox) - 2)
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
		opt_flash_goals  = true,
		opt_confirm_exit = true,
		opt_save_comp    = true,
		opt_save_safe    = true,
		opt_print_to_idx = 1, // File (exact CM 01/02 default!)
		match_speed_idx  = 2, // 0=Very Slow, 1=Slow, 2=Normal, 3=Fast, 4=Very Fast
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

	app.playable_nations = build_playable_nations(&app.database, app.playable_leagues)
	defer {
		for pn in app.playable_nations {delete(pn.comp_ids)}
		delete(app.playable_nations)
	}
	app.nation_modes = make([]League_Pick_Mode, len(app.playable_nations))
	defer delete(app.nation_modes)
	defer delete(app.friendlies)
	// No countries pre-selected by default on Start New Game (exact original CM 01/02!)
	for pn, ni in app.playable_nations {
		if pn.name == "England" {
			app.selected_nation_i = ni
			app.start_date_nation_i = ni
		}
	}
	// Manager First Name & Second Name start EMPTY (matching original CM 01/02!)
	app.mgr_first_len = 0
	app.mgr_second_len = 0
	app.mgr_active_field = 0
	app.mgr_nat_idx = 9 // English
	app.fixtures_my_only = true

	pre_start, league_start, _ := nation_start_date("England")
	app.mw, ok = season.init_english_pyramid_world(&app.database, league_start, 20010818, 7023)
	if !ok {
		fmt.eprintfln("failed to initialize 4-tier English Pyramid world")
		os.exit(1)
	}
	for d in 0..<app.mw.active_divisions {
		app.mw.divisions[d].today = pre_start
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
		g_currency_idx = app.opt_currency_idx
		g_wages_idx = app.opt_wages_idx
		if rl.WindowShouldClose() {
			if app.opt_confirm_exit {app.confirm_quit = true} else {app.should_quit = true}
		}
		if app.confirm_quit && rl.IsKeyPressed(.ESCAPE) {app.confirm_quit = false}
		dt := rl.GetFrameTime()
		W := f32(rl.GetScreenWidth())
		H := f32(rl.GetScreenHeight())
		th := current_theme(&app.media)

		// Automated visual-audit screenshot sequence (--screenshot-dir)
		if len(screenshot_dir) > 0 && shot_warmup == 0 {
			switch shot_step {
			case 0:
				app.view = .New_Game; app.new_game_step = 0
			case 1:
				app.view = .Hall_Of_Fame
			case 2:
				app.view = .Game_Settings
			case 3:
				start_career_with_selected(&app)
				app.fixtures_my_only = true
				switch_view(&app, .Fixtures)
			case: app.should_quit = true
			}
		}

		// Live match auto-stepping when playing (5 CM 01/02 speed levels)
		if app.has_live_match && app.match_playing &&
		   (app.live_match.phase == .First_Half || app.live_match.phase == .Second_Half) {
			speeds := [5]f32{0.55, 0.32, 0.14, 0.06, 0.02}
			app.match_accum += dt
			step_dt := speeds[clamp(app.match_speed_idx, 0, 4)]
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

		// Keyboard shortcuts (disable hotkeys while typing manager name on New Game step 3!)
		typing_name := app.view == .New_Game && app.new_game_step == 3
		in_career := app.view != .Main_Menu && app.view != .Game_Settings && app.view != .Hall_Of_Fame && app.view != .Credits && app.view != .Websites && app.view != .New_Game && !app.has_live_match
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
				for _, ni in app.nation_modes {app.nation_modes[ni] = .None}
				app.new_game_step = 0
				app.list_scroll = 0
				app.mgr_first_len = 0
				app.mgr_second_len = 0
				app.mgr_active_field = 0
				app.setup_progress = 0
				app.setup_world_done = false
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
				app.list_scroll = 0
				switch_view(&app, .Hall_Of_Fame)
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*3, gw, gh}, "Game Credits") && !app.confirm_quit {
				switch_view(&app, .Credits)
			}
			if draw_cm_glass_btn(&app.media, {banner_r.x + (banner_r.width - gw) * 0.5, gy + (gh + 2)*4 + 2, gw, gh}, "Web Sites") && !app.confirm_quit {
				switch_view(&app, .Websites)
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
		// 1b. AUTHENTIC CM 01/02 GAME SETTINGS MODAL (1:1 User Screen 2 — dark-green pitch overlay!)
		// =========================================================================
		if app.view == .Game_Settings {
			draw_cm_background(&app.media, .Default2, sb_w, 55)
			draw_cm_left_bar(&app.media, sb_w, H, false)
			bx: f32 = 5
			bw := sb_w - 11
			_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
			if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
			_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
			if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {app.confirm_quit = true}

			// Dimmed Setup Game chrome behind the green modal (just like original CM 01/02!)
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{168, 0, 0, 255}, rl.Color{40, 20, 20, 255}, "Championship Manager 2001/02")
			_ = draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back", false)
			_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)

			// Iconic CM 01/02 Dark-Green Pitch Modal Overlay!
			mx := banner_r.x + 54
			my: f32 = 64
			mw := banner_r.width - 108
			mh := bot_bar_y - my - 10
			rl.DrawRectangle(i32(mx), i32(my), i32(mw), i32(mh), rl.Color{0, 62, 0, 248})
			rl.DrawRectangleLinesEx({mx, my, mw, mh}, 2, rl.Color{0, 108, 0, 255})

			// Subtle horizontal pitch stripes & field lines inside modal
			pf_x := mx + 18
			pf_y := my + 124
			pf_w := mw - 36
			pf_h := mh - 186
			for si in 0..<15 {
				sy := pf_y + f32(si) * (pf_h / 15.0)
				if si % 2 == 0 {rl.DrawRectangle(i32(pf_x), i32(sy), i32(pf_w), i32(pf_h / 15.0), rl.Color{0, 74, 0, 160})}
			}
			pitch_l := rl.Color{0, 114, 0, 175}
			rl.DrawRectangleLinesEx({pf_x, pf_y, pf_w, pf_h}, 1.5, pitch_l)
			rl.DrawLine(i32(pf_x + pf_w * 0.5), i32(pf_y), i32(pf_x + pf_w * 0.5), i32(pf_y + pf_h), pitch_l)
			rl.DrawCircleLines(i32(pf_x + pf_w * 0.5), i32(pf_y + pf_h * 0.5), 62, pitch_l)
			rl.DrawRectangleLinesEx({pf_x, pf_y + pf_h * 0.25, 86, pf_h * 0.50}, 1.5, pitch_l)
			rl.DrawRectangleLinesEx({pf_x + pf_w - 86, pf_y + pf_h * 0.25, 86, pf_h * 0.50}, 1.5, pitch_l)

			// Black Title Bar with Royal Blue top/left bevel ("Game Settings")
			tb_r := rl.Rectangle{mx + 14, my + 12, mw - 28, 52}
			draw_bevel_rect(tb_r, rl.BLACK, rl.Color{0, 0, 230, 255}, rl.Color{0, 32, 0, 255})
			ui_text_center(&app.media, "Game Settings", tb_r.x + tb_r.width * 0.5, tb_r.y + 13, 24, rl.WHITE, .Bold, true)

			// Version line + grey Reset button
			ui_text(&app.media, "Version: 3.9.68 - Build: Nov 21 2002 13:10:31", mx + 24, my + 86, 13, rl.Color{198, 224, 198, 255}, .Narrow_Bold, true)
			if draw_cm_grey_btn(&app.media, {mx + mw - 178, my + 80, 162, 26}, "Reset", true, 13) && !app.confirm_quit {
				app.opt_language_idx = 0
				app.opt_currency_idx = 0
				app.opt_font_idx = 0
				app.opt_wages_idx = 0
				app.opt_fullscreen = false
				app.media.bg_override = -1
				app.media.sfx_enabled = true
				app.opt_db_size_idx = 0
				app.opt_matches_idx = 0
				app.opt_autosave_idx = 0
				app.opt_save_comp = true
				app.opt_save_safe = true
				app.opt_flash_goals = true
				app.opt_bg_matches_idx = 0
				app.opt_print_to_idx = 1
			}

			// Helper for radio-box option buttons (yellow border + yellow text when selected, bright green when unselected!)
			draw_gs_opt :: proc(m: ^Media_State, r: rl.Rectangle, lbl: string, sel: bool, blocked: bool) -> bool {
				hov := !blocked && rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
				if sel {
					rl.DrawRectangleLinesEx(r, 1.5, rl.Color{255, 242, 0, 255})
				} else if hov {
					rl.DrawRectangleLinesEx(r, 1, rl.Color{0, 210, 0, 200})
				}
				col := sel ? rl.Color{255, 242, 0, 255} : rl.Color{0, 212, 0, 255}
				ui_text_center(m, lbl, r.x + r.width * 0.5, r.y + 4, 14, col, .Narrow_Bold, true)
				return hov && rl.IsMouseButtonPressed(.LEFT)
			}
			// Helper for dark-blue left-arrow cycle box (exact Screen 2!)
			draw_gs_arrow :: proc(r: rl.Rectangle, blocked: bool) -> bool {
				hov := !blocked && rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
				rl.DrawRectangleRec(r, hov ? rl.Color{0, 0, 160, 255} : rl.Color{0, 0, 96, 255})
				rl.DrawRectangleLinesEx(r, 1, rl.Color{0, 0, 230, 255})
				cx_a := r.x + r.width * 0.5
				cy_a := r.y + r.height * 0.5
				rl.DrawTriangle({cx_a + 4, cy_a - 5}, {cx_a - 4, cy_a}, {cx_a + 4, cy_a + 5}, rl.WHITE)
				return hov && rl.IsMouseButtonPressed(.LEFT)
			}

			langs := [6]string{"English", "Polish", "Spanish", "Italian", "French", "German"}
			curs  := [3]string{"£", "€", "$"}
			fonts := [2]string{"Futuristic", "Standard"}
			autos := [3]string{"Never", "Every Month", "Every Season"}

			row_h_gs := pf_h / 15.0
			lbl_x := pf_x + 12
			v1_x  := pf_x + pf_w * 0.43
			v2_x  := v1_x + 106
			v3_x  := v2_x + 106
			arr_x := pf_x + pf_w * 0.77
			opt_w: f32 = 98
			opt_h := row_h_gs - 3

			gs_labels := [15]string{
				"Language", "Currency", "Fonts", "Wages", "Screen Mode",
				"Background Changes", "Sound", "Database", "Matches Stored", "Auto Save",
				"Save Compressed", "Save Safely", "Flashing Text", "Background Matches", "Print To",
			}
			for gl, gi in gs_labels {
				ry := pf_y + f32(gi) * row_h_gs + 1
				ui_text(&app.media, gl, lbl_x, ry + 3, 17, rl.Color{216, 232, 216, 255}, .Narrow_Bold, true)
				switch gi {
				case 0: // Language
					ui_text(&app.media, langs[app.opt_language_idx % 6], v1_x + 6, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
					if draw_gs_arrow({arr_x, ry + 1, 24, opt_h}, app.confirm_quit) {app.opt_language_idx = (app.opt_language_idx + 1) % 6}
				case 1: // Currency
					ui_text(&app.media, curs[app.opt_currency_idx % 3], v1_x + 6, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
					if draw_gs_arrow({arr_x, ry + 1, 24, opt_h}, app.confirm_quit) {app.opt_currency_idx = (app.opt_currency_idx + 1) % 3}
				case 2: // Fonts
					ui_text(&app.media, fonts[app.opt_font_idx % 2], v1_x + 6, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
					if draw_gs_arrow({arr_x, ry + 1, 24, opt_h}, app.confirm_quit) {app.opt_font_idx = (app.opt_font_idx + 1) % 2}
				case 3: // Wages
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Weekly", app.opt_wages_idx == 0, app.confirm_quit) {app.opt_wages_idx = 0}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Monthly", app.opt_wages_idx == 1, app.confirm_quit) {app.opt_wages_idx = 1}
					if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "Yearly", app.opt_wages_idx == 2, app.confirm_quit) {app.opt_wages_idx = 2}
				case 4: // Screen Mode
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Full", app.opt_fullscreen, app.confirm_quit) {app.opt_fullscreen = true}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Windowed", !app.opt_fullscreen, app.confirm_quit) {app.opt_fullscreen = false}
				case 5: // Background Changes
					bg_on := app.media.bg_override <= int(Bg_Kind.Referee)
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "On", bg_on, app.confirm_quit) {app.media.bg_override = -1}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Off", !bg_on, app.confirm_quit) {app.media.bg_override = int(Bg_Kind.Referee) + 1}
				case 6: // Sound
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "On", app.media.sfx_enabled, app.confirm_quit) {app.media.sfx_enabled = true}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Off", !app.media.sfx_enabled, app.confirm_quit) {app.media.sfx_enabled = false}
				case 7: // Database
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Normal", app.opt_db_size_idx == 0, app.confirm_quit) {app.opt_db_size_idx = 0}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Minimum", app.opt_db_size_idx == 1, app.confirm_quit) {app.opt_db_size_idx = 1}
					if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "Maximum", app.opt_db_size_idx == 2, app.confirm_quit) {app.opt_db_size_idx = 2}
				case 8: // Matches Stored
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "10000", app.opt_matches_idx == 0, app.confirm_quit) {app.opt_matches_idx = 0}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "5000", app.opt_matches_idx == 1, app.confirm_quit) {app.opt_matches_idx = 1}
					if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "20000", app.opt_matches_idx == 2, app.confirm_quit) {app.opt_matches_idx = 2}
				case 9: // Auto Save
					ui_text(&app.media, autos[app.opt_autosave_idx % 3], v1_x + 6, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
					if draw_gs_arrow({arr_x, ry + 1, 24, opt_h}, app.confirm_quit) {app.opt_autosave_idx = (app.opt_autosave_idx + 1) % 3}
				case 10: // Save Compressed
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Yes", app.opt_save_comp, app.confirm_quit) {app.opt_save_comp = true}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "No", !app.opt_save_comp, app.confirm_quit) {app.opt_save_comp = false}
				case 11: // Save Safely
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Yes", app.opt_save_safe, app.confirm_quit) {app.opt_save_safe = true}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "No", !app.opt_save_safe, app.confirm_quit) {app.opt_save_safe = false}
				case 12: // Flashing Text
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Off", !app.opt_flash_goals, app.confirm_quit) {app.opt_flash_goals = false}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "On", app.opt_flash_goals, app.confirm_quit) {app.opt_flash_goals = true}
				case 13: // Background Matches
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Normal", app.opt_bg_matches_idx == 0, app.confirm_quit) {app.opt_bg_matches_idx = 0}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Off", app.opt_bg_matches_idx == 1, app.confirm_quit) {app.opt_bg_matches_idx = 1}
					if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "High", app.opt_bg_matches_idx == 2, app.confirm_quit) {app.opt_bg_matches_idx = 2}
				case 14: // Print To
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Printer", app.opt_print_to_idx == 0, app.confirm_quit) {app.opt_print_to_idx = 0}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "File", app.opt_print_to_idx == 1, app.confirm_quit) {app.opt_print_to_idx = 1}
					if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "Both", app.opt_print_to_idx == 2, app.confirm_quit) {app.opt_print_to_idx = 2}
				}
			}

			// Bottom Cancel | Ok inside the green modal!
			mb_y := my + mh - 46
			if draw_cm_grey_btn(&app.media, {mx + 14, mb_y, (mw - 32) * 0.74, 34}, "Cancel") && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			if draw_cm_grey_btn(&app.media, {mx + 18 + (mw - 32) * 0.74, mb_y, (mw - 32) * 0.26, 34}, "Ok") && !app.confirm_quit {switch_view(&app, .Main_Menu)}

			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			if len(screenshot_dir) > 0 {
				shot_warmup += 1
				if shot_warmup >= 2 {
					rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/03_game_settings_green.png", screenshot_dir), context.temp_allocator))
					shot_step += 1
					shot_warmup = 0
				}
			}
			continue
		}

		// =========================================================================
		// 1c. AUTHENTIC CM 01/02 HALL OF FAME (1:1 User Screen 1 — preloaded at startup!)
		// =========================================================================
		if app.view == .Hall_Of_Fame {
			draw_cm_background(&app.media, .Default_Pic, sb_w, 28)
			draw_cm_left_bar(&app.media, sb_w, H, false)
			bx: f32 = 5
			bw := sb_w - 11
			_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
			if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
			_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
			if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {app.confirm_quit = true}

			draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Hall of Fame")
			hof_views := [3]string{"January - December", "All Time", "Current Career"}
			draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 46}, hof_views[app.hof_view_idx % 3])

			tb_y: f32 = 136
			if draw_cm_dropdown_btn(&app.media, {banner_r.x + 8, tb_y, 152, 24}, "View") && !app.confirm_quit {
				app.hof_view_idx = (app.hof_view_idx + 1) % 3
			}
			_ = draw_cm_dropdown_btn(&app.media, {banner_r.x + banner_r.width - 160, tb_y, 152, 24}, "File")

			Hof_Entry :: struct {name: string, club: string, pts: int}
			hof_entries := [20]Hof_Entry{
				{"Ov Collyer", "Everton", 500000}, {"Paul Collyer", "Everton", 490000},
				{"Miles", "Watford", 480000}, {"Marc Vaughan", "Brighton", 470000},
				{"Paul Norman", "Everton", 460000}, {"Kevin Turner", "Falkirk", 450000},
				{"Woodg", "England", 440000}, {"Pete Sottrel", "Ipswich", 430000},
				{"Marc Duffy", "Watford", 420000}, {"Svein Kvernoey", "Leeds", 410000},
				{"Keith Flannery", "Everton", 400000}, {"Grez", "Liverpool", 390000},
				{"Kate Scott", "Man Utd", 380000}, {"Kenchi Collyer", "Everton", 370000},
				{"Graeme Turner", "Hearts", 360000}, {"Barry Middleton", "Aberdeen", 350000},
				{"Lesa Vaughan", "Norwich", 340000}, {"Haley", "Brighton", 330000},
				{"Carol Booth", "Republic of Ireland", 320000}, {"Marissa", "NY/NJ MetroStars", 310000},
			}

			hp_y := tb_y + 30
			hp_h := bot_bar_y - hp_y - 10
			rl.DrawRectangle(i32(banner_r.x + 8), i32(hp_y), i32(banner_r.width - 16), i32(hp_h), rl.Color{10, 14, 20, 178})
			vis_h := min(20, max(12, int((hp_h - 10) / 26)))
			draw_cm_scrollbar(&app.media, banner_r.x + banner_r.width - 30, hp_y + 2, hp_h - 4, &app.list_scroll, len(hof_entries), vis_h, app.confirm_quit)
			h_off := clamp(app.list_scroll, 0, max(0, len(hof_entries) - vis_h))
			row_step := (hp_h - 8) / f32(vis_h)
			for i in 0..<min(vis_h, len(hof_entries) - h_off) {
				he := hof_entries[h_off + i]
				ry := hp_y + 4 + f32(i) * row_step
				draw_cm_blue_badge(&app.media, {banner_r.x + 12, ry, 62, row_step - 2}, fmt_ordinal(h_off + i + 1))
				ui_text(&app.media, he.name, banner_r.x + 88, ry + 3, 15, rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, he.club, banner_r.x + banner_r.width * 0.42, ry + 3, 15, th.text_yellow, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {banner_r.x + banner_r.width - 118, ry, 84, row_step - 2}, fmt.tprintf("%d", he.pts))
			}

			if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)
			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			if len(screenshot_dir) > 0 {
				shot_warmup += 1
				if shot_warmup >= 2 {
					rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/02_hall_of_fame.png", screenshot_dir), context.temp_allocator))
					shot_step += 1
					shot_warmup = 0
				}
			}
			continue
		}

		// =========================================================================
		// 1d. GAME CREDITS SCREEN
		// =========================================================================
		if app.view == .Credits {
			draw_cm_background(&app.media, .Setup_Pitch, sb_w, 34)
			draw_cm_left_bar(&app.media, sb_w, H, false)
			bx: f32 = 5; bw := sb_w - 11
			_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
			if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
			_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
			if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {app.confirm_quit = true}

			draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
			draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 44}, "Game Credits")
			cp_y: f32 = 136
			cp_h := bot_bar_y - cp_y - 10
			rl.DrawRectangle(i32(banner_r.x), i32(cp_y), i32(banner_r.width), i32(cp_h), rl.Color{10, 14, 22, 182})

			cred_lines := [12][2]string{
				{"Original Game",       "Championship Manager 2001/02 (v3.9.68)"},
				{"Original Creators",   "Paul Collyer & Oliver Collyer — Sports Interactive"},
				{"Publisher",           "Eidos Interactive (2001 / 2002)"},
				{"Managing Director",   "Miles Jacobson"},
				{"Lead Programming",    "Paul Collyer, Oliver Collyer, Marc Vaughan"},
				{"Database & Research", "Sports Interactive Global Research Team"},
				{"",                    ""},
				{"OpenCM 01/02 Engine", "Clean-Room Native Odin + Raylib Port"},
				{"Simulation Core",     "1:1 PRNG, Match Engine, Daily Recovery & 176 Leagues"},
				{"Original Data Layer", "Direct game/Data/*.dat, *.rgn, *.mbr & *.wav Reader"},
				{"Repository",          "github.com/PushUpek/opencm0102"},
				{"Platform",            "macOS Native (Apple Silicon / ARM64)"},
			}
			for cl, ci in cred_lines {
				ry := cp_y + 24 + f32(ci * 38)
				if len(cl[0]) == 0 {continue}
				ui_text_right(&app.media, cl[0], banner_r.x + banner_r.width * 0.42, ry, 16, th.text_yellow, .Bold, true)
				ui_text(&app.media, cl[1], banner_r.x + banner_r.width * 0.46, ry, 16, rl.WHITE, .Narrow_Bold, true)
			}

			if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)
			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			continue
		}

		// =========================================================================
		// 1e. WEB SITES SCREEN
		// =========================================================================
		if app.view == .Websites {
			draw_cm_background(&app.media, .Setup_Pitch, sb_w, 34)
			draw_cm_left_bar(&app.media, sb_w, H, false)
			bx: f32 = 5; bw := sb_w - 11
			_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
			if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
			_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
			if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {app.confirm_quit = true}

			draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
			draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 44}, "Web Sites")
			wp_y: f32 = 136
			wp_h := bot_bar_y - wp_y - 10
			rl.DrawRectangle(i32(banner_r.x), i32(wp_y), i32(banner_r.width), i32(wp_h), rl.Color{10, 14, 22, 182})

			sites := [4][3]string{
				{"OpenCM 01/02 GitHub",       "https://github.com/PushUpek/opencm0102",    "Native clean-room Odin implementation of CM 01/02"},
				{"Sports Interactive",        "https://www.sigames.com",                   "Original creators of Championship Manager 01/02"},
				{"ChampMan 01/02 Community",  "https://www.champman0102.net",              "Classic CM 01/02 community, updates & patches"},
				{"Eidos / Square Enix",       "https://www.eidosinteractive.com",          "Original publisher of Championship Manager 01/02"},
			}
			for st, si in sites {
				ry := wp_y + 36 + f32(si * 96)
				rr := rl.Rectangle{banner_r.x + 48, ry, banner_r.width - 96, 76}
				hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				rl.DrawRectangleRec(rr, hov ? rl.Color{0, 0, 144, 210} : rl.Color{18, 24, 34, 195})
				rl.DrawRectangleLinesEx(rr, 1.5, hov ? th.text_yellow : rl.Color{64, 78, 108, 220})
				ui_text(&app.media, st[0], rr.x + 18, ry + 10, 18, th.text_yellow, .Bold, true)
				ui_text(&app.media, st[1], rr.x + 18, ry + 34, 15, th.text_cyan, .Narrow_Bold, true)
				ui_text(&app.media, st[2], rr.x + 18, ry + 54, 13, th.text_white, .Narrow, true)
				if hov && rl.IsMouseButtonPressed(.LEFT) {
					rl.OpenURL(strings.clone_to_cstring(st[1], context.temp_allocator))
				}
			}

			if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)
			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			continue
		}

		// =========================================================================
		// 2. AUTHENTIC 9-STEP CM 01/02 NEW GAME WIZARD
		//    0=Select League(s), 1=Select Start Date, 2=Creating Game/History,
		//    3=Enter Name, 4=Select Nationality, 5=Select Team,
		//    6=Club Squad Preview + Take Control, 7=Please Confirm, 8=Manager Status
		// =========================================================================
		if app.view == .New_Game {
			ng_bg: Bg_Kind = .Setup_Pitch
			switch app.new_game_step {
			case 0, 1, 2: ng_bg = .Setup_Pitch
			case 3, 7, 8: ng_bg = .Default2
			case 4:       ng_bg = .Setup_Pitch
			case 5:       ng_bg = .Default_Pic
			case 6:       ng_bg = .Team
			}
			draw_cm_background(&app.media, ng_bg, sb_w, app.new_game_step == 5 ? 22 : 34)
			draw_cm_left_bar(&app.media, sb_w, H, false)

			// Left game.mbr (identical to CrossOver New Game setup!)
			bx: f32 = 5
			bw := sb_w - 11
			_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
			if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, app.new_game_step != 2) && !app.confirm_quit {
				if app.new_game_step == 3 {app.new_game_step = 0}
				else if app.new_game_step > 0 {app.new_game_step -= 1; app.list_scroll = 0}
				else {switch_view(&app, .Main_Menu)}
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

				// Count selected & background countries
				sel_cnt := 0
				bg_cnt := 0
				for nm in app.nation_modes {
					if nm == .Selected {sel_cnt += 1} else if nm == .Background {bg_cnt += 1}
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
					// Select top 4 major European countries (England Selected + Italy, Spain, Germany Background)
					for _, ni in app.nation_modes {app.nation_modes[ni] = .None}
					for nat, ni in app.playable_nations {
						if nat.name == "England" {app.nation_modes[ni] = .Selected; app.selected_nation_i = ni}
						else if nat.name == "Italy" || nat.name == "Spain" || nat.name == "Germany" {app.nation_modes[ni] = .Background}
					}
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng - 138, opt_y + 1, 136, 24}, "De-Select All", true, 13) && !app.confirm_quit {
					for _, ni in app.nation_modes {app.nation_modes[ni] = .None}
				}

				// Translucent dark Country list with SELECTED + BACKGROUND columns & authentic scrollbar!
				lp_y := opt_y + 30
				lp_h := bot_bar_y - lp_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(lp_y), i32(cw_ng), i32(lp_h), rl.Color{10, 14, 20, 178})
				vis_l := max(10, int((lp_h - 14) / 28))
				draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, lp_y + 2, lp_h - 4, &app.list_scroll, len(app.playable_nations), vis_l, app.confirm_quit)
				max_l := max(0, len(app.playable_nations) - vis_l)
				l_off := clamp(app.list_scroll, 0, max_l)
				for idx in 0..<min(vis_l, len(app.playable_nations) - l_off) {
					ni := l_off + idx
					nat := app.playable_nations[ni]
					mode := app.nation_modes[ni]
					ry := lp_y + 6 + f32(idx * 28)

					// Country Name (yellow when Selected, cyan when Background, crisp white otherwise)
					name_col := mode == .Selected ? th.text_yellow : (mode == .Background ? th.text_cyan : th.text_white)
					ui_text(&app.media, nat.name, cx_ng + 16, ry + 4, 16, name_col, .Narrow_Bold, true)

					// Column 2: SELECTED clickable box
					sel_box := rl.Rectangle{cx_ng + cw_ng * 0.38, ry + 1, 118, 23}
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
							app.nation_modes[ni] = .None
						} else if sel_cnt + bg_cnt < 4 || mode == .Background {
							app.nation_modes[ni] = .Selected
							app.selected_nation_i = ni
						} else {
							set_status(&app, "Maximum 4 active countries (Selected + Background) reached.")
						}
					}

					// Column 3: BACKGROUND clickable box
					bg_box := rl.Rectangle{cx_ng + cw_ng * 0.53, ry + 1, 126, 23}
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
							app.nation_modes[ni] = .None
						} else if sel_cnt + bg_cnt < 4 || mode == .Selected {
							app.nation_modes[ni] = .Background
						} else {
							set_status(&app, "Maximum 4 active countries (Selected + Background) reached.")
						}
					}

					// Column 4: Country leagues summary
					info_s := len(nat.comp_ids) > 1 ? fmt.tprintf("%d divs (%s)", len(nat.comp_ids), nat.top_league_name) : nat.top_league_name
					ui_text(&app.media, info_s, cx_ng + cw_ng * 0.69, ry + 5, 13, mode != .None ? th.text_white : th.text_muted, .Narrow_Bold, true)
				}

				// Bottom Back | Next (requires >= 1 SELECTED country!)
				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
					switch_view(&app, .Main_Menu)
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", sel_cnt > 0) && !app.confirm_quit {
					// Default start date country to the first SELECTED country
					for nm, ni in app.nation_modes {
						if nm == .Selected {app.start_date_nation_i = ni; break}
					}
					app.setup_progress = 0
					app.setup_world_done = false
					app.list_scroll = 0
					// If >1 active country selected -> show Select Start Date first (exact CM 01/02 flow!)
					if sel_cnt > 1 {
						app.new_game_step = 1
					} else {
						app.new_game_step = 2
					}
				}

			case 1:
				// STEP 2 (when >1 country selected): Select Start Date — pick which country starts the season!
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select Start Date")

				sp_y: f32 = 148
				sp_h := bot_bar_y - sp_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(sp_y), i32(cw_ng), i32(sp_h), rl.Color{10, 14, 22, 178})
				ui_text_center(&app.media, "Please select which country's start date you wish to begin the game on:", cx_ng + cw_ng * 0.5, sp_y + 18, 16, th.text_yellow, .Narrow_Bold, true)

				row_i := 0
				for nm, ni in app.nation_modes {
					if nm != .Selected {continue}
					nat := app.playable_nations[ni]
					d_pre, _, d_lbl := nation_start_date(nat.name)
					ry := sp_y + 62 + f32(row_i * 46)
					rr := rl.Rectangle{cx_ng + 80, ry, cw_ng - 160, 38}
					sel := ni == app.start_date_nation_i
					hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
					rl.DrawRectangleRec(rr, sel ? rl.Color{0, 0, 148, 220} : rl.Color{16, 20, 28, 175})
					rl.DrawRectangleLinesEx(rr, sel ? 2.0 : 1.0, sel || hov ? th.text_yellow : rl.Color{64, 78, 108, 200})
					if hov && rl.IsMouseButtonPressed(.LEFT) {app.start_date_nation_i = ni}
					ui_text(&app.media, nat.name, rr.x + 18, ry + 9, 18, sel ? th.text_yellow : rl.WHITE, .Bold, true)
					ui_text_right(&app.media, fmt.tprintf("%s  (%s)", d_lbl, fmt_cm_date(d_pre)), rr.x + rr.width - 18, ry + 11, 15, sel ? th.text_yellow : th.text_cyan, .Narrow_Bold, true)
					row_i += 1
				}

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
					app.new_game_step = 0
					app.list_scroll = 0
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next") && !app.confirm_quit {
					app.setup_progress = 0
					app.setup_world_done = false
					app.new_game_step = 2
				}

			case 2:
				// STEP 3: Setting Up Game Database / Loading Competition History / Creating League Fixtures (BEFORE Add Manager!)
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Setting Up Game Database")

				pp_y: f32 = 160
				pp_h := bot_bar_y - pp_y - 20
				rl.DrawRectangle(i32(cx_ng), i32(pp_y), i32(cw_ng), i32(pp_h), rl.Color{10, 14, 22, 178})

				stage_lbl := "Initialising Game Database..."
				if app.setup_progress >= 25 && app.setup_progress < 55 {stage_lbl = "Loading Competition History..."}
				else if app.setup_progress >= 55 && app.setup_progress < 85 {stage_lbl = "Creating League Fixtures..."}
				else if app.setup_progress >= 85 {stage_lbl = "Setting Up Players & Staff..."}

				ui_text_center(&app.media, stage_lbl, cx_ng + cw_ng * 0.5, pp_y + pp_h * 0.36, 20, th.text_yellow, .Bold, true)

				// Authentic CM 01/02 beveled progress bar
				pb_w := cw_ng - 180
				pb_x := cx_ng + 90
				pb_y := pp_y + pp_h * 0.50
				draw_bevel_rect({pb_x, pb_y, pb_w, 28}, rl.Color{20, 24, 34, 255}, rl.Color{50, 56, 70, 255}, rl.Color{190, 196, 206, 255})
				fill_w := (pb_w - 6) * f32(clamp(app.setup_progress, 0, 100)) / 100.0
				if fill_w > 2 {
					rl.DrawRectangle(i32(pb_x + 3), i32(pb_y + 3), i32(fill_w), 22, rl.Color{0, 0, 212, 255})
				}
				ui_text_center(&app.media, fmt.tprintf("%d%%", clamp(app.setup_progress, 0, 100)), pb_x + pb_w * 0.5, pb_y + 6, 15, rl.WHITE, .Narrow_Bold, true)

				// Perform actual world initialization once progress reaches 55%
				if app.setup_progress >= 55 && !app.setup_world_done {
					app.setup_world_done = true
					cids := make([dynamic]i32, 0, season.MAX_DIVISIONS, context.temp_allocator)
					app.bg_div_flags = {}
					for i in 0..<season.MAX_DIVISIONS {
						app.div_nation_idx[i] = -1
						app.div_tier_idx[i] = 0
					}
					// Load up to 4 tiers of EVERY SELECTED country (England: Premier + Div 1-3; Italy: Serie A/B/C; Poland: 1/2 Liga; etc.)!
					for nm, ni in app.nation_modes {
						if nm != .Selected {continue}
						nat := app.playable_nations[ni]
						if nat.name == "England" {
							for cid, tier in ([4]i32{7, 8, 9, 10}) {
								if len(cids) >= season.MAX_DIVISIONS {break}
								app.div_nation_idx[len(cids)] = ni
								app.div_tier_idx[len(cids)] = tier
								append(&cids, cid)
							}
						} else {
							for k in 0..<min(4, len(nat.comp_ids)) {
								if len(cids) >= season.MAX_DIVISIONS {break}
								app.div_nation_idx[len(cids)] = ni
								app.div_tier_idx[len(cids)] = k
								append(&cids, nat.comp_ids[k])
							}
						}
					}
					// Also load top division of each BACKGROUND country into remaining slots
					for nm, ni in app.nation_modes {
						if nm == .Background && len(cids) < season.MAX_DIVISIONS && len(app.playable_nations[ni].comp_ids) > 0 {
							app.bg_div_flags[len(cids)] = true
							app.div_nation_idx[len(cids)] = ni
							app.div_tier_idx[len(cids)] = 0
							append(&cids, app.playable_nations[ni].comp_ids[0])
						}
					}
					sd_name := app.start_date_nation_i >= 0 && app.start_date_nation_i < len(app.playable_nations) ? app.playable_nations[app.start_date_nation_i].name : "England"
					chosen_pre, chosen_league, _ := nation_start_date(sd_name)
					new_mw, ok_new := season.init_custom_leagues_world(&app.database, cids[:], chosen_league, 20010818)
					if ok_new {
						for d in 0..<new_mw.active_divisions {
							new_mw.divisions[d].today = chosen_pre
						}
						if app.mw_loaded {save.destroy_loaded_multi_league_world(&app.mw)} else {season.destroy_multi_league_world(&app.mw)}
						app.mw = new_mw
						app.mw_loaded = false
						for _, v in app.name_map {delete(v)}
						delete(app.name_map)
						app.name_map = build_name_map(&app.database, &app.mw)
						app.team_pick_nation_i = app.start_date_nation_i
						init_div := 0
						for d in 0..<app.mw.active_divisions {
							if !app.bg_div_flags[d] && app.div_nation_idx[d] == app.team_pick_nation_i {
								init_div = d
								break
							}
						}
						app.view_div = init_div; app.selected_div = init_div; app.selected_team = 0
					}
				}
				app.setup_progress += 5
				if app.setup_progress >= 100 {
					app.mgr_first_len = 0
					app.mgr_second_len = 0
					app.mgr_active_field = 0
					app.new_game_step = 3
					app.list_scroll = 0
				}

				_ = draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back", false)
				_ = draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", false)

			case 3:
				// STEP 4: Enter Name (EMPTY by default — exact CrossOver screen_05_add_manager.png!)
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

				can_next_name := app.mgr_first_len > 0 || app.mgr_second_len > 0
				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Cancel") && !app.confirm_quit {
					app.new_game_step = 0
				}
				if (draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", can_next_name) || (can_next_name && rl.IsKeyPressed(.ENTER))) && !app.confirm_quit {
					app.new_game_step = 4
					app.list_scroll = 0
				}

			case 4:
				// STEP 5: Select Nationality — exact CrossOver screen_06_step.png!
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
					app.new_game_step = 3
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next") && !app.confirm_quit {
					app.new_game_step = 5
					app.list_scroll = 0
				}

			case 5:
				// STEP 6: Select Team — filtered by active country (defaulting to the selected start-date country, with country tabs if >1 country active!)
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select Team")

				// Collect distinct foreground (SELECTED) nations present in loaded divisions
				active_nats := make([dynamic]int, 0, 4, context.temp_allocator)
				for d in 0..<app.mw.active_divisions {
					if app.bg_div_flags[d] {continue}
					ni := app.div_nation_idx[d]
					if ni < 0 || ni >= len(app.playable_nations) {continue}
					exists := false
					for an in active_nats {if an == ni {exists = true; break}}
					if !exists {append(&active_nats, ni)}
				}

				tp_y: f32 = 134
				if len(active_nats) > 1 {
					// Ensure team_pick_nation_i is valid
					valid_pick := false
					for an in active_nats {if an == app.team_pick_nation_i {valid_pick = true; break}}
					if !valid_pick {app.team_pick_nation_i = active_nats[0]}

					nt_w := (cw_ng - f32((len(active_nats) - 1) * 3)) / f32(len(active_nats))
					for an, idx in active_nats {
						if draw_cm_purple_tab(&app.media, {cx_ng + f32(idx) * (nt_w + 3), 128, nt_w, 30}, app.playable_nations[an].name, an == app.team_pick_nation_i) && !app.confirm_quit {
							app.team_pick_nation_i = an
							app.list_scroll = 0
							for d in 0..<app.mw.active_divisions {
								if !app.bg_div_flags[d] && app.div_nation_idx[d] == an {
									app.selected_div = d
									app.selected_team = 0
									app.view_div = d
									break
								}
							}
						}
					}
					tp_y = 164
				}

				Club_Entry :: struct {div: int, idx: int, name: string, tag: string}
				clubs := make([dynamic]Club_Entry, 0, 128, context.temp_allocator)
				div_tags := [4]string{"PRM", "D1", "D2", "D3"}
				for d in 0..<app.mw.active_divisions {
					if app.bg_div_flags[d] {continue} // Background leagues are view-only, just like original CM 01/02!
					if len(active_nats) > 1 && app.div_nation_idx[d] != app.team_pick_nation_i {continue}
					tier := clamp(app.div_tier_idx[d], 0, 3)
					dtag := div_tags[tier]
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
					app.new_game_step = 4
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next") && !app.confirm_quit {
					app.new_game_step = 6
					app.list_scroll = 0
				}

			case 6:
				// STEP 7: Club Squad Preview with white "Take Control" button top-right (exact User Screen 1!)
				draw_cm_floating_banner(&app.media, banner_r, chosen_kit.bg, chosen_kit.fg, chosen.name)
				tc_r := rl.Rectangle{banner_r.x + banner_r.width - 154, banner_r.y + 3, 148, 26}
				tc_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), tc_r)
				draw_bevel_rect(tc_r, tc_hov ? th.text_yellow : rl.WHITE, rl.WHITE, rl.Color{80, 80, 80, 255})
				ui_text_center(&app.media, "Take Control", tc_r.x + tc_r.width * 0.5, tc_r.y + 5, 14, rl.Color{210, 0, 0, 255}, .Narrow_Bold)
				if tc_hov && rl.IsMouseButtonPressed(.LEFT) {app.new_game_step = 7}

				// Top 5 purple tabs matching Screen 1: Squad | Transfers | Next Match | Fixtures | General Info
				t5 := (cw_ng - 12) / 5
				_ = draw_cm_purple_tab(&app.media, {cx_ng, tab_y, t5, tab_h}, "Squad", true)
				_ = draw_cm_purple_tab(&app.media, {cx_ng + t5 + 3, tab_y, t5, tab_h}, "Transfers")
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*2, tab_y, t5, tab_h}, "Next Match")
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures")
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*4, tab_y, t5, tab_h}, "General Info")

				// Grey dropdown strip: View ▼ | Sort By ▼ | Filter ▼
				tb_y := tab_y + tab_h + 6
				_ = draw_cm_dropdown_btn(&app.media, {cx_ng, tb_y, 144, 24}, "View")
				_ = draw_cm_dropdown_btn(&app.media, {cx_ng + 148, tb_y, 144, 24}, "Sort By")
				_ = draw_cm_dropdown_btn(&app.media, {cx_ng + cw_ng - 144, tb_y, 144, 24}, "Filter")

				bot_t_h: f32 = 30
				bot_t_y := bot_bar_y - bot_t_h - 6
				sp_y := tb_y + 28
				sp_h := bot_t_y - sp_y - 6
				rl.DrawRectangle(i32(cx_ng), i32(sp_y), i32(cw_ng), i32(sp_h), rl.Color{10, 14, 20, 178})
				ui_text_center(&app.media, "Position(s)", cx_ng + cw_ng * 0.5, sp_y + 6, 18, th.text_yellow, .Bold, true)

				sq_list := make([dynamic]int, 0, 48, context.temp_allocator)
				for pr, g in chosen_div.profiles {
					if !pr.retired && pr.team_idx == app.selected_team {append(&sq_list, g)}
				}
				rows_pc := max(10, int((sp_h - 40) / 27))
				draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, sp_y + 34, sp_h - 38, &app.list_scroll, (len(sq_list) + 1) / 2, rows_pc, app.confirm_quit)
				max_sq_o := max(0, (len(sq_list) - rows_pc * 2 + 1) / 2)
				sq_o := clamp(app.list_scroll, 0, max_sq_o) * 2
				col_w := (cw_ng - 44) * 0.5
				for idx in 0..<min(rows_pc * 2, len(sq_list) - sq_o) {
					g := sq_list[sq_o + idx]
					pr := chosen_div.profiles[g]
					ps := chosen_div.players[g]
					pos := player_short_pos(pr)
					col := idx % 2
					row := idx / 2
					rx := cx_ng + 10 + f32(col) * (col_w + 10)
					ry := sp_y + 36 + f32(row * 27)
					draw_cm_blue_badge(&app.media, {rx, ry + 1, 34, 21}, "")
					nx := rx + 42
					if ps.injury_idx >= 0 {
						rl.DrawRectangle(i32(nx), i32(ry + 2), 26, 19, rl.Color{196, 0, 0, 255})
						ui_text_center(&app.media, "Inj", nx + 13, ry + 4, 12, rl.WHITE, .Narrow_Bold, true)
						nx += 30
					}
					ui_text(&app.media, player_name(&app, pr.staff_id), nx, ry + 3, 15, rl.WHITE, .Narrow_Bold, true)
					ui_text(&app.media, pos, rx + col_w - 64, ry + 4, 13, th.text_yellow, .Narrow_Bold, true)
				}

				// Bottom 5 purple tabs matching Screen 1: Tactics | Training | Last Match | <League> | History
				_ = draw_cm_purple_tab(&app.media, {cx_ng, bot_t_y, t5, bot_t_h}, "Tactics")
				_ = draw_cm_purple_tab(&app.media, {cx_ng + t5 + 3, bot_t_y, t5, bot_t_h}, "Training")
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*2, bot_t_y, t5, bot_t_h}, "Last Match")
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*3, bot_t_y, t5, bot_t_h}, chosen_div.competition_name)
				_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*4, bot_t_y, t5, bot_t_h}, "History")

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
					app.new_game_step = 5
					app.list_scroll = 0
				}
				_ = draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", false)

			case 7:
				// STEP 8: Please Confirm — exact CrossOver screen_09_career.png!
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, manager_full_name(&app))
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Please Confirm")
				cp_y: f32 = 136
				cp_h := bot_bar_y - cp_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(cp_y), i32(cw_ng), i32(cp_h), rl.Color{10, 14, 20, 138})
				ui_text_center(&app.media, fmt.tprintf("Take control of %s ?", chosen.name), cx_ng + cw_ng * 0.5, cp_y + cp_h * 0.45, 22, rl.WHITE, .Bold, true)

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "No") && !app.confirm_quit {
					app.new_game_step = 6
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Yes") && !app.confirm_quit {
					app.new_game_step = 8
				}

			case 8:
				// STEP 9: Manager Status — exact CM 01/02 screen before entering the game via "Finish"!
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Manager Status")

				ms_y: f32 = 140
				ms_h := bot_bar_y - ms_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(ms_y), i32(cw_ng), i32(ms_h), rl.Color{10, 14, 22, 178})

				// Grey column headers
				hy := ms_y + 10
				draw_cm_col_hdr(&app.media, {cx_ng + 10, hy, 250, 24}, "Manager Name")
				draw_cm_col_hdr(&app.media, {cx_ng + 264, hy, 260, 24}, "Club")
				draw_cm_col_hdr(&app.media, {cx_ng + 528, hy, 180, 24}, "Competition")
				draw_cm_col_hdr(&app.media, {cx_ng + 712, hy, cw_ng - 722, 24}, "Status")

				// Active human manager row
				ry := hy + 32
				rl.DrawRectangle(i32(cx_ng + 10), i32(ry), i32(cw_ng - 20), 32, rl.Color{0, 0, 144, 195})
				rl.DrawRectangleLinesEx({cx_ng + 10, ry, cw_ng - 20, 32}, 1.5, th.text_yellow)
				ui_text(&app.media, manager_full_name(&app), cx_ng + 20, ry + 7, 16, th.text_yellow, .Bold, true)
				ui_text(&app.media, chosen.name, cx_ng + 274, ry + 7, 16, rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, chosen_div.competition_name, cx_ng + 538, ry + 7, 14, th.text_cyan, .Narrow_Bold, true)
				ui_text(&app.media, "Ready", cx_ng + 722, ry + 7, 15, rl.Color{136, 240, 168, 255}, .Narrow_Bold, true)

				// Start date & summary
				ui_text_center(&app.media, fmt.tprintf("Game Start Date: %s  •  %d Active Division(s)  •  Fixtures Generated",
					fmt_cm_date(chosen_div.today), app.mw.active_divisions), cx_ng + cw_ng * 0.5, ms_y + ms_h - 46, 15, th.text_white, .Narrow_Bold, true)

				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
					app.new_game_step = 6
				}
				if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Finish") && !app.confirm_quit {
					start_career_with_selected(&app)
				}
			}

			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			if len(screenshot_dir) > 0 {
				names := [2]string{"01_select_leagues_none_selected.png", "02_fixtures_with_friendlies.png"}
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
			// Exact User Screen 2: Club-colored "<Manager> News" banner + All/Messages/Competitions/Injuries and Bans + blue date pills + Filter/Next Unread + reading pane + Contracts/Transfers/Jobs/Records!
			kit := club_kit_colors(&app.media, mt.club_id)
			draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, fmt.tprintf("%s News", manager_full_name(&app)))

			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "All", app.inbox_tab == 0) && !app.confirm_quit {app.inbox_tab = 0; app.list_scroll = 0}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Messages", app.inbox_tab == 1) && !app.confirm_quit {app.inbox_tab = 1; app.list_scroll = 0}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Competitions", app.inbox_tab == 2) && !app.confirm_quit {app.inbox_tab = 2; app.list_scroll = 0}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Injuries and Bans", app.inbox_tab == 3) && !app.confirm_quit {app.inbox_tab = 3; app.list_scroll = 0}

			// Filter inbox indices by active tab
			filtered_n := make([dynamic]int, 0, len(app.mw.inbox), context.temp_allocator)
			for item, idx in app.mw.inbox {
				keep := true
				switch app.inbox_tab {
				case 1: keep = item.kind == .Welcome || item.kind == .Board_Update || item.kind == .Job_Offer || item.kind == .Contract_Expiring || item.kind == .Transfer_News
				case 2: keep = item.kind == .Cup_Update || item.kind == .Season_Summary
				case 3: keep = item.kind == .Injury_Report
				}
				if keep {append(&filtered_n, idx)}
			}

			// Upper News List (blue date pill on left + white headline, crimson highlight on selected!)
			list_y := tab_y + tab_h + 6
			list_h: f32 = 152
			rl.DrawRectangle(i32(cx), i32(list_y), i32(cw), i32(list_h), th.panel_bg)
			total_n := len(filtered_n)
			vis_n := 6
			max_off := max(0, total_n - vis_n)
			off := clamp(app.list_scroll, 0, max_off)
			shown_n := 0
			for fi := total_n - 1 - off; fi >= 0 && shown_n < vis_n; fi -= 1 {
				idx := filtered_n[fi]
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
				draw_cm_blue_badge(&app.media, {cx + 6, ry, 144, 21}, fmt.tprintf("%s AM", fmt_cm_short_date(item.item_date)))
				ui_text(&app.media, item.title, cx + 160, ry + 3, 14, !item.read ? th.text_yellow : th.text_white, .Narrow_Bold, true)
				shown_n += 1
			}

			// Filter : + Next Unread grey bar (matching Screen 2!)
			mid_y := list_y + list_h + 4
			ui_text(&app.media, "Filter :", cx + cw * 0.48, mid_y + 4, 13, rl.WHITE, .Narrow_Bold, true)
			if draw_cm_grey_btn(&app.media, {cx + cw - 156, mid_y, 156, 24}, "Next Unread", true, 13) && !app.confirm_quit {
				found_u := false
				for i := len(app.mw.inbox) - 1; i >= 0; i -= 1 {
					if !app.mw.inbox[i].read {
						app.selected_news_idx = i
						app.mw.inbox[i].read = true
						found_u = true
						break
					}
				}
				if !found_u {season.mark_all_news_read(&app.mw)}
			}

			// Lower Reading Pane (Big Yellow Headline + Crisp White Body + Board Confidence!)
			read_y := mid_y + 28
			read_h := bot_tab_y - read_y - 6
			rl.DrawRectangle(i32(cx), i32(read_y), i32(cw), i32(read_h), th.panel_bg)
			if len(app.mw.inbox) > 0 && app.selected_news_idx >= 0 && app.selected_news_idx < len(app.mw.inbox) {
				cur := app.mw.inbox[app.selected_news_idx]
				rl.DrawRectangle(i32(cx), i32(read_y), i32(cw), 36, rl.Color{24, 28, 34, 175})
				ui_text_center(&app.media, cur.title, cx + cw * 0.5, read_y + 7, 20, th.text_yellow, .Bold, true)
				ui_text(&app.media, cur.body, cx + 16, read_y + 52, 17, th.text_white, .Narrow_Bold, true)
			}

			// Board Confidence strip inside bottom of reading pane
			b := &app.mw.board
			conf_y := read_y + read_h - 36
			rl.DrawLine(i32(cx + 8), i32(conf_y - 6), i32(cx + cw - 8), i32(conf_y - 6), th.line_col)
			conf_col := b.confidence >= 70 ? rl.Color{110, 240, 140, 255} : (b.confidence >= 45 ? th.text_yellow : rl.Color{255, 90, 90, 255})
			ui_text(&app.media, fmt.tprintf("Board Confidence: %d%%   •   Expectation: %s   •   Balance: %s   •   Budget: %s",
				b.confidence, season.board_expectation_name(b.expectation), fmt_money(mt.balance), fmt_money(mt.transfer_budget)),
				cx + 14, conf_y, 13, conf_col, .Narrow_Bold, true)
			if b.job_offer_club_id >= 0 && !app.has_live_match {
				if draw_cm_small_btn(&app.media, {cx + cw - 190, conf_y - 4, 178, 24}, fmt.tprintf("Accept: %s", b.job_offer_club_name), false, true) && !app.confirm_quit {
					if season.accept_job_offer(&app.mw) {
						app.view_div = app.mw.managed_div; app.selected_div = app.mw.managed_div; app.selected_team = app.mw.managed_team
					}
				}
			}

			// Bottom 4 purple tabs matching Screen 2: Contracts and Media | Transfers | Jobs | Records
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Contracts and Media") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Transfers") && !app.confirm_quit {switch_view(&app, .Transfers)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Jobs") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "Records") && !app.confirm_quit {switch_view(&app, .Europe)}

		case .Table:
			// CrossOver screen_17_table.png: WHITE banner with ROYAL BLUE bold league name + grey column headers + blue 1st/2nd badges + purple Pts badges + yellow/orange dashed cutoff lines!
			dw := &app.mw.divisions[app.view_div]
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, dw.competition_name)

			// Purple-blue division switcher tabs (or Prev / Active / Next when >4 divisions loaded!)
			dn := max(1, app.mw.active_divisions)
			if dn <= 4 {
				tw := (cw - f32((dn - 1) * 3)) / f32(dn)
				for d in 0..<app.mw.active_divisions {
					if draw_cm_purple_tab(&app.media, {cx + f32(d)*(tw + 3), tab_y, tw, tab_h}, app.mw.divisions[d].competition_name, app.view_div == d) && !app.confirm_quit {
						app.view_div = d
					}
				}
			} else {
				if draw_cm_purple_tab(&app.media, {cx, tab_y, 170, tab_h}, "<< Prev League") && !app.confirm_quit {
					app.view_div = (app.view_div + dn - 1) % dn
				}
				_ = draw_cm_purple_tab(&app.media, {cx + 173, tab_y, cw - 346, tab_h}, fmt.tprintf("%s (%d/%d)", dw.competition_name, app.view_div + 1, dn), true)
				if draw_cm_purple_tab(&app.media, {cx + cw - 170, tab_y, 170, tab_h}, "Next League >>") && !app.confirm_quit {
					app.view_div = (app.view_div + 1) % dn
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
				ui_text_right(&app.media, fmt_wage(pr.weekly_wage), c_wage, ry + 3, 12, th.text_muted)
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
				{"Wage",          fmt_wage(pr.weekly_wage)},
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
			// Exact User Screen 3: Club-colored banner + 5 purple tabs + grey season/filter toolbar + yellow "Season 2001/2" bar + blue date pills + white opponent + cyan H/A + yellow comp + purple score pill!
			fw := app.fixtures_my_only ? managed_world(&app) : &app.mw.divisions[app.view_div]
			if app.fixtures_my_only {
				kit := club_kit_colors(&app.media, mt.club_id)
				draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, mt.name)
			} else {
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, fmt.tprintf("%s Fixtures", fw.competition_name))
			}

			t5 := (cw - 12) / 5
			if draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "Transfers") && !app.confirm_quit {switch_view(&app, .Transfers)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Next Match") && !app.confirm_quit {switch_view(&app, .Table)}
			_ = draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures", true)
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, "Finances & Info") && !app.confirm_quit {switch_view(&app, .Inbox)}

			// Grey beveled toolbar matching Screen 3 (<< Season | Season >> | My Club / All | Division ▼)
			tb_y := tab_y + tab_h + 4
			_ = draw_cm_grey_btn(&app.media, {cx, tb_y, 134, 22}, "<< Season", false, 12)
			_ = draw_cm_grey_btn(&app.media, {cx + 138, tb_y, 134, 22}, "Season >>", false, 12)
			if draw_cm_grey_btn(&app.media, {cx + cw - 332, tb_y, 152, 22}, app.fixtures_my_only ? "Show All League" : "Show My Club", true, 12) && !app.confirm_quit {
				app.fixtures_my_only = !app.fixtures_my_only
				app.list_scroll = 0
			}
			if draw_cm_dropdown_btn(&app.media, {cx + cw - 176, tb_y, 176, 22}, fw.competition_name) && !app.confirm_quit {
				app.fixtures_my_only = false
				app.view_div = (app.view_div + 1) % max(1, app.mw.active_divisions)
				app.list_scroll = 0
			}

			// Build unified fixtures list: Pre-Season Friendlies first (in July), then League Fixtures (from Aug 18!)
			f_idxs := make([dynamic]int, 0, len(fw.fixtures), context.temp_allocator)
			for f, fi in fw.fixtures {
				if app.fixtures_my_only && (f.home_idx != app.mw.managed_team && f.away_idx != app.mw.managed_team) {
					continue
				}
				append(&f_idxs, fi)
			}
			n_fr := app.fixtures_my_only ? len(app.friendlies) : 0
			total_rows := n_fr + len(f_idxs)

			// Translucent panel + grey "Season 2001/2" sub-header + scrollbar!
			tp_y := tb_y + 26
			tp_h := bot_tab_y - tp_y - 6
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), 30, rl.Color{92, 96, 102, 185})
			yr := 2000 + app.mw.season_num
			ui_text_center(&app.media, fmt.tprintf("Season %d/%d", yr, (yr + 1) % 100), cx + cw * 0.5, tp_y + 6, 18, th.text_yellow, .Bold, true)

			vis_f := max(10, int((tp_h - 38) / 26))
			draw_cm_scrollbar(&app.media, cx + cw - 24, tp_y + 34, tp_h - 38, &app.list_scroll, total_rows, vis_f, app.confirm_quit)
			f_off := clamp(app.list_scroll, 0, max(0, total_rows - vis_f))
			for i in 0..<min(vis_f, total_rows - f_off) {
				row_i := f_off + i
				ry := tp_y + 36 + f32(i * 26)
				if row_i < n_fr {
					fr := app.friendlies[row_i]
					draw_cm_blue_badge(&app.media, {cx + 6, ry, 128, 22}, fmt_cm_short_date(fr.match_date))
					ui_text(&app.media, fr.opponent, cx + 148, ry + 3, 16, rl.WHITE, .Narrow_Bold, true)
					ui_text_center(&app.media, fr.nation_tag, cx + cw * 0.49, ry + 4, 14, th.text_yellow, .Narrow_Bold, true)
					ui_text_center(&app.media, fr.is_home ? "H" : "A", cx + cw * 0.56, ry + 4, 15, th.text_cyan, .Narrow_Bold, true)
					ui_text(&app.media, "Friendly", cx + cw * 0.59, ry + 4, 14, rl.Color{72, 188, 255, 255}, .Narrow_Bold, true)
					score_s := fr.played ? fmt.tprintf("%d - %d", fr.home_goals, fr.away_goals) : "---"
					draw_cm_pts_badge(&app.media, {cx + cw - 112, ry, 82, 22}, score_s)
				} else {
					f := fw.fixtures[f_idxs[row_i - n_fr]]
					draw_cm_blue_badge(&app.media, {cx + 6, ry, 128, 22}, fmt_cm_short_date(f.match_date))
					if app.fixtures_my_only {
						is_home := f.home_idx == app.mw.managed_team
						opp_name := is_home ? fw.teams[f.away_idx].name : fw.teams[f.home_idx].name
						ha_lbl := is_home ? "H" : "A"
						ui_text(&app.media, opp_name, cx + 148, ry + 3, 16, rl.WHITE, .Narrow_Bold, true)
						ui_text_center(&app.media, ha_lbl, cx + cw * 0.56, ry + 4, 15, th.text_cyan, .Narrow_Bold, true)
						ui_text(&app.media, fw.competition_name, cx + cw * 0.59, ry + 4, 14, th.text_yellow, .Narrow_Bold, true)
						score_s := f.played ? fmt.tprintf("%d - %d", f.home_goals, f.away_goals) : "---"
						draw_cm_pts_badge(&app.media, {cx + cw - 112, ry, 82, 22}, score_s)
					} else {
						is_user := app.view_div == app.mw.managed_div && (f.home_idx == app.mw.managed_team || f.away_idx == app.mw.managed_team)
						col := is_user ? th.text_yellow : (f.played ? th.text_white : th.text_muted)
						ui_text_right(&app.media, fw.teams[f.home_idx].name, cx + 430, ry + 4, 14, col, .Narrow_Bold, true)
						draw_cm_pts_badge(&app.media, {cx + 440, ry, 76, 22}, f.played ? fmt.tprintf("%d - %d", f.home_goals, f.away_goals) : "---")
						ui_text(&app.media, fw.teams[f.away_idx].name, cx + 528, ry + 4, 14, col, .Narrow_Bold, true)
					}
				}
			}

			// Bottom 5 purple tabs matching Screen 3: Tactics | Training | Last Match | <League> | History
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Training") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "Last Match") && !app.confirm_quit {switch_view(&app, .Cup)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, fw.competition_name) && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "History") && !app.confirm_quit {switch_view(&app, .Europe)}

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
				if draw_cm_small_btn(&app.media, {cx + 178 + f32(sidx * 58), ctrl_y, 54, 26}, sp_lbl, app.match_speed_idx == sidx + 1) && !app.confirm_quit {
					app.match_speed_idx = sidx + 1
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
			names := [4]string{"01_select_leagues_none_selected.png", "02_hall_of_fame.png", "03_game_settings_green.png", "04_fixtures_with_friendlies.png"}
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
