package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import vfs "../platform/vfs"
import r "../sim/random"
import save "../sim/save"
import season "../sim/season"

// Stage 7+ Raylib presentation layer over the headless CM 01/02 simulation.
// Visual design verified 1:1 against original Championship Manager 01/02 v3.9.68 in CrossOver.
// Architecture rule (PLAN.md): src/app/ reads model state and dispatches user
// commands; frame rate / rendering never drives simulation RNG or outcomes.

View_Mode :: enum {
	Game_Data_Setup,
	Main_Menu,
	Quick_Start,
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
	Finances,
	Club_Info,
	Manager_Profile,
	Confirm_Action,
	Board_Confidence,
	Board_Request,
	FA_Request,
	Manager_History,
	Manager_Stats,
	Job_Information,
	Transfers_History,
	Compare_Players,
	Go_On_Holiday,
	National_Squad,
	Staff_Profile,
	Intl_Tournament,
	Selected_Leagues,
	Training,
	League_Stats,
	Match_Report,
	Pre_Match,
	Matchday_Fixtures,
	Next_Match,
	Pre_Match_Confirm,
	Matchday_Results,
	Nations_Clubs,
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
	mgr_pass_buf:        [32]u8,
	mgr_pass_len:        int,
	mgr_repass_buf:      [32]u8,
	mgr_repass_len:      int,
	mgr_active_field:    int, // 0=First Name, 1=Second Name, 2=Password, 3=Re-Type
	mgr_nat_idx:         int,
	mw:                 season.Multi_League_World,
	mw_loaded:          bool,
	view:               View_Mode,
	prev_view:          View_Mode,
	settings_return_view: View_Mode,
	nav:                Nav_History,
	dropdown:           Dropdown_State,
	save_dialog:        Save_Dialog_State,
	websites:           [dynamic]Web_Site_Entry,
	pct_tactics:        [dynamic]Pct_Tactic_Entry,
	selected_pct_idx:   int,
	all_nations:        [dynamic]Nation_List_Entry,
	qstart_entries:     [dynamic]Qstart_Entry,
	qstart_sel_idx:     int,
	view_div:           int,
	selected_div:       int,
	selected_team:      int,
	selected_player_g:  int,
	fixtures_my_only:   bool,
	squad_view_mode:    int, // 0=Selection, 1=Contract, 2=Position(s), 3=Stats
	squad_sort_mode:    int, // 0=Pos+CA, 1=Name, 2=CA, 3=Value
	squad_filter_mode:  int, // 0=All, 1=GK, 2=DEF, 3=MID, 4=FWD, 5=Injured
	squad_reserves_mode: bool, // false=First Team (default), true=Reserves
	tactics_tab:        int, // 0=Overview, 1=With Ball, 2=Without Ball
	tactics_view_mode:  int, // 0=Ratings, 1=Condition, 2=Ability, 3=Position
	tactic_passing:     int, // 0=Mixed, 1=Short, 2=Direct, 3=Long Ball
	tactic_pressing:    bool,
	tactic_offside:     bool,
	tactic_counter:     bool,
	captain_slot:       int,
	tactic_swap_slot:   int,
	custom_xi_ready:    bool,
	custom_xi:          season.Live_Squad,
	selected_news_idx:  int,
	options_popup:      bool,
	user_tactic:        season.Team_Tactic,
	transfer_pos_filt:  int, // 0=ALL, 1=GK, 2=DEF, 3=MID, 4=FWD
	scout_wonderkids:   bool,
	scout_bosman:       bool,
	search_tab:         int, // 0=All Players, 1=Shortlist
	search_staff_mode:  bool, // false=Players, true=Staff (Managers, Coaches, Scouts, Physios)
	search_query_buf:   [32]u8,
	search_query_len:   int,
	search_typing:      bool,
	shortlist:          map[i32]bool,
	bid_mult_pct:       int, // 100 = 100% of value, adjustable 75..150%
	// Authentic Manager Menu subviews state
	confirm_kind:          Confirm_Action_Kind,
	confirm_return_view:   View_Mode,
	board_req_sel:         int,
	fa_req_sel:            int,
	history_view_mode:     int, // 0=Achievements, 1=Manager Stats
	history_filter_mode:   int, // 0=All, 1=Competitions, 2=Awards, 3=Transfers, 4=Jobs
	history_input_mode:    int, // 0=none, 1=Nickname, 2=Note
	history_input_buf:     [64]u8,
	history_input_len:     int,
	mgr_stats_nation_mode: int, // 0=All Nations, 1=Home Nation
	mgr_stats_page:        int,
	job_info_view_mode:    int, // 0=International, 1=Home Nation
	transfers_hist_month:  int,
	transfers_hist_year:   int,
	transfers_hist_view:   int, // 0=All Transfers, 1=Home Nation
	transfers_hist_page:   int,
	compare_slots:         [2]Compare_Slot,
	holiday_dur_idx:       int,
	holiday_reject_offers: bool,
	holiday_use_tactics:   bool,
	holiday_use_xi:        bool,
	selected_staff_idx:    int,
	intl_tourn_kind:       int,
	search_max_age:        int, // 0=Any, 21, 25, 30
	search_max_fee_m:      int, // 0=Any, 1, 5, 15 (£M)
	training_sched:     int,
	training_intensity: int,
	league_stats_tab:   int,
	report_div:         int,
	report_fixture:     int,
	match_sub_view:     Match_Sub_View,
	last_autosave_month: int,
	list_scroll:        int,
	should_quit:        bool,
	confirm_quit:       bool,
	match_show_pitch:   bool,
	// Authentic CM 01/02 Pre-Match, Post-Match, Day Phase & Sidebar Popup state
	day_phase:                 season.Day_Phase,
	sidebar_popup:             Sidebar_Popup,
	comp_submenu_idx:          int,
	pending:                   Pending_Match_Info,
	matchday_rows:             [dynamic]Matchday_Row,
	post_match_results_active: bool,
	results_comp_name:         string,
	results_kind:              season.Match_Kind,
	results_ctx:               season.Match_Context,
	last_match_report:         season.Match_Report_Summary,
	player_setup:              season.Player_Setup_State,
	intl_state:                season.International_State,
	in_match_tactics_side:     int, // -1=none, 0=home, 1=away
	match_speed_popup:         bool,
	match_highlight_pause:     f32,
	squad_pick_slot:           int,
	// Pre-match team selection state (legacy fallback)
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
	tactic_drag_slot:   int, // -1=none, 0..10=starter, 11..=bench
	tactic_drag_start:  rl.Vector2,
	status_buf:         [256]u8,
	status_len:         int,
	save_path:          string,
	name_map:           map[i32]string,
	surname_map:        map[i32]string,
	shirt_num_map:      map[i32]u8,
	pos_map:            map[i32]string,
	friendlies:         [dynamic]Preseason_Friendly,
	// Game files location & first-run setup state
	game_root:            string,
	data_dir:             string,
	assets_loaded:        bool,
	data_setup_first_run: bool,
	data_path_buf:        [512]u8,
	data_path_len:        int,
	data_path_typing:     bool,
	data_report:          Game_Files_Report,
	data_setup_scroll:    int,
	data_setup_error:     string,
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

switch_view :: proc(app: ^App_State, next: View_Mode, record_nav := true) {
	if app.view != next {
		app.prev_view = app.view
		app.view = next
		app.list_scroll = 0
		app.options_popup = false
		app.dropdown.open_id = .None
		app.search_typing = false
		if record_nav {
			nav_push(&app.nav, Nav_Entry{
				view              = app.view,
				new_game_step     = app.new_game_step,
				view_div          = app.view_div,
				selected_div      = app.selected_div,
				selected_team     = app.selected_team,
				selected_player_g = app.selected_player_g,
			})
		}
	}
}

apply_nav_entry :: proc(app: ^App_State, e: Nav_Entry) {
	app.prev_view = app.view
	app.view = e.view
	app.new_game_step = e.new_game_step
	app.view_div = clamp(e.view_div, 0, max(0, app.mw.active_divisions - 1))
	app.selected_div = clamp(e.selected_div, 0, max(0, app.mw.active_divisions - 1))
	app.selected_team = e.selected_team
	app.selected_player_g = e.selected_player_g
	app.list_scroll = 0
	app.options_popup = false
	app.dropdown.open_id = .None
}

draw_setup_sidebar :: proc(app: ^App_State, sb_w: f32) {
	th := current_theme(&app.media)
	bx: f32 = 5
	bw := sb_w - 11
	blocked := app.confirm_quit || app.save_dialog.mode != .None
	_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
	if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, nav_can_back(&app.nav)) && !blocked {
		if e, ok := nav_go_back(&app.nav); ok {apply_nav_entry(app, e)}
	}
	if draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, nav_can_forward(&app.nav)) && !blocked {
		if e, ok := nav_go_forward(&app.nav); ok {apply_nav_entry(app, e)}
	}
	_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
	if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !blocked {
		app.new_game_step = 0
		switch_view(app, .Main_Menu)
	}
	if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !blocked {
		app.confirm_quit = true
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
	return days[dow], fmt.tprintf("%d.%d.%02d", dom, m, y % 100)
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

// Exact 1:1 CM 01/02 multi-position formatter from 70-byte player.dat records (e.g. "SW/D LC", "D/M RL", "AM/F C", "S C").
format_db_player_pos :: proc(pl: db.Player_Info) -> string {
	if pl.gk >= 15 {return "GK"}
	roles: [6]string
	rn := 0
	if pl.sweeper >= 15 {roles[rn] = "SW"; rn += 1}
	if pl.defender >= 15 {roles[rn] = "D"; rn += 1}
	if pl.defensive_midfielder >= 15 {roles[rn] = "DM"; rn += 1}
	if pl.midfielder >= 15 && pl.defensive_midfielder < 15 && pl.attacking_midfielder < 15 {
		roles[rn] = "M"; rn += 1
	}
	if pl.attacking_midfielder >= 15 && !(pl.attacker >= 15 && pl.attacking_midfielder < 18) {
		roles[rn] = "AM"; rn += 1
	}
	if pl.attacker >= 15 {
		if rn == 0 && pl.right_side < 15 && pl.left_side < 15 && pl.central >= 15 {
			roles[rn] = "S"; rn += 1
		} else {
			roles[rn] = "F"; rn += 1
		}
	}
	if rn == 0 {
		// Fallback to highest role rating
		best_r := "M"
		best_v := pl.midfielder
		if pl.defender > best_v {best_r = "D"; best_v = pl.defender}
		if pl.attacker > best_v {best_r = "F"; best_v = pl.attacker}
		if pl.defensive_midfielder > best_v {best_r = "DM"; best_v = pl.defensive_midfielder}
		if pl.attacking_midfielder > best_v {best_r = "AM"; best_v = pl.attacking_midfielder}
		if pl.sweeper > best_v {best_r = "SW"}
		roles[0] = best_r
		rn = 1
	}

	b: strings.Builder
	strings.builder_init(&b, context.temp_allocator)
	for i in 0..<rn {
		if i > 0 {strings.write_byte(&b, '/')}
		strings.write_string(&b, roles[i])
	}
	side_buf: [3]u8
	sn := 0
	if pl.right_side >= 15 {side_buf[sn] = 'R'; sn += 1}
	if pl.left_side >= 15  {side_buf[sn] = 'L'; sn += 1}
	if pl.central >= 15    {side_buf[sn] = 'C'; sn += 1}
	if sn > 0 {
		strings.write_byte(&b, ' ')
		for i in 0..<sn {strings.write_byte(&b, side_buf[i])}
	}
	return strings.clone(strings.to_string(b))
}

build_pos_map :: proc(database: ^db.Database) -> (pm: map[i32]string, sm: map[i32]string, nm_num: map[i32]u8) {
	pm = make(map[i32]string, 4096)
	sm = make(map[i32]string, 4096)
	nm_num = make(map[i32]u8, 4096)
	for i in 0..<db.staff_count(database) {
		st, ok := db.staff_at(database, i)
		if !ok || st.player_data_id < 0 {continue}
		pl, pok := db.player_at(database, st.player_data_id)
		if !pok {continue}
		pm[st.id] = format_db_player_pos(pl)
		if pl.squad_number > 0 && pl.squad_number <= 99 {
			nm_num[st.id] = pl.squad_number
		}
		if cn, cok := db.common_name(database, st.common_name_id); cok && len(cn) > 0 {
			sm[st.id] = strings.clone(cn)
		} else if sn, sok := db.second_name(database, st.second_name_id); sok && len(sn) > 0 {
			sm[st.id] = strings.clone(sn)
		}
	}
	return pm, sm, nm_num
}

player_surname :: proc(app: ^App_State, staff_id: i32) -> string {
	if s, ok := app.surname_map[staff_id]; ok && len(s) > 0 {
		return len(s) > 14 ? s[:14] : s
	}
	full := player_name(app, staff_id)
	parts := strings.fields(full, context.temp_allocator)
	if len(parts) > 0 {
		last := parts[len(parts) - 1]
		return len(last) > 14 ? last[:14] : last
	}
	return full
}

player_shirt_num :: proc(app: ^App_State, staff_id: i32, fallback: int) -> int {
	if n, ok := app.shirt_num_map[staff_id]; ok && n > 0 {
		return int(n)
	}
	return fallback
}

player_pos_str :: proc(app: ^App_State, pr: season.Player_Profile) -> string {
	if s, ok := app.pos_map[pr.staff_id]; ok && len(s) > 0 {
		return s
	}
	return player_short_pos(pr)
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
	case .Game_Data_Setup, .Main_Menu, .Quick_Start, .Game_Settings, .Hall_Of_Fame, .Credits, .Websites, .New_Game: return .Default_Pic
	case .Table, .Fixtures, .League_Stats, .Matchday_Fixtures, .Matchday_Results, .Nations_Clubs, .Manager_History, .Manager_Stats, .Job_Information, .Compare_Players, .Selected_Leagues, .Staff_Profile: return .Default2
	case .Inbox, .Finances, .Manager_Profile, .Board_Confidence, .Board_Request, .FA_Request, .Confirm_Action, .Go_On_Holiday: return .Board
	case .Squad, .Player_Profile, .Club_Info, .Pre_Match, .Next_Match, .Pre_Match_Confirm, .National_Squad: return .Team
	case .Tactics, .Training:                   return .Training
	case .Transfers, .Transfers_History:        return .Transfer
	case .Cup, .Europe, .Intl_Tournament:       return .Trophy
	case .Match_Day, .Match_Report:             return .Referee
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
	case .Full_Time:    return "90'  FULL TIME! Click Continue Game to view results.", rl.Color{135, 242, 165, 255}, false
	case .Red_Card:     return fmt.tprintf("%2d'  RED CARD!! %s (%s) is sent off!", ev.minute, p1, club), rl.Color{255, 48, 48, 255}, false
	case .Free_Kick:    return fmt.tprintf("%2d'  Free kick awarded to %s.", ev.minute, club), rl.Color{200, 210, 224, 255}, false
	case .Throw_In:     return fmt.tprintf("%2d'  The ball's gone out for a throw-in.", ev.minute), rl.Color{210, 215, 224, 255}, false
	case .Offside:      return fmt.tprintf("%2d'  %s (%s) is caught offside.", ev.minute, p1, club), rl.Color{205, 210, 220, 255}, false
	case .Commentary:   return fmt.tprintf("%2d'  %s helps the ball on for %s.", ev.minute, p1, p2), rl.Color{236, 240, 248, 255}, false
	}
	return "", col, false
}

sync_app_to_save_extras :: proc(app: ^App_State) {
	ex := &app.mw.career_extras
	ex.has_extras = true
	ex.mgr_first = season.set_fstr64(string(app.mgr_first_buf[:app.mgr_first_len]))
	ex.mgr_second = season.set_fstr64(string(app.mgr_second_buf[:app.mgr_second_len]))
	ex.mgr_nat_idx = app.mgr_nat_idx
	ex.user_tactic = app.user_tactic
	ex.selected_pct_idx = app.selected_pct_idx
	ex.tactic_passing = app.tactic_passing
	ex.tactic_pressing = app.tactic_pressing
	ex.tactic_offside = app.tactic_offside
	ex.tactic_counter = app.tactic_counter
	ex.captain_slot = app.captain_slot
	ex.training_sched = app.training_sched
	ex.training_intensity = app.training_intensity
	ex.day_phase = app.day_phase
	ex.last_autosave_month = app.last_autosave_month
	ex.custom_xi_ready = app.custom_xi_ready
	ex.custom_xi_starter_n = app.custom_xi.starter_n
	ex.custom_xi_starters = app.custom_xi.starters
	ex.custom_xi_bench_n = app.custom_xi.bench_n
	ex.custom_xi_bench = app.custom_xi.bench
	clear(&ex.shortlist)
	for sid, listed in app.shortlist {
		if listed {append(&ex.shortlist, sid)}
	}
	clear(&ex.friendlies)
	for fr in app.friendlies {
		append(&ex.friendlies, season.Saved_Friendly{
			match_date = fr.match_date,
			opponent   = season.set_fstr64(fr.opponent),
			nation_tag = season.set_fstr64(fr.nation_tag),
			is_home    = fr.is_home,
			played     = fr.played,
			home_goals = fr.home_goals,
			away_goals = fr.away_goals,
		})
	}
}

save_career_to_slot :: proc(app: ^App_State, slot_name: string) -> save.Save_Error {
	sync_app_to_save_extras(app)
	full := resolve_save_path(slot_name, context.temp_allocator)
	err := save.save_multi_league_to_file(full, &app.mw)
	if err == .None {
		platform_persist_save(full)
	}
	return err
}

try_load_saved_career :: proc(app: ^App_State) -> bool {
	full := resolve_save_path(app.save_path, context.temp_allocator)
	if !vfs.exists(full) {
		set_status(app, fmt.tprintf("No saved game found (%s) — start a career and Save Game (S) first.", strings.trim_suffix(vfs.path_base(full), ".cmsv")))
		return false
	}
	loaded, err := save.load_multi_league_from_file(full)
	if err != .None {
		set_status(app, fmt.tprintf("Failed to load %s (%v)", strings.trim_suffix(vfs.path_base(full), ".cmsv"), err))
		return false
	}
	if app.mw_loaded {save.destroy_loaded_multi_league_world(&app.mw)} else {season.destroy_multi_league_world(&app.mw)}
	app.mw = loaded
	app.mw_loaded = true

	today := managed_world(app).today
	// Restore player_setup.cfg metadata (injury labels, loans, intl_retired) without overwriting saved injuries
	psetup_path, _ := find_child_path(app.data_dir, "player_setup.cfg", context.temp_allocator)
	_, _ = season.apply_player_setup_cfg(&app.mw, &app.database, &app.player_setup, psetup_path, apply_injuries = false)
	season.step_player_setup_loans(&app.player_setup, today)

	// Older CMSV v3 saves did not persist in_reserves; fall back to AI squad assessment only then.
	if !app.mw.career_extras.has_extras {
		season.assess_all_club_squads(&app.mw, &app.database, &app.player_setup)
	}

	// Rebuild international duty state for the loaded calendar date without duplicating Inbox news
	app.intl_state.active_window_key = -1
	clear(&app.intl_state.duty)
	_, _ = season.step_international_duty(&app.mw, &app.intl_state, &app.player_setup, today, app_player_name_cb, app, post_news = false)

	// Restore extended career state (manager identity, tactics, custom XI, shortlist, training, friendlies)
	clear(&app.friendlies)
	clear(&app.shortlist)
	app.custom_xi = {}
	app.custom_xi_ready = true
	if app.mw.career_extras.has_extras {
		ex := &app.mw.career_extras
		fn_s := season.fstr64(&ex.mgr_first)
		sn_s := season.fstr64(&ex.mgr_second)
		app.mgr_first_len = min(len(fn_s), len(app.mgr_first_buf))
		copy(app.mgr_first_buf[:app.mgr_first_len], fn_s[:app.mgr_first_len])
		app.mgr_second_len = min(len(sn_s), len(app.mgr_second_buf))
		copy(app.mgr_second_buf[:app.mgr_second_len], sn_s[:app.mgr_second_len])
		app.mgr_nat_idx = ex.mgr_nat_idx
		app.user_tactic = ex.user_tactic
		app.selected_pct_idx = ex.selected_pct_idx
		app.tactic_passing = ex.tactic_passing
		app.tactic_pressing = ex.tactic_pressing
		app.tactic_offside = ex.tactic_offside
		app.tactic_counter = ex.tactic_counter
		app.captain_slot = ex.captain_slot
		app.training_sched = ex.training_sched
		app.training_intensity = ex.training_intensity
		app.day_phase = ex.day_phase
		app.last_autosave_month = ex.last_autosave_month
		app.custom_xi_ready = ex.custom_xi_ready
		app.custom_xi.starter_n = clamp(ex.custom_xi_starter_n, 0, 11)
		app.custom_xi.starters = ex.custom_xi_starters
		app.custom_xi.bench_n = clamp(ex.custom_xi_bench_n, 0, 9)
		app.custom_xi.bench = ex.custom_xi_bench
		app.custom_xi.tactic = app.user_tactic
		app.custom_xi.captain_slot = app.captain_slot
		for sid in ex.shortlist {
			app.shortlist[sid] = true
		}
		for &fr in ex.friendlies {
			append(&app.friendlies, Preseason_Friendly{
				match_date = fr.match_date,
				opponent   = strings.clone(season.fstr64(&fr.opponent)),
				nation_tag = strings.clone(season.fstr64(&fr.nation_tag)),
				is_home    = fr.is_home,
				played     = fr.played,
				home_goals = fr.home_goals,
				away_goals = fr.away_goals,
			})
		}
	} else {
		// Fallback for older saves created before friendlies were saved: rebuild pre-season friendlies if still in pre-season
		mw_div := managed_world(app)
		if mw_div.matches_played == 0 {
			init_preseason_friendlies(app)
		}
	}

	app.has_pre_match = false
	app.pre_match_pick = -1
	app.has_live_match = false
	app.pending = {}
	app.last_match_report = {}
	app.in_match_tactics_side = -1
	app.match_speed_popup = false
	for _, v in app.name_map {delete(v)}
	delete(app.name_map)
	app.name_map = build_name_map(&app.database, &app.mw)
	app.view_div = app.mw.managed_div
	app.selected_div = app.mw.managed_div
	app.selected_team = app.mw.managed_team
	app.selected_news_idx = max(0, len(app.mw.inbox) - 1)
	switch_view(app, .Inbox)
	set_status(app, fmt.tprintf("Loaded %s — Season %d", strings.trim_suffix(vfs.path_base(app.save_path), ".cmsv"), app.mw.season_num))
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
				// Authentic Auto Save (Every Month)
				_, m_now, _, _ := date.to_ymd(mw_div.today)
				if app.opt_autosave_idx == 1 && int(m_now) != app.last_autosave_month {
					app.last_autosave_month = int(m_now)
					_ = save_career_to_slot(app, "opencm0102-autosave.cmsv")
				}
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
			if app.opt_autosave_idx == 1 || app.opt_autosave_idx == 2 {
				_ = save_career_to_slot(app, "opencm0102-autosave.cmsv")
			}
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
	app.custom_xi = {}
	app.custom_xi_ready = true
	psetup_path, _ := find_child_path(app.data_dir, "player_setup.cfg", context.temp_allocator)
	_, _ = season.apply_player_setup_cfg(&app.mw, &app.database, &app.player_setup, psetup_path)
	season.assess_all_club_squads(&app.mw, &app.database, &app.player_setup)
	app.intl_state.active_window_key = -1
	clear(&app.intl_state.duty)
	_, _ = season.step_international_duty(&app.mw, &app.intl_state, &app.player_setup, today, app_player_name_cb, app)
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

	in_career := app.assets_loaded && app.view != .Game_Data_Setup && app.view != .Main_Menu && app.view != .New_Game
	ui_text_center(&app.media, "Are you sure you want to quit the game?", mx + mw * 0.5, my + 52, 16, rl.WHITE, .Narrow_Bold, true)
	sub := in_career ? (app.has_live_match ? "Live match in progress — unsaved progress will be lost." : "Any unsaved career progress will be lost.") : "Press Cancel or ESC to return."
	ui_text_center(&app.media, sub, mx + mw * 0.5, my + 78, 13, rl.Color{232, 236, 242, 255}, .Narrow, true)

	by := my + mh - 42
	if in_career && !app.has_live_match {
		if draw_cm_grey_btn(&app.media, {mx + 16, by, 122, 28}, "Save & Quit", true, 14) {
			_ = save_career_to_slot(app, app.save_path)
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

// Slot labels 0..10 synchronized 1:1 with formation_coords below!
formation_slot_labels :: proc(f: season.Formation_Kind) -> [11]string {
	switch f {
	case .F_442: return {"GK", "DL", "DR", "DC", "DC", "ML", "MR", "MC", "MC", "FC", "FC"}
	case .F_433: return {"GK", "DL", "DR", "DC", "DC", "MC", "MC", "MC", "FL", "FC", "FR"}
	case .F_352: return {"GK", "DC", "DC", "DC", "ML", "MC", "MC", "MC", "MR", "FC", "FC"}
	case .F_451: return {"GK", "DL", "DR", "DC", "DC", "ML", "MC", "MC", "MC", "MR", "FC"}
	case .F_532: return {"GK", "DL", "DR", "DC", "DC", "DC", "MC", "MC", "MC", "FC", "FC"}
	}
	return {"GK", "DL", "DR", "DC", "DC", "ML", "MR", "MC", "MC", "FC", "FC"}
}

// Formation coordinates (x: 0..1 left->right, y: 0..1 top->bottom) aligned 1:1 with formation_slot_labels!
formation_coords :: proc(f: season.Formation_Kind) -> [11][2]f32 {
	switch f {
	case .F_442:
		// 0=GK, 1=DL, 2=DR, 3=DC, 4=DC, 5=ML, 6=MR, 7=MC, 8=MC, 9=FC, 10=FC
		return {{0.50, 0.90}, {0.16, 0.71}, {0.84, 0.71}, {0.39, 0.71}, {0.61, 0.71},
		        {0.16, 0.47}, {0.84, 0.47}, {0.39, 0.47}, {0.61, 0.47}, {0.39, 0.21}, {0.61, 0.21}}
	case .F_433:
		// 0=GK, 1=DL, 2=DR, 3=DC, 4=DC, 5=MC, 6=MC, 7=MC, 8=FL, 9=FC, 10=FR
		return {{0.50, 0.90}, {0.16, 0.71}, {0.84, 0.71}, {0.39, 0.71}, {0.61, 0.71},
		        {0.28, 0.47}, {0.50, 0.47}, {0.72, 0.47}, {0.22, 0.22}, {0.50, 0.18}, {0.78, 0.22}}
	case .F_352:
		// 0=GK, 1=DC, 2=DC, 3=DC, 4=ML, 5=MC, 6=MC, 7=MC, 8=MR, 9=FC, 10=FC
		return {{0.50, 0.90}, {0.26, 0.72}, {0.50, 0.74}, {0.74, 0.72}, {0.15, 0.47},
		        {0.34, 0.49}, {0.50, 0.45}, {0.66, 0.49}, {0.85, 0.47}, {0.39, 0.21}, {0.61, 0.21}}
	case .F_451:
		// 0=GK, 1=DL, 2=DR, 3=DC, 4=DC, 5=ML, 6=MC, 7=MC, 8=MC, 9=MR, 10=FC
		return {{0.50, 0.90}, {0.16, 0.71}, {0.84, 0.71}, {0.39, 0.71}, {0.61, 0.71},
		        {0.15, 0.47}, {0.34, 0.49}, {0.50, 0.45}, {0.66, 0.49}, {0.85, 0.47}, {0.50, 0.20}}
	case .F_532:
		// 0=GK, 1=DL, 2=DR, 3=DC, 4=DC, 5=DC, 6=MC, 7=MC, 8=MC, 9=FC, 10=FC
		return {{0.50, 0.90}, {0.15, 0.67}, {0.85, 0.67}, {0.33, 0.73}, {0.50, 0.75},
		        {0.67, 0.73}, {0.28, 0.47}, {0.50, 0.45}, {0.72, 0.47}, {0.39, 0.21}, {0.61, 0.21}}
	}
	return {}
}

unload_game_assets :: proc(app: ^App_State) {
	if !app.assets_loaded {return}
	if app.has_live_match {
		season.destroy_live_match(&app.live_match)
		app.has_live_match = false
	}
	if app.mw_loaded {
		save.destroy_loaded_multi_league_world(&app.mw)
		app.mw_loaded = false
	} else {
		season.destroy_multi_league_world(&app.mw)
	}
	app.mw = {}

	for _, v in app.name_map {delete(v)}
	delete(app.name_map)
	app.name_map = nil
	for _, v in app.pos_map {delete(v)}
	delete(app.pos_map)
	app.pos_map = nil
	for _, v in app.surname_map {delete(v)}
	delete(app.surname_map)
	app.surname_map = nil
	delete(app.shirt_num_map)
	app.shirt_num_map = nil

	season.destroy_player_setup_state(&app.player_setup)
	season.destroy_international_state(&app.intl_state)
	delete(app.random_table)
	app.random_table = nil
	season.destroy_full_engine_assets(&app.engine_assets)
	delete(app.playable_leagues)
	app.playable_leagues = nil
	for pn in app.playable_nations {delete(pn.comp_ids)}
	delete(app.playable_nations)
	app.playable_nations = nil
	for ws in app.websites {delete(ws.url); delete(ws.author)}
	delete(app.websites)
	app.websites = nil
	for pt in app.pct_tactics {delete(pt.name); delete(pt.filename)}
	delete(app.pct_tactics)
	app.pct_tactics = nil
	delete(app.all_nations)
	app.all_nations = nil
	for qs in app.qstart_entries {delete(qs.code)}
	delete(app.qstart_entries)
	app.qstart_entries = nil
	delete(app.nation_modes)
	app.nation_modes = nil
	clear(&app.friendlies)

	db.destroy(&app.database)
	destroy_media(&app.media)
	app.media = init_media_fallback()

	delete(app.game_root)
	app.game_root = ""
	delete(app.data_dir)
	app.data_dir = ""
	app.assets_loaded = false
}

load_game_assets :: proc(app: ^App_State, game_root: string, explicit_tbl: string = "") -> bool {
	norm_root := normalize_game_root(game_root, context.temp_allocator)
	data_dir, has_data := find_child_path(norm_root, "Data", context.temp_allocator)
	if !has_data {return false}

	// Probe database before tearing down existing assets so a bad folder never breaks a live session.
	new_db, db_ok := db.load(data_dir)
	if !db_ok {return false}

	// Safe to unload previous assets now.
	unload_game_assets(app)

	app.game_root = strings.clone(norm_root)
	app.data_dir = strings.clone(data_dir)
	app.database = new_db

	app.pos_map, app.surname_map, app.shirt_num_map = build_pos_map(&app.database)
	season.init_international_state(&app.intl_state, &app.database)

	// No dependency on cm0102.exe: uses self-contained deterministic PRNG table unless CLI passed an explicit table.
	tbl_ok: bool
	app.random_table, _, tbl_ok = r.load_cm0102_table(explicit_tbl, explicit_tbl)
	if !tbl_ok {
		app.assets_loaded = true
		unload_game_assets(app)
		return false
	}

	app.engine_assets, _ = season.load_standalone_engine_assets()
	app.playable_leagues = season.list_playable_leagues(&app.database)
	app.playable_nations = build_playable_nations(&app.database, app.playable_leagues)
	app.websites = load_fanclub_urls(app.data_dir)
	app.pct_tactics = load_pct_tactics(app.data_dir)
	app.selected_pct_idx = 0
	for pt, pi in app.pct_tactics {
		if pt.filename == "442_default.pct" {app.selected_pct_idx = pi; break}
	}
	app.all_nations = load_all_nations(&app.database)
	app.qstart_entries = load_qstart_entries(app.game_root, app.playable_nations[:])
	app.qstart_sel_idx = 0
	for qs, qi in app.qstart_entries {
		if qs.code == "ENG" {app.qstart_sel_idx = qi; break}
	}
	app.nation_modes = make([]League_Pick_Mode, len(app.playable_nations))
	for pn, ni in app.playable_nations {
		if pn.name == "England" {
			app.selected_nation_i = ni
			app.start_date_nation_i = ni
		}
	}
	app.mgr_first_len = 0
	app.mgr_second_len = 0
	app.mgr_active_field = 0
	app.mgr_nat_idx = 0
	for an, ai in app.all_nations {
		if an.name == "England" {app.mgr_nat_idx = ai; break}
	}
	app.fixtures_my_only = true

	pre_start, league_start, _ := nation_start_date("England")
	mw_ok: bool
	app.mw, mw_ok = season.init_english_pyramid_world(&app.database, league_start, 20010818, 7023)
	if !mw_ok {
		app.assets_loaded = true
		unload_game_assets(app)
		return false
	}
	for d in 0..<app.mw.active_divisions {
		app.mw.divisions[d].today = pre_start
	}
	app.view_div = app.mw.managed_div
	app.selected_div = app.mw.managed_div
	app.selected_team = app.mw.managed_team
	app.selected_news_idx = max(0, len(app.mw.inbox) - 1)
	app.name_map = build_name_map(&app.database, &app.mw)

	destroy_media(&app.media)
	app.media = init_media(app.game_root, app.data_dir, &app.database)
	app.assets_loaded = true
	return true
}

app: App_State
screenshot_dir: string
shot_step: int
shot_warmup: int

app_init :: proc() {
	cli_data_dir, cli_exe_or_tbl, shot_dir := platform_cli_args()
	screenshot_dir = shot_dir

	app = App_State{
		view                 = .Main_Menu,
		prev_view            = .Main_Menu,
		settings_return_view = .Main_Menu,
		save_path            = resolve_save_path("opencm0102-save.cmsv"),
		opt_real_players     = true,
		opt_attr_masking     = true,
		opt_flash_goals      = true,
		opt_confirm_exit     = true,
		opt_save_comp        = true,
		opt_save_safe        = true,
		opt_print_to_idx     = 1, // File (exact CM 01/02 default!)
		match_speed_idx      = 2, // 0=Very Slow, 1=Slow, 2=Normal, 3=Fast, 4=Very Fast
		sub_out_slot         = -1,
		tactic_drag_slot     = -1,
		match_show_pitch     = false, // Authentic CM 01/02 commentary bar default (Key P toggles 2D Pitch)
		in_match_tactics_side = -1,
		squad_pick_slot      = -1,
		squad_view_mode      = 2, // Position(s) default
		captain_slot         = -1, // Triggers authentic Please Confirm captain warning if unset!
		tactic_swap_slot     = -1,
		bid_mult_pct          = 100,
		board_req_sel         = -1,
		fa_req_sel            = -1,
		mgr_stats_nation_mode = 1,
		job_info_view_mode    = 1,
		holiday_dur_idx       = 1,
		holiday_use_tactics   = true,
		holiday_use_xi        = true,
		comp_submenu_idx      = -1,
		report_fixture       = -1,
		training_intensity   = 1, // Medium
		user_tactic          = season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal},
	}
	nav_init(&app.nav, Nav_Entry{view = .Main_Menu})
	app.shortlist = make(map[i32]bool, 32)
	set_status(&app, "Championship Manager 01/02 — 176 Original Leagues • 3,564 Clubs • 1:1 Match Engine")

	// Classic 4:3 CM 01/02 proportions (1024x768 = 1.28x of original 800x600), resizable!
	rl.SetConfigFlags({.WINDOW_RESIZABLE})
	rl.InitWindow(1024, 768, "Championship Manager 01/02")
	rl.SetExitKey(.KEY_NULL)
	rl.SetTargetFPS(60)

	app.media = init_media_fallback()

	// Startup path resolution:
	//   1. Explicit CLI override or --screenshot-dir (preserves automated audit workflows)
	//   2. Saved config.ini -> validate & auto-load into Main Menu
	//   3. First run (no config.ini) or invalid/incomplete saved path -> open Game Data Setup screen
	if len(cli_data_dir) > 0 || len(screenshot_dir) > 0 {
		root := cli_data_dir
		if len(root) == 0 {
			if local_g, ok := detect_local_game_dir(context.temp_allocator); ok {
				root = local_g
			} else {
				root = "game"
			}
		}
		if !load_game_assets(&app, root, cli_exe_or_tbl) {
			fmt.eprintfln("failed to load CM 01/02 database from %s", root)
			platform_exit_error()
			return
		}
		app.view = .Main_Menu
	} else {
		cfg, cfg_exists := load_app_config(context.temp_allocator)
		loaded := false
		if cfg_exists && len(cfg.game_root) > 0 {
			rep := validate_game_root(cfg.game_root, context.temp_allocator)
			if rep.valid && load_game_assets(&app, rep.normalized_root, "") {
				loaded = true
				app.view = .Main_Menu
			}
		}
		if !loaded {
			// Always show setup on first run (even if ./game exists locally), pre-filling suggestion if found.
			initial := ""
			if cfg_exists && len(cfg.game_root) > 0 {
				initial = cfg.game_root
			} else if local_g, ok := detect_local_game_dir(context.temp_allocator); ok {
				initial = local_g
			}
			open_game_data_setup(&app, initial, true)
			app.view = .Game_Data_Setup
			nav_init(&app.nav, Nav_Entry{view = .Game_Data_Setup})
		}
	}

	shot_step = 0
	shot_warmup = 0
}

app_shutdown :: proc() {
	unload_game_assets(&app)
	destroy_media(&app.media)
	rl.CloseWindow()
	delete(app.shortlist)
	delete(app.friendlies)
	destroy_game_files_report(&app.data_report)
	delete(app.data_setup_error)
}

app_update_and_draw :: proc() -> bool {
	if app.should_quit {return false}
	for _ in 0..<1 {
		free_all(context.temp_allocator)
		g_currency_idx = app.opt_currency_idx
		g_wages_idx = app.opt_wages_idx
		app.media.use_futuristic_fonts = (app.opt_font_idx == 0)
		if !IS_WASM && rl.WindowShouldClose() {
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
				app.view = .Main_Menu
			case 1:
				app.view = .Quick_Start
			case 2:
				app.view = .Game_Settings
			case 3:
				app.view = .Hall_Of_Fame
			case 4:
				start_career_with_selected(&app)
				app.selected_div = app.mw.managed_div
				app.selected_team = app.mw.managed_team
				switch_view(&app, .Squad, false)
			case 5:
				// Player Profile with real 70-byte attributes
				mw_d := managed_world(&app)
				for pr, g in mw_d.profiles {
					if !pr.retired && pr.team_idx == app.mw.managed_team {
						app.selected_player_g = g; break
					}
				}
				switch_view(&app, .Player_Profile, false)
			case 6:
				switch_view(&app, .Tactics, false)
			case 7:
				switch_view(&app, .Finances, false)
			case 8:
				switch_view(&app, .Club_Info, false)
			case 9:
				switch_view(&app, .Manager_Profile, false)
			case:
				app.should_quit = true
			}
		}

		// Live match auto-stepping when playing (5 CM 01/02 speed levels calibrated to CrossOver)
		if app.has_live_match && app.match_playing &&
		   (app.live_match.phase == .First_Half || app.live_match.phase == .Second_Half) {
			if app.match_highlight_pause > 0 {
				app.match_highlight_pause = max(0, app.match_highlight_pause - dt)
			} else {
				speeds := [5]f32{2.00, 1.45, 1.00, 0.60, 0.35}
				app.match_accum += dt
				step_dt := speeds[clamp(app.match_speed_idx, 0, 4)]
				lw := &app.mw.divisions[app.live_match_div]
				if app.match_accum >= step_dt {
					app.match_accum -= step_dt
					ev_before := len(app.live_match.events)
					if !season.step_live_match_minute(lw, &app.live_match, app.random_table) {
						app.match_playing = false
					} else {
						// Brief highlight pause on Goals, Red Cards, and Saves so commentary is readable!
						for ei in ev_before..<len(app.live_match.events) {
							ek := app.live_match.events[ei].kind
							if ek == .Goal || ek == .Red_Card {
								app.match_highlight_pause = 1.25
							} else if ek == .Shot_Saved || ek == .Yellow_Card || ek == .Injury {
								app.match_highlight_pause = max(app.match_highlight_pause, 0.65)
							}
						}
						if app.live_match.phase == .Half_Time || app.live_match.phase == .Full_Time {
							app.match_playing = false
						}
					}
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

		// Keyboard shortcuts (disable hotkeys while typing in any text field!)
		typing_name := (app.view == .New_Game && app.new_game_step == 3) || app.save_dialog.mode != .None || app.search_typing || app.data_path_typing
		in_career := app.assets_loaded && app.view != .Game_Data_Setup && app.view != .Main_Menu && app.view != .Quick_Start && app.view != .Game_Settings && app.view != .Hall_Of_Fame && app.view != .Credits && app.view != .Websites && app.view != .New_Game && !app.has_live_match
		advance_one := !app.confirm_quit && !typing_name && in_career && app.view != .Pre_Match && rl.IsKeyPressed(.SPACE)
		advance_matchday := !app.confirm_quit && !typing_name && in_career && !app.has_pre_match && rl.IsKeyPressed(.M)
		sim_season := !app.confirm_quit && !typing_name && in_career && !app.has_pre_match && rl.IsKeyPressed(.F)
		do_save := !app.confirm_quit && !typing_name && in_career && rl.IsKeyPressed(.S)
		do_load := app.assets_loaded && app.view != .Game_Data_Setup && !app.confirm_quit && !typing_name && !app.has_live_match && rl.IsKeyPressed(.L)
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
		// 0. ORIGINAL GAME FILES SETUP / LOCATION SCREEN
		// =========================================================================
		if app.view == .Game_Data_Setup {
			draw_game_data_setup_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h)
			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			continue
		}

		// =========================================================================
		// 1. AUTHENTIC CM 01/02 SETUP GAME / MAIN MENU (CrossOver screen_01.png 1:1!)
		// =========================================================================
		if app.view == .Main_Menu {
			// Authentic Boro3.RGN stadium background (exact CrossOver Main Menu 1:1!)
			draw_cm_background(&app.media, .Setup_Pitch, sb_w, 16)
			draw_cm_left_bar(&app.media, sb_w, H, false)
			draw_setup_sidebar(&app, sb_w)

			modal_blocked := app.confirm_quit || app.save_dialog.mode != .None

			// Floating RED top banner "Championship Manager 2001/02"
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
			// Translucent grey sub-banner "Setup Game"
			draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 46}, "Setup Game")

			// Exact original CM 01/02 Setup Game buttons (Quick Start is desktop-only; omitted on WASM)
			gw := (banner_r.width - 28) * 0.5
			gx1 := banner_r.x + 12
			gx2 := gx1 + gw + 2
			gy: f32 = 148
			gh: f32 = 66

			new_game_w := IS_WASM ? (banner_r.width - 26) : gw
			if draw_cm_glass_btn(&app.media, {gx1, gy, new_game_w, gh}, "Start New Game") && !modal_blocked {
				for _, ni in app.nation_modes {app.nation_modes[ni] = .None}
				app.new_game_step = 0
				app.list_scroll = 0
				app.mgr_first_len = 0
				app.mgr_second_len = 0
				app.mgr_pass_len = 0
				app.mgr_repass_len = 0
				app.mgr_active_field = 0
				app.setup_progress = 0
				app.setup_world_done = false
				switch_view(&app, .New_Game)
			}
			when !IS_WASM {
				if draw_cm_glass_btn(&app.media, {gx2, gy, gw, gh}, "Quick Start Game") && !modal_blocked {
					switch_view(&app, .Quick_Start)
				}
			}
			if (draw_cm_glass_btn(&app.media, {gx1, gy + gh + 2, gw, gh}, "Restore Saved Game") && !modal_blocked) || do_load {
				open_save_dialog(&app.save_dialog, .Load, app.save_path)
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy + gh + 2, gw, gh}, "Delete Saved Game") && !modal_blocked {
				open_save_dialog(&app.save_dialog, .Delete, app.save_path)
			}
			if draw_cm_glass_btn(&app.media, {gx1, gy + (gh + 2)*2, gw, gh}, "Network Play") && !modal_blocked {
				set_status(&app, "Network Play is single-player only in OpenCM 01/02.")
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*2, gw, gh}, "Game Settings") && !modal_blocked {
				app.settings_return_view = .Main_Menu
				switch_view(&app, .Game_Settings)
			}
			if draw_cm_glass_btn(&app.media, {gx1, gy + (gh + 2)*3, gw, gh}, "Hall Of Fame") && !modal_blocked {
				app.list_scroll = 0
				switch_view(&app, .Hall_Of_Fame)
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*3, gw, gh}, "Game Credits") && !modal_blocked {
				switch_view(&app, .Credits)
			}
			if draw_cm_glass_btn(&app.media, {gx1, gy + (gh + 2)*4, gw, gh}, "Web Sites") && !modal_blocked {
				switch_view(&app, .Websites)
			}
			if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*4, gw, gh}, "Game Data Files") && !modal_blocked {
				open_game_data_setup(&app, app.game_root, false)
			}

			// Show temporary feedback toast ONLY if user triggered an action
			st_msg := get_status(&app)
			if strings.has_prefix(st_msg, "No saved") || strings.has_prefix(st_msg, "Failed") || strings.has_prefix(st_msg, "Deleted") || strings.has_prefix(st_msg, "Hall Of") || strings.has_prefix(st_msg, "OpenCM") || strings.has_prefix(st_msg, "Network") {
				rl.DrawRectangle(i32(banner_r.x), i32(bot_bar_y - 26), i32(banner_r.width), 22, rl.Color{10, 14, 22, 185})
				ui_text_center(&app.media, st_msg, banner_r.x + banner_r.width * 0.5, bot_bar_y - 22, 13, th.text_yellow, .Narrow_Bold, true)
			}

			// Authentic bottom grey beveled Back | Next bar (BOTH disabled on Setup Game, 1:1 CrossOver!)
			_ = draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back", false)
			_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)

			draw_save_dialog_modal(&app, W, H)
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
		// 1a. QUICK START GAME SCREEN (26 game/qstart/*.qst countries — Desktop only)
		// =========================================================================
		if !IS_WASM && app.view == .Quick_Start {
			draw_quick_start_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h)
			draw_save_dialog_modal(&app, W, H)
			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			if len(screenshot_dir) > 0 {
				shot_warmup += 1
				if shot_warmup >= 2 {
					rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/02_quick_start.png", screenshot_dir), context.temp_allocator))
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
				case 4: // Screen Mode (wired to raylib ToggleFullscreen!)
					if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Full", app.opt_fullscreen, app.confirm_quit) {
						if !app.opt_fullscreen {app.opt_fullscreen = true; rl.ToggleFullscreen()}
					}
					if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Windowed", !app.opt_fullscreen, app.confirm_quit) {
						if app.opt_fullscreen {app.opt_fullscreen = false; rl.ToggleFullscreen()}
					}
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
			if draw_cm_grey_btn(&app.media, {mx + 14, mb_y, (mw - 32) * 0.74, 34}, "Cancel") && !app.confirm_quit {switch_view(&app, app.settings_return_view)}
			if draw_cm_grey_btn(&app.media, {mx + 18 + (mw - 32) * 0.74, mb_y, (mw - 32) * 0.26, 34}, "Ok") && !app.confirm_quit {switch_view(&app, app.settings_return_view)}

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
			view_r := rl.Rectangle{banner_r.x + 8, tb_y, 152, 24}
			file_r := rl.Rectangle{banner_r.x + banner_r.width - 160, tb_y, 152, 24}
			if draw_cm_dropdown_btn(&app.media, view_r, "View") && !app.confirm_quit {
				open_dropdown(&app.dropdown, .Hof_View, view_r, hof_views[:])
			}
			if draw_cm_dropdown_btn(&app.media, file_r, "File") && !app.confirm_quit {
				fopts := [3]string{"Save Career Entry", "Reset Custom Entries", "Back to Menu"}
				open_dropdown(&app.dropdown, .Hof_File, file_r, fopts[:])
			}

			mw_d0 := managed_world(&app)
			u_club := app.mw.managed_team >= 0 && app.mw.managed_team < len(mw_d0.teams) ? mw_d0.teams[app.mw.managed_team].name : ""
			hof_all := load_hof_entries(manager_full_name(&app), u_club, app.mw.board.trophies_won)
			hof_entries := make([dynamic]Hof_Entry, 0, len(hof_all), context.temp_allocator)
			for he in hof_all {
				if app.hof_view_idx == 2 && !he.is_user {continue}
				append(&hof_entries, he)
			}

			hp_y := tb_y + 30
			hp_h := bot_bar_y - hp_y - 10
			rl.DrawRectangle(i32(banner_r.x + 8), i32(hp_y), i32(banner_r.width - 16), i32(hp_h), rl.Color{10, 14, 20, 178})
			vis_h := min(20, max(12, int((hp_h - 10) / 26)))
			draw_cm_scrollbar(&app.media, banner_r.x + banner_r.width - 30, hp_y + 2, hp_h - 4, &app.list_scroll, len(hof_entries), vis_h, app.confirm_quit)
			h_off := clamp(app.list_scroll, 0, max(0, len(hof_entries) - vis_h))
			row_step := (hp_h - 8) / f32(vis_h)
			if len(hof_entries) == 0 {
				ui_text_center(&app.media, "Win trophies in your career to enter the Current Career Hall of Fame!", banner_r.x + banner_r.width * 0.5, hp_y + hp_h * 0.45, 16, th.text_yellow, .Narrow_Bold, true)
			}
			for i in 0..<min(vis_h, len(hof_entries) - h_off) {
				he := hof_entries[h_off + i]
				ry := hp_y + 4 + f32(i) * row_step
				draw_cm_blue_badge(&app.media, {banner_r.x + 12, ry, 62, row_step - 2}, fmt_ordinal(h_off + i + 1))
				ui_text(&app.media, he.name, banner_r.x + 88, ry + 3, 15, he.is_user ? th.text_cyan : rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, he.club, banner_r.x + banner_r.width * 0.42, ry + 3, 15, th.text_yellow, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {banner_r.x + banner_r.width - 118, ry, 84, row_step - 2}, fmt.tprintf("%d", he.pts))
			}

			if dd_id, dd_i := draw_active_dropdown(&app.media, &app.dropdown, W, H); dd_id != .None {
				if dd_id == .Hof_View {app.hof_view_idx = dd_i; app.list_scroll = 0}
				else if dd_id == .Hof_File {
					if dd_i == 0 && app.mw.board.trophies_won > 0 {
						line := fmt.tprintf("%s|%s|%d\n", manager_full_name(&app), u_club, app.mw.board.trophies_won * 120000)
						_ = vfs.write_entire_string(hof_file_path(), line)
					} else if dd_i == 1 {
						_ = vfs.remove(hof_file_path())
					} else if dd_i == 2 {
						switch_view(&app, .Main_Menu)
					}
				}
			}

			if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {switch_view(&app, .Main_Menu)}
			_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)
			draw_quit_confirm_modal(&app, W, H)
			rl.EndDrawing()
			if len(screenshot_dir) > 0 {
				shot_warmup += 1
				if shot_warmup >= 2 {
					rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/04_hall_of_fame.png", screenshot_dir), context.temp_allocator))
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
			draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 44}, "Web Sites (fancluburls.txt)")
			wp_y: f32 = 136
			wp_h := bot_bar_y - wp_y - 10
			rl.DrawRectangle(i32(banner_r.x), i32(wp_y), i32(banner_r.width), i32(wp_h), rl.Color{10, 14, 22, 182})

			vis_w := max(10, int((wp_h - 14) / 28))
			draw_cm_scrollbar(&app.media, banner_r.x + banner_r.width - 22, wp_y + 2, wp_h - 4, &app.list_scroll, len(app.websites), vis_w, app.confirm_quit)
			w_off := clamp(app.list_scroll, 0, max(0, len(app.websites) - vis_w))
			for i in 0..<min(vis_w, len(app.websites) - w_off) {
				ws := app.websites[w_off + i]
				ry := wp_y + 6 + f32(i * 28)
				rr := rl.Rectangle{banner_r.x + 12, ry, banner_r.width - 42, 24}
				hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				if hov {rl.DrawRectangleRec(rr, th.row_hover)}
				ui_text(&app.media, ws.url, rr.x + 8, ry + 4, 14, hov ? th.text_yellow : th.text_cyan, .Narrow_Bold, true)
				if len(ws.author) > 0 {
					ui_text_right(&app.media, ws.author, rr.x + rr.width - 10, ry + 4, 13, th.text_white, .Narrow_Bold, true)
				}
				if hov && rl.IsMouseButtonPressed(.LEFT) {
					rl.OpenURL(strings.clone_to_cstring(ws.url, context.temp_allocator))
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
						// Apply Day-1 injuries, loans, squad assessment, and international duty immediately
						// so Club Squad Preview (Step 6) reflects authentic starting availability!
						psetup_path, _ := find_child_path(app.data_dir, "player_setup.cfg", context.temp_allocator)
						_, _ = season.apply_player_setup_cfg(&app.mw, &app.database, &app.player_setup, psetup_path)
						season.assess_all_club_squads(&app.mw, &app.database, &app.player_setup)
						app.intl_state.active_window_key = -1
						clear(&app.intl_state.duty)
						_, _ = season.step_international_duty(&app.mw, &app.intl_state, &app.player_setup, chosen_pre, app_player_name_cb, &app, post_news = false)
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
					if rl.IsKeyPressed(.TAB) {app.mgr_active_field = (app.mgr_active_field + 1) % 4}
					switch app.mgr_active_field {
					case 0: poll_text_input(app.mgr_first_buf[:], &app.mgr_first_len)
					case 1: poll_text_input(app.mgr_second_buf[:], &app.mgr_second_len)
					case 2: poll_text_input(app.mgr_pass_buf[:], &app.mgr_pass_len)
					case 3: poll_text_input(app.mgr_repass_buf[:], &app.mgr_repass_len)
					}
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
				rl.DrawRectangleRec(r3, rl.Color{10, 14, 22, 140})
				rl.DrawRectangleLinesEx(r3, 1.5, app.mgr_active_field == 2 ? th.text_yellow : rl.Color{0, 0, 196, 210})
				if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), r3) && rl.IsMouseButtonPressed(.LEFT) {app.mgr_active_field = 2}
				ui_text(&app.media, "Password (Optional)", fx + 22, fy + (fh + 2)*2 + 22, 18, rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, ":", fx + 260, fy + (fh + 2)*2 + 22, 18, rl.WHITE, .Narrow_Bold, true)
				p_stars := strings.repeat("*", app.mgr_pass_len, context.temp_allocator)
				ui_text(&app.media, app.mgr_active_field == 2 ? fmt.tprintf("%s|", p_stars) : p_stars, fx + 286, fy + (fh + 2)*2 + 22, 18, th.text_yellow, .Narrow_Bold, true)

				r4 := rl.Rectangle{fx, fy + (fh + 2)*3, fw, fh}
				rl.DrawRectangleRec(r4, rl.Color{10, 14, 22, 130})
				rl.DrawRectangleLinesEx(r4, 1.5, app.mgr_active_field == 3 ? th.text_yellow : rl.Color{0, 0, 180, 195})
				if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), r4) && rl.IsMouseButtonPressed(.LEFT) {app.mgr_active_field = 3}
				ui_text(&app.media, "Re-Type", fx + 22, fy + (fh + 2)*3 + 22, 18, app.mgr_pass_len > 0 ? rl.WHITE : th.text_muted, .Narrow_Bold, true)
				ui_text(&app.media, ":", fx + 260, fy + (fh + 2)*3 + 22, 18, app.mgr_pass_len > 0 ? rl.WHITE : th.text_muted, .Narrow_Bold, true)
				rp_stars := strings.repeat("*", app.mgr_repass_len, context.temp_allocator)
				ui_text(&app.media, app.mgr_active_field == 3 ? fmt.tprintf("%s|", rp_stars) : rp_stars, fx + 286, fy + (fh + 2)*3 + 22, 18, th.text_yellow, .Narrow_Bold, true)

				can_next_name := app.mgr_first_len > 0 || app.mgr_second_len > 0
				if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Cancel") && !app.confirm_quit {
					app.new_game_step = 0
				}
				if (draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", can_next_name) || (can_next_name && rl.IsKeyPressed(.ENTER))) && !app.confirm_quit {
					app.new_game_step = 4
					app.list_scroll = 0
				}

			case 4:
				// STEP 5: Select Nationality — full scrollable list from game/Data/nation.dat!
				draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
				draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select Nationality")

				np_y: f32 = 148
				np_h := bot_bar_y - np_y - 10
				rl.DrawRectangle(i32(cx_ng), i32(np_y), i32(cw_ng), i32(np_h), rl.Color{10, 14, 20, 168})
				rows_n := max(12, int((np_h - 14) / 29))
				vis_n_pairs := rows_n * 2
				draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, np_y + 2, np_h - 4, &app.list_scroll, (len(app.all_nations) + 1) / 2, rows_n, app.confirm_quit)
				max_no := max(0, (len(app.all_nations) - vis_n_pairs + 1) / 2)
				n_off := clamp(app.list_scroll, 0, max_no) * 2
				col_w := (cw_ng - 44) * 0.5
				for k in 0..<min(vis_n_pairs, len(app.all_nations) - n_off) {
					ni := n_off + k
					nt := app.all_nations[ni]
					col := k % 2
					row := k / 2
					rx := cx_ng + 14 + f32(col) * (col_w + 10)
					ry := np_y + 8 + f32(row * 29)
					rr := rl.Rectangle{rx, ry, col_w - 6, 26}
					sel := ni == app.mgr_nat_idx
					hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
					if sel {rl.DrawRectangleRec(rr, rl.Color{0, 0, 148, 210}); rl.DrawRectangleLinesEx(rr, 1.5, th.text_yellow)}
					else if hover {rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)}
					if hover && rl.IsMouseButtonPressed(.LEFT) {app.mgr_nat_idx = ni}
					ui_text(&app.media, nt.name, rx + 8, ry + 4, 16, sel ? th.text_yellow : th.text_white, .Narrow_Bold, true)
					ui_text_right(&app.media, nt.short_tag, rx + col_w - 10, ry + 6, 13, th.text_yellow, .Narrow_Bold, true)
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
					pos := player_pos_str(&app, pr)
					col := idx % 2
					row := idx / 2
					rx := cx_ng + 10 + f32(col) * (col_w + 10)
					ry := sp_y + 36 + f32(row * 27)
					draw_cm_blue_badge(&app.media, {rx, ry + 1, 34, 21}, "")
					_, on_loan := season.is_player_on_loan_out(&app.player_setup, pr.staff_id)
					_, on_intl := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id)
					nx := rx + 42
					if ps.injury_idx >= 0 {
						draw_bevel_rect({rx + 40, ry + 2, 28, 20}, rl.Color{198, 24, 24, 255}, rl.Color{255, 110, 110, 255}, rl.Color{90, 0, 0, 255})
						ui_text_center(&app.media, "Inj", rx + 54, ry + 5, 11, rl.WHITE, .Narrow_Bold)
						nx = rx + 72
					} else if on_loan {
						draw_bevel_rect({rx + 40, ry + 2, 28, 20}, rl.Color{0, 128, 176, 255}, rl.Color{110, 224, 255, 255}, rl.Color{0, 56, 86, 255})
						ui_text_center(&app.media, "Loa", rx + 54, ry + 5, 11, rl.WHITE, .Narrow_Bold)
						nx = rx + 72
					} else if on_intl {
						draw_bevel_rect({rx + 40, ry + 2, 28, 20}, rl.Color{20, 74, 198, 255}, rl.Color{110, 170, 255, 255}, rl.Color{10, 32, 96, 255})
						ui_text_center(&app.media, "Int", rx + 54, ry + 5, 11, rl.WHITE, .Narrow_Bold)
						nx = rx + 72
					} else if ps.condition < 8200 {
						draw_bevel_rect({rx + 40, ry + 2, 28, 20}, rl.Color{196, 86, 0, 255}, rl.Color{255, 170, 64, 255}, rl.Color{96, 40, 0, 255})
						ui_text_center(&app.media, "Tir", rx + 54, ry + 5, 11, rl.WHITE, .Narrow_Bold)
						nx = rx + 72
					}
					nm_col := rl.WHITE
					if on_loan {
						nm_col = rl.Color{48, 176, 255, 255}
					} else if ps.injury_idx >= 0 || on_intl {
						nm_col = rl.Color{146, 152, 162, 235}
					}
					ui_text(&app.media, player_name(&app, pr.staff_id), nx, ry + 3, 15, nm_col, .Narrow_Bold, true)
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
		// 3. AUTHENTIC CM 01/02 IN-GAME CHROME (game.mbr / match.mbr 1:1!)
		// =========================================================================
		bg_k := (app.view == .Match_Day && app.in_match_tactics_side >= 0) ? Bg_Kind.Training : bg_for_view(app.view)
		draw_cm_background(&app.media, bg_k, sb_w)
		is_match_screen := app.view == .Match_Day && app.has_live_match
		draw_cm_left_bar(&app.media, sb_w, H, is_match_screen)

		mw_div := managed_world(&app)
		mt := mw_div.teams[app.mw.managed_team]
		unread := season.unread_news_count(&app.mw)
		can_back := nav_can_back(&app.nav)

		if is_match_screen {
			draw_match_day_sidebar(&app, sb_w, H)
		} else {
			draw_authentic_game_sidebar(&app, sb_w, H, advance_one)
		}

		// Handle keyboard actions (Matchday / Holiday / Save / Load)
		if advance_matchday {
			for _ in 0..<30 {
				if season.is_multi_league_season_complete(&app.mw) {break}
				if detect_user_match_today(&app) {break}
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
			err := save_career_to_slot(&app, app.save_path)
			set_status(&app, err == .None ? fmt.tprintf("Saved %s (CMSV v3)", vfs.path_base(app.save_path)) : fmt.tprintf("Save error: %v", err))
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

			// Filter inbox indices by active tab (0..3 top tabs, 4..7 bottom tabs — exact CrossOver 06_news.png!)
			filtered_n := make([dynamic]int, 0, len(app.mw.inbox), context.temp_allocator)
			for item, idx in app.mw.inbox {
				keep := true
				switch app.inbox_tab {
				case 1: keep = item.kind == .Welcome || item.kind == .Board_Update
				case 2: keep = item.kind == .Cup_Update || item.kind == .Season_Summary
				case 3: keep = item.kind == .Injury_Report
				case 4: keep = item.kind == .Contract_Expiring || item.kind == .Board_Update
				case 5: keep = item.kind == .Transfer_News
				case 6: keep = item.kind == .Job_Offer
				case 7: keep = item.kind == .Season_Summary || item.kind == .Cup_Update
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

			// Filter ▼ + Next Unread grey bar (real dropdown!)
			mid_y := list_y + list_h + 4
			inbox_f_names := [8]string{"All", "Messages", "Competitions", "Injuries and Bans", "Contracts and Media", "Transfers", "Jobs", "Records"}
			inb_fr := rl.Rectangle{cx + cw * 0.46, mid_y, 198, 24}
			if draw_cm_dropdown_btn(&app.media, inb_fr, fmt.tprintf("Filter: %s", inbox_f_names[app.inbox_tab % 8])) && !app.confirm_quit {
				open_dropdown(&app.dropdown, .Inbox_Filter, inb_fr, inbox_f_names[:], app.inbox_tab % 8)
			}
			if draw_cm_grey_btn(&app.media, {cx + cw - 156, mid_y, 156, 24}, "Next Unread", true, 13) && !app.confirm_quit {
				open_next_unread_news(&app)
			}

			// Lower Reading Pane (Big Yellow Headline + Word-Wrapped Crisp White Body — exact CrossOver 06_news.png!)
			read_y := mid_y + 28
			read_h := bot_tab_y - read_y - 6
			rl.DrawRectangle(i32(cx), i32(read_y), i32(cw), i32(read_h), th.panel_bg)
			if len(app.mw.inbox) > 0 && app.selected_news_idx >= 0 && app.selected_news_idx < len(app.mw.inbox) {
				cur := app.mw.inbox[app.selected_news_idx]
				rl.DrawRectangle(i32(cx), i32(read_y), i32(cw), 36, rl.Color{24, 28, 34, 175})
				ui_text_center(&app.media, cur.title, cx + cw * 0.5, read_y + 7, 20, th.text_yellow, .Bold, true)
				_ = ui_text_wrapped(&app.media, cur.body, cx + 16, read_y + 48, cw - 32, 23, 16, th.text_white, .Narrow_Bold, true, 10)
			}

			// Authentic CrossOver 06_news.png bottom 4 purple category filter tabs!
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Contracts and Media", app.inbox_tab == 4) && !app.confirm_quit {app.inbox_tab = 4; app.list_scroll = 0}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Transfers", app.inbox_tab == 5) && !app.confirm_quit {app.inbox_tab = 5; app.list_scroll = 0}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Jobs", app.inbox_tab == 6) && !app.confirm_quit {app.inbox_tab = 6; app.list_scroll = 0}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "Records", app.inbox_tab == 7) && !app.confirm_quit {app.inbox_tab = 7; app.list_scroll = 0}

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

			// Bottom purple tabs (with League Player Stats!)
			t5 := (cw - 12) / 5
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}
			if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Player Stats") && !app.confirm_quit {switch_view(&app, .League_Stats)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "Domestic Cup") && !app.confirm_quit {switch_view(&app, .Cup)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(&app, .Europe)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}

		case .Squad:
			// CrossOver screen_15_squad.png: Club-colored banner + purple tabs + green position slot strip + blue pick squares!
			sw := &app.mw.divisions[app.selected_div]
			t := sw.teams[app.selected_team]
			is_my_club := app.selected_div == app.mw.managed_div && app.selected_team == app.mw.managed_team
			kit := club_kit_colors(&app.media, t.club_id)
			sq_banner_title := app.squad_reserves_mode ? fmt.tprintf("%s Reserves", t.name) : t.name
			draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, sq_banner_title,
				fmt.tprintf("Bal %s  •  Bud %s", fmt_money(t.balance), fmt_money(t.transfer_budget)))
			// Authentic CrossOver [▸] quick-action button (top-left) & Print ▼ button (top-right) inside club banner!
			qa_r := rl.Rectangle{banner_r.x + 6, banner_r.y + 6, 18, 20}
			draw_bevel_rect(qa_r, rl.Color{180, 0, 0, 235}, rl.Color{255, 110, 110, 255}, rl.Color{80, 0, 0, 255})
			rl.DrawTriangle({qa_r.x + 6, qa_r.y + 5}, {qa_r.x + 6, qa_r.y + 15}, {qa_r.x + 13, qa_r.y + 10}, rl.BLACK)
			if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), qa_r) && rl.IsMouseButtonPressed(.LEFT) {
				qa_items := [4]string{"General Info", "Finances", "Tactics", "Training"}
				open_dropdown(&app.dropdown, .Club_Quick_Action, qa_r, qa_items[:])
			}
			pr_r := rl.Rectangle{banner_r.x + banner_r.width - 96, banner_r.y + 6, 90, 20}
			draw_bevel_rect(pr_r, rl.Color{196, 0, 0, 235}, rl.Color{255, 120, 120, 255}, rl.Color{80, 0, 0, 255})
			ui_text_center(&app.media, "Print", pr_r.x + pr_r.width * 0.44, pr_r.y + 3, 12, rl.BLACK, .Narrow_Bold)
			rl.DrawTriangle({pr_r.x + pr_r.width - 14, pr_r.y + 7}, {pr_r.x + pr_r.width - 10, pr_r.y + 13}, {pr_r.x + pr_r.width - 6, pr_r.y + 7}, rl.BLACK)
			if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), pr_r) && rl.IsMouseButtonPressed(.LEFT) {
				pr_items := [1]string{"Print Squad to File (.txt)"}
				open_dropdown(&app.dropdown, .Banner_Print, pr_r, pr_items[:])
			}

			t5 := (cw - 12) / 5
			_ = draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad", true)
			if draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "Transfers") && !app.confirm_quit {switch_view(&app, .Transfers)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Next Match") && !app.confirm_quit {switch_view(&app, .Next_Match)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, is_my_club ? "Finances & Info" : "Take Control") && !app.confirm_quit {
				if is_my_club {
					switch_view(&app, .Finances)
				} else if !app.has_live_match {
					app.mw.managed_club_id = t.club_id
					season.locate_managed_club(&app.mw)
					set_status(&app, fmt.tprintf("Now managing %s!", t.name))
				}
			}

			// Authentic CrossOver grey beveled toolbar row with Clear Squad + Auto Pick + dropdowns!
			tb_y := tab_y + tab_h + 4
			view_names := [4]string{"Selection", "Contract", "Position(s)", "Stats"}
			sort_names := [4]string{"Position", "Name", "Ability", "Value"}
			filt_names := [6]string{"All", "GK", "DEF", "MID", "FWD", "Injured"}
			sv_r := rl.Rectangle{cx, tb_y, 128, 22}
			ss_r := rl.Rectangle{cx + 132, tb_y, 120, 22}
			sf_r := rl.Rectangle{cx + cw - 118, tb_y, 118, 22}
			if draw_cm_dropdown_btn(&app.media, sv_r, fmt.tprintf("View: %s", view_names[app.squad_view_mode % 4])) && !app.confirm_quit {
				open_dropdown(&app.dropdown, .Squad_View, sv_r, view_names[:])
			}
			if draw_cm_dropdown_btn(&app.media, ss_r, fmt.tprintf("Sort: %s", sort_names[app.squad_sort_mode % 4])) && !app.confirm_quit {
				open_dropdown(&app.dropdown, .Squad_Sort, ss_r, sort_names[:])
			}
			if draw_cm_grey_btn(&app.media, {cx + 256, tb_y, 102, 22}, app.squad_reserves_mode ? "Reserves" : "First Team", true, 12) && !app.confirm_quit {
				app.squad_reserves_mode = !app.squad_reserves_mode
				app.list_scroll = 0
			}
			if draw_cm_grey_btn(&app.media, {cx + cw - 332, tb_y, 100, 22}, "Clear Squad", is_my_club, 12) && !app.confirm_quit && is_my_club {
				app.custom_xi.starter_n = 0
				app.custom_xi.bench_n = 0
				app.custom_xi_ready = true
				set_status(&app, "Cleared squad selection — click blue slot boxes or Auto Pick XI.")
			}
			if draw_cm_grey_btn(&app.media, {cx + cw - 228, tb_y, 106, 22}, "Auto Pick XI", is_my_club, 12) && !app.confirm_quit && is_my_club {
				max_n := (app.pending.active && app.pending.kind == .Friendly) ? 9 : 5
				max_u := (app.pending.active && app.pending.kind == .Friendly) ? 9 : 3
				app.custom_xi = season.select_matchday_squad_subs(sw, app.selected_team, app.user_tactic, max_n, max_u)
				prune_and_fill_available_xi(&app, &app.custom_xi, max_n)
				app.custom_xi_ready = true
				set_status(&app, "Assistant picked strongest XI for current formation.")
			}
			if draw_cm_dropdown_btn(&app.media, sf_r, fmt.tprintf("Filter: %s", filt_names[app.squad_filter_mode % 6])) && !app.confirm_quit {
				open_dropdown(&app.dropdown, .Squad_Filter, sf_r, filt_names[:])
			}

			// Classic green position slot strip (yellow = filled, white = empty; synced to active formation!)
			strip_y := tb_y + 26
			max_subs_show := (app.pending.active && app.pending.kind == .Friendly) ? 9 : 5
			total_slots := 11 + max_subs_show
			f_lbls := formation_slot_labels(app.user_tactic.formation)
			slot_lbls := [20]string{
				f_lbls[0], f_lbls[1], f_lbls[2], f_lbls[3], f_lbls[4], f_lbls[5],
				f_lbls[6], f_lbls[7], f_lbls[8], f_lbls[9], f_lbls[10],
				"SB1", "SB2", "SB3", "SB4", "SB5", "SB6", "SB7", "SB8", "SB9",
			}
			sw_slot := (cw - f32(total_slots - 1)) / f32(total_slots)
			for sidx in 0..<total_slots {
				filled := is_my_club && app.custom_xi_ready && ((sidx < 11 && sidx < app.custom_xi.starter_n) || (sidx >= 11 && (sidx - 11) < app.custom_xi.bench_n))
				bg_sl := filled ? rl.Color{0, 108, 0, 238} : rl.Color{0, 68, 0, 225}
				draw_bevel_rect({cx + f32(sidx)*(sw_slot + 1), strip_y, sw_slot, 22}, bg_sl, rl.Color{72, 192, 72, 235}, rl.Color{0, 44, 0, 245})
				ui_text_center(&app.media, slot_lbls[sidx], cx + f32(sidx)*(sw_slot + 1) + sw_slot * 0.5, strip_y + 4, 10, filled ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
			}

			// Squad table panel
			sp_y := strip_y + 26
			res_bar_h: f32 = (app.squad_reserves_mode && is_my_club) ? 26 : 0
			sp_h := bot_tab_y - sp_y - 6 - res_bar_h
			rl.DrawRectangle(i32(cx), i32(sp_y), i32(cw), i32(sp_h), th.panel_bg)
			if res_bar_h > 0 {
				rs := &app.mw.board.reserves
				rby := sp_y + sp_h + 2
				rl.DrawRectangle(i32(cx), i32(rby), i32(cw), 22, rl.Color{14, 22, 34, 225})
				rl.DrawRectangleLinesEx({cx, rby, cw, 22}, 1, th.line_col)
				ctrl_s := app.mw.board.control_reserves ? "You" : "Assistant"
				last_s := "No matches yet"
				if len(rs.results) > 0 {
					lr := rs.results[len(rs.results) - 1]
					last_s = fmt.tprintf("%s %d-%d %s", lr.home_name, lr.home_goals, lr.away_goals, lr.away_name)
				}
				ui_text(&app.media, fmt.tprintf("Reserve League: P%d W%d D%d L%d (%d pts)  |  Last: %s",
					rs.played, rs.won, rs.drawn, rs.lost, rs.points, last_s), cx + 8, rby + 4, 12, th.text_yellow, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("Control: %s", ctrl_s), cx + cw - 8, rby + 4, 12,
					app.mw.board.control_reserves ? rl.Color{110, 240, 140, 255} : th.text_cyan, .Narrow_Bold, true)
			}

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

			// Authentic CM 01/02 First Team vs Reserves (populated by FUN_0083CB40 squad assessment, plus any currently selected XI/sub)
			selected_in_xi := make(map[int]bool, 32, context.temp_allocator)
			if is_my_club && app.custom_xi_ready {
				for s in 0..<app.custom_xi.starter_n {selected_in_xi[app.custom_xi.starters[s]] = true}
				for b in 0..<app.custom_xi.bench_n   {selected_in_xi[app.custom_xi.bench[b]] = true}
			}

			// Filter & Sort squad by First Team/Reserves + active toolbar modes (Position / Name / Ability / Value)
			squad_idxs := make([dynamic]int, 0, 48, context.temp_allocator)
			for pr, g in sw.profiles {
				if pr.retired || pr.team_idx != app.selected_team {continue}
				in_first := !pr.in_reserves || selected_in_xi[g]
				if !app.squad_reserves_mode && !in_first {continue}
				if app.squad_reserves_mode && in_first {continue}
				ps := sw.players[g]
				keep := true
				switch app.squad_filter_mode {
				case 1: keep = pr.gk >= 15
				case 2: keep = pr.gk < 15 && pr.defender >= 15
				case 3: keep = pr.gk < 15 && pr.defender < 15 && pr.midfielder >= 15
				case 4: keep = pr.gk < 15 && pr.defender < 15 && pr.midfielder < 15
				case 5: keep = ps.injury_idx >= 0
				}
				if keep {append(&squad_idxs, g)}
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
				kname := player_name(&app, kpr.staff_id)
				kval := season.estimate_player_value(kpr, sw.today)
				j := i - 1
				for j >= 0 {
					jpr := sw.profiles[squad_idxs[j]]
					swap_needed := false
					switch app.squad_sort_mode {
					case 0:
						jr := pos_rank(jpr)
						swap_needed = jr > kr || (jr == kr && jpr.current_ability < kpr.current_ability)
					case 1:
						swap_needed = player_name(&app, jpr.staff_id) > kname
					case 2:
						swap_needed = jpr.current_ability < kpr.current_ability
					case 3:
						swap_needed = season.estimate_player_value(jpr, sw.today) < kval
					}
					if swap_needed {
						squad_idxs[j + 1] = squad_idxs[j]
						j -= 1
					} else {break}
				}
				squad_idxs[j + 1] = key
			}

			pick_badge := make(map[int]string, 20, context.temp_allocator)
			if is_my_club {
				app.custom_xi_ready = true
				for s in 0..<app.custom_xi.starter_n {pick_badge[app.custom_xi.starters[s]] = slot_lbls[min(s, 10)]}
				for b in 0..<app.custom_xi.bench_n   {pick_badge[app.custom_xi.bench[b]]    = fmt.tprintf("SB%d", b + 1)}
			}

			// Authentic 2-column CM 01/02 Position(s) & Reserves view with Inj (red), Loa (cyan), Int (blue), Tir (orange) badges!
			if app.squad_view_mode == 2 || (app.squad_reserves_mode && app.squad_view_mode == 0) {
				col_w2 := (cw - 36) * 0.5
				max_rows_col := max(10, int((sp_h - 14) / 26))
				vis_total := max_rows_col * 2
				draw_cm_scrollbar(&app.media, cx + cw - 22, sp_y + 6, sp_h - 12, &app.list_scroll, len(squad_idxs), vis_total, app.confirm_quit)
				sq_off := clamp(app.list_scroll, 0, max(0, len(squad_idxs) - vis_total))
				shown_cnt := min(vis_total, len(squad_idxs) - sq_off)
				// Balance both columns evenly (e.g. 24 players -> 12 left, 12 right, just like CM 01/02!)
				rows_per_col := max(1, min(max_rows_col, (shown_cnt + 1) / 2))
				row_step := min(f32(28), (sp_h - 16) / f32(rows_per_col))
				for shown in 0..<shown_cnt {
					g := squad_idxs[sq_off + shown]
					pr := sw.profiles[g]
					ps := sw.players[g]
					col_i := shown / rows_per_col
					row_i := shown % rows_per_col
					rx := cx + 6 + f32(col_i) * (col_w2 + 8)
					ry := sp_y + 8 + f32(row_i) * row_step

					// Clickable blue pick box on left to toggle player in/out of matchday squad!
					pick_r := rl.Rectangle{rx, ry + 1, 38, 22}
					p_lbl := pick_badge[g]
					draw_cm_blue_badge(&app.media, pick_r, p_lbl, len(p_lbl) > 0 ? rl.WHITE : th.text_muted)
					_, on_loan := season.is_player_on_loan_out(&app.player_setup, pr.staff_id)
					_, on_intl := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id)
					if is_my_club && !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), pick_r) && rl.IsMouseButtonPressed(.LEFT) {
						if len(p_lbl) > 0 {
							// Remove player from starters or bench
							for s in 0..<app.custom_xi.starter_n {
								if app.custom_xi.starters[s] == g {
									for k := s; k + 1 < app.custom_xi.starter_n; k += 1 {app.custom_xi.starters[k] = app.custom_xi.starters[k+1]}
									app.custom_xi.starter_n -= 1
									break
								}
							}
							for b in 0..<app.custom_xi.bench_n {
								if app.custom_xi.bench[b] == g {
									for k := b; k + 1 < app.custom_xi.bench_n; k += 1 {app.custom_xi.bench[k] = app.custom_xi.bench[k+1]}
									app.custom_xi.bench_n -= 1
									break
								}
							}
						} else if ps.injury_idx < 0 && !on_loan && !on_intl {
							// Add to next open starter slot or bench slot
							if app.custom_xi.starter_n < 11 {
								app.custom_xi.starters[app.custom_xi.starter_n] = g
								app.custom_xi.starter_n += 1
							} else if app.custom_xi.bench_n < max_subs_show {
								app.custom_xi.bench[app.custom_xi.bench_n] = g
								app.custom_xi.bench_n += 1
							}
						}
					}

					// Authentic red "Inj", cyan "Loa", royal-blue "Int", or orange "Tir" badge right beside blue slot!
					nm_x := rx + 44
					if ps.injury_idx >= 0 {
						draw_bevel_rect({rx + 42, ry + 2, 28, 20}, rl.Color{198, 24, 24, 255}, rl.Color{255, 110, 110, 255}, rl.Color{90, 0, 0, 255})
						ui_text_center(&app.media, "Inj", rx + 56, ry + 5, 11, rl.WHITE, .Narrow_Bold)
						nm_x = rx + 74
					} else if on_loan {
						draw_bevel_rect({rx + 42, ry + 2, 28, 20}, rl.Color{0, 128, 176, 255}, rl.Color{110, 224, 255, 255}, rl.Color{0, 56, 86, 255})
						ui_text_center(&app.media, "Loa", rx + 56, ry + 5, 11, rl.WHITE, .Narrow_Bold)
						nm_x = rx + 74
					} else if on_intl {
						draw_bevel_rect({rx + 42, ry + 2, 28, 20}, rl.Color{20, 74, 198, 255}, rl.Color{110, 170, 255, 255}, rl.Color{10, 32, 96, 255})
						ui_text_center(&app.media, "Int", rx + 56, ry + 5, 11, rl.WHITE, .Narrow_Bold)
						nm_x = rx + 74
					} else if ps.condition < 8200 {
						draw_bevel_rect({rx + 42, ry + 2, 28, 20}, rl.Color{196, 86, 0, 255}, rl.Color{255, 170, 64, 255}, rl.Color{96, 40, 0, 255})
						ui_text_center(&app.media, "Tir", rx + 56, ry + 5, 11, rl.WHITE, .Narrow_Bold)
						nm_x = rx + 74
					}

					row_r := rl.Rectangle{nm_x, ry, col_w2 - (nm_x - rx), 23}
					hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), row_r)
					if hov {rl.DrawRectangleRec(row_r, th.row_hover)}
					if hov && rl.IsMouseButtonPressed(.LEFT) {
						app.selected_player_g = g
						switch_view(&app, .Player_Profile)
					}
					nm_col := rl.WHITE
					if hov {
						nm_col = th.text_yellow
					} else if on_loan {
						nm_col = rl.Color{48, 176, 255, 255}
					} else if ps.injury_idx >= 0 || on_intl {
						nm_col = rl.Color{146, 152, 162, 235}
					}
					ui_text(&app.media, player_name(&app, pr.staff_id), nm_x + 2, ry + 3, 15, nm_col, .Bold, true)
					ui_text_right(&app.media, player_pos_str(&app, pr), rx + col_w2 - 4, ry + 4, 13, th.text_yellow, .Narrow_Bold, true)
				}
			} else {
				// Single-column table headers (only drawn in Selection / Contract / Stats views!)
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

				vis_sq := max(10, int((sp_h - 28) / 23))
				draw_cm_scrollbar(&app.media, cx + cw - 22, hy + 22, sp_h - 26, &app.list_scroll, len(squad_idxs), vis_sq, app.confirm_quit)
				max_sq_off := max(0, len(squad_idxs) - vis_sq)
				sq_off := clamp(app.list_scroll, 0, max_sq_off)
				for shown in 0..<min(vis_sq, len(squad_idxs) - sq_off) {
					g := squad_idxs[sq_off + shown]
					pr := sw.profiles[g]
					ps := sw.players[g]
					pos := player_pos_str(&app, pr)
					age := season.player_age(pr, sw.today)
					val := season.estimate_player_value(pr, sw.today)
					_, on_loan := season.is_player_on_loan_out(&app.player_setup, pr.staff_id)
					_, on_intl := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id)
					ctr := pr.contract_years_left <= 0 ? "FREE" : fmt.tprintf("%dy", pr.contract_years_left)
					stat := ps.injury_idx >= 0 ? "Inj" : (on_loan ? "Loa" : (on_intl ? "Int" : (ps.condition < 8200 ? "Tir" : (app.squad_view_mode == 1 ? fmt.tprintf("%dy", pr.contract_years_left) : "Fit"))))
					ry := hy + 22 + f32(shown * 23)
					row_click_r := rl.Rectangle{cx + 42, ry, cw - 148, 22}
					row_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), row_click_r)
					if row_hov {rl.DrawRectangleRec(row_click_r, th.row_hover)}
					if row_hov && rl.IsMouseButtonPressed(.LEFT) {
						app.selected_player_g = g
						switch_view(&app, .Player_Profile)
					}
					p_lbl := pick_badge[g]
					draw_cm_blue_badge(&app.media, {cx + 6, ry + 1, 30, 19}, p_lbl, len(p_lbl) > 0 && p_lbl[0] != 'S' ? th.text_yellow : th.text_white)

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
					st_c := ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : (on_loan ? rl.Color{110, 224, 255, 255} : (on_intl ? rl.Color{110, 178, 255, 255} : (ps.condition < 8200 ? rl.Color{255, 160, 48, 255} : rl.Color{136, 240, 168, 255})))
					ui_text(&app.media, stat, c_stat, ry + 3, 12, st_c)

					if is_my_club && !app.has_live_match && pr.contract_years_left <= 2 {
						if draw_cm_small_btn(&app.media, {cx + cw - 98, ry + 1, 68, 20}, "Renew", false, pr.contract_years_left <= 1) && !app.confirm_quit {
							if season.renew_managed_player_contract(&app.mw, g, 3) {
								set_status(&app, fmt.tprintf("Renewed contract for %s!", player_name(&app, pr.staff_id)))
							}
						}
					}
				}
			}

			// Authentic 5 bottom purple tabs (Tactics > | Training > | Last Match > | <Division> > | History >)
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Tactics >") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Training >") && !app.confirm_quit {switch_view(&app, .Training)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "Last Match >") && !app.confirm_quit {
				if app.last_match_report.valid {switch_view(&app, .Match_Report)} else {switch_view(&app, .Fixtures)}
			}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, sw.competition_name) && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "History >") && !app.confirm_quit {switch_view(&app, .Club_Info)}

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
			// Authentic CM 01/02 white/red Action ▼ dropdown in top-right of Player Profile banner!
			pa_r := rl.Rectangle{banner_r.x + banner_r.width - 128, banner_r.y + 2, 124, 22}
			hov_pa := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), pa_r)
			draw_bevel_rect(pa_r, hov_pa ? rl.Color{255, 255, 210, 255} : rl.WHITE, rl.WHITE, rl.Color{90, 90, 90, 255})
			ui_text_center(&app.media, "Action", pa_r.x + pa_r.width * 0.45, pa_r.y + 4, 13, rl.Color{196, 0, 0, 255}, .Narrow_Bold)
			rl.DrawTriangle({pa_r.x + pa_r.width - 14, pa_r.y + 8}, {pa_r.x + pa_r.width - 10, pa_r.y + 14}, {pa_r.x + pa_r.width - 6, pa_r.y + 8}, rl.BLACK)
			if hov_pa && rl.IsMouseButtonPressed(.LEFT) {
				pa_items := [4]string{"Select for Compare", app.shortlist[pr.staff_id] ? "Remove from Shortlist" : "Add to Shortlist", pr.in_reserves ? "Promote to First Team" : "Move to Reserves", "Offer New Contract (+3y)"}
				open_dropdown(&app.dropdown, .Player_Action, pa_r, pa_items[:])
			}

			t4 := (cw - 9) / 4
			_ = draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "Profile", true)
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Club Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Player Search") && !app.confirm_quit {switch_view(&app, .Transfers)}

			pp_y := tab_y + tab_h + 8
			pp_h := bot_tab_y - pp_y - 6
			rl.DrawRectangle(i32(cx), i32(pp_y), i32(cw), i32(pp_h), th.panel_bg)
			pos := player_pos_str(&app, pr)
			age := season.player_age(pr, sw.today)
			val := season.estimate_player_value(pr, sw.today)
			full_a := lookup_player_full_attrs(&app.database, pr.staff_id, pr.current_ability)
			is_my_p := app.selected_div == app.mw.managed_div && pr.team_idx == app.mw.managed_team
			masked := app.opt_attr_masking && !is_my_p && app.selected_div != app.mw.managed_div

			// Sub-header strip inside profile
			rl.DrawRectangle(i32(cx), i32(pp_y), i32(cw), 32, rl.Color{32, 38, 46, 185})
			ui_text(&app.media, fmt.tprintf("%s  |  %s  |  %s  |  Age %d", player_name(&app, pr.staff_id), pos, full_a.nation_name, age), cx + 14, pp_y + 7, 16, th.text_yellow, .Bold, true)
			on_sl := app.shortlist[pr.staff_id]
			if draw_cm_small_btn(&app.media, {cx + cw - 152, pp_y + 4, 142, 24}, on_sl ? "Remove Shortlist" : "Add to Shortlist", on_sl) && !app.confirm_quit {
				app.shortlist[pr.staff_id] = !on_sl
			}
			in_cmp0 := app.compare_slots[0].valid && app.compare_slots[0].staff_id == pr.staff_id
			in_cmp1 := app.compare_slots[1].valid && app.compare_slots[1].staff_id == pr.staff_id
			cmp_lbl := in_cmp0 ? "Compare: Slot 1" : (in_cmp1 ? "Compare: Slot 2" : "Select Compare")
			if draw_cm_small_btn(&app.media, {cx + cw - 294, pp_y + 4, 136, 24}, cmp_lbl, in_cmp0 || in_cmp1) && !app.confirm_quit {
				if in_cmp0 {
					app.compare_slots[0].valid = false
				} else if in_cmp1 {
					app.compare_slots[1].valid = false
				} else if !app.compare_slots[0].valid {
					app.compare_slots[0] = Compare_Slot{valid = true, div_idx = app.selected_div, player_g = app.selected_player_g, staff_id = pr.staff_id}
					set_status(&app, fmt.tprintf("Selected %s as Compare Player 1.", player_name(&app, pr.staff_id)))
				} else {
					app.compare_slots[1] = Compare_Slot{valid = true, div_idx = app.selected_div, player_g = app.selected_player_g, staff_id = pr.staff_id}
					set_status(&app, fmt.tprintf("Selected %s as Compare Player 2 — open Compare from Manager menu!", player_name(&app, pr.staff_id)))
				}
			}

			// Left column: Blue CM info badges (Contract, Value, Wage, Foot, Condition, Season Stats)
			foot_s := full_a.right_foot >= 15 && full_a.left_foot >= 15 ? "Either" : (full_a.left_foot > full_a.right_foot ? "Left Only" : "Right Only")
			info_l := [8][2]string{
				{"Club",         t.name},
				{"Nationality",  full_a.nation_name},
				{"Status",       ps.injury_idx >= 0 ? "Injured" : fmt.tprintf("Fit (%d%%)", int(ps.condition)/100)},
				{"Foot",         foot_s},
				{"Market Value", fmt_money(val)},
				{"Wage",         fmt_wage(pr.weekly_wage)},
				{"Contract",     pr.contract_years_left <= 0 ? "Expiring / Free" : fmt.tprintf("%d year(s) left", pr.contract_years_left)},
				{"Season Stats", fmt.tprintf("%d Apps  |  %d Gls  |  %d Yel", pr.appearances, pr.goals, pr.yellow_cards)},
			}
			for row, ridx in info_l {
				ry := pp_y + 40 + f32(ridx * 29)
				draw_cm_blue_badge(&app.media, {cx + 12, ry, 118, 22}, row[0], th.text_yellow)
				ui_text(&app.media, row[1], cx + 138, ry + 3, 14, th.text_white, .Narrow_Bold, true)
			}

			// Right side: Authentic 3-Column CM 01/02 Real Attributes from database.players_raw!
			attr_x := cx + cw * 0.38
			attr_w := cw * 0.61
			cw3 := (attr_w - 12) / 3.0
			fmt_a :: proc(v: int, m: bool) -> string {
				if m {return "--"}
				return fmt.tprintf("%d", v)
			}
			tech_col := [9]struct{lbl: string, v: int}{
				{"Crossing", full_a.crossing}, {"Dribbling", full_a.dribbling}, {"Finishing", full_a.finishing},
				{"Free Kicks", full_a.free_kicks}, {"Heading", full_a.heading}, {"Long Shots", full_a.long_shots},
				{"Marking", full_a.marking}, {"Passing", full_a.passing}, {"Tackling", full_a.tackling},
			}
			ment_col := [9]struct{lbl: string, v: int}{
				{"Aggression", full_a.aggression}, {"Anticipation", full_a.anticipation}, {"Bravery", full_a.bravery},
				{"Creativity", full_a.creativity}, {"Decisions", full_a.decisions}, {"Flair", full_a.flair},
				{"Influence", full_a.leadership}, {"Positioning", full_a.positioning}, {"Work Rate", full_a.work_rate},
			}
			phys_col := [9]struct{lbl: string, v: int}{
				{"Acceleration", full_a.acceleration}, {"Agility", full_a.agility}, {"Balance", full_a.balance},
				{"Jumping", full_a.jumping}, {"Pace", full_a.pace}, {"Stamina", full_a.stamina},
				{"Strength", full_a.strength}, {"Handling", full_a.handling}, {"Reflexes", full_a.reflexes},
			}
			draw_cm_col_hdr(&app.media, {attr_x, pp_y + 40, cw3, 21}, "Technical")
			draw_cm_col_hdr(&app.media, {attr_x + cw3 + 6, pp_y + 40, cw3, 21}, "Mental")
			draw_cm_col_hdr(&app.media, {attr_x + (cw3 + 6)*2, pp_y + 40, cw3, 21}, "Physical / GK")
			for idx in 0..<9 {
				ry := pp_y + 66 + f32(idx * 26)
				// Col 1
				ui_text(&app.media, tech_col[idx].lbl, attr_x + 4, ry + 3, 13, th.text_white, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {attr_x + cw3 - 34, ry, 34, 21}, fmt_a(tech_col[idx].v, masked))
				// Col 2
				x2 := attr_x + cw3 + 6
				ui_text(&app.media, ment_col[idx].lbl, x2 + 4, ry + 3, 13, th.text_white, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {x2 + cw3 - 34, ry, 34, 21}, fmt_a(ment_col[idx].v, masked))
				// Col 3
				x3 := attr_x + (cw3 + 6)*2
				ui_text(&app.media, phys_col[idx].lbl, x3 + 4, ry + 3, 13, th.text_white, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {x3 + cw3 - 34, ry, 34, 21}, fmt_a(phys_col[idx].v, masked))
			}

			// Action CTA: Move First Team/Reserves + Renew (own player) OR Interactive Transfer Bid (-/+ fee!)
			if is_my_p && !app.has_live_match {
				mv_lbl := pr.in_reserves ? "Promote to First Team" : "Move to Reserves"
				if draw_cm_small_btn(&app.media, {cx + 12, pp_y + pp_h - 42, 180, 28}, mv_lbl, false, true) && !app.confirm_quit {
					target_res := !pr.in_reserves
					if season.set_player_reserves(sw, app.selected_player_g, target_res) {
						set_status(&app, fmt.tprintf("%s moved to %s.", player_name(&app, pr.staff_id), target_res ? "Reserves" : "First Team"))
					}
				}
				if pr.contract_years_left <= 2 {
					if draw_cm_small_btn(&app.media, {cx + 200, pp_y + pp_h - 42, 200, 28}, "Offer New Contract (+3y)", false, true) && !app.confirm_quit {
						if season.renew_managed_player_contract(&app.mw, app.selected_player_g, 3) {
							set_status(&app, fmt.tprintf("Renewed contract for %s!", player_name(&app, pr.staff_id)))
						}
					}
				}
			} else if !is_my_p && !app.has_live_match {
				offer_fee := pr.contract_years_left <= 0 ? i64(0) : (val * i64(clamp(app.bid_mult_pct, 75, 150)) / 100)
				can_buy := offer_fee <= mt.transfer_budget
				if offer_fee > 0 {
					if draw_cm_grey_btn(&app.media, {cx + 12, pp_y + pp_h - 42, 32, 28}, "-", true, 15) && !app.confirm_quit {app.bid_mult_pct = max(75, app.bid_mult_pct - 10)}
					if draw_cm_grey_btn(&app.media, {cx + 48, pp_y + pp_h - 42, 32, 28}, "+", true, 15) && !app.confirm_quit {app.bid_mult_pct = min(150, app.bid_mult_pct + 10)}
				}
				bx_bid := offer_fee > 0 ? cx + 86 : cx + 12
				lbl := offer_fee == 0 ? "Approach to Sign (FREE)" : fmt.tprintf("Make Bid (%s — %d%%)", fmt_money(offer_fee), app.bid_mult_pct)
				if draw_cm_small_btn(&app.media, {bx_bid, pp_y + pp_h - 42, 240, 28}, lbl, false, can_buy) && !app.confirm_quit {
					res := season.attempt_multi_league_transfer(&app.mw, app.mw.managed_div, app.mw.managed_team, app.selected_div, app.selected_player_g, offer_fee)
					set_status(&app, res == .Accepted ? fmt.tprintf("Signed %s for %s!", player_name(&app, pr.staff_id), fmt_money(offer_fee)) : fmt.tprintf("Transfer failed: %v", res))
				}
			}

			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(&app, .Inbox)}

		case .Tactics:
			// Exact CrossOver CM 01/02 Tactics: Club banner + 4-button grey toolbar (Tactics ▼ | View ▼ | Last Match | Edit ▼)
			// + aligned grey formation header & Overview/With Ball/Without Ball purple tabs + real shirt numbers & yellow surnames!
			tw := managed_world(&app)
			kit := club_kit_colors(&app.media, mt.club_id)
			draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, fmt.tprintf("%s Tactics", mt.name))

			opt_y := tab_y
			tac_r := rl.Rectangle{cx, opt_y, 146, 24}
			view_r := rl.Rectangle{cx + 150, opt_y, 146, 24}
			lm_r := rl.Rectangle{cx + cw - 296, opt_y, 144, 24}
			ed_r := rl.Rectangle{cx + cw - 148, opt_y, 148, 24}
			if draw_cm_dropdown_btn(&app.media, tac_r, "Tactics") && !app.confirm_quit {
				names_pct := make([]string, min(24, len(app.pct_tactics)), context.temp_allocator)
				for i in 0..<len(names_pct) {names_pct[i] = app.pct_tactics[i].name}
				open_dropdown(&app.dropdown, .Tactics_Pct, tac_r, names_pct)
			}
			tv_names := [4]string{"Ratings", "Condition", "Ability", "Position"}
			if draw_cm_dropdown_btn(&app.media, view_r, fmt.tprintf("View: %s", tv_names[app.tactics_view_mode % 4])) && !app.confirm_quit {
				open_dropdown(&app.dropdown, .Tactics_View, view_r, tv_names[:])
			}
			if draw_cm_grey_btn(&app.media, lm_r, "Last Match", app.last_match_report.valid, 13) && !app.confirm_quit && app.last_match_report.valid {
				switch_view(&app, .Match_Report)
			}
			if draw_cm_dropdown_btn(&app.media, ed_r, "Edit") && !app.confirm_quit {
				pass_arr := [4]string{"Mixed", "Short", "Direct", "Long Ball"}
				inst_items := [7]string{
					fmt.tprintf("Mentality: %s", season.mentality_name(app.user_tactic.mentality)),
					app.user_tactic.tackling == .Hard ? "Tackling: Hard" : "Tackling: Normal",
					fmt.tprintf("Passing: %s", pass_arr[app.tactic_passing % 4]),
					app.tactic_pressing ? "Pressing: ON" : "Pressing: OFF",
					app.tactic_offside ? "Offside Trap: ON" : "Offside Trap: OFF",
					app.tactic_counter ? "Counter Attack: ON" : "Counter Attack: OFF",
					"Auto Pick Best XI",
				}
				open_dropdown(&app.dropdown, .Tactics_Edit, ed_r, inst_items[:])
			}

			// Left half: aligned grey formation header + click-to-swap list with REAL shirt numbers!
			app.custom_xi_ready = true
			sq := &app.custom_xi
			body_y := opt_y + 30
			body_h := bot_tab_y - body_y - 6
			left_w := cw * 0.50 - 6
			hdr_h: f32 = 30
			rl.DrawRectangle(i32(cx), i32(body_y), i32(left_w), i32(hdr_h), rl.Color{74, 78, 84, 185})
			ui_text_center(&app.media, season.formation_name(app.user_tactic.formation), cx + left_w * 0.5, body_y + 5, 18, th.text_yellow, .Bold, true)
			rl.DrawRectangle(i32(cx), i32(body_y + hdr_h + 2), i32(left_w), i32(body_h - hdr_h - 2), th.panel_bg)

			row_t := min(f32(25), (body_h - hdr_h - 10) / 16)
			list_y0 := body_y + hdr_h + 6
			for s in 0..<sq.starter_n {
				g := sq.starters[s]
				if g < 0 || g >= len(tw.profiles) {continue}
				pr := tw.profiles[g]
				ps := tw.players[g]
				ry := list_y0 + f32(s) * row_t
				rr := rl.Rectangle{cx + 6, ry, left_w - 12, row_t - 1}
				sel := app.tactic_swap_slot == s
				hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				if sel {rl.DrawRectangleRec(rr, th.cm_crimson)}
				else if hov {rl.DrawRectangleRec(rr, th.row_hover)}
				if hov && rl.IsMouseButtonPressed(.LEFT) {
					if app.tactic_swap_slot < 0 {app.tactic_swap_slot = s}
					else if app.tactic_swap_slot == s {app.tactic_swap_slot = -1}
					else if app.tactic_swap_slot < 11 {sq.starters[s], sq.starters[app.tactic_swap_slot] = sq.starters[app.tactic_swap_slot], sq.starters[s]; app.tactic_swap_slot = -1}
					else {bi := app.tactic_swap_slot - 11; sq.starters[s], sq.bench[bi] = sq.bench[bi], sq.starters[s]; app.tactic_swap_slot = -1}
				}
				sh_num := player_shirt_num(&app, pr.staff_id, s + 1)
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, row_t - 2}, fmt.tprintf("%d", sh_num))
				ui_text(&app.media, player_name(&app, pr.staff_id), cx + 50, ry + 3, 14, sel ? th.text_yellow : th.text_white, .Narrow_Bold, true)
				cap_r := rl.Rectangle{cx + left_w - 112, ry + 2, 34, row_t - 4}
				if s == app.captain_slot {
					ui_text(&app.media, "capt", cap_r.x, ry + 4, 12, th.text_yellow, .Narrow_Bold)
				} else if hov {
					ui_text(&app.media, "set C", cap_r.x, ry + 4, 11, th.text_muted, .Narrow)
				}
				if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), cap_r) && rl.IsMouseButtonPressed(.RIGHT) {
					app.captain_slot = s
				}
				switch app.tactics_view_mode % 4 {
				case 0, 2:
					ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), cx + left_w - 10, ry + 3, 13, th.text_cyan, .Bold)
				case 1:
					ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + left_w - 10, ry + 3, 13, rl.Color{136, 240, 168, 255})
				case 3:
					ui_text_right(&app.media, player_pos_str(&app, pr), cx + left_w - 10, ry + 3, 12, th.text_yellow, .Narrow_Bold)
				}
			}
			for b in 0..<sq.bench_n {
				g := sq.bench[b]
				if g < 0 || g >= len(tw.profiles) {continue}
				pr := tw.profiles[g]
				ps := tw.players[g]
				ry := list_y0 + f32(11 + b) * row_t
				slot_id := 11 + b
				rr := rl.Rectangle{cx + 6, ry, left_w - 12, row_t - 1}
				sel := app.tactic_swap_slot == slot_id
				hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
				if sel {rl.DrawRectangleRec(rr, th.cm_crimson)}
				else if hov {rl.DrawRectangleRec(rr, th.row_hover)}
				if hov && rl.IsMouseButtonPressed(.LEFT) {
					if app.tactic_swap_slot < 0 {app.tactic_swap_slot = slot_id}
					else if app.tactic_swap_slot == slot_id {app.tactic_swap_slot = -1}
					else if app.tactic_swap_slot < 11 {sq.bench[b], sq.starters[app.tactic_swap_slot] = sq.starters[app.tactic_swap_slot], sq.bench[b]; app.tactic_swap_slot = -1}
					else {bi := app.tactic_swap_slot - 11; sq.bench[b], sq.bench[bi] = sq.bench[bi], sq.bench[b]; app.tactic_swap_slot = -1}
				}
				sh_num := player_shirt_num(&app, pr.staff_id, 12 + b)
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, row_t - 2}, fmt.tprintf("%d", sh_num), th.text_white)
				ui_text(&app.media, player_name(&app, pr.staff_id), cx + 50, ry + 3, 13, sel ? th.text_yellow : th.text_muted, .Narrow_Bold, true)
				switch app.tactics_view_mode % 4 {
				case 0, 2:
					ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), cx + left_w - 10, ry + 3, 13, th.text_cyan, .Bold)
				case 1:
					ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + left_w - 10, ry + 3, 13, rl.Color{136, 240, 168, 255})
				case 3:
					ui_text_right(&app.media, player_pos_str(&app, pr), cx + left_w - 10, ry + 3, 12, th.text_yellow, .Narrow_Bold)
				}
			}

			// Right half: 3 purple-blue tabs (Overview | With Ball | Without Ball) aligned with left header!
			rx_p := cx + left_w + 12
			rw_p := cw - left_w - 12
			pt3 := (rw_p - 4) / 3
			t_tab_names := [3]string{"Overview", "With Ball", "Without Ball"}
			for tn, ti in t_tab_names {
				if draw_cm_purple_tab(&app.media, {rx_p + f32(ti)*(pt3 + 2), body_y, pt3, hdr_h}, tn, app.tactics_tab == ti) && !app.confirm_quit {
					app.tactics_tab = ti
				}
			}

			px := i32(rx_p)
			py := i32(body_y + hdr_h + 2)
			pw := i32(rw_p)
			ph := i32(body_h - hdr_h - 2)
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
			if app.tactics_tab > 0 && app.selected_pct_idx >= 0 && app.selected_pct_idx < len(app.pct_tactics) {
				pt := app.pct_tactics[app.selected_pct_idx]
				if app.tactics_tab == 1 {coords = pt.with_ball}
				else if app.tactics_tab == 2 {coords = pt.without_ball}
			}
			for s in 0..<11 {
				sx := f32(px + 12) + coords[s][0] * f32(pw - 24)
				sy := f32(py + 12) + coords[s][1] * f32(ph - 34)
				c_fill := s == 0 ? rl.Color{0, 148, 0, 255} : kit.bg
				c_ring := s == 0 ? rl.BLACK : kit.fg
				sh_num := s + 1
				if s < sq.starter_n && sq.starters[s] >= 0 && sq.starters[s] < len(tw.profiles) {
					sh_num = player_shirt_num(&app, tw.profiles[sq.starters[s]].staff_id, s + 1)
				}
				rl.DrawCircle(i32(sx), i32(sy), 13, c_fill)
				rl.DrawCircleLines(i32(sx), i32(sy), 13, c_ring)
				ui_text_center(&app.media, fmt.tprintf("%d", sh_num), sx, sy - 6, 12, c_ring, .Narrow_Bold, false)
				if s < sq.starter_n {
					g_pl := sq.starters[s]
					if g_pl >= 0 && g_pl < len(tw.profiles) {
						ui_text_center(&app.media, player_surname(&app, tw.profiles[g_pl].staff_id), sx, sy + 14, 11, th.text_yellow, .Narrow_Bold, true)
					}
				}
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

			if draw_cm_purple_tab(&app.media, {cx, tab_y, 72, tab_h}, app.search_staff_mode ? "Staff" : "Players", true) && !app.confirm_quit {
				app.search_staff_mode = !app.search_staff_mode; app.list_scroll = 0
			}
			for fl, fidx in ([5]string{"ALL", "GK", "DEF", "MID", "FWD"}) {
				if draw_cm_purple_tab(&app.media, {cx + 76 + f32(fidx * 46), tab_y, 44, tab_h}, fl, !app.search_staff_mode && app.transfer_pos_filt == fidx) && !app.confirm_quit {
					app.search_staff_mode = false; app.transfer_pos_filt = fidx; app.list_scroll = 0
				}
			}
			if draw_cm_purple_tab(&app.media, {cx + 310, tab_y, 108, tab_h}, "Wonderkids", !app.search_staff_mode && app.scout_wonderkids) && !app.confirm_quit {
				app.search_staff_mode = false; app.scout_wonderkids = !app.scout_wonderkids; app.list_scroll = 0
			}
			if draw_cm_purple_tab(&app.media, {cx + 422, tab_y, 92, tab_h}, "Bosman", !app.search_staff_mode && app.scout_bosman) && !app.confirm_quit {
				app.search_staff_mode = false; app.scout_bosman = !app.scout_bosman; app.list_scroll = 0
			}
			if draw_cm_purple_tab(&app.media, {cx + 518, tab_y, 96, tab_h}, "Shortlist", !app.search_staff_mode && app.search_tab == 1) && !app.confirm_quit {
				app.search_staff_mode = false; app.search_tab = app.search_tab == 1 ? 0 : 1; app.list_scroll = 0
			}
			// Live Text Search box (click to type player/staff/club name!)
			srch_r := rl.Rectangle{cx + 620, tab_y + 3, cw - 620, tab_h - 6}
			rl.DrawRectangleRec(srch_r, rl.Color{14, 18, 26, 235})
			rl.DrawRectangleLinesEx(srch_r, 1.5, app.search_typing ? th.text_yellow : rl.Color{72, 92, 138, 220})
			if !app.confirm_quit && rl.IsMouseButtonPressed(.LEFT) {
				app.search_typing = rl.CheckCollisionPointRec(rl.GetMousePosition(), srch_r)
			}
			if app.search_typing && !app.confirm_quit {
				poll_text_input(app.search_query_buf[:], &app.search_query_len)
			}
			q_str := string(app.search_query_buf[:app.search_query_len])
			if app.search_query_len == 0 && !app.search_typing {
				ui_text(&app.media, "Search name...", srch_r.x + 8, srch_r.y + 6, 13, th.text_muted, .Narrow)
			} else {
				ui_text(&app.media, app.search_typing ? fmt.tprintf("%s|", q_str) : q_str, srch_r.x + 8, srch_r.y + 6, 13, th.text_yellow, .Narrow_Bold, true)
			}

			// Grey beveled column headers + authentic scrollbar + clickable Player Profile!
			tp_y := tab_y + tab_h + 6
			tp_h := bot_tab_y - tp_y - 6
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)

			split_x := cx + cw - 236
			hy := tp_y + 4
			if app.search_staff_mode {
				// Staff Search mode (Managers, Asst. Managers, Coaches, Scouts, Physios from staff.dat!)
				draw_cm_col_hdr(&app.media, {cx + 4, hy, 220, 21}, "Staff Name")
				draw_cm_col_hdr(&app.media, {cx + 226, hy, 200, 21}, "Club")
				draw_cm_col_hdr(&app.media, {cx + 428, hy, 120, 21}, "Role")
				draw_cm_col_hdr(&app.media, {split_x + 4, hy, cw - (split_x - cx) - 8, 21}, "Tip")
				staff_hits := make([dynamic]Staff_Search_Row, 0, 256, context.temp_allocator)
				q_low := strings.to_lower(q_str, context.temp_allocator)
				for si in 0..<db.staff_count(&app.database) {
					off := si * db.STAFF_DISK_RECORD_SIZE
					if off + db.STAFF_DISK_RECORD_SIZE > len(app.database.staff_raw) {break}
					job := app.database.staff_raw[off + 61]
					if job < 1 || job > 9 {continue}
					st, ok := db.staff_at(&app.database, si)
					if !ok {continue}
					fn, _ := db.first_name(&app.database, st.first_name_id)
					sn, _ := db.second_name(&app.database, st.second_name_id)
					nm := fmt.tprintf("%s %s", latin1_to_utf8(fn, context.temp_allocator), latin1_to_utf8(sn, context.temp_allocator))
					det := st.club_id >= 0 ? lookup_club_detail(&app.database, st.club_id) : Club_Detail_Info{}
					cname := len(det.short_name) > 0 ? det.short_name : "Unemployed"
					if len(q_low) > 0 {
						if !strings.contains(strings.to_lower(nm, context.temp_allocator), q_low) &&
						   !strings.contains(strings.to_lower(cname, context.temp_allocator), q_low) {continue}
					}
					role_s := "Staff"
					switch job {
					case 1: role_s = "Chairman"
					case 2: role_s = "Managing Dir."
					case 3: role_s = "General Mgr"
					case 4: role_s = "Dir. Football"
					case 5: role_s = "Manager"
					case 6: role_s = "Asst. Manager"
					case 7: role_s = "Coach"
					case 8: role_s = "Scout"
					case 9: role_s = "Physio"
					}
					append(&staff_hits, Staff_Search_Row{staff_idx = si, staff_id = st.id, name = nm, club_name = cname, role = role_s})
					if len(staff_hits) >= 240 {break}
				}
				vis_s := max(10, int((tp_h - 32) / 24))
				draw_cm_scrollbar(&app.media, split_x - 24, hy + 24, tp_h - 30, &app.list_scroll, len(staff_hits), vis_s, app.confirm_quit)
				sc_off := clamp(app.list_scroll, 0, max(0, len(staff_hits) - vis_s))
				for idx in 0..<min(vis_s, len(staff_hits) - sc_off) {
					sh := staff_hits[sc_off + idx]
					ry := hy + 25 + f32(idx * 24)
					sr := rl.Rectangle{cx + 4, ry, split_x - cx - 32, 22}
					hov_s := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), sr)
					if hov_s {rl.DrawRectangleRec(sr, th.row_hover)}
					if hov_s && rl.IsMouseButtonPressed(.LEFT) {
						app.selected_staff_idx = sh.staff_idx
						switch_view(&app, .Staff_Profile)
						break
					}
					ui_text(&app.media, sh.name, cx + 8, ry + 3, 13, hov_s ? th.text_yellow : th.text_white, .Narrow_Bold, true)
					ui_text(&app.media, sh.club_name, cx + 228, ry + 3, 13, th.text_yellow)
					ui_text(&app.media, sh.role, cx + 432, ry + 3, 13, th.text_cyan, .Narrow_Bold)
				}
				_ = ui_text_wrapped(&app.media, "Click any Staff member to view their profile and hire them to your club (£50K).", split_x + 8, hy + 30, cw - (split_x - cx) - 16, 18, 12, th.text_muted)
			} else {
			draw_cm_col_hdr(&app.media, {cx + 4, hy, 180, 21}, "Player")
			draw_cm_col_hdr(&app.media, {cx + 186, hy, 156, 21}, "Club")
			draw_cm_col_hdr(&app.media, {cx + 344, hy, 42, 21}, "Pos")
			draw_cm_col_hdr(&app.media, {cx + 388, hy, 38, 21}, "Age")
			draw_cm_col_hdr(&app.media, {cx + 428, hy, 42, 21}, "CA")
			draw_cm_col_hdr(&app.media, {cx + 472, hy, 78, 21}, "Fee")
			draw_cm_col_hdr(&app.media, {split_x + 4, hy, cw - (split_x - cx) - 8, 21}, "Recent Transfers")

			// Advanced Filter quick-toggles inside right panel (Max Age & Max Fee)
			age_lbl := app.search_max_age == 0 ? "Max Age: Any" : fmt.tprintf("Max Age: <=%d", app.search_max_age)
			fee_lbl := app.search_max_fee_m == 0 ? "Max Fee: Any" : fmt.tprintf("Max Fee: <=£%dM", app.search_max_fee_m)
			if draw_cm_small_btn(&app.media, {split_x + 6, tp_y + tp_h - 62, cw - (split_x - cx) - 12, 24}, age_lbl, app.search_max_age > 0) && !app.confirm_quit {
				if app.search_max_age == 0 {app.search_max_age = 21}
				else if app.search_max_age == 21 {app.search_max_age = 25}
				else if app.search_max_age == 25 {app.search_max_age = 30}
				else {app.search_max_age = 0}
				app.list_scroll = 0
			}
			if draw_cm_small_btn(&app.media, {split_x + 6, tp_y + tp_h - 32, cw - (split_x - cx) - 12, 24}, fee_lbl, app.search_max_fee_m > 0) && !app.confirm_quit {
				if app.search_max_fee_m == 0 {app.search_max_fee_m = 1}
				else if app.search_max_fee_m == 1 {app.search_max_fee_m = 5}
				else if app.search_max_fee_m == 5 {app.search_max_fee_m = 15}
				else {app.search_max_fee_m = 0}
				app.list_scroll = 0
			}

			eff_max_age := app.scout_wonderkids ? 21 : app.search_max_age
			raw_hits := season.search_players(&app.mw, season.Scout_Query{
				pos_filter = app.transfer_pos_filt, max_age = eff_max_age,
				min_ca = (app.search_query_len > 0 || app.search_tab == 1) ? i16(1) : (app.scout_bosman ? i16(90) : (app.scout_wonderkids ? i16(100) : i16(125))),
				bosman_only = app.scout_bosman, exclude_div = app.mw.managed_div, exclude_team = app.mw.managed_team, limit = 400,
			}, context.temp_allocator)
			hits := make([dynamic]season.Scout_Hit, 0, len(raw_hits), context.temp_allocator)
			q_low := strings.to_lower(q_str, context.temp_allocator)
			for rh in raw_hits {
				if app.search_tab == 1 && !app.shortlist[rh.staff_id] {continue}
				if app.search_max_fee_m > 0 && rh.asking_fee > i64(app.search_max_fee_m) * 1_000_000 {continue}
				if len(q_low) > 0 {
					pn_low := strings.to_lower(player_name(&app, rh.staff_id), context.temp_allocator)
					cn_low := strings.to_lower(rh.club_name, context.temp_allocator)
					if !strings.contains(pn_low, q_low) && !strings.contains(cn_low, q_low) {continue}
				}
				append(&hits, rh)
			}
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
			} // end else Players search

			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(&app, .Squad)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(&app, .Inbox)}

		case .Cup:
			prem := &app.mw.divisions[0]
			cup := &prem.cup
			win_txt := cup.winner_team_idx >= 0 ? prem.teams[cup.winner_team_idx].name : "In Progress"
			cup_title := strings.has_prefix(prem.competition_name, "English") ? "English FA Cup" : fmt.tprintf("%s Cup", prem.competition_name)
			draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, cup_title,
				fmt.tprintf("Round %d/5  |  %s", min(5, cup.current_round), win_txt))
			t4 := (cw - 9) / 4
			if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "League Table") && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(&app, .Fixtures)}
			_ = draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Domestic Cup", true)
			if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(&app, .Europe)}

			tp_y := tab_y + tab_h + 6
			tp_h := bot_bar_y - tp_y - 10
			rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)
			vis_c := max(10, int((tp_h - 14) / 25))
			draw_cm_scrollbar(&app.media, cx + cw - 24, tp_y + 4, tp_h - 8, &app.list_scroll, len(cup.ties), vis_c, app.confirm_quit)
			c_off := clamp(app.list_scroll, 0, max(0, len(cup.ties) - vis_c))
			for idx in 0..<min(vis_c, len(cup.ties) - c_off) {
				tie := cup.ties[c_off + idx]
				ry := tp_y + 8 + f32(idx * 25)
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
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Next Match") && !app.confirm_quit {switch_view(&app, .Next_Match)}
			_ = draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures", true)
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, "Finances & Info") && !app.confirm_quit {switch_view(&app, .Finances)}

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
					f_real_idx := f_idxs[row_i - n_fr]
					f := fw.fixtures[f_real_idx]
					if f.played {
						fr_r := rl.Rectangle{cx + 6, ry, cw - 36, 23}
						if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), fr_r) {
							rl.DrawRectangleRec(fr_r, th.row_hover)
							if rl.IsMouseButtonPressed(.LEFT) {
								app.report_div = app.fixtures_my_only ? app.mw.managed_div : app.view_div
								app.report_fixture = f_real_idx
								switch_view(&app, .Match_Report)
							}
						}
					}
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

			// Bottom 5 purple tabs wired to real screens!
			if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(&app, .Tactics)}
			if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Training") && !app.confirm_quit {switch_view(&app, .Training)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "General Info") && !app.confirm_quit {switch_view(&app, .Club_Info)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, fw.competition_name) && !app.confirm_quit {switch_view(&app, .Table)}
			if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "Finances") && !app.confirm_quit {switch_view(&app, .Finances)}

		case .Finances:
			draw_finances_board_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Club_Info:
			draw_club_info_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Manager_Profile:
			draw_manager_profile_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Confirm_Action:
			draw_confirm_action_view(&app, cx, cw, bot_bar_y, bot_bar_h)

		case .Board_Confidence:
			draw_board_confidence_view(&app, cx, cw, bot_bar_y)

		case .Board_Request:
			draw_board_request_view(&app, cx, cw, bot_bar_y, bot_bar_h)

		case .FA_Request:
			draw_fa_request_view(&app, cx, cw, bot_bar_y, bot_bar_h)

		case .Manager_History:
			draw_manager_history_view(&app, cx, cw, tab_y, tab_h, bot_bar_y)

		case .Manager_Stats:
			draw_manager_stats_ranking_view(&app, cx, cw, bot_bar_y)

		case .Job_Information:
			draw_job_information_view(&app, cx, cw, bot_bar_y)

		case .Transfers_History:
			draw_transfers_history_view(&app, cx, cw, bot_bar_y)

		case .Compare_Players:
			draw_compare_players_view(&app, cx, cw, bot_bar_y, bot_bar_h)

		case .Go_On_Holiday:
			draw_go_on_holiday_view(&app, cx, cw, bot_bar_y, bot_bar_h)

		case .National_Squad:
			draw_national_squad_view(&app, cx, cw, bot_bar_y)

		case .Staff_Profile:
			draw_staff_profile_view(&app, cx, cw, bot_bar_y)

		case .Intl_Tournament:
			draw_intl_tournament_view(&app, cx, cw, bot_bar_y)

		case .Selected_Leagues:
			draw_selected_leagues_view(&app, cx, cw, bot_bar_y)

		case .Training:
			draw_training_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .League_Stats:
			draw_league_stats_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Match_Report:
			draw_match_report_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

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

		case .Matchday_Fixtures:
			draw_matchday_fixtures_view(&app, cx, cw, bot_bar_y)

		case .Next_Match:
			draw_next_match_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Pre_Match_Confirm:
			draw_pre_match_confirm_view(&app, cx, cw, bot_bar_y)

		case .Matchday_Results:
			draw_matchday_results_view(&app, cx, cw, bot_bar_y)

		case .Nations_Clubs:
			draw_nations_clubs_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Match_Day:
			draw_match_day_view(&app, cx, cw, tab_y, bot_bar_y)
		}

		// Authentic CM 01/02 contextual bottom grey beveled bar:
		//   - Match Day (main): Stadium / Live Commentary ticker bar (drawn inside draw_match_day_view!)
		//   - In-Match Tactics: Cancel | Ok (returns to Match Day in Paused state, exact CrossOver!)
		//   - Please Confirm:   No | Yes (Yes launches Match Day!)
		//   - All other views:  Back | Next (Next disabled unless contextual, Continue Game is on sidebar!)
		modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
		if app.view == .Match_Day && app.in_match_tactics_side >= 0 {
			if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Cancel", true) && modal_ok {
				app.in_match_tactics_side = -1
				app.sub_out_slot = -1
				app.tactic_drag_slot = -1
			}
			if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Ok", true) && modal_ok {
				app.in_match_tactics_side = -1
				app.sub_out_slot = -1
				app.tactic_drag_slot = -1
				app.live_match.auto_pause_reason = ""
				// Exact CM 01/02 behavior: match remains PAUSED until user clicks Resume Match!
				app.match_playing = false
			}
		} else if app.view == .Pre_Match_Confirm {
			if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "No", true) && modal_ok {
				app.pending.stage = .Squad_Selection
				switch_view(&app, .Squad)
			}
			can_yes := app.pending.validation.can_proceed
			if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Yes", can_yes) && modal_ok && can_yes {
				if app.captain_slot < 0 {
					app.captain_slot = app.pending.validation.auto_captain_slot
				}
				_ = launch_confirmed_match(&app)
			}
		} else if app.view != .Match_Day && app.view != .Confirm_Action && app.view != .Board_Request && app.view != .FA_Request && app.view != .Go_On_Holiday && !(app.view == .Compare_Players && (!app.compare_slots[0].valid || !app.compare_slots[1].valid)) {
			if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Back", can_back) && modal_ok {
				if e, ok := nav_go_back(&app.nav); ok {apply_nav_entry(&app, e)}
			}
			can_fwd := nav_can_forward(&app.nav)
			if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Next", can_fwd) && modal_ok && can_fwd {
				if e, ok := nav_go_forward(&app.nav); ok {apply_nav_entry(&app, e)}
			}
		}

		// Dispatch any active floating CM 01/02 Dropdown menu!
		if dd_id, dd_i := draw_active_dropdown(&app.media, &app.dropdown, W, H); dd_id != .None {
			switch dd_id {
			case .Inbox_Filter:
				app.inbox_tab = dd_i; app.list_scroll = 0
			case .Squad_View:
				app.squad_view_mode = dd_i
			case .Squad_Sort:
				app.squad_sort_mode = dd_i; app.list_scroll = 0
			case .Squad_Filter:
				app.squad_filter_mode = dd_i; app.list_scroll = 0
			case .Tactics_Pct:
				if dd_i >= 0 && dd_i < len(app.pct_tactics) {
					app.selected_pct_idx = dd_i
					fn := app.pct_tactics[dd_i].filename
					if strings.has_prefix(fn, "433") || strings.has_prefix(fn, "343") {app.user_tactic.formation = .F_433}
					else if strings.has_prefix(fn, "352") {app.user_tactic.formation = .F_352}
					else if strings.has_prefix(fn, "451") {app.user_tactic.formation = .F_451}
					else if strings.has_prefix(fn, "532") || strings.has_prefix(fn, "sweeper") {app.user_tactic.formation = .F_532}
					else {app.user_tactic.formation = .F_442}
					set_status(&app, fmt.tprintf("Loaded original CM 01/02 tactic: %s", app.pct_tactics[dd_i].name))
				}
			case .Tactics_View:
				app.tactics_view_mode = dd_i
			case .Tactics_Edit:
				switch dd_i {
				case 0:
					mns := [3]season.Mentality_Kind{.Defensive, .Normal, .Attacking}
					next_m := 0
					for mn, mi in mns {if mn == app.user_tactic.mentality {next_m = (mi + 1) % 3; break}}
					app.user_tactic.mentality = mns[next_m]
				case 1:
					app.user_tactic.tackling = app.user_tactic.tackling == .Hard ? .Normal : .Hard
				case 2: app.tactic_passing = (app.tactic_passing + 1) % 4
				case 3: app.tactic_pressing = !app.tactic_pressing
				case 4: app.tactic_offside = !app.tactic_offside
				case 5: app.tactic_counter = !app.tactic_counter
				case 6:
					app.custom_xi = season.select_matchday_squad(managed_world(&app), app.mw.managed_team, app.user_tactic)
					prune_and_fill_available_xi(&app, &app.custom_xi, 5)
					app.custom_xi_ready = true
				}
			case .Mgr_Stats_Nation:
				app.mgr_stats_nation_mode = dd_i; app.mgr_stats_page = 0
			case .Job_Info_View:
				app.job_info_view_mode = dd_i; app.list_scroll = 0
			case .Transfers_View:
				app.transfers_hist_view = dd_i; app.transfers_hist_page = 0
			case .History_View:
				app.history_view_mode = dd_i; app.list_scroll = 0
			case .History_Filter:
				app.history_filter_mode = dd_i; app.list_scroll = 0
			case .History_Action:
				if dd_i == 0 {
					app.history_input_mode = 1
					cur_n := app.mw.board.manager_nickname
					n := min(len(cur_n), len(app.history_input_buf))
					copy(app.history_input_buf[:n], cur_n[:n])
					app.history_input_len = n
				} else if dd_i == 1 {
					app.history_input_mode = 2
					app.history_input_len = 0
				}
			case .Player_Action:
				sw := &app.mw.divisions[app.selected_div]
				if app.selected_player_g >= 0 && app.selected_player_g < len(sw.profiles) {
					pr := sw.profiles[app.selected_player_g]
					switch dd_i {
					case 0:
						if !app.compare_slots[0].valid {
							app.compare_slots[0] = Compare_Slot{valid = true, div_idx = app.selected_div, player_g = app.selected_player_g, staff_id = pr.staff_id}
							set_status(&app, fmt.tprintf("Selected %s as Compare Player 1.", player_name(&app, pr.staff_id)))
						} else {
							app.compare_slots[1] = Compare_Slot{valid = true, div_idx = app.selected_div, player_g = app.selected_player_g, staff_id = pr.staff_id}
							set_status(&app, fmt.tprintf("Selected %s as Compare Player 2.", player_name(&app, pr.staff_id)))
						}
					case 1:
						app.shortlist[pr.staff_id] = !app.shortlist[pr.staff_id]
					case 2:
						if app.selected_div == app.mw.managed_div && pr.team_idx == app.mw.managed_team {
							_ = season.set_player_reserves(sw, app.selected_player_g, !pr.in_reserves)
						}
					case 3:
						if app.selected_div == app.mw.managed_div && pr.team_idx == app.mw.managed_team {
							if season.renew_managed_player_contract(&app.mw, app.selected_player_g, 3) {
								set_status(&app, fmt.tprintf("Renewed contract for %s!", player_name(&app, pr.staff_id)))
							}
						}
					}
				}
			case .Club_Quick_Action:
				switch dd_i {
				case 0: switch_view(&app, .Club_Info)
				case 1: switch_view(&app, .Finances)
				case 2: switch_view(&app, .Tactics)
				case 3: switch_view(&app, .Training)
				}
			case .Banner_Print:
				export_current_view_to_txt(&app)
			case .Hof_View, .Hof_File, .Fixtures_Div, .None:
			}
		}

		// Authentic CM 01/02 GREEN FLYOUT POPUP MENUS (Manager / Competitions / Find / Game Options)
		if !is_match_screen {
			draw_sidebar_popups(&app, sb_w)
		}

		draw_save_dialog_modal(&app, W, H)
		draw_quit_confirm_modal(&app, W, H)
		rl.EndDrawing()

		// Save automated screenshots when --screenshot-dir is active
		if len(screenshot_dir) > 0 {
			names := [10]string{
				"01_main_menu.png", "02_quick_start.png", "03_game_settings_green.png", "04_hall_of_fame.png",
				"05_squad.png", "06_player_profile.png", "07_tactics_pct.png", "08_finances_board.png",
				"09_club_info.png", "10_manager_profile.png",
			}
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
	return !app.should_quit
}
