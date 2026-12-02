package main

import "core:fmt"
import "core:slice"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import season "../sim/season"

// Authentic CM 01/02 Player Profile (5 tabs: Profile | Injuries & Bans | Contract | Transfer | History)
// + Full Action ▼ menu with left-opening Compare Players submenu & dedicated action sub-screens.

Player_Action_Subscreen :: enum {
	None,
	Set_Transfer_Status,
	Offer_Contract,
	Discipline_Player,
	Release_Confirm,
	Set_Nickname,
	Physio_Report,
	Coach_Report,
	Create_Staff_Note,
	Compare_Set1_Confirm,
	Compare_Set2_Confirm,
}

Player_Custom_Meta :: struct {
	nickname:        string,
	asking_price:    i64,
	squad_status:    int, // 0=Indispensable..6=Not needed
	transfer_listed: bool,
	loan_listed:     bool,
	listed_by_req:   bool,
}

player_display_name :: proc(app: ^App_State, staff_id: i32) -> string {
	if meta, ok := app.player_meta[staff_id]; ok && len(meta.nickname) > 0 {
		return meta.nickname
	}
	return player_name(app, staff_id)
}

player_full_position_title :: proc(pr: season.Player_Profile, fa: Player_Full_Attrs) -> string {
	if pr.gk >= 15 || fa.pos_gk >= 15 {return "Goalkeeper"}
	role := "Midfielder"
	if fa.pos_sw >= 15 && fa.pos_d >= 15 {role = "Sweeper/Defender"}
	else if fa.pos_sw >= 15 {role = "Sweeper"}
	else if fa.pos_d >= 15 && fa.pos_dm >= 15 {role = "Defender/Defensive Midfielder"}
	else if fa.pos_d >= 15 && fa.pos_m >= 15 {role = "Defender/Midfielder"}
	else if fa.pos_d >= 15 || pr.defender >= 15 {role = "Defender"}
	else if fa.pos_dm >= 15 {role = "Defensive Midfielder"}
	else if fa.pos_am >= 15 && fa.pos_f >= 15 {role = "Attacking Midfielder/Forward"}
	else if fa.pos_am >= 15 {role = "Attacking Midfielder"}
	else if fa.pos_f >= 15 || pr.attacker >= 15 {
		if fa.left_side >= 15 || fa.right_side >= 15 {role = "Forward"} else {role = "Striker"}
	} else if fa.pos_wb >= 15 {role = "Wing Back"}

	if role == "Striker" {return role}
	sides := make([dynamic]string, 0, 3, context.temp_allocator)
	if fa.right_side >= 15 {append(&sides, "Right")}
	if fa.left_side >= 15 {append(&sides, "Left")}
	if fa.central >= 15 || len(sides) == 0 {append(&sides, "Centre")}
	return fmt.tprintf("%s (%s)", role, strings.join(sides[:], "/", context.temp_allocator))
}

player_morale_label :: proc(morale: i8) -> string {
	if morale >= 16 {return "Superb"}
	if morale >= 12 {return "Very Good"}
	if morale >= 8  {return "Good"}
	if morale >= 4  {return "Ok"}
	return "Poor"
}

player_dob_subtitle :: proc(pr: season.Player_Profile, fa: Player_Full_Attrs, today: date.CM_Date) -> string {
	age := season.player_age(pr, today)
	dob_cm := date.CM_Date{day = pr.dob.day, year = pr.dob.year}
	y, m, d, ok := date.to_ymd(dob_cm)
	dob_s := ok ? fmt.tprintf("%02d.%02d.%02d", d, m, y % 100) : "01.01.80"
	caps_s := "uncapped"
	if fa.intl_caps > 0 {
		if fa.intl_goals > 0 {
			caps_s = fmt.tprintf("%d caps/%d goals", fa.intl_caps, fa.intl_goals)
		} else {
			caps_s = fmt.tprintf("%d caps", fa.intl_caps)
		}
	}
	nat := len(fa.nation_name) > 0 ? fa.nation_name : "Unknown"
	return fmt.tprintf("Born %s (Age %d). %s (%s).", dob_s, age, nat, caps_s)
}

draw_player_season_stats_table :: proc(app: ^App_State, cx, cw, y: f32, pr: season.Player_Profile, label_left := "") {
	th := current_theme(&app.media)
	// Header strip: [◂ ▸] Apps | Gls | Asts | MoM | Pass | Tck | Drb | Sh Tar | Av R
	cols := [9]string{"Apps", "Gls", "Asts", "MoM", "Pass", "Tck", "Drb", "Sh Tar", "Av R"}
	left_w: f32 = 162
	if len(label_left) > 0 {
		ui_text(&app.media, label_left, cx + 10, y + 2, 13, rl.Color{110, 178, 255, 255}, .Narrow_Bold, true)
	}
	// Small blue ◂ ▸ buttons
	draw_cm_blue_badge(&app.media, {cx + left_w - 38, y, 16, 18}, "<")
	draw_cm_blue_badge(&app.media, {cx + left_w - 20, y, 16, 18}, ">")
	col_w := (cw - left_w - 10) / 9.0
	for c, ci in cols {
		draw_cm_col_hdr(&app.media, {cx + left_w + f32(ci) * col_w, y, col_w - 2, 18}, c)
	}

	rows := [6]string{"Non Competitive", "League", "Cup", "Continental", "International", "Senior Club"}
	for r_lbl, ri in rows {
		ry := y + 20 + f32(ri * 17)
		ui_text(&app.media, r_lbl, cx + 10, ry + 1, 12, rl.WHITE, .Narrow_Bold, true)
		show_vals := (ri == 1 || ri == 5) && pr.appearances > 0
		if show_vals {
			apps_s := fmt.tprintf("%d", pr.appearances)
			gls_s := fmt.tprintf("%d", pr.goals)
			ui_text_center(&app.media, apps_s, cx + left_w + col_w * 0.5, ry + 1, 12, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, gls_s, cx + left_w + col_w * 1.5, ry + 1, 12, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, "0", cx + left_w + col_w * 2.5, ry + 1, 12, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, "0", cx + left_w + col_w * 3.5, ry + 1, 12, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, "-", cx + left_w + col_w * 4.5, ry + 1, 12, rl.WHITE, .Narrow_Bold)
			ui_text_center(&app.media, "-", cx + left_w + col_w * 5.5, ry + 1, 12, rl.WHITE, .Narrow_Bold)
			ui_text_center(&app.media, "-", cx + left_w + col_w * 6.5, ry + 1, 12, rl.WHITE, .Narrow_Bold)
			ui_text_center(&app.media, "-", cx + left_w + col_w * 7.5, ry + 1, 12, rl.WHITE, .Narrow_Bold)
			draw_cm_pts_badge(&app.media, {cx + left_w + col_w * 8, ry, col_w - 2, 16}, "7.10")
		} else {
			draw_cm_pts_badge(&app.media, {cx + left_w + col_w * 8, ry, col_w - 2, 16}, "----")
		}
	}
}

draw_player_profile_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	if app.selected_player_g < 0 || app.selected_player_g >= len(sw.profiles) {
		switch_view(app, .Squad)
		return
	}
	pr := sw.profiles[app.selected_player_g]
	ps := sw.players[app.selected_player_g]
	t := sw.teams[pr.team_idx]
	kit := club_kit_colors(&app.media, t.club_id)
	det := lookup_club_detail(&app.database, t.club_id)
	short_club := len(det.short_name) > 0 ? det.short_name : t.name
	full_a := lookup_player_full_attrs(&app.database, pr.staff_id, pr.current_ability)
	is_my_p := app.selected_div == app.mw.managed_div && pr.team_idx == app.mw.managed_team
	masked := app.opt_attr_masking && !is_my_p && app.selected_div != app.mw.managed_div
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None && app.dropdown.open_id == .None && !app.player_action_open

	// If an Action sub-screen is active, render it full-screen inside the main area!
	if app.player_subscreen != .None {
		draw_player_action_subscreen(app, cx, cw, bot_bar_y, bot_bar_h, pr, clamp(int(ps.condition) / 100, 0, 100), ps.injury_idx >= 0, t, short_club, kit, full_a)
		return
	}

	// Banner: "<Nr>. <Name> (<ShortClub>[ Reserves])" + left [▸] squad switcher + right Action ▼
	club_tag := pr.in_reserves ? fmt.tprintf("%s Reserves", short_club) : short_club
	disp_name := player_display_name(app, pr.staff_id)
	banner_title := full_a.squad_number > 0 ? fmt.tprintf("%d. %s (%s)", full_a.squad_number, disp_name, club_tag) : fmt.tprintf("%s (%s)", disp_name, club_tag)
	banner_r := rl.Rectangle{cx, 10, cw, 60}
	draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, banner_title)

	// Left [▸] quick-switcher for squad players (exact CrossOver Sheet 06 cell 6!)
	sw_r := rl.Rectangle{banner_r.x + 6, banner_r.y + 6, 18, 20}
	draw_bevel_rect(sw_r, rl.Color{240, 240, 240, 235}, rl.WHITE, rl.Color{80, 80, 80, 255})
	rl.DrawTriangle({sw_r.x + 6, sw_r.y + 5}, {sw_r.x + 6, sw_r.y + 15}, {sw_r.x + 13, sw_r.y + 10}, rl.BLACK)
	if modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), sw_r) && rl.IsMouseButtonPressed(.LEFT) {
		Squad_Pick :: struct {lbl: string, g: int}
		picks := make([dynamic]Squad_Pick, 0, 48, context.temp_allocator)
		for sp, sg in sw.profiles {
			if sp.retired || sp.team_idx != pr.team_idx {continue}
			full := player_name(app, sp.staff_id)
			lbl := full
			if idx_sp := strings.last_index(full, " "); idx_sp > 0 && idx_sp + 1 < len(full) {
				lbl = fmt.tprintf("%s, %c", full[idx_sp+1:], full[0])
			}
			append(&picks, Squad_Pick{lbl = lbl, g = sg})
		}
		slice.sort_by(picks[:], proc(a, b: Squad_Pick) -> bool {return a.lbl < b.lbl})
		labels := make([dynamic]string, 0, 48, context.temp_allocator)
		checked_i := -1
		for pk, pi in picks {
			if pi >= len(app.player_switcher_gs) {break}
			app.player_switcher_gs[pi] = pk.g
			if pk.g == app.selected_player_g {checked_i = pi}
			append(&labels, pk.lbl)
		}
		open_dropdown(&app.dropdown, .Player_Switcher, sw_r, labels[:], checked_i)
	}

	// Right white/red Action ▼ button (top-right of banner)
	pa_r := rl.Rectangle{banner_r.x + banner_r.width - 118, banner_r.y + 2, 114, 20}
	hov_pa := !app.confirm_quit && app.save_dialog.mode == .None && rl.CheckCollisionPointRec(rl.GetMousePosition(), pa_r)
	draw_bevel_rect(pa_r, hov_pa ? rl.Color{255, 255, 210, 255} : rl.WHITE, rl.WHITE, rl.Color{90, 90, 90, 255})
	ui_text_center(&app.media, "Action", pa_r.x + pa_r.width * 0.45, pa_r.y + 3, 13, rl.Color{196, 0, 0, 255}, .Narrow_Bold)
	rl.DrawTriangle({pa_r.x + pa_r.width - 14, pa_r.y + 7}, {pa_r.x + pa_r.width - 10, pa_r.y + 13}, {pa_r.x + pa_r.width - 6, pa_r.y + 7}, rl.BLACK)
	if hov_pa && rl.IsMouseButtonPressed(.LEFT) {
		app.player_action_open = !app.player_action_open
		app.player_compare_sub_open = false
		app.player_action_anchor = pa_r
	}

	// 5 Top Purple Tabs: Profile | Injuries & Bans | Contract | Transfer | History
	t5 := (cw - 12) / 5
	ptabs := [5]string{"Profile", "Injuries & Bans", "Contract", "Transfer", "History"}
	for tn, ti in ptabs {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t5 + 3), tab_y, t5, tab_h}, tn, app.player_profile_tab == ti) && modal_ok {
			app.player_profile_tab = ti
			app.list_scroll = 0
		}
	}

	pp_y := tab_y + tab_h + 6
	pp_h := bot_bar_y - pp_y - 8
	rl.DrawRectangle(i32(cx), i32(pp_y), i32(cw), i32(pp_h), th.panel_bg)

	// Bottom position text & stats table Y coordinates (shared across tabs!)
	pos_y := pp_y + pp_h - 24
	stats_y := pos_y - 126

	switch app.player_profile_tab {
	case 0: // Profile (34 alphabetical attributes in 3 columns + season stats + position)
		ui_text_center(&app.media, player_dob_subtitle(pr, full_a, sw.today), cx + cw * 0.5, pp_y + 6, 15, th.text_yellow, .Bold, true)
		fmt_a :: proc(v: int, m: bool) -> string {
			if m {return "--"}
			return fmt.tprintf("%d", v)
		}
		Attr_Row :: struct {lbl, val: string, hi: bool, col: rl.Color}
		a_col :: proc(v: int, m: bool) -> rl.Color {
			if m {return rl.Color{160, 168, 178, 255}}
			if v >= 15 {return rl.Color{255, 232, 72, 255}}
			if v >= 10 {return rl.Color{235, 198, 72, 255}}
			return rl.Color{212, 152, 64, 255}
		}
		col1 := [12]Attr_Row{
			{"Acceleration",  fmt_a(full_a.acceleration, masked),  false, a_col(full_a.acceleration, masked)},
			{"Aggression",    fmt_a(full_a.aggression, masked),    false, a_col(full_a.aggression, masked)},
			{"Agility",       fmt_a(full_a.agility, masked),       false, a_col(full_a.agility, masked)},
			{"Anticipation",  fmt_a(full_a.anticipation, masked),  false, a_col(full_a.anticipation, masked)},
			{"Balance",       fmt_a(full_a.balance, masked),       false, a_col(full_a.balance, masked)},
			{"Bravery",       fmt_a(full_a.bravery, masked),       false, a_col(full_a.bravery, masked)},
			{"Creativity",    fmt_a(full_a.creativity, masked),    false, a_col(full_a.creativity, masked)},
			{"Crossing",      fmt_a(full_a.crossing, masked),      false, a_col(full_a.crossing, masked)},
			{"Decisions",     fmt_a(full_a.decisions, masked),     false, a_col(full_a.decisions, masked)},
			{"Determination", fmt_a(full_a.determination, masked), false, a_col(full_a.determination, masked)},
			{"Dribbling",     fmt_a(full_a.dribbling, masked),     false, a_col(full_a.dribbling, masked)},
			{"Finishing",     fmt_a(full_a.finishing, masked),     false, a_col(full_a.finishing, masked)},
		}
		col2 := [12]Attr_Row{
			{"Flair",        fmt_a(full_a.flair, masked),        false, a_col(full_a.flair, masked)},
			{"Handling",     fmt_a(full_a.handling, masked),     false, a_col(full_a.handling, masked)},
			{"Heading",      fmt_a(full_a.heading, masked),      false, a_col(full_a.heading, masked)},
			{"Influence",    fmt_a(full_a.leadership, masked),   false, a_col(full_a.leadership, masked)},
			{"Jumping",      fmt_a(full_a.jumping, masked),      false, a_col(full_a.jumping, masked)},
			{"Long Shots",   fmt_a(full_a.long_shots, masked),   false, a_col(full_a.long_shots, masked)},
			{"Marking",      fmt_a(full_a.marking, masked),      false, a_col(full_a.marking, masked)},
			{"Off The Ball", fmt_a(full_a.off_the_ball, masked), false, a_col(full_a.off_the_ball, masked)},
			{"Pace",         fmt_a(full_a.pace, masked),         false, a_col(full_a.pace, masked)},
			{"Passing",      fmt_a(full_a.passing, masked),      false, a_col(full_a.passing, masked)},
			{"Positioning",  fmt_a(full_a.positioning, masked),  false, a_col(full_a.positioning, masked)},
			{"Reflexes",     fmt_a(full_a.reflexes, masked),     false, a_col(full_a.reflexes, masked)},
		}
		foot_s := full_a.right_foot >= 15 && full_a.left_foot >= 15 ? "Either" : (full_a.left_foot > full_a.right_foot ? "Left" : "Right")
		cond_pct := clamp(int(ps.condition) / 100, 0, 100)
		col3 := [11]Attr_Row{
			{"Set Pieces",     fmt_a(full_a.free_kicks, masked), false, a_col(full_a.free_kicks, masked)},
			{"Stamina",        fmt_a(full_a.stamina, masked),    false, a_col(full_a.stamina, masked)},
			{"Strength",       fmt_a(full_a.strength, masked),   false, a_col(full_a.strength, masked)},
			{"Tackling",       fmt_a(full_a.tackling, masked),   false, a_col(full_a.tackling, masked)},
			{"Teamwork",       fmt_a(full_a.teamwork, masked),   false, a_col(full_a.teamwork, masked)},
			{"Technique",      fmt_a(full_a.technique, masked),  false, a_col(full_a.technique, masked)},
			{"Work Rate",      fmt_a(full_a.work_rate, masked),  false, a_col(full_a.work_rate, masked)},
			{"Preferred Foot", foot_s,                           false, rl.Color{235, 168, 52, 255}},
			{"Form",           "-",                              false, rl.Color{235, 168, 52, 255}},
			{"Morale",         player_morale_label(ps.morale),   false, rl.Color{235, 198, 72, 255}},
			{"Condition",      fmt.tprintf("%d%%", cond_pct),    false, rl.Color{235, 220, 72, 255}},
		}

		c3_w := (cw - 36) / 3.0
		row_h: f32 = min(20, (stats_y - (pp_y + 30)) / 12.2)
		for i in 0..<12 {
			ry := pp_y + 28 + f32(i) * row_h
			// Col 1
			x1 := cx + 14
			ui_text(&app.media, col1[i].lbl, x1, ry, 13, rl.WHITE, .Narrow_Bold, true)
			ui_text_right(&app.media, col1[i].val, x1 + c3_w - 16, ry, 13, col1[i].col, .Narrow_Bold, true)
			// Col 2
			x2 := cx + 18 + c3_w
			ui_text(&app.media, col2[i].lbl, x2, ry, 13, rl.WHITE, .Narrow_Bold, true)
			ui_text_right(&app.media, col2[i].val, x2 + c3_w - 16, ry, 13, col2[i].col, .Narrow_Bold, true)
			// Col 3
			if i < len(col3) {
				x3 := cx + 22 + c3_w * 2
				ui_text(&app.media, col3[i].lbl, x3, ry, 13, rl.WHITE, .Narrow_Bold, true)
				ui_text_right(&app.media, col3[i].val, x3 + c3_w - 16, ry, 13, col3[i].col, .Narrow_Bold, true)
			}
		}
		draw_player_season_stats_table(app, cx, cw, stats_y, pr)

	case 1: // Injuries & Bans (exact CrossOver Sheet 01 cell 3!)
		ui_text_center(&app.media, player_dob_subtitle(pr, full_a, sw.today), cx + cw * 0.5, pp_y + 6, 15, th.text_yellow, .Bold, true)
		cond_pct := clamp(int(ps.condition) / 100, 0, 100)
		inj_s := ps.injury_idx >= 0 ? "Injured" : "None"
		type_s := ps.injury_idx >= 0 ? "Match / Training Injury" : "-"
		train_s := ps.injury_idx >= 0 ? "Rehabilitation" : "Full"
		ban_s := pr.yellow_cards >= 5 ? "1 Match Ban" : "None"
		ib_rows := [5][2]string{
			{"Injury",    inj_s},
			{"Type",      type_s},
			{"Condition", fmt.tprintf("%d%%", cond_pct)},
			{"Training",  train_s},
			{"Bans",      ban_s},
		}
		for r, ri in ib_rows {
			ry := pp_y + 34 + f32(ri * 22)
			ui_text(&app.media, r[0], cx + 20, ry, 14, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, r[1], cx + 190, ry, 14, th.text_yellow, .Narrow_Bold, true)
		}
		draw_player_season_stats_table(app, cx, cw, stats_y, pr)

	case 2: // Contract
		ui_text_center(&app.media, player_dob_subtitle(pr, full_a, sw.today), cx + cw * 0.5, pp_y + 6, 15, th.text_yellow, .Bold, true)
		meta := app.player_meta[pr.staff_id]
		sq_statuses := [7]string{
			"Indispensable to the club", "Important first team player", "Squad rotation system",
			"Backup for the first team", "Hot prospect for the future", "Decent young player", "Not needed by the club",
		}
		exp_yr := 2001 + app.mw.season_num + int(max(0, pr.contract_years_left))
		c_rows := [6][2]string{
			{"Club",             t.name},
			{"Squad Status",     sq_statuses[clamp(meta.squad_status, 0, 6)]},
			{"Weekly Wage",      fmt_wage(pr.weekly_wage)},
			{"Contract Expires", pr.contract_years_left <= 0 ? "Expiring / Free" : fmt.tprintf("Jun %d", exp_yr)},
			{"Contract Type",    "Full Time"},
			{"Estimated Value",  fmt_money(season.estimate_player_value(pr, sw.today))},
		}
		for r, ri in c_rows {
			ry := pp_y + 34 + f32(ri * 24)
			ui_text(&app.media, r[0], cx + 20, ry, 14, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, r[1], cx + 210, ry, 14, th.text_yellow, .Narrow_Bold, true)
		}
		if is_my_p && !app.has_live_match {
			if draw_cm_small_btn(&app.media, {cx + 20, stats_y - 38, 178, 26}, "Offer New Contract", false, true) && modal_ok {
				open_player_offer_contract(app, pr)
			}
		}
		draw_player_season_stats_table(app, cx, cw, stats_y, pr)

	case 3: // Transfer
		ui_text_center(&app.media, player_dob_subtitle(pr, full_a, sw.today), cx + cw * 0.5, pp_y + 6, 15, th.text_yellow, .Bold, true)
		val := season.estimate_player_value(pr, sw.today)
		meta := app.player_meta[pr.staff_id]
		ask := meta.asking_price > 0 ? meta.asking_price : val
		ts_str := "Not Listed"
		if meta.transfer_listed {ts_str = "Transfer Listed"}
		else if meta.loan_listed {ts_str = "Available for Loan"}
		else if meta.listed_by_req {ts_str = "Transfer Listed by Request"}
		t_rows := [5][2]string{
			{"Estimated Value", fmt_money(val)},
			{"Asking Price",    fmt_money(ask)},
			{"Transfer Status", ts_str},
			{"Shortlisted",     app.shortlist[pr.staff_id] ? "Yes" : "No"},
			{"Interested Clubs", "None"},
		}
		for r, ri in t_rows {
			ry := pp_y + 34 + f32(ri * 24)
			ui_text(&app.media, r[0], cx + 20, ry, 14, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, r[1], cx + 210, ry, 14, th.text_yellow, .Narrow_Bold, true)
		}
		if is_my_p && !app.has_live_match {
			if draw_cm_small_btn(&app.media, {cx + 20, stats_y - 38, 178, 26}, "Set Transfer Status", false, true) && modal_ok {
				open_player_transfer_status(app, pr, sw.today)
			}
		} else if !is_my_p && !app.has_live_match {
			mt := managed_world(app).teams[app.mw.managed_team]
			offer_fee := pr.contract_years_left <= 0 ? i64(0) : (val * i64(clamp(app.bid_mult_pct, 75, 150)) / 100)
			can_buy := offer_fee <= mt.transfer_budget
			if offer_fee > 0 {
				if draw_cm_grey_btn(&app.media, {cx + 20, stats_y - 38, 30, 26}, "-", true, 14) && modal_ok {app.bid_mult_pct = max(75, app.bid_mult_pct - 10)}
				if draw_cm_grey_btn(&app.media, {cx + 54, stats_y - 38, 30, 26}, "+", true, 14) && modal_ok {app.bid_mult_pct = min(150, app.bid_mult_pct + 10)}
			}
			bx := offer_fee > 0 ? cx + 90 : cx + 20
			lbl := offer_fee == 0 ? "Approach to Sign (FREE)" : fmt.tprintf("Make Bid (%s — %d%%)", fmt_money(offer_fee), app.bid_mult_pct)
			if draw_cm_small_btn(&app.media, {bx, stats_y - 38, 236, 26}, lbl, false, can_buy) && modal_ok {
				res := season.attempt_multi_league_transfer(&app.mw, app.mw.managed_div, app.mw.managed_team, app.selected_div, app.selected_player_g, offer_fee)
				set_status(app, res == .Accepted ? fmt.tprintf("Signed %s for %s!", disp_name, fmt_money(offer_fee)) : fmt.tprintf("Transfer failed: %v", res))
			}
			on_sl := app.shortlist[pr.staff_id]
			if draw_cm_small_btn(&app.media, {bx + 244, stats_y - 38, 154, 26}, on_sl ? "Remove Shortlist" : "Add to Shortlist", on_sl) && modal_ok {
				app.shortlist[pr.staff_id] = !on_sl
			}
		}
		draw_player_season_stats_table(app, cx, cw, stats_y, pr)

	case 4: // History (exact CrossOver Sheet 01 cell 4!)
		vw_r := rl.Rectangle{cx + 6, pp_y + 4, 128, 20}
		if draw_cm_dropdown_btn(&app.media, vw_r, "View") && modal_ok {
			hv_items := [2]string{"Playing Career", "Achievements"}
			open_dropdown(&app.dropdown, .Player_History_View, vw_r, hv_items[:], 0)
		}
		ui_text_center(&app.media, "Playing Career", cx + cw * 0.5, pp_y + 24, 15, th.text_yellow, .Bold, true)
		hy := pp_y + 44
		left_w: f32 = 220
		cols := [9]string{"Apps", "Gls", "Asts", "MoM", "Pass", "Tck", "Drb", "Sh Tar", "Av R"}
		col_w := (cw - left_w - 10) / 9.0
		for c, ci in cols {
			draw_cm_col_hdr(&app.media, {cx + left_w + f32(ci) * col_w, hy, col_w - 2, 18}, c)
		}
		// Current season + synthetic prior career rows based on age (deterministic from staff_id)
		age := season.player_age(pr, sw.today)
		past_n := clamp(age - 17, 0, 5)
		tot_apps := int(pr.appearances)
		tot_gls := int(pr.goals)
		for si in 0..=past_n {
			ry := hy + 20 + f32(si * 18)
			yr := 2001 - si
			yr_lbl := fmt.tprintf("%d/%d", yr, (yr + 1) % 10)
			is_cur := si == 0
			if is_cur {
				draw_bevel_rect({cx + 10, ry, 58, 17}, rl.WHITE, rl.WHITE, rl.Color{110, 110, 110, 255})
				ui_text_center(&app.media, yr_lbl, cx + 39, ry + 1, 12, rl.BLACK, .Narrow_Bold)
			} else {
				draw_cm_blue_badge(&app.media, {cx + 10, ry, 58, 17}, yr_lbl)
			}
			ui_text(&app.media, short_club, cx + 76, ry + 1, 12, rl.WHITE, .Narrow_Bold, true)
			a_v := is_cur ? int(pr.appearances) : clamp((int(pr.current_ability) / 6) - si * 3 + (abs(int(pr.staff_id) + si * 7) % 11), 0, 34)
			g_v := is_cur ? int(pr.goals) : (pr.attacker >= 15 ? a_v / 3 : (pr.midfielder >= 15 ? a_v / 8 : a_v / 22))
			if !is_cur {
				tot_apps += a_v
				tot_gls += g_v
			}
			ui_text_center(&app.media, fmt.tprintf("%d", a_v), cx + left_w + col_w * 0.5, ry + 1, 12, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, fmt.tprintf("%d", g_v), cx + left_w + col_w * 1.5, ry + 1, 12, th.text_yellow, .Narrow_Bold)
			if is_cur {
				ui_text_center(&app.media, "0", cx + left_w + col_w * 2.5, ry + 1, 12, th.text_yellow, .Narrow_Bold)
				ui_text_center(&app.media, "0", cx + left_w + col_w * 3.5, ry + 1, 12, th.text_yellow, .Narrow_Bold)
				draw_cm_pts_badge(&app.media, {cx + left_w + col_w * 8, ry, col_w - 2, 16}, "----")
			}
		}
		tot_y := hy + 20 + f32((past_n + 1) * 18) + 2
		ui_text(&app.media, "Total", cx + 76, tot_y, 12, th.text_cyan, .Narrow_Bold, true)
		ui_text_center(&app.media, fmt.tprintf("%d", tot_apps), cx + left_w + col_w * 0.5, tot_y, 12, th.text_cyan, .Narrow_Bold)
		ui_text_center(&app.media, fmt.tprintf("%d", tot_gls), cx + left_w + col_w * 1.5, tot_y, 12, th.text_cyan, .Narrow_Bold)

		draw_player_season_stats_table(app, cx, cw, stats_y, pr, fmt.tprintf("2001/2 %s", short_club))
	}

	// Bottom cyan position string (exact CrossOver!)
	ui_text_center(&app.media, player_full_position_title(pr, full_a), cx + cw * 0.5, pos_y, 15, th.text_cyan, .Bold, true)
}

// =========================================================================
// Phase 2: Full Action ▼ Green Flyout Menu + Left-Opening Compare Submenu
// =========================================================================

open_player_transfer_status :: proc(app: ^App_State, pr: season.Player_Profile, today: date.CM_Date) {
	meta := app.player_meta[pr.staff_id]
	val := season.estimate_player_value(pr, today)
	app.p_act_asking_price = meta.asking_price > 0 ? meta.asking_price : val
	app.p_act_squad_status = meta.squad_status
	app.p_act_t_listed = meta.transfer_listed
	app.p_act_l_listed = meta.loan_listed
	app.p_act_req_listed = meta.listed_by_req
	app.player_subscreen = .Set_Transfer_Status
}

open_player_offer_contract :: proc(app: ^App_State, pr: season.Player_Profile) {
	app.p_act_contract_tab = 0
	app.p_act_wage = max(i64(1000), pr.weekly_wage)
	app.p_act_sign_fee = app.p_act_wage * 12
	app.p_act_years = 4
	app.player_subscreen = .Offer_Contract
}

draw_player_action_overlay :: proc(app: ^App_State) {
	if !app.player_action_open || app.view != .Player_Profile || app.player_subscreen != .None {
		return
	}
	sw := &app.mw.divisions[app.selected_div]
	if app.selected_player_g < 0 || app.selected_player_g >= len(sw.profiles) {
		app.player_action_open = false
		return
	}
	pr := sw.profiles[app.selected_player_g]
	is_my_p := app.selected_div == app.mw.managed_div && pr.team_idx == app.mw.managed_team
	mp := rl.GetMousePosition()

	Act_Item :: struct {label: string, id: int, is_div: bool, disabled: bool, left_sub: bool}
	items := make([dynamic]Act_Item, 0, 14, context.temp_allocator)
	append(&items, Act_Item{label = pr.in_reserves ? "Promote To Seniors" : "Relegate To Reserves", id = 0, disabled = !is_my_p || app.has_live_match})
	append(&items, Act_Item{label = "Set Transfer Status", id = 1, disabled = !is_my_p || app.has_live_match})
	append(&items, Act_Item{label = "Offer New Contract", id = 2, disabled = !is_my_p || app.has_live_match})
	append(&items, Act_Item{label = "Discipline Player", id = 3, disabled = !is_my_p || app.has_live_match})
	append(&items, Act_Item{label = "Release On A Free", id = 4, disabled = !is_my_p || app.has_live_match})
	append(&items, Act_Item{label = "Set Nickname", id = 5})
	append(&items, Act_Item{is_div = true})
	append(&items, Act_Item{label = "Request Physio Report", id = 6, disabled = !is_my_p})
	append(&items, Act_Item{label = "Request Coach Report", id = 7, disabled = !is_my_p})
	append(&items, Act_Item{is_div = true})
	append(&items, Act_Item{label = "Create Manager Note", id = 8})
	append(&items, Act_Item{label = "Compare Players", id = 9, left_sub = true})

	row_h: f32 = 20
	div_h: f32 = 10
	pop_w: f32 = 166
	pop_h: f32 = 6
	for it in items {pop_h += it.is_div ? div_h : row_h}
	pop_x := app.player_action_anchor.x + app.player_action_anchor.width - pop_w
	pop_y := app.player_action_anchor.y + app.player_action_anchor.height + 1
	pop_r := rl.Rectangle{pop_x, pop_y, pop_w, pop_h}
	draw_bevel_rect(pop_r, rl.Color{0, 146, 0, 252}, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})

	clicked := -1
	cy := pop_y + 3
	compare_row_y: f32 = pop_y
	for it in items {
		if it.is_div {
			ly := i32(cy + div_h * 0.5)
			rl.DrawLine(i32(pop_x + 4), ly, i32(pop_x + pop_w - 4), ly, rl.Color{0, 82, 0, 255})
			rl.DrawLine(i32(pop_x + 4), ly + 1, i32(pop_x + pop_w - 4), ly + 1, rl.Color{88, 212, 88, 255})
			cy += div_h
			continue
		}
		ir := rl.Rectangle{pop_x + 2, cy, pop_w - 4, row_h}
		if it.left_sub {compare_row_y = cy}
		hov := !it.disabled && rl.CheckCollisionPointRec(mp, ir)
		if hov || (it.left_sub && app.player_compare_sub_open) {
			rl.DrawRectangleRec(ir, rl.Color{255, 255, 0, 255})
		}
		if it.left_sub {
			// Left-pointing triangle ◂
			rl.DrawTriangle({ir.x + 9, ir.y + 6}, {ir.x + 4, ir.y + 10}, {ir.x + 9, ir.y + 14}, rl.BLACK)
			if hov {app.player_compare_sub_open = true}
		} else if hov {
			app.player_compare_sub_open = false
		}
		tx := it.left_sub ? ir.x + 14 : ir.x + 10
		if it.disabled {
			ui_text(&app.media, it.label, tx, ir.y + 3, 12, rl.Color{0, 76, 0, 255}, .Narrow_Bold)
		} else {
			ui_text(&app.media, it.label, tx, ir.y + 3, 12, rl.BLACK, .Narrow_Bold)
		}
		if hov && rl.IsMouseButtonPressed(.LEFT) && !it.left_sub {
			clicked = it.id
		}
		cy += row_h
	}

	// Left-opening Compare Players submenu!
	sub_r := rl.Rectangle{}
	if app.player_compare_sub_open {
		s1_lbl := app.compare_slots[0].valid ? fmt.tprintf("Set as 1st player in comparison [ %s ]", player_name(app, app.compare_slots[0].staff_id)) : "Set as 1st player in comparison"
		s2_lbl := app.compare_slots[1].valid ? fmt.tprintf("Set as 2nd player in comparison [ %s ]", player_name(app, app.compare_slots[1].staff_id)) : "Set as 2nd player in comparison"
		sub_items := [3]string{s1_lbl, s2_lbl, "Compare two chosen players"}
		sub_w: f32 = 240
		for sl in sub_items {
			w := ui_measure(&app.media, sl, 12, .Narrow_Bold) + 24
			if w > sub_w {sub_w = min(f32(340), w)}
		}
		sub_h := f32(3) * row_h + 6
		sub_x := pop_x - sub_w + 2
		sub_y := compare_row_y - 3
		sub_r = rl.Rectangle{sub_x, sub_y, sub_w, sub_h}
		draw_bevel_rect(sub_r, rl.Color{0, 146, 0, 252}, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})
		for sl, si in sub_items {
			sir := rl.Rectangle{sub_x + 2, sub_y + 3 + f32(si) * row_h, sub_w - 4, row_h}
			shov := rl.CheckCollisionPointRec(mp, sir)
			if shov {rl.DrawRectangleRec(sir, rl.Color{255, 255, 0, 255})}
			ui_text(&app.media, sl, sir.x + 8, sir.y + 3, 12, rl.BLACK, .Narrow_Bold)
			if shov && rl.IsMouseButtonPressed(.LEFT) {
				clicked = 100 + si
			}
		}
	}

	if clicked >= 0 {
		app.player_action_open = false
		app.player_compare_sub_open = false
		switch clicked {
		case 0: // Relegate To Reserves / Promote To Seniors
			target_res := !pr.in_reserves
			if season.set_player_reserves(sw, app.selected_player_g, target_res) {
				set_status(app, fmt.tprintf("%s moved to %s.", player_display_name(app, pr.staff_id), target_res ? "Reserves" : "First Team"))
			}
		case 1: open_player_transfer_status(app, pr, sw.today)
		case 2: open_player_offer_contract(app, pr)
		case 3:
			app.p_act_disc_action = 0
			app.p_act_disc_reason = 0
			app.player_subscreen = .Discipline_Player
		case 4:
			app.player_subscreen = .Release_Confirm
		case 5:
			cur := app.player_meta[pr.staff_id].nickname
			n := min(len(cur), len(app.p_act_text_buf))
			copy(app.p_act_text_buf[:n], cur[:n])
			app.p_act_text_len = n
			app.player_subscreen = .Set_Nickname
		case 6:
			app.p_act_staff_sel = 0
			app.player_subscreen = .Physio_Report
		case 7:
			app.p_act_staff_sel = 0
			app.player_subscreen = .Coach_Report
		case 8:
			app.p_act_text_len = 0
			app.p_act_note_rem = 0
			app.p_act_note_reason = 0
			app.player_subscreen = .Create_Staff_Note
		case 100:
			app.player_subscreen = .Compare_Set1_Confirm
		case 101:
			app.player_subscreen = .Compare_Set2_Confirm
		case 102:
			app.confirm_return_view = .Player_Profile
			switch_view(app, .Compare_Players)
		}
		return
	}

	// Dismiss when clicking outside
	if rl.IsMouseButtonPressed(.LEFT) {
		in_pop := rl.CheckCollisionPointRec(mp, pop_r)
		in_sub := sub_r.width > 0 && rl.CheckCollisionPointRec(mp, sub_r)
		in_anc := rl.CheckCollisionPointRec(mp, app.player_action_anchor)
		if !in_pop && !in_sub && !in_anc {
			app.player_action_open = false
			app.player_compare_sub_open = false
		}
	}
}

draw_player_action_subscreen :: proc(
	app: ^App_State,
	cx, cw, bot_bar_y, bot_bar_h: f32,
	pr: season.Player_Profile,
	cond_pct: int,
	is_injured: bool,
	t: season.Team_Info,
	short_club: string,
	kit: Club_Kit_Colors,
	full_a: Player_Full_Attrs,
) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	disp_name := player_display_name(app, pr.staff_id)
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	mp := rl.GetMousePosition()

	banner_r := rl.Rectangle{cx, 10, cw, 60}
	py: f32 = 78
	ph := bot_bar_y - py - 8

	// Keyboard text input helper for Nickname & Staff Note
	if (app.player_subscreen == .Set_Nickname || app.player_subscreen == .Create_Staff_Note) && modal_ok {
		for {
			ch := rl.GetCharPressed()
			if ch == 0 {break}
			if ch >= 32 && ch < 127 && app.p_act_text_len < len(app.p_act_text_buf) - 1 {
				app.p_act_text_buf[app.p_act_text_len] = u8(ch)
				app.p_act_text_len += 1
			}
		}
		if rl.IsKeyPressed(.BACKSPACE) && app.p_act_text_len > 0 {
			app.p_act_text_len -= 1
		}
	}

	switch app.player_subscreen {
	case .None:
		return

	case .Set_Transfer_Status:
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, disp_name)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, "Set Staff Transfer Status", cx + cw * 0.5, py + 10, 20, th.text_yellow, .Bold, true)
		val := season.estimate_player_value(pr, sw.today)
		ui_text(&app.media, fmt.tprintf("%s is currently valued at %s.", disp_name, fmt_money(val)), cx + 22, py + 48, 15, rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, "Asking Price", cx + 38, py + 82, 14, rl.WHITE, .Narrow_Bold, true)
		step := max(i64(50_000), val / 10)
		if draw_player_step_btn(&app.media, {cx + 260, py + 78, 22, 22}, "-") && modal_ok {
			app.p_act_asking_price = max(i64(0), app.p_act_asking_price - step)
		}
		ui_text_center(&app.media, fmt_money(app.p_act_asking_price), cx + 332, py + 81, 14, rl.WHITE, .Bold, true)
		if draw_player_step_btn(&app.media, {cx + 384, py + 78, 22, 22}, "+") && modal_ok {
			app.p_act_asking_price += step
		}
		if draw_player_step_btn(&app.media, {cx + 412, py + 78, 48, 22}, "Auto") && modal_ok {
			app.p_act_asking_price = val
		}

		ui_text(&app.media, "Squad Status", cx + 38, py + 118, 14, rl.WHITE, .Narrow_Bold, true)
		sq_opts := [7]string{
			"This player is indispensable to the club",
			"This player is an important first team player",
			"This player is used in a squad rotation system",
			"This player is a backup for the first team",
			"This player is a hot prospect for the future",
			"This player is a decent young player",
			"This player is not needed by the club",
		}
		for opt, oi in sq_opts {
			ry := py + 142 + f32(oi * 21)
			rr := rl.Rectangle{cx + 58, ry, cw - 80, 20}
			hov := modal_ok && rl.CheckCollisionPointRec(mp, rr)
			if hov && rl.IsMouseButtonPressed(.LEFT) {app.p_act_squad_status = oi}
			col := app.p_act_squad_status == oi ? th.text_yellow : (hov ? rl.WHITE : rl.Color{215, 220, 225, 255})
			ui_text(&app.media, opt, cx + 62, ry + 2, 13, col, .Narrow_Bold, true)
		}

		ui_text(&app.media, "Transfer Status", cx + 38, py + 302, 14, rl.WHITE, .Narrow_Bold, true)
		ts_opts := [3]struct{lbl: string, ptr: ^bool}{
			{"This player is transfer listed",            &app.p_act_t_listed},
			{"This player is available for loan",         &app.p_act_l_listed},
			{"This player is transfer listed by request", &app.p_act_req_listed},
		}
		for to, ti in ts_opts {
			ry := py + 324 + f32(ti * 21)
			rr := rl.Rectangle{cx + 58, ry, cw - 80, 20}
			hov := modal_ok && rl.CheckCollisionPointRec(mp, rr)
			if hov && rl.IsMouseButtonPressed(.LEFT) {to.ptr^ = !to.ptr^}
			col := to.ptr^ ? th.text_yellow : (hov ? rl.WHITE : rl.Color{215, 220, 225, 255})
			ui_text(&app.media, to.lbl, cx + 62, ry + 2, 13, col, .Narrow_Bold, true)
		}

		bw := (cw - 6) * 0.5
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, bw, bot_bar_h}, "Back", true) && modal_ok {
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + bw + 6, bot_bar_y, bw, bot_bar_h}, "Set", true) && modal_ok {
			meta := app.player_meta[pr.staff_id]
			meta.asking_price = app.p_act_asking_price
			meta.squad_status = app.p_act_squad_status
			meta.transfer_listed = app.p_act_t_listed
			meta.loan_listed = app.p_act_l_listed
			meta.listed_by_req = app.p_act_req_listed
			app.player_meta[pr.staff_id] = meta
			set_status(app, fmt.tprintf("Updated transfer status for %s.", disp_name))
			app.player_subscreen = .None
		}

	case .Offer_Contract:
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, fmt.tprintf("%s (%s)", disp_name, short_club))
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, "Offer Contract", cx + cw * 0.5, py + 10, 20, th.text_yellow, .Bold, true)
		t3 := (cw - 16) / 3
		ctabs := [3]string{"Basic", "Bonuses", "Clauses"}
		for ct, ci in ctabs {
			if draw_cm_purple_tab(&app.media, {cx + 4 + f32(ci)*(t3 + 4), py + 40, t3, 24}, ct, app.p_act_contract_tab == ci) && modal_ok {
				app.p_act_contract_tab = ci
			}
		}
		want_wage := max(i64(1000), pr.weekly_wage)
		want_fee := want_wage * 12
		max_wage := max(want_wage + 20_000, i64(55_000))
		ui_text(&app.media, fmt.tprintf("%s wants %s p/w until Jun %d plus a signing on fee of %s.",
			disp_name, fmt_wage(want_wage), 2001 + app.mw.season_num + 4, fmt_money(want_fee)), cx + 24, py + 82, 14, rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, fmt.tprintf("Your board will allow wages up to %s p/w.", fmt_wage(max_wage)), cx + 24, py + 114, 14, rl.WHITE, .Narrow_Bold, true)

		if app.p_act_contract_tab == 0 {
			// Weekly Wage
			ry := py + 158
			ui_text(&app.media, "Weekly Wage", cx + 44, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
			if draw_player_step_btn(&app.media, {cx + 220, ry, 24, 22}, "-") && modal_ok {app.p_act_wage = max(i64(500), app.p_act_wage - 1000)}
			ui_text_center(&app.media, fmt_wage(app.p_act_wage), cx + 320, ry + 3, 14, rl.WHITE, .Bold, true)
			if draw_player_step_btn(&app.media, {cx + 400, ry, 24, 22}, "+") && modal_ok {app.p_act_wage = min(max_wage, app.p_act_wage + 1000)}
			if draw_player_step_btn(&app.media, {cx + 428, ry, 24, 22}, "=") && modal_ok {app.p_act_wage = want_wage}

			// Signing On Fee
			ry += 28
			ui_text(&app.media, "Signing On Fee", cx + 44, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
			if draw_player_step_btn(&app.media, {cx + 220, ry, 24, 22}, "-") && modal_ok {app.p_act_sign_fee = max(i64(0), app.p_act_sign_fee - 25_000)}
			ui_text_center(&app.media, fmt_money(app.p_act_sign_fee), cx + 320, ry + 3, 14, rl.WHITE, .Bold, true)
			if draw_player_step_btn(&app.media, {cx + 400, ry, 24, 22}, "+") && modal_ok {app.p_act_sign_fee += 25_000}
			if draw_player_step_btn(&app.media, {cx + 428, ry, 24, 22}, "=") && modal_ok {app.p_act_sign_fee = want_fee}

			// Contract Expires
			ry += 28
			ui_text(&app.media, "Contract Expires", cx + 44, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
			if draw_player_step_btn(&app.media, {cx + 220, ry, 24, 22}, "-") && modal_ok {app.p_act_years = max(1, app.p_act_years - 1)}
			ui_text_center(&app.media, fmt.tprintf("Jun %d", 2001 + app.mw.season_num + app.p_act_years), cx + 320, ry + 3, 14, rl.WHITE, .Bold, true)
			if draw_player_step_btn(&app.media, {cx + 400, ry, 24, 22}, "+") && modal_ok {app.p_act_years = min(5, app.p_act_years + 1)}
			if draw_player_step_btn(&app.media, {cx + 428, ry, 24, 22}, "=") && modal_ok {app.p_act_years = 4}

			ry += 28
			ui_text(&app.media, "Contract Type", cx + 44, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
			ui_text_center(&app.media, "Full Time", cx + 320, ry + 3, 14, rl.WHITE, .Bold, true)
		} else if app.p_act_contract_tab == 1 {
			ui_text(&app.media, "Goal Bonus:  None   |   Assist Bonus:  None   |   Clean Sheet Bonus:  None", cx + 36, py + 170, 14, rl.WHITE, .Narrow_Bold, true)
		} else {
			ui_text(&app.media, "Minimum Fee Release Clause:  None   |   Non-Promotion Release:  No", cx + 36, py + 170, 14, rl.WHITE, .Narrow_Bold, true)
		}

		bw := (cw - 6) * 0.5
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, bw, bot_bar_h}, "Cancel", true) && modal_ok {
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + bw + 6, bot_bar_y, bw, bot_bar_h}, "Offer", true) && modal_ok {
			if season.renew_managed_player_contract(&app.mw, app.selected_player_g, i8(app.p_act_years)) {
				sw.profiles[app.selected_player_g].weekly_wage = app.p_act_wage
				set_status(app, fmt.tprintf("Offered %s %s p/w until Jun %d — accepted!", disp_name, fmt_wage(app.p_act_wage), 2001 + app.mw.season_num + app.p_act_years))
			}
			app.player_subscreen = .None
		}

	case .Discipline_Player:
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, disp_name)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, "Discipline Player", cx + cw * 0.5, py + 10, 20, th.text_yellow, .Bold, true)
		ui_text(&app.media, fmt.tprintf("Specify the details of the disciplinary action for %s", disp_name), cx + 22, py + 48, 15, rl.WHITE, .Narrow_Bold, true)
		disc_actions := [3]string{"Official Warning", "Fine 1 Week Wages", "Fine 2 Weeks Wages"}
		ui_text(&app.media, "Disciplinary action:", cx + 38, py + 84, 14, rl.WHITE, .Narrow_Bold, true)
		if draw_player_step_btn(&app.media, {cx + 240, py + 80, 24, 22}, "-") && modal_ok {app.p_act_disc_action = max(0, app.p_act_disc_action - 1)}
		ui_text_center(&app.media, disc_actions[clamp(app.p_act_disc_action, 0, 2)], cx + 350, py + 83, 14, rl.WHITE, .Bold, true)
		if draw_player_step_btn(&app.media, {cx + 436, py + 80, 24, 22}, "+") && modal_ok {app.p_act_disc_action = min(2, app.p_act_disc_action + 1)}

		ui_text(&app.media, "Reason For Disciplinary Action:", cx + 38, py + 124, 14, rl.WHITE, .Narrow_Bold, true)
		reasons := [5]string{"No Reason", "Unprofessional Behaviour", "Dismissal in prior match", "Violent Behaviour", "Poor performance"}
		for r, ri in reasons {
			ry := py + 150 + f32(ri * 22)
			rr := rl.Rectangle{cx + 58, ry, cw - 80, 20}
			hov := modal_ok && rl.CheckCollisionPointRec(mp, rr)
			if hov && rl.IsMouseButtonPressed(.LEFT) {app.p_act_disc_reason = ri}
			col := app.p_act_disc_reason == ri ? th.text_yellow : (hov ? rl.WHITE : rl.Color{190, 198, 206, 255})
			ui_text(&app.media, r, cx + 62, ry + 2, 13, col, .Narrow_Bold, true)
		}

		bw := (cw - 6) * 0.5
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, bw, bot_bar_h}, "Cancel", true) && modal_ok {
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + bw + 6, bot_bar_y, bw, bot_bar_h}, "Confirm", true) && modal_ok {
			act_lbl := disc_actions[clamp(app.p_act_disc_action, 0, 2)]
			rsn_lbl := reasons[clamp(app.p_act_disc_reason, 0, 4)]
			season.push_news(&app.mw, sw.today, .Board_Update,
				fmt.tprintf("%s disciplined (%s)", disp_name, act_lbl),
				fmt.tprintf("You issued %s to %s. Reason: %s.", act_lbl, disp_name, rsn_lbl))
			set_status(app, fmt.tprintf("Issued %s to %s.", act_lbl, disp_name))
			app.player_subscreen = .None
		}

	case .Release_Confirm:
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, t.name)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, fmt.tprintf("Release %s?", disp_name), cx + cw * 0.5, py + 12, 20, th.text_yellow, .Bold, true)
		comp_fee := max(i64(50_000), pr.weekly_wage * 52 * i64(max(1, int(pr.contract_years_left))))
		msg := fmt.tprintf("Are you sure you want to release %s on a free transfer ? %s will have to pay %s in compensation.",
			disp_name, short_club, fmt_money(comp_fee))
		_ = ui_text_wrapped(&app.media, msg, cx + 26, py + 58, cw - 52, 22, 15, rl.WHITE, .Narrow_Bold, true, 4)

		bw := (cw - 6) * 0.5
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, bw, bot_bar_h}, "No", true) && modal_ok {
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + bw + 6, bot_bar_y, bw, bot_bar_h}, "Yes", true) && modal_ok {
			sw.teams[pr.team_idx].balance -= comp_fee
			sw.profiles[app.selected_player_g].retired = true
			season.push_news(&app.mw, sw.today, .Transfer_News,
				fmt.tprintf("%s released on a free transfer", disp_name),
				fmt.tprintf("%s have released %s on a free transfer, paying %s in compensation.", t.name, disp_name, fmt_money(comp_fee)))
			set_status(app, fmt.tprintf("Released %s on a free transfer.", disp_name))
			app.player_subscreen = .None
			switch_view(app, .Squad)
		}

	case .Set_Nickname:
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, disp_name)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, "Player Nickname", cx + cw * 0.5, py + 12, 20, th.text_yellow, .Bold, true)
		box := rl.Rectangle{cx + 42, py + ph * 0.44, cw - 84, 34}
		draw_bevel_rect(box, rl.Color{14, 24, 52, 235}, rl.Color{90, 120, 210, 255}, rl.Color{8, 12, 24, 255})
		txt := string(app.p_act_text_buf[:app.p_act_text_len])
		ui_text(&app.media, fmt.tprintf("%s|", txt), box.x + 10, box.y + 8, 16, rl.WHITE, .Bold, true)

		bw := (cw - 12) / 3
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, bw, bot_bar_h}, "Cancel", true) && modal_ok {
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + bw + 6, bot_bar_y, bw, bot_bar_h}, "Remove", true) && modal_ok {
			meta := app.player_meta[pr.staff_id]
			if len(meta.nickname) > 0 {delete(meta.nickname); meta.nickname = ""}
			app.player_meta[pr.staff_id] = meta
			set_status(app, fmt.tprintf("Removed nickname for %s.", player_name(app, pr.staff_id)))
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + (bw + 6)*2, bot_bar_y, bw, bot_bar_h}, "Ok", true) && modal_ok {
			meta := app.player_meta[pr.staff_id]
			if len(meta.nickname) > 0 {delete(meta.nickname)}
			meta.nickname = app.p_act_text_len > 0 ? strings.clone(txt) : ""
			app.player_meta[pr.staff_id] = meta
			app.player_subscreen = .None
		}

	case .Physio_Report, .Coach_Report:
		is_physio := app.player_subscreen == .Physio_Report
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, disp_name)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, is_physio ? "Request Physio Report" : "Request Coach Report", cx + cw * 0.5, py + 12, 20, th.text_yellow, .Bold, true)
		ui_text(&app.media, fmt.tprintf("Specify the %s you want to file a report on %s:", is_physio ? "physio" : "coach", disp_name), cx + 22, py + 52, 14, rl.WHITE, .Narrow_Bold, true)

		Staff_Pick :: struct {name, role: string}
		staff_list := make([dynamic]Staff_Pick, 0, 16, context.temp_allocator)
		for si in 0..<db.staff_count(&app.database) {
			off_s := si * db.STAFF_DISK_RECORD_SIZE
			if off_s + db.STAFF_DISK_RECORD_SIZE > len(app.database.staff_raw) {break}
			job := app.database.staff_raw[off_s + 61]
			match_j := is_physio ? (job == 9) : (job == 5 || job == 7 || job == 6)
			if !match_j {continue}
			st, ok := db.staff_at(&app.database, si)
			if !ok || st.club_id != t.club_id {continue}
			fn, _ := db.first_name(&app.database, st.first_name_id)
			sn, _ := db.second_name(&app.database, st.second_name_id)
			append(&staff_list, Staff_Pick{
				name = fmt.tprintf("%s %s", latin1_to_utf8(fn, context.temp_allocator), latin1_to_utf8(sn, context.temp_allocator)),
				role = staff_job_role_name(job),
			})
			if len(staff_list) >= 12 {break}
		}
		if len(staff_list) == 0 {
			append(&staff_list, Staff_Pick{name = is_physio ? "Club Physio" : "Assistant Manager", role = is_physio ? "Physio" : "Assistant Manager"})
		}
		if !is_physio {
			if draw_cm_grey_btn(&app.media, {cx + cw - 110, py + 34, 96, 20}, "Select All", true, 12) && modal_ok {
				app.p_act_staff_sel = 0
			}
		}
		for sp, spi in staff_list {
			ry := py + 84 + f32(spi * 22)
			rr := rl.Rectangle{cx + 42, ry, cw - 84, 20}
			hov := modal_ok && rl.CheckCollisionPointRec(mp, rr)
			if hov && rl.IsMouseButtonPressed(.LEFT) {app.p_act_staff_sel = spi}
			col := app.p_act_staff_sel == spi ? th.text_yellow : (hov ? rl.WHITE : rl.Color{190, 198, 206, 255})
			ui_text(&app.media, sp.name, cx + 48, ry + 2, 14, col, .Narrow_Bold, true)
			if !is_physio {
				ui_text(&app.media, sp.role, cx + cw * 0.55, ry + 2, 14, col, .Narrow_Bold, true)
			}
		}

		bw := (cw - 6) * 0.5
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, bw, bot_bar_h}, "Cancel", true) && modal_ok {
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + bw + 6, bot_bar_y, bw, bot_bar_h}, "Confirm", true) && modal_ok {
			picked := staff_list[clamp(app.p_act_staff_sel, 0, len(staff_list) - 1)]
			if is_physio {
				season.push_news(&app.mw, sw.today, .Injury_Report,
					fmt.tprintf("Physio report on %s", disp_name),
					fmt.tprintf("%s reports that %s is currently at %d%% condition (%s).", picked.name, disp_name, cond_pct, is_injured ? "currently injured" : "no injury concerns"))
			} else {
				season.push_news(&app.mw, sw.today, .Board_Update,
					fmt.tprintf("Coach report on %s", disp_name),
					fmt.tprintf("%s (%s) rates %s as a %s (CA %d / PA %d) who can contribute strongly to the squad.", picked.name, picked.role, disp_name, player_full_position_title(pr, full_a), pr.current_ability, pr.potential))
			}
			set_status(app, fmt.tprintf("Requested %s report on %s — check News.", is_physio ? "physio" : "coach", disp_name))
			app.player_subscreen = .None
		}

	case .Create_Staff_Note:
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, disp_name)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, "Create Staff Note", cx + cw * 0.5, py + 12, 20, th.text_yellow, .Bold, true)
		ui_text(&app.media, fmt.tprintf("Specify the details of the manager note for %s", disp_name), cx + 22, py + 48, 14, rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, "Note :", cx + 32, py + 76, 14, rl.WHITE, .Narrow_Bold, true)
		txt := string(app.p_act_text_buf[:app.p_act_text_len])
		ui_text(&app.media, fmt.tprintf("%s|", txt), cx + 92, py + 76, 14, th.text_yellow, .Bold, true)

		ui_text(&app.media, "Reminder Required ?", cx + 32, py + 116, 14, rl.WHITE, .Narrow_Bold, true)
		rems := [3]string{"No Reminder", "One Week", "One Month"}
		for rm, ri in rems {
			ry := py + 140 + f32(ri * 21)
			rr := rl.Rectangle{cx + 52, ry, 240, 20}
			hov := modal_ok && rl.CheckCollisionPointRec(mp, rr)
			if hov && rl.IsMouseButtonPressed(.LEFT) {app.p_act_note_rem = ri}
			ui_text(&app.media, rm, cx + 58, ry + 2, 13, app.p_act_note_rem == ri ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
		}

		ui_text(&app.media, "Reason for note:", cx + 32, py + 220, 14, rl.WHITE, .Narrow_Bold, true)
		nrs := [5]string{"None", "Promising Youngster", "Transfer Prospect", "Contract Renewal", "Squad Member"}
		for nr, ni in nrs {
			ry := py + 244 + f32(ni * 21)
			rr := rl.Rectangle{cx + 52, ry, 260, 20}
			hov := modal_ok && rl.CheckCollisionPointRec(mp, rr)
			if hov && rl.IsMouseButtonPressed(.LEFT) {app.p_act_note_reason = ni}
			ui_text(&app.media, nr, cx + 58, ry + 2, 13, app.p_act_note_reason == ni ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
		}

		bw := (cw - 6) * 0.5
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, bw, bot_bar_h}, "Cancel", true) && modal_ok {
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + bw + 6, bot_bar_y, bw, bot_bar_h}, "Confirm", true) && modal_ok {
			note_s := app.p_act_text_len > 0 ? fmt.tprintf("[%s / %s] %s", disp_name, nrs[clamp(app.p_act_note_reason, 0, 4)], txt) : fmt.tprintf("[%s] %s", disp_name, nrs[clamp(app.p_act_note_reason, 0, 4)])
			season.add_manager_note(&app.mw, sw.today, note_s)
			set_status(app, fmt.tprintf("Created staff note for %s.", disp_name))
			app.player_subscreen = .None
		}

	case .Compare_Set1_Confirm, .Compare_Set2_Confirm:
		slot_i := app.player_subscreen == .Compare_Set1_Confirm ? 0 : 1
		ord := slot_i == 0 ? "1st" : "2nd"
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, manager_full_name(app))
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, fmt.tprintf("Set as %s player in comparison?", ord), cx + cw * 0.5, py + 12, 20, th.text_yellow, .Bold, true)
		ui_text_center(&app.media, fmt.tprintf("Set %s as %s player in comparison?", disp_name, ord), cx + cw * 0.5, py + ph * 0.45, 16, rl.WHITE, .Bold, true)

		bw := (cw - 6) * 0.5
		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, bw, bot_bar_h}, "No", true) && modal_ok {
			app.player_subscreen = .None
		}
		if draw_cm_grey_btn(&app.media, {cx + bw + 6, bot_bar_y, bw, bot_bar_h}, "Yes", true) && modal_ok {
			app.compare_slots[slot_i] = Compare_Slot{
				valid    = true,
				div_idx  = app.selected_div,
				player_g = app.selected_player_g,
				staff_id = pr.staff_id,
			}
			set_status(app, fmt.tprintf("Set %s as %s player in comparison.", disp_name, ord))
			app.player_subscreen = .None
		}
	}
}

draw_player_step_btn :: proc(ms: ^Media_State, r: rl.Rectangle, label: string) -> bool {
	hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
	bg := hov ? rl.Color{32, 78, 198, 255} : rl.Color{0, 28, 132, 255}
	draw_bevel_rect(r, bg, rl.Color{110, 148, 240, 255}, rl.Color{0, 12, 64, 255})
	ui_text_center(ms, label, r.x + r.width * 0.5, r.y + 3, 13, rl.WHITE, .Bold)
	return hov && rl.IsMouseButtonPressed(.LEFT)
}
