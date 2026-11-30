package main

import "core:fmt"
import rl "vendor:raylib"
import season "../sim/season"

// Dedicated CM 01/02 Career & Setup screens:
//   - Quick Start Game (26 game/qstart/*.qst countries)
//   - Finances & Board Room
//   - Club General Info (real stadium.dat + club.dat)
//   - Manager Profile / Job Centre / Go on Holiday
//   - Training Schedules
//   - League Player Stats (Top Scorers, Discipline, Ratings)
//   - Match Report (post-match & clickable from Fixtures)

draw_quick_start_view :: proc(app: ^App_State, W, H, sb_w: f32, banner_r: rl.Rectangle, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	draw_cm_background(&app.media, .Setup_Pitch, sb_w, 26)
	draw_cm_left_bar(&app.media, sb_w, H, false)
	draw_setup_sidebar(app, sb_w)

	cx := banner_r.x
	cw := banner_r.width
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 44}, "Quick Start Game - Select Country")

	p_y: f32 = 136
	p_h := bot_bar_y - p_y - 10
	rl.DrawRectangle(i32(cx), i32(p_y), i32(cw), i32(p_h), rl.Color{10, 14, 22, 178})
	ui_text_center(&app.media, "Select a pre-configured Quick Start country to jump straight into club selection:",
		cx + cw * 0.5, p_y + 10, 14, th.text_yellow, .Narrow_Bold, true)

	col_w := (cw - 44) * 0.5
	rows_pc := max(10, int((p_h - 42) / 30))
	for qs, qi in app.qstart_entries {
		col := qi % 2
		row := qi / 2
		if row >= rows_pc {break}
		rx := cx + 14 + f32(col) * (col_w + 16)
		ry := p_y + 38 + f32(row * 30)
		rr := rl.Rectangle{rx, ry, col_w, 26}
		sel := qi == app.qstart_sel_idx
		hov := !app.confirm_quit && app.save_dialog.mode == .None && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if sel {rl.DrawRectangleRec(rr, rl.Color{0, 0, 148, 220}); rl.DrawRectangleLinesEx(rr, 1.5, th.text_yellow)}
		else if hov {rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			app.qstart_sel_idx = qi
		}
		pn := app.playable_nations[qs.nation_idx]
		ui_text(&app.media, qs.nation_name, rx + 10, ry + 4, 16, sel ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
		ui_text_right(&app.media, fmt.tprintf("%s.qst  (%d divs)", qs.code, len(pn.comp_ids)), rx + col_w - 10, ry + 5, 13, th.text_cyan, .Narrow_Bold, true)
	}

	if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
		switch_view(app, .Main_Menu)
	}
	can_go := app.qstart_sel_idx >= 0 && app.qstart_sel_idx < len(app.qstart_entries)
	if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Load Quick Start", can_go) && !app.confirm_quit && can_go {
		qs := app.qstart_entries[app.qstart_sel_idx]
		for _, ni in app.nation_modes {app.nation_modes[ni] = .None}
		app.nation_modes[qs.nation_idx] = .Selected
		app.selected_nation_i = qs.nation_idx
		app.start_date_nation_i = qs.nation_idx
		app.setup_progress = 0
		app.setup_world_done = false
		app.new_game_step = 2
		switch_view(app, .New_Game)
	}
}

draw_finances_board_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	t := sw.teams[app.selected_team]
	is_my := app.selected_div == app.mw.managed_div && app.selected_team == app.mw.managed_team
	kit := club_kit_colors(&app.media, t.club_id)

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, fmt.tprintf("%s Finances & Board", t.name))

	t5 := (cw - 12) / 5
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "General Info") && !app.confirm_quit {switch_view(app, .Club_Info)}
	_ = draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Finances", true)
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Training") && !app.confirm_quit {switch_view(app, .Training)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}

	py := tab_y + tab_h + 8
	ph := bot_tab_y - py - 8
	half_w := (cw - 10) * 0.5
	rl.DrawRectangle(i32(cx), i32(py), i32(half_w), i32(ph), th.panel_bg)
	rl.DrawRectangle(i32(cx + half_w + 10), i32(py), i32(half_w), i32(ph), th.panel_bg)

	// Left panel: Financial Summary
	rl.DrawRectangle(i32(cx), i32(py), i32(half_w), 30, rl.Color{32, 38, 46, 190})
	ui_text_center(&app.media, "Club Financial Overview", cx + half_w * 0.5, py + 6, 17, th.text_yellow, .Bold, true)

	wage_bill: i64 = 0
	squad_val: i64 = 0
	sq_cnt := 0
	for pr in sw.profiles {
		if !pr.retired && pr.team_idx == app.selected_team {
			wage_bill += pr.weekly_wage
			squad_val += season.estimate_player_value(pr, sw.today)
			sq_cnt += 1
		}
	}
	est_gate := i64(max(8000, int(t.reputation) * 4)) * 22
	fin_rows := [8][2]string{
		{"Club Balance",          fmt_money(t.balance)},
		{"Transfer Budget",       fmt_money(t.transfer_budget)},
		{"Wage Bill",             fmt.tprintf("%s (%d players)", fmt_wage(wage_bill), sq_cnt)},
		{"Annual Wage Spend",     fmt_money(wage_bill * 52)},
		{"Est. Squad Value",      fmt_money(squad_val)},
		{"Est. Home Gate",        fmt_money(est_gate)},
		{"Financial Status",      t.balance >= 5_000_000 ? "Rich / Secure" : (t.balance >= 0 ? "Okay" : "Insecure")},
		{"Transfer Policy",       t.transfer_budget >= 2_000_000 ? "Active Buyer" : "Careful / Bosman"},
	}
	for row, idx in fin_rows {
		ry := py + 42 + f32(idx * 34)
		draw_cm_blue_badge(&app.media, {cx + 12, ry, 148, 24}, row[0], th.text_yellow)
		col := (idx == 0 && t.balance < 0) ? rl.Color{255, 90, 90, 255} : (idx <= 1 ? rl.Color{136, 240, 168, 255} : rl.WHITE)
		ui_text(&app.media, row[1], cx + 170, ry + 4, 15, col, .Narrow_Bold, true)
	}

	// Right panel: Board Room & Confidence
	rx := cx + half_w + 10
	rl.DrawRectangle(i32(rx), i32(py), i32(half_w), 30, rl.Color{32, 38, 46, 190})
	ui_text_center(&app.media, "Board Room & Confidence", rx + half_w * 0.5, py + 6, 17, th.text_yellow, .Bold, true)

	b := &app.mw.board
	if is_my {
		conf_col := b.confidence >= 70 ? rl.Color{110, 240, 140, 255} : (b.confidence >= 45 ? th.text_yellow : rl.Color{255, 90, 90, 255})
		ui_text(&app.media, "Board Confidence:", rx + 16, py + 46, 15, th.text_white, .Narrow_Bold, true)
		bar_r := rl.Rectangle{rx + 16, py + 72, half_w - 32, 24}
		rl.DrawRectangleRec(bar_r, rl.Color{18, 22, 30, 235})
		rl.DrawRectangle(i32(bar_r.x + 2), i32(bar_r.y + 2), i32((bar_r.width - 4) * f32(clamp(int(b.confidence), 0, 100)) / 100.0), i32(bar_r.height - 4), conf_col)
		rl.DrawRectangleLinesEx(bar_r, 1.5, rl.WHITE)
		ui_text_center(&app.media, fmt.tprintf("%d%%", b.confidence), bar_r.x + bar_r.width * 0.5, bar_r.y + 4, 14, rl.BLACK, .Narrow_Bold)

		board_rows := [5][2]string{
			{"Expectation",      season.board_expectation_name(b.expectation)},
			{"Manager",          manager_full_name(app)},
			{"Seasons Managed",  fmt.tprintf("%d", max(1, b.seasons_managed + 1))},
			{"Trophies Won",     fmt.tprintf("%d", b.trophies_won)},
			{"Board Warnings",   fmt.tprintf("%d", b.warnings)},
		}
		for row, idx in board_rows {
			ry := py + 114 + f32(idx * 34)
			draw_cm_blue_badge(&app.media, {rx + 14, ry, 142, 24}, row[0], th.text_yellow)
			ui_text(&app.media, row[1], rx + 166, ry + 4, 15, rl.WHITE, .Narrow_Bold, true)
		}

		if draw_cm_grey_btn(&app.media, {rx + 16, py + ph - 82, half_w - 32, 28}, "Request Extra Transfer Funds", true, 13) && !app.confirm_quit {
			if b.confidence >= 65 && t.balance > t.transfer_budget + 2_000_000 {
				bonus := min(i64(2_000_000), (t.balance - t.transfer_budget) / 3)
				sw.teams[app.selected_team].transfer_budget += bonus
				set_status(app, fmt.tprintf("Board approved extra %s transfer funds!", fmt_money(bonus)))
			} else {
				set_status(app, "Board rejected transfer funds request - improve results or club balance first.")
			}
		}
		if draw_cm_grey_btn(&app.media, {rx + 16, py + ph - 44, half_w - 32, 28}, "Board Confidence & Requests", true, 13) && !app.confirm_quit {
			switch_view(app, .Board_Confidence)
		}
	} else {
		_ = ui_text_wrapped(&app.media, fmt.tprintf("You are viewing financial estimates for %s. Detailed board confidence and budget requests are only available for your managed club.", t.name),
			rx + 18, py + 54, half_w - 36, 22, 15, th.text_white, .Narrow_Bold, true)
	}

	t4 := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(app, .Tactics)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(app, .Inbox)}
}

draw_club_info_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	t := sw.teams[app.selected_team]
	is_my := app.selected_div == app.mw.managed_div && app.selected_team == app.mw.managed_team
	kit := club_kit_colors(&app.media, t.club_id)
	det := lookup_club_detail(&app.database, t.club_id)

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, fmt.tprintf("%s - General Info", t.name))

	t5 := (cw - 12) / 5
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	_ = draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "General Info", true)
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Finances") && !app.confirm_quit {switch_view(app, .Finances)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Training") && !app.confirm_quit {switch_view(app, .Training)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}

	py := tab_y + tab_h + 8
	ph := bot_tab_y - py - 8
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	sq_cnt := 0
	age_sum := 0
	Key_P :: struct {g: int, ca: i16}
	keys := make([dynamic]Key_P, 0, 48, context.temp_allocator)
	for pr, g in sw.profiles {
		if !pr.retired && pr.team_idx == app.selected_team {
			sq_cnt += 1
			age_sum += season.player_age(pr, sw.today)
			append(&keys, Key_P{g = g, ca = pr.current_ability})
		}
	}
	for i := 1; i < len(keys); i += 1 {
		k := keys[i]; j := i - 1
		for j >= 0 && keys[j].ca < k.ca {keys[j + 1] = keys[j]; j -= 1}
		keys[j + 1] = k
	}
	avg_age := sq_cnt > 0 ? f32(age_sum) / f32(sq_cnt) : 24.0
	rep_lbl := det.reputation >= 8500 ? "World Class" : (det.reputation >= 7000 ? "Continental" : (det.reputation >= 5500 ? "National" : "Regional"))

	eff_cap := det.capacity + (is_my ? i32(app.mw.board.stadium_capacity_bonus) : 0)
	eff_seat := det.seating_capacity + (is_my ? i32(app.mw.board.stadium_capacity_bonus) : 0)
	rows := [8][2]string{
		{"Full Name",       t.name},
		{"Nation",          det.nation_name},
		{"Division",        sw.competition_name},
		{"Manager",         is_my ? manager_full_name(app) : "AI Manager"},
		{"Stadium",         det.stadium_name},
		{"Capacity",        fmt.tprintf("%d (%d seated)", eff_cap, eff_seat)},
		{"Reputation",      fmt.tprintf("%s (%d)", rep_lbl, det.reputation)},
		{"Squad Overview",  fmt.tprintf("%d players  |  Avg Age %.1f", sq_cnt, avg_age)},
	}
	for r, ri in rows {
		ry := py + 18 + f32(ri * 34)
		draw_cm_blue_badge(&app.media, {cx + 16, ry, 146, 24}, r[0], th.text_yellow)
		ui_text(&app.media, r[1], cx + 174, ry + 4, 15, rl.WHITE, .Narrow_Bold, true)
	}

	rx := cx + cw * 0.56
	rw := cw * 0.42
	rl.DrawRectangle(i32(rx), i32(py + 16), i32(rw), 64, rl.Color{20, 26, 36, 210})
	draw_bevel_rect({rx + 12, py + 26, 72, 44}, kit.bg, rl.WHITE, rl.BLACK)
	ui_text_center(&app.media, len(det.short_name) > 0 ? det.short_name[:min(3, len(det.short_name))] : "KIT", rx + 48, py + 40, 15, kit.fg, .Bold, true)
	ui_text(&app.media, "Official Club Kit", rx + 98, py + 28, 15, th.text_yellow, .Narrow_Bold, true)
	ui_text(&app.media, "Loaded from colour.dat", rx + 98, py + 50, 12, th.text_muted, .Narrow)

	ui_text(&app.media, "Key Squad Players", rx, py + 98, 16, th.text_yellow, .Bold, true)
	rl.DrawLine(i32(rx), i32(py + 120), i32(rx + rw), i32(py + 120), th.line_col)
	for i in 0..<min(7, len(keys)) {
		g := keys[i].g
		pr := sw.profiles[g]
		ry := py + 128 + f32(i * 28)
		rr := rl.Rectangle{rx, ry, rw, 24}
		hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			app.selected_player_g = g
			switch_view(app, .Player_Profile)
		}
		draw_cm_blue_badge(&app.media, {rx + 2, ry + 1, 64, 21}, player_pos_str(app, pr))
		ui_text(&app.media, player_name(app, pr.staff_id), rx + 74, ry + 4, 14, hov ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
		draw_cm_pts_badge(&app.media, {rx + rw - 48, ry + 1, 44, 21}, fmt.tprintf("%d", pr.current_ability))
	}

	t4 := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Finances") && !app.confirm_quit {switch_view(app, .Finances)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "League Stats") && !app.confirm_quit {switch_view(app, .League_Stats)}
}

draw_manager_profile_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, manager_full_name(app), mt.name)

	t4 := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "News") && !app.confirm_quit {switch_view(app, .Inbox)}
	_ = draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Manager Profile", true)
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Finances & Board") && !app.confirm_quit {switch_view(app, .Finances)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Hall of Fame") && !app.confirm_quit {switch_view(app, .Hall_Of_Fame)}

	py := tab_y + tab_h + 8
	ph := bot_tab_y - py - 8
	half_w := (cw - 10) * 0.5
	rl.DrawRectangle(i32(cx), i32(py), i32(half_w), i32(ph), th.panel_bg)
	rl.DrawRectangle(i32(cx + half_w + 10), i32(py), i32(half_w), i32(ph), th.panel_bg)

	rl.DrawRectangle(i32(cx), i32(py), i32(half_w), 30, rl.Color{32, 38, 46, 190})
	ui_text_center(&app.media, "Manager Career & Holiday", cx + half_w * 0.5, py + 6, 17, th.text_yellow, .Bold, true)

	nat_name := (app.mgr_nat_idx >= 0 && app.mgr_nat_idx < len(app.all_nations)) ? app.all_nations[app.mgr_nat_idx].name : "England"
	trow := mw_div.table[app.mw.managed_team]
	m_rows := [6][2]string{
		{"Name",           manager_full_name(app)},
		{"Nationality",    nat_name},
		{"Current Club",   mt.name},
		{"Division",       mw_div.competition_name},
		{"Season Record",  fmt.tprintf("P%d  W%d  D%d  L%d  (%d pts)", trow.played, trow.won, trow.drawn, trow.lost, trow.points)},
		{"Trophies Won",   fmt.tprintf("%d", app.mw.board.trophies_won)},
	}
	for r, ri in m_rows {
		ry := py + 42 + f32(ri * 32)
		draw_cm_blue_badge(&app.media, {cx + 12, ry, 134, 24}, r[0], th.text_yellow)
		ui_text(&app.media, r[1], cx + 156, ry + 4, 14, rl.WHITE, .Narrow_Bold, true)
	}

	hy := py + 248
	ui_text(&app.media, "Go on Holiday (Assistant takes charge):", cx + 14, hy, 15, th.text_yellow, .Bold, true)
	hol_opts := [4]struct{lbl: string, days: int}{
		{"1 Week (7 days)", 7},
		{"1 Month (30 days)", 30},
		{"3 Months (90 days)", 90},
		{"Rest of Season", 365},
	}
	for ho, hi in hol_opts {
		col := hi % 2; row := hi / 2
		bw := (half_w - 34) * 0.5
		if draw_cm_grey_btn(&app.media, {cx + 14 + f32(col)*(bw + 6), hy + 28 + f32(row * 36), bw, 28}, ho.lbl, !app.has_live_match && !app.has_pre_match, 13) && !app.confirm_quit {
			for _ in 0..<ho.days {
				if season.is_multi_league_season_complete(&app.mw) {break}
				if !season.step_multi_league_day(&app.mw, app.random_table) {break}
			}
			app.selected_news_idx = max(0, len(app.mw.inbox) - 1)
			set_status(app, fmt.tprintf("Returned from holiday (%s) - %s", ho.lbl, fmt_cm_date(managed_world(app).today)))
		}
	}

	rx := cx + half_w + 10
	rl.DrawRectangle(i32(rx), i32(py), i32(half_w), 30, rl.Color{32, 38, 46, 190})
	ui_text_center(&app.media, "Job Centre & Available Positions", rx + half_w * 0.5, py + 6, 17, th.text_yellow, .Bold, true)

	b := &app.mw.board
	if b.job_offer_club_id >= 0 {
		rl.DrawRectangle(i32(rx + 12), i32(py + 42), i32(half_w - 24), 56, rl.Color{0, 96, 24, 210})
		ui_text(&app.media, fmt.tprintf("ACTIVE OFFER: %s", b.job_offer_club_name), rx + 22, py + 48, 15, th.text_yellow, .Bold, true)
		if draw_cm_small_btn(&app.media, {rx + 22, py + 70, 156, 22}, "Accept Job Offer", false, true) && !app.confirm_quit {
			if season.accept_job_offer(&app.mw) {
				app.view_div = app.mw.managed_div; app.selected_div = app.mw.managed_div; app.selected_team = app.mw.managed_team
				set_status(app, fmt.tprintf("Accepted job at %s!", managed_world(app).teams[app.mw.managed_team].name))
			}
		}
	} else {
		ui_text(&app.media, "No direct rival job offers today. Apply to clubs below:", rx + 14, py + 46, 13, th.text_muted, .Narrow_Bold, true)
	}

	jy := py + 110
	shown := 0
	for d in 0..<app.mw.active_divisions {
		if app.bg_div_flags[d] {continue}
		dw := &app.mw.divisions[d]
		rows := season.standings(dw, context.temp_allocator)
		for k := max(0, len(rows) - 3); k < len(rows) && shown < 8; k += 1 {
			r := rows[k]
			if d == app.mw.managed_div && r.team_idx == app.mw.managed_team {continue}
			ry := jy + f32(shown * 32)
			draw_cm_blue_badge(&app.media, {rx + 12, ry, 46, 22}, fmt_ordinal(int(r.position)))
			ui_text(&app.media, r.name, rx + 66, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
			if draw_cm_small_btn(&app.media, {rx + half_w - 94, ry, 82, 22}, "Take Job", false, false) && !app.confirm_quit && !app.has_live_match {
				app.mw.managed_club_id = r.club_id
				season.locate_managed_club(&app.mw)
				app.view_div = app.mw.managed_div; app.selected_div = app.mw.managed_div; app.selected_team = app.mw.managed_team
				set_status(app, fmt.tprintf("Appointed manager of %s!", r.name))
			}
			shown += 1
		}
	}

	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(app, .Tactics)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(app, .Inbox)}
}

draw_training_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, fmt.tprintf("%s Training", mt.name))

	t5 := (cw - 12) / 5
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "General Info") && !app.confirm_quit {switch_view(app, .Club_Info)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Finances") && !app.confirm_quit {switch_view(app, .Finances)}
	_ = draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Training", true)
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, "Tactics") && !app.confirm_quit {switch_view(app, .Tactics)}

	py := tab_y + tab_h + 8
	ph := bot_tab_y - py - 8
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	scheds := [5]string{"General", "Goalkeepers", "Fitness", "Tactics", "Shooting & Skills"}
	ui_text(&app.media, "Training Schedule:", cx + 14, py + 12, 15, th.text_yellow, .Bold, true)
	for sc, si in scheds {
		if draw_cm_small_btn(&app.media, {cx + 178 + f32(si * 124), py + 8, 118, 26}, sc, app.training_sched == si) && !app.confirm_quit {
			app.training_sched = si
		}
	}
	intens := [3]string{"Light", "Medium", "Intensive"}
	ui_text(&app.media, "Workload Intensity:", cx + 14, py + 48, 15, th.text_yellow, .Bold, true)
	for it, ii in intens {
		if draw_cm_small_btn(&app.media, {cx + 178 + f32(ii * 116), py + 44, 110, 26}, it, app.training_intensity == ii) && !app.confirm_quit {
			app.training_intensity = ii
		}
	}
	if draw_cm_grey_btn(&app.media, {cx + cw - 196, py + 44, 182, 26}, "Rest Tired Players", true, 13) && !app.confirm_quit {
		rested := 0
		for pr, g in mw_div.profiles {
			if !pr.retired && pr.team_idx == app.mw.managed_team && mw_div.players[g].injury_idx < 0 && mw_div.players[g].condition < 8800 {
				mw_div.players[g].condition = min(i16(9800), mw_div.players[g].condition + 600)
				rested += 1
			}
		}
		set_status(app, fmt.tprintf("Rested %d tired squad player(s) (+6%% condition).", rested))
	}

	hy := py + 84
	draw_cm_col_hdr(&app.media, {cx + 10, hy, 220, 22}, "Player")
	draw_cm_col_hdr(&app.media, {cx + 234, hy, 70, 22}, "Pos")
	draw_cm_col_hdr(&app.media, {cx + 308, hy, 120, 22}, "Schedule")
	draw_cm_col_hdr(&app.media, {cx + 432, hy, 90, 22}, "Cond")
	draw_cm_col_hdr(&app.media, {cx + 526, hy, 90, 22}, "Morale")
	draw_cm_col_hdr(&app.media, {cx + 620, hy, cw - 654, 22}, "Status")

	sq := make([dynamic]int, 0, 48, context.temp_allocator)
	for pr, g in mw_div.profiles {
		if !pr.retired && pr.team_idx == app.mw.managed_team {append(&sq, g)}
	}
	vis := max(8, int((ph - 120) / 24))
	draw_cm_scrollbar(&app.media, cx + cw - 24, hy + 24, ph - 116, &app.list_scroll, len(sq), vis, app.confirm_quit)
	off := clamp(app.list_scroll, 0, max(0, len(sq) - vis))
	for i in 0..<min(vis, len(sq) - off) {
		g := sq[off + i]
		pr := mw_div.profiles[g]
		ps := mw_div.players[g]
		ry := hy + 26 + f32(i * 24)
		ui_text(&app.media, player_name(app, pr.staff_id), cx + 16, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
		ui_text_center(&app.media, player_pos_str(app, pr), cx + 269, ry + 3, 13, th.text_yellow, .Narrow_Bold)
		p_sched := pr.gk >= 15 ? "Goalkeepers" : scheds[app.training_sched % 5]
		ui_text_center(&app.media, p_sched, cx + 368, ry + 3, 13, th.text_cyan, .Narrow_Bold)
		cond_pct := int(ps.condition) / 100
		cond_col := cond_pct >= 85 ? rl.Color{136, 240, 168, 255} : (cond_pct >= 70 ? th.text_yellow : rl.Color{255, 96, 96, 255})
		ui_text_center(&app.media, fmt.tprintf("%d%%", cond_pct), cx + 477, ry + 3, 13, cond_col, .Narrow_Bold)
		mor_lbl := ps.morale >= 16 ? "Superb" : (ps.morale >= 13 ? "Good" : (ps.morale >= 9 ? "Okay" : "Poor"))
		ui_text_center(&app.media, mor_lbl, cx + 571, ry + 3, 13, rl.WHITE, .Narrow_Bold)
		st_s := ps.injury_idx >= 0 ? "Injured (Physio)" : fmt.tprintf("Training (%s)", intens[app.training_intensity % 3])
		ui_text(&app.media, st_s, cx + 628, ry + 3, 13, ps.injury_idx >= 0 ? rl.Color{255, 96, 96, 255} : th.text_muted, .Narrow_Bold)
	}

	t4 := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Tactics") && !app.confirm_quit {switch_view(app, .Tactics)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(app, .Inbox)}
}

draw_league_stats_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	dw := &app.mw.divisions[app.view_div]
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, fmt.tprintf("%s - Player Stats", dw.competition_name))

	t4 := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "Top Scorers", app.league_stats_tab == 0) && !app.confirm_quit {app.league_stats_tab = 0; app.list_scroll = 0}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Most Appearances", app.league_stats_tab == 1) && !app.confirm_quit {app.league_stats_tab = 1; app.list_scroll = 0}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Highest Ability", app.league_stats_tab == 2) && !app.confirm_quit {app.league_stats_tab = 2; app.list_scroll = 0}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Discipline (Cards)", app.league_stats_tab == 3) && !app.confirm_quit {app.league_stats_tab = 3; app.list_scroll = 0}

	py := tab_y + tab_h + 8
	ph := bot_tab_y - py - 8
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	Stat_Row :: struct {g: int, metric: int}
	rows := make([dynamic]Stat_Row, 0, len(dw.profiles), context.temp_allocator)
	for pr, g in dw.profiles {
		if pr.retired {continue}
		m := int(pr.goals)
		switch app.league_stats_tab {
		case 1: m = int(pr.appearances)
		case 2: m = int(pr.current_ability)
		case 3: m = int(pr.yellow_cards)
		}
		append(&rows, Stat_Row{g = g, metric = m})
	}
	top_n := min(40, len(rows))
	for i in 0..<top_n {
		best := i
		for j := i + 1; j < len(rows); j += 1 {
			if rows[j].metric > rows[best].metric {best = j}
		}
		rows[i], rows[best] = rows[best], rows[i]
	}

	hy := py + 6
	draw_cm_col_hdr(&app.media, {cx + 8, hy, 54, 22}, "Pos")
	draw_cm_col_hdr(&app.media, {cx + 66, hy, 220, 22}, "Player")
	draw_cm_col_hdr(&app.media, {cx + 290, hy, 210, 22}, "Club")
	draw_cm_col_hdr(&app.media, {cx + 504, hy, 64, 22}, "Apps")
	draw_cm_col_hdr(&app.media, {cx + 572, hy, 64, 22}, "Goals")
	draw_cm_col_hdr(&app.media, {cx + 640, hy, 64, 22}, "Yel")
	draw_cm_col_hdr(&app.media, {cx + 708, hy, cw - 742, 22}, "CA")

	vis := max(10, int((ph - 36) / 25))
	draw_cm_scrollbar(&app.media, cx + cw - 24, hy + 24, ph - 34, &app.list_scroll, top_n, vis, app.confirm_quit)
	off := clamp(app.list_scroll, 0, max(0, top_n - vis))
	for i in 0..<min(vis, top_n - off) {
		sr := rows[off + i]
		pr := dw.profiles[sr.g]
		ry := hy + 26 + f32(i * 25)
		rr := rl.Rectangle{cx + 8, ry, cw - 36, 23}
		hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			app.selected_div = app.view_div
			app.selected_team = pr.team_idx
			app.selected_player_g = sr.g
			switch_view(app, .Player_Profile)
		}
		draw_cm_blue_badge(&app.media, {cx + 8, ry, 54, 22}, fmt_ordinal(off + i + 1))
		is_my := app.view_div == app.mw.managed_div && pr.team_idx == app.mw.managed_team
		ui_text(&app.media, player_name(app, pr.staff_id), cx + 72, ry + 4, 14, is_my ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, dw.teams[pr.team_idx].name, cx + 296, ry + 4, 14, th.text_cyan, .Narrow_Bold, true)
		ui_text_center(&app.media, fmt.tprintf("%d", pr.appearances), cx + 536, ry + 4, 14, rl.WHITE, .Narrow_Bold)
		ui_text_center(&app.media, fmt.tprintf("%d", pr.goals), cx + 604, ry + 4, 14, th.text_yellow, .Narrow_Bold)
		ui_text_center(&app.media, fmt.tprintf("%d", pr.yellow_cards), cx + 672, ry + 4, 14, rl.WHITE, .Narrow_Bold)
		draw_cm_pts_badge(&app.media, {cx + 712, ry, cw - 748, 22}, fmt.tprintf("%d", pr.current_ability))
	}

	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Domestic Cup") && !app.confirm_quit {switch_view(app, .Cup)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(app, .Europe)}
}

draw_match_report_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)

	// Prefer the real saved Match_Report_Summary from the user's played match!
	if app.last_match_report.valid {
		rep := &app.last_match_report
		hk := club_kit_colors(&app.media, rep.home_club_id)
		ak := club_kit_colors(&app.media, rep.away_club_id)

		half_w := (cw - 4) * 0.5
		score_box: f32 = 46
		draw_bevel_rect({cx, 10, half_w, 58}, hk.bg, rl.WHITE, rl.BLACK)
		ui_text(&app.media, rep.home_name, cx + 14, 24, 24, hk.fg, .Bold, true)
		draw_bevel_rect({cx + half_w - score_box - 5, 15, score_box, 48}, rl.Color{220, 222, 226, 255}, rl.WHITE, rl.Color{64, 64, 64, 255})
		ui_text_center(&app.media, fmt.tprintf("%d", rep.home_goals), cx + half_w - score_box * 0.5 - 5, 24, 28, rl.BLACK, .Bold)

		rx_sc := cx + half_w + 4
		draw_bevel_rect({rx_sc, 10, half_w, 58}, ak.bg, rl.WHITE, rl.BLACK)
		ui_text(&app.media, rep.away_name, rx_sc + 14, 24, 24, ak.fg, .Bold, true)
		draw_bevel_rect({rx_sc + half_w - score_box - 5, 15, score_box, 48}, rl.Color{220, 222, 226, 255}, rl.WHITE, rl.Color{64, 64, 64, 255})
		ui_text_center(&app.media, fmt.tprintf("%d", rep.away_goals), rx_sc + half_w - score_box * 0.5 - 5, 24, 28, rl.BLACK, .Bold)

		rl.DrawRectangle(i32(cx), i32(tab_y), i32(cw), 28, rl.Color{24, 28, 36, 200})
		ui_text_center(&app.media, fmt.tprintf("%s  |  %s (HT %d-%d)  |  %s  |  Att: %d  |  Ref: %s",
			fmt_cm_date(rep.match_date), rep.competition_name, rep.ht_home_goals, rep.ht_away_goals,
			rep.venue_name, rep.attendance, rep.referee_name),
			cx + cw * 0.5, tab_y + 6, 12, th.text_yellow, .Narrow_Bold, true)

		py := tab_y + 34
		ph := bot_tab_y - py - 8
		lw := (cw - 10) * 0.5
		rl.DrawRectangle(i32(cx), i32(py), i32(lw), i32(ph), th.panel_bg)
		rl.DrawRectangle(i32(cx + lw + 10), i32(py), i32(lw), i32(ph), th.panel_bg)

		// Left: Real Player Ratings (Home & Away side by side)
		ui_text_center(&app.media, "Player Ratings", cx + lw * 0.5, py + 6, 15, th.text_yellow, .Bold, true)
		col_r := (lw - 14) * 0.5
		for s in 0..<min(11, rep.home_lineup_n) {
			ry := py + 30 + f32(s * 24)
			ui_text(&app.media, player_name(app, rep.home_staff_ids[s]), cx + 8, ry + 2, 12, rl.WHITE, .Narrow_Bold, true)
			ui_text_right(&app.media, fmt.tprintf("%d", rep.home_ratings[s]), cx + col_r, ry + 2, 13, th.text_cyan, .Bold)
		}
		for s in 0..<min(11, rep.away_lineup_n) {
			ry := py + 30 + f32(s * 24)
			ui_text(&app.media, player_name(app, rep.away_staff_ids[s]), cx + col_r + 12, ry + 2, 12, rl.WHITE, .Narrow_Bold, true)
			ui_text_right(&app.media, fmt.tprintf("%d", rep.away_ratings[s]), cx + lw - 8, ry + 2, 13, th.text_cyan, .Bold)
		}

		// Right: Real Match Stats + Key Events Log
		rx := cx + lw + 10
		ui_text_center(&app.media, "Match Summary & Key Events", rx + lw * 0.5, py + 6, 15, th.text_yellow, .Bold, true)
		stats_s := fmt.tprintf("Shots: %d-%d (On Target %d-%d)  |  Corners: %d-%d  |  Cards: Y %d-%d R %d-%d",
			rep.shots[0], rep.shots[1], rep.shots_on[0], rep.shots_on[1],
			rep.corners[0], rep.corners[1], rep.yellows[0], rep.yellows[1], rep.reds[0], rep.reds[1])
		ui_text_center(&app.media, stats_s, rx + lw * 0.5, py + 28, 11, th.text_cyan, .Narrow_Bold, true)
		rl.DrawLine(i32(rx + 6), i32(py + 46), i32(rx + lw - 6), i32(py + 46), th.line_col)

		vis_e := max(8, int((ph - 56) / 21))
		draw_cm_scrollbar(&app.media, rx + lw - 20, py + 50, ph - 54, &app.list_scroll, len(rep.events), vis_e, app.confirm_quit)
		off := clamp(app.list_scroll, 0, max(0, len(rep.events) - vis_e))
		for i in 0..<min(vis_e, len(rep.events) - off) {
			ev := rep.events[off + i]
			ry := py + 50 + f32(i * 21)
			ui_text(&app.media, fmt.tprintf("%2d'", ev.minute), rx + 8, ry + 2, 12, th.text_yellow, .Narrow_Bold)
			p1 := player_name(app, ev.player_staff_id)
			txt := fmt.tprintf("%v — %s", ev.kind, p1)
			switch ev.kind {
			case .Goal:         txt = fmt.tprintf("GOAL!! %s", p1)
			case .Red_Card:     txt = fmt.tprintf("SENT OFF: %s", p1)
			case .Yellow_Card:  txt = fmt.tprintf("Booked: %s", p1)
			case .Injury:       txt = fmt.tprintf("Injured: %s", p1)
			case .Substitution: txt = fmt.tprintf("Sub: %s on", p1)
			case .Shot_Saved:   txt = fmt.tprintf("Shot saved (%s)", p1)
			case .Shot_Wide:    txt = fmt.tprintf("Shot wide (%s)", p1)
			case .Corner:       txt = "Corner kick"
			case .Foul:         txt = fmt.tprintf("Foul by %s", p1)
			case .Throw_In:     txt = "Throw-in"
			case .Offside:      txt = fmt.tprintf("Offside (%s)", p1)
			case .Commentary:   txt = fmt.tprintf("%s passes forward", p1)
			case .Kick_Off:     txt = "Kick Off"
			case .Half_Time:    txt = "Half Time"
			case .Full_Time:    txt = "Full Time"
			case .Free_Kick:    txt = "Free kick"
			}
			ui_text(&app.media, txt, rx + 42, ry + 2, 12, ev.kind == .Goal ? th.text_yellow : (ev.kind == .Red_Card ? rl.Color{255, 64, 64, 255} : rl.WHITE), .Narrow_Bold, true)
		}

		t4 := (cw - 9) / 4
		if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}
		if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(app, .Table)}
		if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
		if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(app, .Inbox)}
		return
	}

	dw := &app.mw.divisions[clamp(app.report_div, 0, max(0, app.mw.active_divisions - 1))]
	if app.report_fixture < 0 || app.report_fixture >= len(dw.fixtures) {
		switch_view(app, .Fixtures)
		return
	}
	f := dw.fixtures[app.report_fixture]
	ht := dw.teams[f.home_idx]
	at := dw.teams[f.away_idx]
	hk := club_kit_colors(&app.media, ht.club_id)
	ak := club_kit_colors(&app.media, at.club_id)

	score_w: f32 = 156
	side_w := (cw - score_w) * 0.5
	draw_bevel_rect({cx, 10, side_w, 60}, hk.bg, rl.WHITE, rl.BLACK)
	ui_text_center(&app.media, ht.name, cx + side_w * 0.5, 25, 24, hk.fg, .Bold, true)
	draw_bevel_rect({cx + side_w, 10, score_w, 60}, rl.Color{0, 0, 112, 252}, rl.Color{90, 120, 240, 255}, rl.BLACK)
	ui_text_center(&app.media, fmt.tprintf("%d - %d", f.home_goals, f.away_goals), cx + side_w + score_w * 0.5, 14, 30, th.text_yellow, .Bold, true)
	ui_text_center(&app.media, "FULL TIME", cx + side_w + score_w * 0.5, 48, 12, rl.Color{136, 242, 168, 255}, .Narrow_Bold)
	draw_bevel_rect({cx + side_w + score_w, 10, side_w, 60}, ak.bg, rl.WHITE, rl.BLACK)
	ui_text_center(&app.media, at.name, cx + side_w + score_w + side_w * 0.5, 25, 24, ak.fg, .Bold, true)

	det := lookup_club_detail(&app.database, ht.club_id)
	att := max(i32(4500), det.capacity * 85 / 100)
	rl.DrawRectangle(i32(cx), i32(tab_y), i32(cw), 28, rl.Color{24, 28, 36, 200})
	ui_text_center(&app.media, fmt.tprintf("%s  |  %s  |  %s  |  Attendance: %d",
		fmt_cm_date(f.match_date), dw.competition_name, det.stadium_name, att),
		cx + cw * 0.5, tab_y + 6, 13, th.text_yellow, .Narrow_Bold, true)

	py := tab_y + 34
	ph := bot_tab_y - py - 8
	half_w := (cw - 10) * 0.5
	rl.DrawRectangle(i32(cx), i32(py), i32(half_w), i32(ph), th.panel_bg)
	rl.DrawRectangle(i32(cx + half_w + 10), i32(py), i32(half_w), i32(ph), th.panel_bg)

	draw_report_team :: proc(app: ^App_State, dw: ^season.Season_World, team_idx: int, goals_for, goals_ag: i16, x, y, w, h: f32, title: string) {
		th := current_theme(&app.media)
		rl.DrawRectangle(i32(x), i32(y), i32(w), 28, rl.Color{32, 38, 46, 195})
		ui_text_center(&app.media, title, x + w * 0.5, y + 6, 15, th.text_yellow, .Bold, true)
		sq := season.select_matchday_squad(dw, team_idx, season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal})
		won_bonus := goals_for > goals_ag ? 1 : (goals_for < goals_ag ? -1 : 0)
		for s in 0..<sq.starter_n {
			g := sq.starters[s]
			pr := dw.profiles[g]
			ry := y + 34 + f32(s * 28)
			rating := clamp(6 + won_bonus + ((abs(int(pr.staff_id)) + int(goals_for)*3 + s) % 3), 4, 10)
			draw_cm_blue_badge(&app.media, {x + 8, ry, 28, 22}, fmt.tprintf("%d", s + 1))
			ui_text(&app.media, player_name(app, pr.staff_id), x + 44, ry + 4, 14, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, player_pos_str(app, pr), x + w - 122, ry + 4, 12, th.text_muted, .Narrow_Bold)
			draw_cm_pts_badge(&app.media, {x + w - 52, ry, 42, 22}, fmt.tprintf("%d", rating))
		}
	}

	draw_report_team(app, dw, f.home_idx, f.home_goals, f.away_goals, cx, py, half_w, ph, fmt.tprintf("%s Ratings", ht.name))
	draw_report_team(app, dw, f.away_idx, f.away_goals, f.home_goals, cx + half_w + 10, py, half_w, ph, fmt.tprintf("%s Ratings", at.name))

	t4 := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "News") && !app.confirm_quit {switch_view(app, .Inbox)}
}
