package main

import "core:fmt"
import "core:strings"
import "core:unicode/utf8"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import vfs "../platform/vfs"
import sim_db "../sim/db"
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
	Penalty_Takers,
	Club_Transfers,
	Past_Meetings,
	No_Recent_Matches,
	Club_History,
	Friendly_Arrange,
	Division_History,
	Division_Awards,
	FIFA_Rankings,
	Find_Browser,
	Global_History,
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
	database:            db.Database,
	db_handle:           sim_db.Database_Handle,
	db_catalog:          sim_db.Database_Catalog,
	active_db_idx:       int,
	active_db_id:        string,
	selected_start_year: u16,
	random_table:        []i32,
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
	tactics_tab:           int, // 0=Overview, 1=With Ball, 2=Without Ball
	tactics_view_mode:     int, // 0..4=Stats (Pos, Cond, Goals, Form, AvR), 5..18=Individual instructions
	tactic_passing:        int, // 0=Mixed, 1=Short, 2=Direct, 3=Long Ball
	tactic_pressing:       bool,
	tactic_offside:        bool,
	tactic_counter:        bool,
	tactic_men_behind:     bool,
	tactic_roles:          [5]int,     // Free Kicks L/R, Corners L/R, Playmaker (-1=Auto, 0..10=slot)
	tactic_player_inst:    [11][14]u8, // Individual instruction per starter slot (0=Team)
	tactic_ball_zone:      int,        // 0..11 active ball zone in With/Without Ball
	tactic_team_inst_open: bool,
	tactic_session_active: bool,
	tactic_return_view:    View_Mode,
	tactic_bk_xi:          season.Live_Squad,
	tactic_bk_tactic:      season.Team_Tactic,
	tactic_bk_captain:     int,
	tactic_bk_pct_idx:     int,
	tactic_bk_passing:     int,
	tactic_bk_pressing:    bool,
	tactic_bk_offside:     bool,
	tactic_bk_counter:     bool,
	tactic_bk_men_behind:  bool,
	tactic_bk_roles:       [5]int,
	tactic_bk_player_inst: [11][14]u8,
	// Team Instructions modal local backup (for modal Cancel)
	tinst_bk_tactic:       season.Team_Tactic,
	tinst_bk_passing:      int,
	tinst_bk_pressing:     bool,
	tinst_bk_offside:      bool,
	tinst_bk_counter:      bool,
	tinst_bk_men_behind:   bool,
	tinst_bk_roles:        [5]int,
	// Penalty takers ordered list (staff_ids, up to 50)
	penalty_takers:        [50]i32,
	penalty_takers_n:      int,
	// Squad side filter & extra flags (Stage 2)
	squad_side_filter:     int,  // 0=All Sides, 1=Left, 2=Central, 3=Right
	squad_avail_filter:    int,  // 0=All, 1=Available Only, 2=Unavailable
	squad_inc_reserves:    bool,
	// Printout modal (Stage 2)
	printout_modal_open:   bool,
	printout_name_buf:     [48]u8,
	printout_name_len:     int,
	// Club Transfers / Next Match / Finances & Info (Stages 2-3)
	club_transfers_view:   int, // 0=Players In, 1=Players Out, 2=Loans In, 3=Loans Out
	next_match_offset:     int, // 0=next match, +1/+2... future matches
	finances_info_view:    int, // 0=General Info, 1=Stats, 2=Finances, 3=Income, 4=Expenditure
	// Training 1:1 (Stage 4)
	training_tab:          int, // 0=Overview, 1=No Training, 2=General, 3=Fitness, 4=Shooting, 5=Skill, 6=Tactics, 7=Gk
	training_filter_pos:   int, // 0=All, 1=GK, 2=DEF, 3=MID, 4=ATK
	training_filter_side:  int, // 0=All, 1=Left, 2=Central, 3=Right
	training_coaches_open: bool,
	training_coach_mask:   [12]u8, // bit 0..4: Fitness, Tactics, Shooting, Skills, Goalkeeping
	training_return_view:  View_Mode,
	training_player_sched: map[i32]u8, // staff_id -> schedule index (1=No Training, 2=General, ..., 7=Gk)
	// Fixtures Cancel & Friendly Arranger (Stage 5)
	fixtures_sel_friendly: int,
	arrange_kind:          int, // 0=Home Friendly, 1=Away Friendly, 2=Tour, 3=Tournament
	arrange_step:          int, // 0=Select Date(s)/Nation, 1=Choose Team / Dates, 2=Confirm
	arrange_page:          int,
	arrange_dates:         [4]date.CM_Date,
	arrange_date_n:        int,
	arrange_nation_name:   string,
	arrange_nation_tag:    string,
	arrange_team_tab:      int, // 0=Major Clubs, 1=League, 2=Non-League, 3=Other
	arrange_pick_club:     string,
	arrange_pick_div:      int,
	arrange_pick_team:     int,
	arrange_tour_modal:    bool,
	arrange_tour_name_buf: [32]u8,
	arrange_tour_name_len: int,
	arrange_tour_type:     int, // 0=League, 1=Cup
	arrange_tour_pts:      int, // 0=Three, 1=Two
	arrange_tour_sep:      int, // 0=Goal Diff, 1=Goals For, 2=Games Won
	arrange_tour_et:       int, // 0=None, 1=30 Mins, 2=Golden Goal
	arrange_tour_dec:      int, // 0=None, 1=Pens
	arrange_tour_teams:    int, // 0=Four, 1=Three
	// Division & Club History (Stage 6)
	league_subtab:         int, // 0=Table, 1=Results, 2=Fixtures, 3=Schedule, 4=Team Stats, 5=Player Stats, 6=Referee Stats
	league_team_stat_mode: int, // 0..15
	div_hist_tab:          int, // 0=Winners, 1=Records, 2=Attendances, 3=Results, 4=Sequences, 5=Teams, 6=Players
	div_hist_view:         int,
	club_hist_tab:         int, // 0=Competitions, 1=Landmarks, 2=Records, 3=Positions, 4=Attendances, 5=Results, 6=Sequences, 7=Players, 8=Transfers
	// Recording 2: World / Search / Competitions / Find / Global History
	search_return_view:    View_Mode,
	search_page:           int,
	search_scout_tab:      int, // 0=Short List, 1=Player Search, 2=Staff Search, 3..9=Scout #1..#7
	search_scout_region:   [7]int,
	fifa_rank_page:        int,
	intl_subtab:           int,
	intl_hist_tab:         int,
	euro_subtab:           int,
	euro_hist_tab:         int,
	nc_tab:                int, // 0=Nations, 1=Under-21s, 2=Major Clubs, 3=League, 4=Non-League, 5=Other
	nc_continent:          int, // 0=Africa, 1=Asia, 2=Europe, 3=North America, 4=Oceania, 5=South America
	nc_submenu_idx:        int,
	selected_nation_id:    i32,
	nat_squad_tab:         int,
	nat_squad_sort:        int,
	nat_squad_filter:      int,
	nat_switcher_ids:      [48]i32,
	// Player Profile tabs, squad switcher, Action ▼ flyout & sub-screens
	player_profile_tab:      int,
	player_switcher_gs:      [48]int,
	player_action_open:      bool,
	player_compare_sub_open: bool,
	player_action_anchor:    rl.Rectangle,
	player_subscreen:        Player_Action_Subscreen,
	player_meta:             map[i32]Player_Custom_Meta,
	p_act_asking_price:      i64,
	p_act_squad_status:      int,
	p_act_t_listed:          bool,
	p_act_l_listed:          bool,
	p_act_req_listed:        bool,
	p_act_contract_tab:      int,
	p_act_wage:              i64,
	p_act_sign_fee:          i64,
	p_act_years:             int,
	p_act_disc_action:       int,
	p_act_disc_reason:       int,
	p_act_staff_sel:         int,
	p_act_note_rem:          int,
	p_act_note_reason:       int,
	p_act_text_buf:          [64]u8,
	p_act_text_len:          int,
	find_tab:              int, // 0=Nation, 1=Club, 2=Non-Player, 3=Player
	find_page:             int,
	find_query_buf:        [32]u8,
	find_query_len:        int,
	find_typing:           bool,
	global_hist_tab:       int, // 0=Nations, 1=Competitions, 2=Leagues, 3=Clubs, 4=Players
	captain_slot:          int,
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
	pending_tactics_side:      int, // -1=none, 0=home, 1=away (queued until next stoppage in play!)
	pending_tactics_since_min: int,
	match_speed_popup:         bool,
	match_highlight_pause:     f32,
	squad_pick_slot:           int,
	// Pre-match team selection state (legacy fallback)
	has_pre_match:      bool,
	pre_match_fixture:  int,
	pre_match_squad:    season.Live_Squad,
	pre_match_pick:     int, // -1=none, 0..10=starter, 11..15=bench
	// Live match UI state
	has_live_match:        bool,
	live_match_div:        int,
	has_guest_match_world: bool,
	guest_match_world:     season.Season_World,
	live_match:            season.Live_Match_State,
	last_sfx_ev_count:  int,
	match_playing:      bool,
	match_speed_idx:    int,
	match_accum:        f32,
	sub_out_slot:         int,
	tactic_drag_slot:     int, // -1=none, 0..10=starter, 11..19=bench, 20=unselected squad player
	tactic_drag_player_g: int, // global player index when tactic_drag_slot == 20
	tactic_drag_start:    rl.Vector2,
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
		if ch >= 32 && ch != 127 && (ch <= 0x017F || ch == 0x2013 || ch == 0x2014) {
			enc, n := utf8.encode_rune(ch)
			if n > 0 && cur_len^ + n <= len(buf) {
				copy(buf[cur_len^:cur_len^ + n], enc[:n])
				cur_len^ += n
			}
		}
	}
	if (rl.IsKeyPressed(.BACKSPACE) || rl.IsKeyPressedRepeat(.BACKSPACE)) && cur_len^ > 0 {
		// Delete one full UTF-8 codepoint
		cur_len^ -= 1
		for cur_len^ > 0 && (buf[cur_len^] & 0xC0) == 0x80 {
			cur_len^ -= 1
		}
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
		app.player_action_open = false
		app.player_compare_sub_open = false
		app.player_subscreen = .None
		app.search_typing = false
		app.tactic_drag_slot = -1
		app.tactic_drag_player_g = -1
		app.tactic_team_inst_open = false
		app.training_coaches_open = false
		if next == .Tactics && app.prev_view != .Penalty_Takers {
			app.tactic_return_view = app.prev_view
			app.tactic_session_active = true
			app.tactic_bk_xi = app.custom_xi
			app.tactic_bk_tactic = app.user_tactic
			app.tactic_bk_captain = app.captain_slot
			app.tactic_bk_pct_idx = app.selected_pct_idx
			app.tactic_bk_passing = app.tactic_passing
			app.tactic_bk_pressing = app.tactic_pressing
			app.tactic_bk_offside = app.tactic_offside
			app.tactic_bk_counter = app.tactic_counter
			app.tactic_bk_men_behind = app.tactic_men_behind
			app.tactic_bk_roles = app.tactic_roles
			app.tactic_bk_player_inst = app.tactic_player_inst
		}
		if next == .Training {
			app.training_return_view = app.prev_view
		}
		if next == .Transfers {
			app.search_return_view = app.prev_view
		}
		app.find_typing = false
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
	for i in 0..<db.nation_count(database) {
		if n, ok := db.nation_at(database, i); ok {
			nat_names[n.id] = n.name
		}
	}
	comp_nat := make(map[i32]i32, 512, context.temp_allocator)
	for i in 0..<db.club_comp_count(database) {
		if cc, ok := db.club_comp_at(database, i); ok {
			comp_nat[cc.id] = cc.nation_id
		}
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

fmt_season_label :: proc(start_year: u16) -> string {
	sy := start_year > 0 ? start_year : sim_db.DEFAULT_START_YEAR
	return fmt.tprintf("%d/%02d", sy, (int(sy) + 1) % 100)
}

nation_start_date :: proc(name: string, start_year: u16 = sim_db.DEFAULT_START_YEAR) -> (pre_start: date.CM_Date, league_start: date.CM_Date, label: string) {
	sy := start_year > 0 ? start_year : sim_db.DEFAULT_START_YEAR
	switch name {
	case "Brazil", "Argentina", "Australia", "Colombia":
		pre_start, _ = date.from_ymd(sy, 1, 14)
		league_start, _ = date.from_ymd(sy, 2, 18)
		return pre_start, league_start, fmt.tprintf("January %d", sy)
	case "Japan", "South Korea", "China PR":
		pre_start, _ = date.from_ymd(sy, 2, 10)
		league_start, _ = date.from_ymd(sy, 3, 17)
		return pre_start, league_start, fmt.tprintf("February %d", sy)
	case "Norway", "Sweden", "Finland", "Russia", "Ireland", "USA":
		pre_start, _ = date.from_ymd(sy, 3, 10)
		league_start, _ = date.from_ymd(sy, 4, 14)
		return pre_start, league_start, fmt.tprintf("March %d", sy)
	}
	// Authentic CM 01/02 England / Europe: Game begins mid-July (pre-season), League kicks off mid-August!
	pre_start, _ = date.from_ymd(sy, 7, 14)
	league_start, _ = date.from_ymd(sy, 8, 18)
	return pre_start, league_start, fmt.tprintf("July %d", sy)
}

init_preseason_friendlies :: proc(app: ^App_State) {
	clear(&app.friendlies)
	destroy_guest_match_world(app)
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
	if pl.gk >= 15 {return strings.clone("GK")}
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
	case .Table, .Fixtures, .League_Stats, .Matchday_Fixtures, .Matchday_Results, .Nations_Clubs, .Manager_History, .Manager_Stats, .Job_Information, .Compare_Players, .Selected_Leagues, .Staff_Profile, .Friendly_Arrange, .Division_Awards, .FIFA_Rankings, .Find_Browser: return .Default2
	case .Inbox, .Finances, .Manager_Profile, .Board_Confidence, .Board_Request, .FA_Request, .Confirm_Action, .Go_On_Holiday: return .Board
	case .Squad, .Player_Profile, .Club_Info, .Pre_Match, .Next_Match, .Pre_Match_Confirm, .National_Squad, .Penalty_Takers, .Club_Transfers, .Past_Meetings, .No_Recent_Matches, .Club_History: return .Team
	case .Tactics, .Training:                   return .Training
	case .Transfers, .Transfers_History:        return .Transfer
	case .Cup, .Europe, .Intl_Tournament, .Division_History, .Global_History: return .Trophy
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

live_match_world :: proc(app: ^App_State) -> ^season.Season_World {
	if app.has_guest_match_world {
		return &app.guest_match_world
	}
	return &app.mw.divisions[app.live_match_div]
}

destroy_guest_match_world :: proc(app: ^App_State) {
	if app.has_guest_match_world {
		season.destroy_world(&app.guest_match_world)
		app.has_guest_match_world = false
	}
}

format_event_line :: proc(app: ^App_State, ev: season.Match_Event) -> (text: string, col: rl.Color, is_goal: bool) {
	col = rl.Color{240, 242, 248, 255}
	w := live_match_world(app)
	club := ""
	if ev.side == 0 {
		club = season.ctx_home(&app.live_match.ctx)
		if len(club) == 0 && app.live_match.home_idx >= 0 && app.live_match.home_idx < len(w.teams) {
			club = w.teams[app.live_match.home_idx].name
		}
	} else if ev.side == 1 {
		club = season.ctx_away(&app.live_match.ctx)
		if len(club) == 0 && app.live_match.away_idx >= 0 && app.live_match.away_idx < len(w.teams) {
			club = w.teams[app.live_match.away_idx].name
		}
	}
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
	// CEX5: player_meta, detailed tactics, multi-nation division flags, exact loans & intl duty
	ex.has_cex5 = true
	clear(&ex.player_meta)
	for sid, pm in app.player_meta {
		append(&ex.player_meta, season.Saved_Player_Meta{
			staff_id        = sid,
			nickname        = season.set_fstr64(pm.nickname),
			asking_price    = pm.asking_price,
			squad_status    = i32(pm.squad_status),
			transfer_listed = pm.transfer_listed,
			loan_listed     = pm.loan_listed,
			listed_by_req   = pm.listed_by_req,
		})
	}
	ex.tactic_men_behind = app.tactic_men_behind
	ex.tactic_roles = app.tactic_roles
	ex.tactic_player_inst = app.tactic_player_inst
	ex.bg_div_flags = app.bg_div_flags
	ex.div_nation_idx = app.div_nation_idx
	ex.div_tier_idx = app.div_tier_idx
	ex.intl_window_key = app.intl_state.active_window_key
	clear(&ex.loans_out)
	for sid, ln in app.player_setup.loans_out {
		append(&ex.loans_out, season.Saved_Loan_Entry{
			staff_id = sid,
			to_club  = ln.to_club,
			end_date = ln.end_date,
			active   = ln.active,
		})
	}
	clear(&ex.intl_duty)
	for sid, id in app.intl_state.duty {
		append(&ex.intl_duty, season.Saved_Intl_Duty_Entry{
			staff_id    = sid,
			nation_name = id.nation_name,
			event_name  = id.event_name,
			return_date = id.return_date,
			active      = id.active,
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

	// If save recorded a specific database ID/fingerprint, auto-switch if installed or warn.
	cur_meta := sim_db.meta(app.db_handle)
	saved_db_id := season.world_db_id(&app.mw)
	if app.mw.db_fingerprint != 0 && app.mw.db_fingerprint != cur_meta.fingerprint {
		if idx, found := sim_db.find_catalog_entry(&app.db_catalog, saved_db_id); found && idx != app.active_db_idx {
			_ = switch_active_database(app, idx, persist = false)
		}
	}
	app.selected_start_year = season.world_start_year(&app.mw)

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
	destroy_guest_match_world(app)
	clear(&app.shortlist)
	for _, pm in app.player_meta {
		if len(pm.nickname) > 0 {delete(pm.nickname)}
	}
	clear(&app.player_meta)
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
		// CEX5: restore player_meta, detailed tactics, multi-nation division flags, exact loans & intl duty
		if ex.has_cex5 {
			for &pm in ex.player_meta {
				nk := season.fstr64(&pm.nickname)
				app.player_meta[pm.staff_id] = Player_Custom_Meta{
					nickname        = len(nk) > 0 ? strings.clone(nk) : "",
					asking_price    = pm.asking_price,
					squad_status    = int(pm.squad_status),
					transfer_listed = pm.transfer_listed,
					loan_listed     = pm.loan_listed,
					listed_by_req   = pm.listed_by_req,
				}
			}
			app.tactic_men_behind = ex.tactic_men_behind
			app.tactic_roles = ex.tactic_roles
			app.tactic_player_inst = ex.tactic_player_inst
			app.bg_div_flags = ex.bg_div_flags
			app.div_nation_idx = ex.div_nation_idx
			app.div_tier_idx = ex.div_tier_idx
			clear(&app.player_setup.loans_out)
			for &ln in ex.loans_out {
				app.player_setup.loans_out[ln.staff_id] = season.Loan_Status{
					to_club  = ln.to_club,
					end_date = ln.end_date,
					active   = ln.active,
				}
			}
			app.intl_state.active_window_key = ex.intl_window_key
			clear(&app.intl_state.duty)
			for &id in ex.intl_duty {
				app.intl_state.duty[id.staff_id] = season.Intl_Duty_Status{
					nation_name = id.nation_name,
					event_name  = id.event_name,
					return_date = id.return_date,
					active      = id.active,
				}
			}
		} else {
			app.tactic_men_behind = false
			app.tactic_roles = {-1, -1, -1, -1, -1}
			app.tactic_player_inst = {}
			app.bg_div_flags = {}
			for i in 0..<season.MAX_DIVISIONS {app.div_nation_idx[i] = -1}
			app.div_tier_idx = {}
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
	app.pending_tactics_side = -1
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
		next_year := u16(int(season.world_start_year(&app.mw)) + app.mw.season_num)
		next_start, _ := date.from_ymd(next_year, 8, 17)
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
	for _, pm in app.player_meta {
		if len(pm.nickname) > 0 {delete(pm.nickname)}
	}
	clear(&app.player_meta)

	// Add authentic CM 01/02 Day-1 news items (matching CrossOver Screen 2!)
	today := app.mw.divisions[app.mw.managed_div].today
	mgr := manager_full_name(app)
	exp_txt := season.board_expectation_name(app.mw.board.expectation)
	season_lbl := fmt_season_label(season.world_start_year(&app.mw))
	append(&app.mw.inbox, season.News_Item{
		item_date = today,
		kind      = .Welcome,
		read      = false,
		title     = fmt.aprintf("%s appoint %s as manager", chosen.name, mgr),
		body      = fmt.aprintf("%s have announced the appointment of %s as their new manager ahead of the %s season.", chosen.name, mgr, season_lbl),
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
		title     = fmt.aprintf("%s %s fixture list decided", season_lbl, chosen_div.competition_name),
		body      = fmt.aprintf("The fixtures for the %s %s season have been announced (%d league matches scheduled).", season_lbl, chosen_div.competition_name, len(chosen_div.fixtures)),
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
	// Select the oldest Day-1 message ("Welcome to <Club>!") and keep it scrolled into view.
	app.selected_news_idx = 0
	switch_view(app, .Inbox)
	if len(app.mw.inbox) > 6 {
		app.list_scroll = len(app.mw.inbox) - 6
	}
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
	destroy_guest_match_world(app)

	sim_db.destroy(&app.db_handle)
	app.database = {}
	sim_db.destroy_catalog(&app.db_catalog)
	app.active_db_idx = 0
	delete(app.active_db_id)
	app.active_db_id = ""
	destroy_media(&app.media)
	app.media = init_media_fallback()
	app.media.ui_style = len(screenshot_dir) > 0 ? .Classic : .Modern

	delete(app.game_root)
	app.game_root = ""
	delete(app.data_dir)
	app.data_dir = ""
	app.assets_loaded = false
}

// Hot-swap the active player database from app.db_catalog without reloading shared UI/audio assets.
switch_active_database :: proc(app: ^App_State, catalog_idx: int, persist := true) -> bool {
	if catalog_idx < 0 || catalog_idx >= len(app.db_catalog.entries) {return false}
	entry := app.db_catalog.entries[catalog_idx]
	new_handle, ok := db.open_cm0102_database(entry.root_path, entry)
	if !ok {return false}
	raw_ptr, uok := db.unwrap_cm0102(new_handle)
	if !uok {
		sim_db.destroy(&new_handle)
		return false
	}

	// Tear down previous DB-derived caches safely
	for _, v in app.surname_map {delete(v)}
	delete(app.surname_map)
	delete(app.pos_map)
	delete(app.shirt_num_map)
	season.destroy_international_state(&app.intl_state)
	delete(app.playable_leagues)
	for pn in app.playable_nations {delete(pn.comp_ids)}
	delete(app.playable_nations)
	delete(app.all_nations)
	delete(app.nation_modes)

	sim_db.destroy(&app.db_handle)
	app.db_handle = new_handle
	app.database = raw_ptr^
	app.active_db_idx = catalog_idx
	delete(app.active_db_id)
	app.active_db_id = strings.clone(entry.id)
	delete(app.data_dir)
	app.data_dir = strings.clone(entry.root_path)
	meta := sim_db.meta(app.db_handle)
	app.selected_start_year = meta.start_year

	app.pos_map, app.surname_map, app.shirt_num_map = build_pos_map(&app.database)
	season.init_international_state(&app.intl_state, &app.database)
	app.playable_leagues = season.list_playable_leagues(&app.database)
	app.playable_nations = build_playable_nations(&app.database, app.playable_leagues)
	app.all_nations = load_all_nations(&app.database)
	app.nation_modes = make([]League_Pick_Mode, len(app.playable_nations))
	app.selected_nation_i = 0
	app.start_date_nation_i = 0
	for pn, ni in app.playable_nations {
		if pn.name == "England" {
			app.selected_nation_i = ni
			app.start_date_nation_i = ni
			break
		}
	}
	if persist && len(app.game_root) > 0 {
		_ = save_app_config(App_Config{
			game_root    = app.game_root,
			ui_style     = ui_style_config_str(app.media.ui_style),
			active_db_id = app.active_db_id,
		})
	}
	return true
}

load_game_assets :: proc(app: ^App_State, game_root: string, explicit_tbl: string = "") -> bool {
	norm_root := normalize_game_root(game_root, context.temp_allocator)
	data_dir, has_data := find_child_path(norm_root, "Data", context.temp_allocator)
	if !has_data {return false}

	// Discover available databases (base game Data/ + user databases/ folder)
	dbs_dir := app_databases_dir(context.temp_allocator)
	extra_roots := [1]string{dbs_dir}
	catalog := sim_db.discover_databases(data_dir, extra_roots[:])
	if len(catalog.entries) == 0 {
		sim_db.destroy_catalog(&catalog)
		return false
	}

	// Pick configured active_db_id if present, otherwise default (index 0)
	pick_idx := 0
	if cfg, cfg_ok := load_app_config(context.temp_allocator); cfg_ok && len(cfg.active_db_id) > 0 {
		if idx, found := sim_db.find_catalog_entry(&catalog, cfg.active_db_id); found {
			pick_idx = idx
		}
	}
	picked := catalog.entries[pick_idx]

	// Probe database before tearing down existing assets so a bad folder never breaks a live session.
	new_handle, db_ok := db.open_cm0102_database(picked.root_path, picked)
	if !db_ok {
		// Fall back to default database if custom DB failed to load
		if pick_idx != 0 {
			pick_idx = 0
			picked = catalog.entries[0]
			new_handle, db_ok = db.open_cm0102_database(picked.root_path, picked)
		}
		if !db_ok {
			sim_db.destroy_catalog(&catalog)
			return false
		}
	}
	raw_ptr, uok := db.unwrap_cm0102(new_handle)
	if !uok {
		sim_db.destroy(&new_handle)
		sim_db.destroy_catalog(&catalog)
		return false
	}

	// Safe to unload previous assets now.
	unload_game_assets(app)

	app.game_root = strings.clone(norm_root)
	app.data_dir = strings.clone(picked.root_path)
	app.db_catalog = catalog
	app.db_handle = new_handle
	app.database = raw_ptr^
	app.active_db_idx = pick_idx
	app.active_db_id = strings.clone(picked.id)
	cur_meta := sim_db.meta(app.db_handle)
	app.selected_start_year = cur_meta.start_year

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
	app.mgr_nat_idx = -1
	app.fixtures_my_only = true

	pre_start, league_start, _ := nation_start_date("England", app.selected_start_year)
	mw_ok: bool
	app.mw, mw_ok = season.init_english_pyramid_world(&app.database, league_start, 20010818, 7023)
	if !mw_ok {
		app.assets_loaded = true
		unload_game_assets(app)
		return false
	}
	season.set_world_db_meta(&app.mw, app.selected_start_year, cur_meta.id, cur_meta.fingerprint)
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
		selected_nation_id   = -1,
		mgr_nat_idx          = -1,
		opt_flash_goals      = true,
		opt_confirm_exit     = true,
		opt_save_comp        = true,
		opt_save_safe        = true,
		opt_print_to_idx     = 1, // File (exact CM 01/02 default!)
		match_speed_idx      = 2, // 0=Very Slow, 1=Slow, 2=Normal, 3=Fast, 4=Very Fast
		sub_out_slot         = -1,
		tactic_drag_slot     = -1,
		tactic_drag_player_g = -1,
		match_show_pitch     = false, // Authentic CM 01/02 commentary bar default (Key P toggles 2D Pitch on key highlights)
		in_match_tactics_side = -1,
		pending_tactics_side  = -1,
		squad_pick_slot      = -1,
		squad_view_mode       = 2, // Position(s) default
		squad_sort_mode       = 1, // Position(s) default
		captain_slot          = -1, // Triggers authentic Please Confirm captain warning if unset!
		tactic_swap_slot      = -1,
		tactic_roles          = {-1, -1, -1, -1, -1},
		tactic_ball_zone      = 5,
		tactic_return_view    = .Squad,
		training_return_view  = .Squad,
		search_return_view    = .Squad,
		search_scout_tab      = 1, // Player Search default
		nc_continent          = 2, // Europe default
		nc_submenu_idx        = -1,
		fixtures_sel_friendly = -1,
		arrange_pick_div      = -1,
		arrange_pick_team     = -1,
		training_coach_mask   = {0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F},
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

	// Classic 4:3 CM 01/02 proportions (1024x768 = 1.28x of original 800x600), resizable + crisp HiDPI!
	when IS_WASM {
		rl.SetConfigFlags({.WINDOW_RESIZABLE})
	} else {
		rl.SetConfigFlags({.WINDOW_RESIZABLE, .WINDOW_HIGHDPI})
	}
	rl.InitWindow(1024, 768, "Championship Manager 01/02")
	rl.SetExitKey(.KEY_NULL)
	rl.SetTargetFPS(60)

	app.media = init_media_fallback()
	app.media.ui_style = len(screenshot_dir) > 0 ? .Classic : .Modern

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
		if cfg_exists {
			if st, ok := parse_ui_style(cfg.ui_style); ok {
				app.media.ui_style = st
			}
		}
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
	delete(app.training_player_sched)
	destroy_game_files_report(&app.data_report)
	delete(app.data_setup_error)
}

end_app_drawing :: proc(web_hidpi: bool) {
	when IS_WASM {
		if web_hidpi {rl.EndMode2D()}
	}
	rl.EndDrawing()
}

capture_screenshot_if_ready :: proc(filename: string) {
	if len(screenshot_dir) == 0 {return}
	shot_warmup += 1
	if shot_warmup >= 2 {
		rl.TakeScreenshot(strings.clone_to_cstring(fmt.tprintf("%s/%s", screenshot_dir, filename), context.temp_allocator))
		shot_step += 1
		shot_warmup = 0
	}
}

step_screenshot_audit_pre :: proc(app: ^App_State) {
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
			start_career_with_selected(app)
			app.selected_div = app.mw.managed_div
			app.selected_team = app.mw.managed_team
			switch_view(app, .Squad, false)
		case 5:
			// Player Profile with real 70-byte attributes
			mw_d := managed_world(app)
			for pr, g in mw_d.profiles {
				if !pr.retired && pr.team_idx == app.mw.managed_team {
					app.selected_player_g = g; break
				}
			}
			switch_view(app, .Player_Profile, false)
		case 6:
			switch_view(app, .Tactics, false)
		case 7:
			switch_view(app, .Finances, false)
		case 8:
			switch_view(app, .Club_Info, false)
		case 9:
			switch_view(app, .Manager_Profile, false)
		case:
			app.should_quit = true
		}
	}
}

step_live_match_frame :: proc(app: ^App_State, dt: f32) {
	if app.has_live_match && app.match_playing &&
	   (app.live_match.phase == .First_Half || app.live_match.phase == .Second_Half) {
		if app.match_highlight_pause > 0 {
			app.match_highlight_pause = max(0, app.match_highlight_pause - dt)
		} else {
			speeds := [5]f32{2.00, 1.45, 1.00, 0.60, 0.35}
			app.match_accum += dt
			step_dt := speeds[clamp(app.match_speed_idx, 0, 4)]
			lw := live_match_world(app)
			if app.match_accum >= step_dt {
				app.match_accum -= step_dt
				ev_before := len(app.live_match.events)
				if !season.step_live_match_minute(lw, &app.live_match, app.random_table) {
					app.match_playing = false
				} else {
					// Brief highlight pause on Goals, Red Cards, and Saves so commentary is readable!
					stoppage_in_play := false
					for ei in ev_before..<len(app.live_match.events) {
						ek := app.live_match.events[ei].kind
						if ek == .Goal || ek == .Red_Card {
							app.match_highlight_pause = 1.25
						} else if ek == .Shot_Saved || ek == .Yellow_Card || ek == .Injury {
							app.match_highlight_pause = max(app.match_highlight_pause, 0.65)
						}
						if ek == .Goal || ek == .Shot_Wide || ek == .Shot_Saved || ek == .Corner ||
						   ek == .Free_Kick || ek == .Throw_In || ek == .Foul || ek == .Offside ||
						   ek == .Yellow_Card || ek == .Red_Card || ek == .Injury ||
						   ek == .Half_Time || ek == .Full_Time {
							stoppage_in_play = true
						}
					}
					if app.live_match.phase == .Half_Time || app.live_match.phase == .Full_Time {
						app.match_playing = false
						stoppage_in_play = true
					}
					// Authentic CM 01/02 delayed in-match tactics: open on next break in play (or after 2 mins)
					if app.pending_tactics_side >= 0 && (stoppage_in_play || app.live_match.minute - app.pending_tactics_since_min >= 2) {
						app.match_playing = false
						app.in_match_tactics_side = app.pending_tactics_side
						app.pending_tactics_side = -1
						app.sub_out_slot = -1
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
}

draw_contextual_bottom_bar :: proc(app: ^App_State, cx, cw, bot_bar_y, bot_bar_h: f32, can_back: bool) {
	//   - Match Day (main): Stadium / Live Commentary ticker bar (drawn inside draw_match_day_view!)
	//   - In-Match Tactics: Cancel | Ok (returns to Match Day in Paused state, exact CrossOver!)
	//   - Tactics:          Cancel | Ok (Cancel restores snapshot, Ok commits and returns!)
	//   - Please Confirm:   No | Yes (Yes launches Match Day!)
	//   - All other views:  Back | Next (Next disabled unless contextual, Continue Game is on sidebar!)
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None && !app.tactic_team_inst_open && !app.training_coaches_open && !app.printout_modal_open && !app.arrange_tour_modal
	if app.view == .Match_Day && app.in_match_tactics_side >= 0 {
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Cancel", true) && modal_ok {
			app.in_match_tactics_side = -1
app.pending_tactics_side = -1
			app.sub_out_slot = -1
			app.tactic_drag_slot = -1
		}
		if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Ok", true) && modal_ok {
			app.in_match_tactics_side = -1
app.pending_tactics_side = -1
			app.sub_out_slot = -1
			app.tactic_drag_slot = -1
			app.live_match.auto_pause_reason = ""
			// Exact CM 01/02 behavior: match remains PAUSED until user clicks Resume Match!
			app.match_playing = false
		}
	} else if app.view == .Tactics {
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Cancel", true) && modal_ok {
			if app.tactic_session_active {
				app.custom_xi = app.tactic_bk_xi
				app.user_tactic = app.tactic_bk_tactic
				app.captain_slot = app.tactic_bk_captain
				app.selected_pct_idx = app.tactic_bk_pct_idx
				app.tactic_passing = app.tactic_bk_passing
				app.tactic_pressing = app.tactic_bk_pressing
				app.tactic_offside = app.tactic_bk_offside
				app.tactic_counter = app.tactic_bk_counter
				app.tactic_men_behind = app.tactic_bk_men_behind
				app.tactic_roles = app.tactic_bk_roles
				app.tactic_player_inst = app.tactic_bk_player_inst
				app.tactic_session_active = false
			}
			ret := app.tactic_return_view
			if ret == .Tactics || ret == .Main_Menu {ret = .Squad}
			switch_view(app, ret, false)
		}
		if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Ok", true) && modal_ok {
			app.tactic_session_active = false
			ret := app.tactic_return_view
			if ret == .Tactics || ret == .Main_Menu {ret = .Squad}
			switch_view(app, ret, false)
		}
	} else if app.view == .Transfers {
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Cancel", true) && modal_ok {
			ret := app.search_return_view
			if ret == .Transfers || ret == .Main_Menu {ret = .Squad}
			switch_view(app, ret, false)
		}
		if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Ok", true) && modal_ok {
			ret := app.search_return_view
			if ret == .Transfers || ret == .Main_Menu {ret = .Squad}
			switch_view(app, ret, false)
		}
	} else if app.view == .Training {
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Cancel", true) && modal_ok {
			ret := app.training_return_view
			if ret == .Training || ret == .Main_Menu {ret = .Squad}
			switch_view(app, ret, false)
		}
		if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Ok", true) && modal_ok {
			ret := app.training_return_view
			if ret == .Training || ret == .Main_Menu {ret = .Squad}
			switch_view(app, ret, false)
		}
	} else if app.view == .Friendly_Arrange {
		if app.arrange_kind <= 1 && app.arrange_step == 2 {
			if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "No", true) && modal_ok {
				app.arrange_step = 1
			}
			if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Yes", true) && modal_ok {
				if app.arrange_date_n > 0 {
					insert_friendly_sorted(app, Preseason_Friendly{
						match_date = app.arrange_dates[0],
						opponent   = fmt.aprintf("%s ?", app.arrange_pick_club),
						nation_tag = "",
						is_home    = app.arrange_kind == 0,
					})
					set_status(app, fmt.tprintf("Invited %s for a friendly match!", app.arrange_pick_club))
				}
				switch_view(app, .Fixtures)
			}
		} else {
			left_lbl := app.arrange_step > 0 ? "Back" : "Cancel"
			if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, left_lbl, true) && modal_ok {
				if app.arrange_step > 0 {app.arrange_step -= 1} else {switch_view(app, .Fixtures)}
			}
			can_next := (app.arrange_kind <= 1 && app.arrange_step == 0 && app.arrange_date_n > 0) ||
			            (app.arrange_kind == 2 && app.arrange_step == 1 && app.arrange_date_n > 0) ||
			            (app.arrange_kind == 3 && app.arrange_date_n > 0)
			if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Next", can_next) && modal_ok && can_next {
				if app.arrange_kind <= 1 {
					app.arrange_step = 1
					app.list_scroll = 0
				} else if app.arrange_kind == 2 {
					for di in 0..<app.arrange_date_n {
						insert_friendly_sorted(app, Preseason_Friendly{
							match_date = app.arrange_dates[di],
							opponent   = "Tba",
							nation_tag = app.arrange_nation_tag,
							is_home    = false,
						})
					}
					set_status(app, fmt.tprintf("Arranged %d-match Tour of %s!", app.arrange_date_n, app.arrange_nation_name))
					switch_view(app, .Fixtures)
				} else if app.arrange_kind == 3 {
					t_nm := string(app.arrange_tour_name_buf[:app.arrange_tour_name_len])
					for di in 0..<app.arrange_date_n {
						insert_friendly_sorted(app, Preseason_Friendly{
							match_date = app.arrange_dates[di],
							opponent   = len(t_nm) > 0 ? strings.clone(t_nm) : "CM Cup",
							nation_tag = "",
							is_home    = true,
						})
					}
					set_status(app, fmt.tprintf("Arranged friendly tournament '%s'!", t_nm))
					switch_view(app, .Fixtures)
				}
			}
		}
	} else if app.view == .No_Recent_Matches {
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw, bot_bar_h}, "Ok", true) && modal_ok {
			if e, ok := nav_go_back(&app.nav); ok {apply_nav_entry(app, e)} else {switch_view(app, .Squad)}
		}
	} else if app.view == .Pre_Match_Confirm {
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "No", true) && modal_ok {
			app.pending.stage = .Squad_Selection
			switch_view(app, .Squad)
		}
		can_yes := app.pending.validation.can_proceed
		if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Yes", can_yes) && modal_ok && can_yes {
			if app.captain_slot < 0 {
				app.captain_slot = app.pending.validation.auto_captain_slot
			}
			_ = launch_confirmed_match(app)
		}
	} else if app.view != .Match_Day && app.view != .Confirm_Action && app.view != .Board_Request && app.view != .FA_Request && app.view != .Go_On_Holiday && !(app.view == .Player_Profile && app.player_subscreen != .None) && !(app.view == .Compare_Players && (!app.compare_slots[0].valid || !app.compare_slots[1].valid)) {
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Back", can_back) && modal_ok {
			if e, ok := nav_go_back(&app.nav); ok {apply_nav_entry(app, e)}
		}
		can_fwd := nav_can_forward(&app.nav)
		if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Next", can_fwd) && modal_ok && can_fwd {
			if e, ok := nav_go_forward(&app.nav); ok {apply_nav_entry(app, e)}
		}
	}

}

handle_active_dropdown :: proc(app: ^App_State, W, H: f32) {
	if dd_id, dd_i := draw_active_dropdown(&app.media, &app.dropdown, W, H); dd_id != .None {
		switch dd_id {
		case .Inbox_Filter:
			app.inbox_tab = dd_i; app.list_scroll = 0
		case .Squad_View:
			switch dd_i {
			case 0: app.squad_view_mode = 2 // Traditional / Position(s)
			case 1: app.squad_view_mode = 1 // Contract
			case 2: app.squad_view_mode = 0 // Selection
			case 3, 4, 5, 6: app.squad_view_mode = 3 // Stats / More Stats / Attributes / Other
			case 8: switch_view(app, .Penalty_Takers)
			}
		case .Squad_Sort:
			if dd_i != 13 {app.squad_sort_mode = dd_i; app.list_scroll = 0}
		case .Squad_Filter:
			if dd_i >= 0 && dd_i <= 4 {app.squad_filter_mode = dd_i; app.list_scroll = 0}
			else if dd_i >= 6 && dd_i <= 9 {app.squad_side_filter = dd_i - 6; app.list_scroll = 0}
			else if dd_i == 11 {app.squad_avail_filter = app.squad_avail_filter == 1 ? 0 : 1; app.list_scroll = 0}
			else if dd_i == 12 {app.squad_avail_filter = app.squad_avail_filter == 2 ? 0 : 2; app.list_scroll = 0}
			else if dd_i == 14 {app.squad_inc_reserves = !app.squad_inc_reserves; app.list_scroll = 0}
		case .Club_Transfers_View:
			app.club_transfers_view = dd_i; app.list_scroll = 0
		case .Finances_Info_View:
			app.finances_info_view = dd_i; app.list_scroll = 0
		case .Tactics_Pct, .Tactics_View, .Tactics_Edit:
			handle_tactics_dropdown(app, dd_id, dd_i)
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
						set_status(app, fmt.tprintf("Selected %s as Compare Player 1.", player_name(app, pr.staff_id)))
					} else {
						app.compare_slots[1] = Compare_Slot{valid = true, div_idx = app.selected_div, player_g = app.selected_player_g, staff_id = pr.staff_id}
						set_status(app, fmt.tprintf("Selected %s as Compare Player 2.", player_name(app, pr.staff_id)))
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
							set_status(app, fmt.tprintf("Renewed contract for %s!", player_name(app, pr.staff_id)))
						}
					}
				}
			}
		case .Club_Quick_Action:
			switch dd_i {
			case 0: switch_view(app, .Club_Info)
			case 1: switch_view(app, .Finances)
			case 2: switch_view(app, .Tactics)
			case 3: switch_view(app, .Training)
			}
		case .Fixtures_Arrange:
			start_friendly_arrange(app, dd_i)
		case .League_Team_Stats_View:
			app.league_team_stat_mode = dd_i; app.list_scroll = 0
		case .League_Hist_View:
			app.div_hist_view = dd_i; app.list_scroll = 0
		case .Training_Filter:
			if dd_i >= 0 && dd_i <= 4 {app.training_filter_pos = dd_i; app.list_scroll = 0}
			else if dd_i >= 6 && dd_i <= 9 {app.training_filter_side = dd_i - 6; app.list_scroll = 0}
		case .Banner_Print:
			open_printout_modal(app, "squad_report.txt")
		case .NC_Continent:
			app.nc_continent = clamp(dd_i, 0, 5)
			app.list_scroll = 0
		case .Nation_Switcher:
			if dd_i >= 0 && dd_i < len(app.nat_switcher_ids) {
				app.selected_nation_id = app.nat_switcher_ids[dd_i]
				app.list_scroll = 0
			}
		case .Comp_Switcher:
			app.intl_tourn_kind = clamp(dd_i, 0, 7)
			app.intl_subtab = 0
		case .Nat_Squad_Sort:
			app.nat_squad_sort = dd_i
		case .Nat_Squad_Filter:
			app.nat_squad_filter = dd_i
		case .Player_Switcher:
			if dd_i >= 0 && dd_i < len(app.player_switcher_gs) {
				app.selected_player_g = app.player_switcher_gs[dd_i]
				app.player_action_open = false
				app.player_subscreen = .None
			}
		case .Nat_Squad_View, .Player_History_View, .Hof_View, .Hof_File, .Fixtures_Div, .Training_Schedule, .Training_View, .Past_Meetings_View, .Past_Meetings_Filter, .None:
		}
	}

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
		W, H := ui_screen_size()
		web_dpr := ui_web_dpr()
		th := current_theme(&app.media)

		// Automated visual-audit screenshot sequence (--screenshot-dir)
		step_screenshot_audit_pre(&app)
		step_live_match_frame(&app, dt)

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
		if !app.confirm_quit && !typing_name && rl.IsKeyPressed(.U) {toggle_ui_style(&app)}

		wheel := rl.GetMouseWheelMove()
		if wheel != 0 && !app.confirm_quit {
			app.list_scroll = max(0, app.list_scroll - int(wheel * 2))
		}

		// Classic CM 01/02 (114px) vs Classic HD Remastered (148px) vs Modern Carbon Gold (216px + 48px top bar)
		modern_career := is_modern_ui(&app.media) && in_career && app.view != .Match_Day
		sb_w: f32 = modern_career ? 216 : (is_classic_hd_ui(&app.media) ? 148 : 114)
		pad: f32 = 12
		banner_r := modern_career ? rl.Rectangle{sb_w + pad, 56, W - sb_w - pad * 2, 46} : rl.Rectangle{sb_w + pad, 10, W - sb_w - pad * 2, 60}
		tab_y: f32 = modern_career ? 110 : 78
		tab_h: f32 = modern_career ? 30 : 34
		bot_bar_h: f32 = 34
		bot_bar_y := H - bot_bar_h - 8

		rl.BeginDrawing()
		web_hidpi_active := false
		when IS_WASM {
			if web_dpr > 1.001 {
				rl.BeginMode2D(rl.Camera2D{zoom = web_dpr})
				web_hidpi_active = true
			}
		}

		// =========================================================================
		// 0. ORIGINAL GAME FILES SETUP / LOCATION SCREEN
		// =========================================================================
		if app.view == .Game_Data_Setup {
			draw_game_data_setup_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h)
			draw_quit_confirm_modal(&app, W, H)
			end_app_drawing(web_hidpi_active)
			continue
		}

		// =========================================================================
		// =========================================================================
		// 1. SETUP / MENU SCREENS (extracted to views_menu.odin & views_new_game.odin)
		// =========================================================================
		if app.view == .Main_Menu {
			if is_modern_ui(&app.media) {
				draw_modern_main_menu(&app, W, H, do_load)
			} else {
				draw_main_menu_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h, do_load)
			}
			draw_save_dialog_modal(&app, W, H)
			draw_quit_confirm_modal(&app, W, H)
			end_app_drawing(web_hidpi_active)
			capture_screenshot_if_ready("01_main_menu.png")
			continue
		}
		if !IS_WASM && app.view == .Quick_Start {
			draw_quick_start_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h)
			draw_save_dialog_modal(&app, W, H)
			draw_quit_confirm_modal(&app, W, H)
			end_app_drawing(web_hidpi_active)
			capture_screenshot_if_ready("02_quick_start.png")
			continue
		}
		if app.view == .Game_Settings {
			if is_modern_ui(&app.media) {
				draw_modern_game_settings(&app, W, H)
			} else {
				draw_game_settings_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h)
			}
			draw_quit_confirm_modal(&app, W, H)
			end_app_drawing(web_hidpi_active)
			capture_screenshot_if_ready("03_game_settings_green.png")
			continue
		}
		if app.view == .Hall_Of_Fame {
			draw_hall_of_fame_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h)
			draw_quit_confirm_modal(&app, W, H)
			end_app_drawing(web_hidpi_active)
			capture_screenshot_if_ready("04_hall_of_fame.png")
			continue
		}
		if app.view == .Credits {
			draw_credits_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h)
			draw_quit_confirm_modal(&app, W, H)
			end_app_drawing(web_hidpi_active)
			continue
		}
		if app.view == .Websites {
			draw_websites_view(&app, W, H, sb_w, banner_r, bot_bar_y, bot_bar_h)
			draw_quit_confirm_modal(&app, W, H)
			end_app_drawing(web_hidpi_active)
			continue
		}
		if app.view == .New_Game {
			draw_new_game_wizard_view(&app, W, H, sb_w, banner_r, tab_y, tab_h, bot_bar_y, bot_bar_h)
			draw_quit_confirm_modal(&app, W, H)
			end_app_drawing(web_hidpi_active)
			if len(screenshot_dir) > 0 {
				names := [2]string{"01_select_leagues_none_selected.png", "02_fixtures_with_friendlies.png"}
				if shot_step >= 0 && shot_step < len(names) {
					capture_screenshot_if_ready(names[shot_step])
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
		} else if is_modern_ui(&app.media) {
			draw_modern_career_sidebar(&app, sb_w, H)
			draw_modern_topbar(&app, sb_w, W, advance_one)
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
			draw_inbox_view(&app, banner_r, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)
		case .Table:
			draw_league_table_view(&app, banner_r, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)
		case .Squad:
			draw_squad_view(&app, W, banner_r, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)
		case .Player_Profile:
			draw_player_profile_view(&app, cx, cw, tab_y, tab_h, bot_bar_y, bot_bar_h)

		case .Tactics:
			draw_tactics_view(&app, cx, cw, tab_y, bot_bar_y)

		case .Penalty_Takers:
			draw_penalty_takers_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Transfers:
			draw_player_staff_search_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Cup:
			draw_cup_view(&app, banner_r, cx, cw, tab_y, tab_h, bot_bar_y)
		case .Europe:
			draw_europe_champions_cup_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Fixtures:
			draw_fixtures_view(&app, H, banner_r, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)
		case .Finances:
			draw_unified_finances_info_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Club_Info:
			app.finances_info_view = 0
			draw_unified_finances_info_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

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
			draw_national_squad_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Staff_Profile:
			draw_staff_profile_view(&app, cx, cw, bot_bar_y)

		case .Intl_Tournament:
			draw_intl_tournament_v2_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Selected_Leagues:
			draw_selected_leagues_view(&app, cx, cw, bot_bar_y)

		case .Training:
			draw_training_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .League_Stats:
			draw_league_stats_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Match_Report:
			draw_match_report_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Pre_Match:
			draw_pre_match_view(&app, banner_r, cx, cw, tab_y, bot_bar_y)
		case .Matchday_Fixtures:
			draw_matchday_fixtures_view(&app, cx, cw, bot_bar_y)

		case .Next_Match:
			draw_next_match_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Pre_Match_Confirm:
			draw_pre_match_confirm_view(&app, cx, cw, bot_bar_y)

		case .Matchday_Results:
			draw_matchday_results_view(&app, cx, cw, bot_bar_y)

		case .Nations_Clubs:
			draw_nations_clubs_v2_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Match_Day:
			draw_match_day_view(&app, cx, cw, tab_y, bot_bar_y)

		case .Club_Transfers:
			draw_club_transfers_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Past_Meetings:
			draw_past_meetings_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .No_Recent_Matches:
			draw_no_recent_matches_view(&app, cx, cw, tab_y, bot_bar_y)

		case .Club_History:
			draw_club_history_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Friendly_Arrange:
			draw_friendly_arrange_view(&app, cx, cw, tab_y, bot_bar_y)

		case .Division_History:
			draw_division_history_view(&app, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h)

		case .Division_Awards:
			draw_division_awards_view(&app, cx, cw, tab_y, bot_bar_y)

		case .FIFA_Rankings:
			draw_fifa_rankings_view(&app, cx, cw, tab_y, bot_bar_y)

		case .Find_Browser:
			draw_find_browser_view(&app, cx, cw, tab_y, tab_h, bot_bar_y)

		case .Global_History:
			draw_global_history_view(&app, cx, cw, tab_y, tab_h, bot_bar_y)
		}

		draw_contextual_bottom_bar(&app, cx, cw, bot_bar_y, bot_bar_h, can_back)
		handle_active_dropdown(&app, W, H)

		draw_player_action_overlay(&app)

		// Authentic CM 01/02 GREEN FLYOUT POPUP MENUS (Manager / Competitions / Find / Game Options)
		if !is_match_screen {
			draw_sidebar_popups(&app, sb_w)
		}

		draw_team_instructions_modal(&app, W, H)
		draw_training_coaches_modal(&app, W, H)
		draw_configure_tournament_modal(&app, W, H)
		draw_printout_modal(&app, W, H)
		draw_save_dialog_modal(&app, W, H)
		draw_quit_confirm_modal(&app, W, H)
		end_app_drawing(web_hidpi_active)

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
