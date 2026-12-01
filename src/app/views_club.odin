package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import db "../legacy/db"
import season "../sim/season"
import date "../legacy/date"

// =========================================================================
// Unified CM 01/02 Club Navigation & Sub-Views (Stages 2 & 3)
//   - Club top 5 tabs: Squad | Transfers | Next Match | Fixtures | Finances & Info
//   - Club bottom 5 tabs: Tactics > | Training > | Last Match > | <League> > | History >
//   - Club Transfers (Players In/Out, Loans In/Out)
//   - Past Meetings H2H
//   - No Recent Matches
//   - Save Printout Modal
//   - Unified Finances & Info (General Info + Non-Playing Staff, Stats, Finances, Income, Expenditure)
// =========================================================================

draw_club_top_tabs :: proc(app: ^App_State, cx, cw, tab_y, tab_h: f32, active_idx: int) {
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None || app.printout_modal_open
	t5 := (cw - 12) / 5
	sw := &app.mw.divisions[app.selected_div]
	is_my_club := app.selected_div == app.mw.managed_div && app.selected_team == app.mw.managed_team
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad", active_idx == 0) && !ui_blocked && active_idx != 0 {
		switch_view(app, .Squad)
	}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "Transfers", active_idx == 1) && !ui_blocked && active_idx != 1 {
		switch_view(app, .Club_Transfers)
	}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Next Match", active_idx == 2) && !ui_blocked && active_idx != 2 {
		app.next_match_offset = 0
		switch_view(app, .Next_Match)
	}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures", active_idx == 3) && !ui_blocked && active_idx != 3 {
		switch_view(app, .Fixtures)
	}
	fin_lbl := is_my_club ? "Finances & Info" : "General Info"
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, fin_lbl, active_idx == 4) && !ui_blocked && active_idx != 4 {
		_ = sw
		if !is_my_club {app.finances_info_view = 0}
		switch_view(app, .Finances)
	}
}

draw_club_bottom_tabs :: proc(app: ^App_State, cx, cw, bot_tab_y, bot_tab_h: f32, comp_name: string) {
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None || app.printout_modal_open
	t5 := (cw - 12) / 5
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Tactics >") && !ui_blocked {
		switch_view(app, .Tactics)
	}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Training >") && !ui_blocked {
		switch_view(app, .Training)
	}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "Last Match >") && !ui_blocked {
		if app.last_match_report.valid {switch_view(app, .Match_Report)}
		else {switch_view(app, .No_Recent_Matches)}
	}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, fmt.tprintf("%s >", comp_name)) && !ui_blocked {
		app.view_div = app.selected_div
		app.league_subtab = 0
		switch_view(app, .Table)
	}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "History >") && !ui_blocked {
		switch_view(app, .Club_History)
	}
}

// =========================================================================
// Save Printout Modal (Banner Print ▼ -> Enter File Name)
// =========================================================================

open_printout_modal :: proc(app: ^App_State, default_name: string) {
	n := min(len(default_name), len(app.printout_name_buf))
	copy(app.printout_name_buf[:n], default_name[:n])
	app.printout_name_len = n
	app.printout_modal_open = true
}

draw_printout_modal :: proc(app: ^App_State, W, H: f32) {
	if !app.printout_modal_open {return}
	th := current_theme(&app.media)

	rl.DrawRectangle(0, 0, i32(W), i32(H), rl.Color{0, 0, 0, 165})
	mw: f32 = 540
	mh: f32 = 260
	mx := (W - mw) * 0.5
	my := (H - mh) * 0.5
	draw_bevel_rect({mx, my, mw, mh}, rl.Color{16, 22, 34, 248}, rl.Color{140, 160, 190, 255}, rl.BLACK)
	draw_cm_floating_banner(&app.media, {mx + 6, my + 6, mw - 12, 48}, rl.Color{178, 0, 0, 255}, rl.WHITE, "Save Printout")
	ui_text_center(&app.media, "Enter File Name", mx + mw * 0.5, my + 64, 18, th.text_yellow, .Bold, true)
	ui_text(&app.media, "Directory :  ./print/", mx + 24, my + 100, 13, th.text_muted, .Narrow_Bold)
	ui_text(&app.media, "File :", mx + 24, my + 132, 15, rl.WHITE, .Bold, true)

	inp_r := rl.Rectangle{mx + 82, my + 128, mw - 106, 28}
	rl.DrawRectangleRec(inp_r, rl.Color{8, 12, 24, 245})
	rl.DrawRectangleLinesEx(inp_r, 1.5, th.text_yellow)
	poll_text_input(app.printout_name_buf[:], &app.printout_name_len)
	fname := string(app.printout_name_buf[:app.printout_name_len])
	ui_text(&app.media, fmt.tprintf("%s|", fname), inp_r.x + 8, inp_r.y + 5, 14, th.text_yellow, .Narrow_Bold, true)

	bw := (mw - 24) * 0.5
	by := my + mh - 40
	if draw_cm_grey_btn(&app.media, {mx + 8, by, bw, 28}, "Cancel", true, 14) || rl.IsKeyPressed(.ESCAPE) {
		app.printout_modal_open = false
	}
	if draw_cm_grey_btn(&app.media, {mx + 16 + bw, by, bw, 28}, "Ok", true, 14) || rl.IsKeyPressed(.ENTER) {
		app.printout_modal_open = false
		export_current_view_to_txt(app)
	}
}

// =========================================================================
// Club Transfers View (Players In / Players Out / Loans In / Loans Out)
// =========================================================================

draw_club_transfers_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	t := sw.teams[app.selected_team]
	kit := club_kit_colors(&app.media, t.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, t.name)
	draw_club_top_tabs(app, cx, cw, tab_y, tab_h, 1)

	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None || app.printout_modal_open
	tb_y := tab_y + tab_h + 4
	_ = draw_cm_grey_btn(&app.media, {cx, tb_y, 134, 22}, "<< Season", false, 12)
	_ = draw_cm_grey_btn(&app.media, {cx + 138, tb_y, 134, 22}, "Season >>", false, 12)
	v_names := [4]string{"Players In", "Players Out", "Loans In", "Loans Out"}
	vr := rl.Rectangle{cx + cw - 148, tb_y, 148, 22}
	if draw_cm_dropdown_btn(&app.media, vr, "View") && !ui_blocked {
		open_dropdown(&app.dropdown, .Club_Transfers_View, vr, v_names[:], app.club_transfers_view % 4)
	}

	py := tb_y + 26
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
	yr := 2000 + app.mw.season_num
	mode := app.club_transfers_view % 4
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), 30, rl.Color{74, 78, 84, 185})
	ui_text_center(&app.media, fmt.tprintf("%s - Season %d/%d", v_names[mode], yr, (yr + 1) % 100), cx + cw * 0.5, py + 6, 17, th.text_yellow, .Bold, true)

	Transfer_Row :: struct {
		dt:     date.CM_Date,
		player: string,
		club:   string,
		fee:    i64,
	}
	rows := make([dynamic]Transfer_Row, 0, 32, context.temp_allocator)
	total_fee: i64 = 0

	if mode == 0 || mode == 1 {
		for rec in sw.transfers {
			if mode == 0 && rec.to_team_idx == app.selected_team {
				from_nm := (rec.from_team_idx >= 0 && rec.from_team_idx < len(sw.teams)) ? sw.teams[rec.from_team_idx].name : "Free Transfer"
				append(&rows, Transfer_Row{dt = rec.transfer_date, player = player_name(app, rec.staff_id), club = from_nm, fee = rec.fee})
				total_fee += rec.fee
			} else if mode == 1 && rec.from_team_idx == app.selected_team {
				to_nm := (rec.to_team_idx >= 0 && rec.to_team_idx < len(sw.teams)) ? sw.teams[rec.to_team_idx].name : "Released"
				append(&rows, Transfer_Row{dt = rec.transfer_date, player = player_name(app, rec.staff_id), club = to_nm, fee = rec.fee})
				total_fee += rec.fee
			}
		}
	} else {
		// Loans In / Loans Out from player_setup.cfg
		for sid, ln in app.player_setup.loans_out {
			if !ln.active {continue}
			ln_c := ln
			to_nm := season.fstr64(&ln_c.to_club)
			if mode == 2 && strings.equal_fold(to_nm, t.name) {
				append(&rows, Transfer_Row{dt = ln.end_date, player = player_name(app, sid), club = t.name, fee = 0})
			} else if mode == 3 {
				// Check if player belongs to selected team
				for pr in sw.profiles {
					if pr.staff_id == sid && pr.team_idx == app.selected_team {
						append(&rows, Transfer_Row{dt = ln.end_date, player = player_name(app, sid), club = to_nm, fee = 0})
						break
					}
				}
			}
		}
	}

	// Authentic purple total bar on top-right of panel (exact CrossOver!)
	draw_cm_pts_badge(&app.media, {cx + cw - 118, py + 34, 110, 22}, fmt_money(total_fee))

	ly0 := py + 62
	vis := max(8, int((ph - 68) / 24))
	if len(rows) > vis {
		draw_cm_scrollbar(&app.media, cx + cw - 22, ly0, ph - 66, &app.list_scroll, len(rows), vis, ui_blocked)
	}
	off := clamp(app.list_scroll, 0, max(0, len(rows) - vis))
	for i in 0..<min(vis, len(rows) - off) {
		r := rows[off + i]
		ry := ly0 + f32(i * 24)
		draw_cm_blue_badge(&app.media, {cx + 8, ry, 108, 21}, fmt_cm_short_date(r.dt))
		ui_text(&app.media, r.player, cx + 126, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, r.club, cx + cw * 0.52, ry + 3, 14, th.text_yellow, .Narrow_Bold, true)
		fee_s := (mode >= 2) ? "Loan" : (r.fee == 0 ? "Free" : fmt_money(r.fee))
		draw_cm_pts_badge(&app.media, {cx + cw - 118, ry, 92, 21}, fee_s)
	}
	if len(rows) == 0 {
		ui_text_center(&app.media, fmt.tprintf("No %s recorded for Season %d/%d.", strings.to_lower(v_names[mode], context.temp_allocator), yr, (yr + 1) % 100),
			cx + cw * 0.5, py + ph * 0.48, 15, th.text_muted, .Narrow_Bold, true)
	}

	draw_club_bottom_tabs(app, cx, cw, bot_tab_y, bot_tab_h, sw.competition_name)
}

// =========================================================================
// Past Meetings H2H View (Next Match -> Past Meetings)
// =========================================================================

draw_past_meetings_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	t := sw.teams[app.selected_team]
	kit := club_kit_colors(&app.media, t.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, t.name)

	found, _, _, _, _, opp_name := find_next_user_match_info(app)
	if !found {opp_name = "Opponent"}

	sub_y := tab_y
	ui_text_center(&app.media, fmt.tprintf("Past Meetings With %s", opp_name), cx + cw * 0.5, sub_y + 2, 20, th.text_yellow, .Bold, true)

	tb_y := sub_y + 30
	_ = draw_cm_dropdown_btn(&app.media, {cx, tb_y, 140, 22}, "View")
	_ = draw_cm_dropdown_btn(&app.media, {cx + cw - 140, tb_y, 140, 22}, "Filter")

	// Compute H2H from played fixtures in current world
	pld, won, drn, lst, gf, ga: int
	for f in sw.fixtures {
		if !f.played {continue}
		ht := sw.teams[f.home_idx].name
		at := sw.teams[f.away_idx].name
		if ht == t.name && at == opp_name {
			pld += 1; gf += int(f.home_goals); ga += int(f.away_goals)
			if f.home_goals > f.away_goals {won += 1}
			else if f.home_goals == f.away_goals {drn += 1}
			else {lst += 1}
		} else if at == t.name && ht == opp_name {
			pld += 1; gf += int(f.away_goals); ga += int(f.home_goals)
			if f.away_goals > f.home_goals {won += 1}
			else if f.away_goals == f.home_goals {drn += 1}
			else {lst += 1}
		}
	}

	py := tb_y + 28
	ph := bot_tab_y - py + bot_tab_h
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	// Column headers: Pld | Won | Drn | Lst | For | Ag | Pts
	hdrs := [7]string{"Pld", "Won", "Drn", "Lst", "For", "Ag", "Pts"}
	col_x0 := cx + cw - 364
	for h, hi in hdrs {
		draw_cm_col_hdr(&app.media, {col_x0 + f32(hi * 51), py + 4, 49, 20}, h)
	}
	pts_my := won * 3 + drn
	pts_op := lst * 3 + drn
	teams_h2h := [2]struct{ord, name: string, p, w, d, l, f, a, pts: int, hi: bool}{
		{"1st", t.name,   pld, won, drn, lst, gf, ga, pts_my, true},
		{"2nd", opp_name, pld, lst, drn, won, ga, gf, pts_op, false},
	}
	for row, ri in teams_h2h {
		ry := py + 28 + f32(ri * 26)
		draw_cm_blue_badge(&app.media, {cx + 6, ry, 52, 22}, row.ord, th.text_white)
		ui_text(&app.media, row.name, cx + 68, ry + 3, 15, row.hi ? th.text_yellow : rl.WHITE, .Bold, true)
		vals := [6]int{row.p, row.w, row.d, row.l, row.f, row.a}
		for v, vi in vals {
			ui_text_center(&app.media, fmt.tprintf("%d", v), col_x0 + f32(vi * 51) + 24, ry + 3, 14, rl.WHITE, .Narrow_Bold)
		}
		draw_cm_pts_badge(&app.media, {col_x0 + 6 * 51, ry, 49, 22}, fmt.tprintf("%d", row.pts))
	}
}

// =========================================================================
// No Recent Matches View (Last Match > when no match played yet)
// =========================================================================

draw_no_recent_matches_view :: proc(app: ^App_State, cx, cw, tab_y, bot_bar_y: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	t := sw.teams[app.selected_team]
	kit := club_kit_colors(&app.media, t.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, t.name)

	ui_text_center(&app.media, "No Recent Matches", cx + cw * 0.5, tab_y + 8, 22, th.text_yellow, .Bold, true)
	py := tab_y + 44
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
	ui_text_center(&app.media, "No recent matches have been played.", cx + cw * 0.5, py + ph * 0.45, 16, rl.WHITE, .Narrow_Bold, true)
}

// =========================================================================
// Stage 3: Unified "Finances & Info" View (General Info + Staff / Stats / Finances / Income / Expenditure)
// =========================================================================

draw_unified_finances_info_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	t := sw.teams[app.selected_team]
	is_my := app.selected_div == app.mw.managed_div && app.selected_team == app.mw.managed_team
	kit := club_kit_colors(&app.media, t.club_id)
	det := lookup_club_detail(&app.database, t.club_id)

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, t.name)
	draw_club_top_tabs(app, cx, cw, tab_y, tab_h, 4)

	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None || app.printout_modal_open
	tb_y := tab_y + tab_h + 4
	vr := rl.Rectangle{cx, tb_y, 148, 22}
	fi_views := [5]string{"General Info", "Stats", "Finances", "Income", "Expenditure"}
	if !is_my && app.finances_info_view > 1 {app.finances_info_view = 0}
	if draw_cm_dropdown_btn(&app.media, vr, "View") && !ui_blocked {
		if is_my {
			open_dropdown(&app.dropdown, .Finances_Info_View, vr, fi_views[:], app.finances_info_view % 5)
		} else {
			open_dropdown(&app.dropdown, .Finances_Info_View, vr, fi_views[:2], app.finances_info_view % 2)
		}
	}
	if is_my && app.finances_info_view >= 2 {
		if draw_cm_grey_btn(&app.media, {cx + cw - 208, tb_y, 208, 22}, "Board Confidence & Requests", true, 12) && !ui_blocked {
			switch_view(app, .Board_Confidence)
		}
	}

	py := tb_y + 26
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	mode := app.finances_info_view % 5
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), 30, rl.Color{74, 78, 84, 185})
	ui_text_center(&app.media, fi_views[mode], cx + cw * 0.5, py + 6, 18, th.text_yellow, .Bold, true)

	// Shared squad stats calculation
	sq_cnt, first_cnt, inj_cnt, intl_cnt, u21_cnt, foreign_cnt, non_eu_cnt: int
	age_all, age_first: int
	wage_all, wage_first: i64
	hi_wage: i64 = -1
	lo_wage: i64 = 1_000_000_000
	hi_wage_nm, lo_wage_nm := "-", "-"
	oldest_age, youngest_age := -1, 999
	oldest_nm, youngest_nm := "-", "-"
	hi_val: i64 = -1
	hi_val_nm := "-"
	club_nation_id: i32 = -1
	for ci in 0..<db.club_count(&app.database) {
		if cl, cok := db.club_at(&app.database, ci); cok && cl.id == t.club_id {
			club_nation_id = cl.nation_id
			break
		}
	}
	staff_nat_map := make(map[i32]i32, 64, context.temp_allocator)
	for si in 0..<db.staff_count(&app.database) {
		if st, ok := db.staff_at(&app.database, si); ok && st.club_id == t.club_id {
			staff_nat_map[st.id] = st.nation_id
		}
	}
	for pr, g in sw.profiles {
		if pr.retired || pr.team_idx != app.selected_team {continue}
		sq_cnt += 1
		age := season.player_age(pr, sw.today)
		age_all += age
		wage_all += pr.weekly_wage
		if !pr.in_reserves {
			first_cnt += 1
			age_first += age
			wage_first += pr.weekly_wage
		}
		if sw.players[g].injury_idx >= 0 {inj_cnt += 1}
		if age <= 21 {u21_cnt += 1}
		nm := player_name(app, pr.staff_id)
		if pr.weekly_wage > hi_wage {hi_wage = pr.weekly_wage; hi_wage_nm = nm}
		if pr.weekly_wage < lo_wage {lo_wage = pr.weekly_wage; lo_wage_nm = nm}
		if age > oldest_age {oldest_age = age; oldest_nm = nm}
		if age < youngest_age {youngest_age = age; youngest_nm = nm}
		val := season.estimate_player_value(pr, sw.today)
		if val > hi_val {hi_val = val; hi_val_nm = nm}
		if pr.current_ability >= 140 {intl_cnt += 1}
		if nid, ok := staff_nat_map[pr.staff_id]; ok && club_nation_id >= 0 && nid != club_nation_id {
			foreign_cnt += 1
			if nid > 790 {non_eu_cnt += 1}
		}
	}

	switch mode {
	case 0: // General Info + Non-Playing Staff (exact CrossOver!)
		eff_cap := det.capacity + (is_my ? i32(app.mw.board.stadium_capacity_bonus) : 0)
		fin_st := t.balance >= 10_000_000 ? "Rich" : (t.balance >= 0 ? "Ok" : "Insecure")
		fac_s := fmt.tprintf("%d all seater with under-soil heating", eff_cap)
		trn_s := det.reputation >= 8000 ? "Top facilities plus youth academy" : (det.reputation >= 6000 ? "Good training facilities" : "Average training facilities")
		info_rows := [6][2]string{
			{"Nation",          det.nation_name},
			{"Status",          "Professional"},
			{"Finances",        fin_st},
			{"Stadium",         det.stadium_name},
			{"Facilities",      fac_s},
			{"Training Ground", trn_s},
		}
		y := py + 42
		for r in info_rows {
			ui_text(&app.media, r[0], cx + 22, y, 16, rl.WHITE, .Bold, true)
			ui_text(&app.media, r[1], cx + 240, y + 2, 13, th.text_yellow, .Narrow_Bold, true)
			y += 22
		}

		// Non-Playing Staff section (orange underlined header + scrollable real staff from staff.dat!)
		y += 14
		ui_text(&app.media, "Non-Playing Staff", cx + 18, y, 17, rl.Color{255, 148, 32, 255}, .Bold, true)
		rl.DrawLine(i32(cx + 18), i32(y + 20), i32(cx + 18 + ui_measure(&app.media, "Non-Playing Staff", 17, .Bold)), i32(y + 20), rl.Color{255, 148, 32, 255})
		y += 28

		Staff_Row :: struct {name, role: string, order: int, staff_id: i32}
		staff_rows := make([dynamic]Staff_Row, 0, 24, context.temp_allocator)
		if is_my {
			append(&staff_rows, Staff_Row{name = manager_full_name(app), role = "Manager", order = 4, staff_id = -1})
		}
		for i in 0..<db.staff_count(&app.database) {
			off_s := i * db.STAFF_DISK_RECORD_SIZE
			if off_s + db.STAFF_DISK_RECORD_SIZE > len(app.database.staff_raw) {break}
			job := app.database.staff_raw[off_s + 61]
			if job < 1 || job > 9 {continue}
			st, ok := db.staff_at(&app.database, i)
			if !ok || st.club_id != t.club_id || st.player_data_id >= 0 {continue}
			if is_my && job == 5 {continue} // User replaced original manager
			role_s := ""
			ord := int(job)
			switch job {
			case 1: role_s = "Chairman"
			case 2: role_s = "Managing Director"
			case 3: role_s = "General Manager"
			case 4: role_s = "Director Of Football"
			case 5: role_s = "Manager"
			case 6: role_s = "Assistant Manager"
			case 7: role_s = "Coach"
			case 8: role_s = "Scout"
			case 9: role_s = "Physio"
			case:   continue
			}
			fn, _ := db.first_name(&app.database, st.first_name_id)
			sn, _ := db.second_name(&app.database, st.second_name_id)
			full := fmt.tprintf("%s %s", latin1_to_utf8(fn, context.temp_allocator), latin1_to_utf8(sn, context.temp_allocator))
			append(&staff_rows, Staff_Row{name = full, role = role_s, order = ord, staff_id = st.id})
		}
		for i := 1; i < len(staff_rows); i += 1 {
			k := staff_rows[i]; j := i - 1
			for j >= 0 && staff_rows[j].order > k.order {staff_rows[j + 1] = staff_rows[j]; j -= 1}
			staff_rows[j + 1] = k
		}
		vis_st := max(4, int((py + ph - y - 8) / 23))
		if len(staff_rows) > vis_st {
			draw_cm_scrollbar(&app.media, cx + cw - 22, y, py + ph - y - 8, &app.list_scroll, len(staff_rows), vis_st, ui_blocked)
		}
		st_off := clamp(app.list_scroll, 0, max(0, len(staff_rows) - vis_st))
		for i in 0..<min(vis_st, len(staff_rows) - st_off) {
			sr := staff_rows[st_off + i]
			ry := y + f32(i * 23)
			ui_text(&app.media, sr.name, cx + 22, ry, 15, rl.WHITE, .Bold, true)
			ui_text(&app.media, sr.role, cx + 240, ry + 2, 13, th.text_yellow, .Narrow_Bold, true)
		}

	case 1: // Stats (exact 16 rows from CrossOver!)
		avg_first := first_cnt > 0 ? f32(age_first) / f32(first_cnt) : 0
		avg_all := sq_cnt > 0 ? f32(age_all) / f32(sq_cnt) : 0
		avg_wage := sq_cnt > 0 ? wage_all / i64(sq_cnt) : 0
		stat_rows := [16][2]string{
			{"Number Of Players",               fmt.tprintf("%d", sq_cnt)},
			{"Number Of Players Injured",       fmt.tprintf("%d", inj_cnt)},
			{"Average Age - First Team",        fmt.tprintf("%.2f", avg_first)},
			{"Average Age - Squad",             fmt.tprintf("%.2f", avg_all)},
			{"Total Wage Bill - First Team (p/w)", fmt_money(wage_first)},
			{"Total Wage Bill - Squad (p/w)",   fmt_money(wage_all)},
			{"Average Wage (p/w)",              fmt_money(avg_wage)},
			{"Highest Wage (p/w)",              hi_wage >= 0 ? fmt.tprintf("%s - %s", fmt_money(hi_wage), hi_wage_nm) : "-"},
			{"Lowest Wage (p/w)",               lo_wage < 1_000_000_000 ? fmt.tprintf("%s - %s", fmt_money(lo_wage), lo_wage_nm) : "-"},
			{"Oldest Player",                   oldest_age >= 0 ? fmt.tprintf("%d - %s", oldest_age, oldest_nm) : "-"},
			{"Youngest Player",                 youngest_age < 999 ? fmt.tprintf("%d - %s", youngest_age, youngest_nm) : "-"},
			{"Highest Valued Player",           hi_val >= 0 ? fmt.tprintf("%s - %s", fmt_money(hi_val), hi_val_nm) : "-"},
			{"No. Of Current International Players", fmt.tprintf("%d", intl_cnt)},
			{"No. Of Current Under 21 Players", fmt.tprintf("%d", u21_cnt)},
			{"Number Of Foreign Players",       fmt.tprintf("%d", foreign_cnt)},
			{"Number Of Non-EU Players",        fmt.tprintf("%d", non_eu_cnt)},
		}
		y := py + 40
		step := min(f32(23), (ph - 46) / 16.0)
		for sr in stat_rows {
			ui_text(&app.media, sr[0], cx + 22, y, 13, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, sr[1], cx + cw * 0.48, y, 13, th.text_yellow, .Narrow_Bold, true)
			y += step
		}

	case 2: // Finances (Item | This Month | Last Month | This Year | Last Year)
		merch := i64(max(120_000, int(det.reputation) * 72))
		exp_m := wage_all * 4 + 150_000
		prof_m := merch - exp_m
		draw_fin_table_hdr(app, cx, cw, py + 42)
		f_rows := [3]struct{lbl: string, m, lm, y, ly: i64, is_profit: bool}{
			{"Income",        merch, 0, merch, 0, false},
			{"Expenditure",   exp_m, 0, exp_m, 0, false},
			{"Profit/(Loss)", prof_m, 0, prof_m, 0, true},
		}
		for fr, fi in f_rows {
			ry := py + 76 + f32(fi * 30)
			if fi == 2 {ry += 12}
			ui_text(&app.media, fr.lbl, cx + 22, ry, 16, rl.WHITE, .Bold, true)
			vals := [4]i64{fr.m, fr.lm, fr.y, fr.ly}
			for v, vi in vals {
				col := fr.is_profit ? (v < 0 ? rl.Color{230, 60, 60, 255} : rl.Color{110, 235, 130, 255}) : th.text_yellow
				txt := (fr.is_profit && v < 0) ? fmt.tprintf("(%s)", fmt_money(-v)) : fmt_money(v)
				ui_text(&app.media, txt, cx + cw * 0.42 + f32(vi) * (cw * 0.14), ry + 2, 13, col, .Narrow_Bold, true)
			}
		}
		by2 := py + 196
		ui_text(&app.media, "Balance", cx + 22, by2, 16, rl.WHITE, .Bold, true)
		ui_text(&app.media, fmt_money(t.balance), cx + cw * 0.42, by2 + 2, 14, t.balance >= 0 ? rl.Color{110, 235, 130, 255} : rl.Color{230, 60, 60, 255}, .Narrow_Bold, true)
		ui_text(&app.media, "Transfer Funds", cx + 22, by2 + 26, 16, rl.WHITE, .Bold, true)
		ui_text(&app.media, fmt_money(t.transfer_budget), cx + cw * 0.42, by2 + 28, 14, rl.Color{110, 235, 130, 255}, .Narrow_Bold, true)

	case 3: // Income breakdown (9 items + Total, exact CrossOver!)
		merch := i64(max(120_000, int(det.reputation) * 72))
		draw_fin_table_hdr(app, cx, cw, py + 42)
		inc_rows := [9]struct{lbl: string, v: i64}{
			{"Gate Receipts", 0}, {"Season Tickets", 0}, {"TV Revenue", 0},
			{"Merchandising", merch}, {"Players Sold", 0}, {"Prize Money", 0},
			{"Investments", 0}, {"Interest", 0}, {"Other", 0},
		}
		for ir, idx in inc_rows {
			ry := py + 72 + f32(idx * 25)
			ui_text(&app.media, ir.lbl, cx + 22, ry, 15, rl.WHITE, .Bold, true)
			ui_text(&app.media, fmt_money(ir.v), cx + cw * 0.42, ry + 2, 13, th.text_yellow, .Narrow_Bold)
			ui_text(&app.media, fmt_money(0),    cx + cw * 0.56, ry + 2, 13, th.text_yellow, .Narrow_Bold)
			ui_text(&app.media, fmt_money(ir.v), cx + cw * 0.70, ry + 2, 13, th.text_yellow, .Narrow_Bold)
			ui_text(&app.media, fmt_money(0),    cx + cw * 0.84, ry + 2, 13, th.text_yellow, .Narrow_Bold)
		}
		ty := py + 72 + 9 * 25 + 12
		ui_text(&app.media, "Total", cx + 22, ty, 16, rl.WHITE, .Bold, true)
		ui_text(&app.media, fmt_money(merch), cx + cw * 0.42, ty + 2, 14, th.text_yellow, .Bold)
		ui_text(&app.media, fmt_money(0),     cx + cw * 0.56, ty + 2, 14, th.text_yellow, .Bold)
		ui_text(&app.media, fmt_money(merch), cx + cw * 0.70, ty + 2, 14, th.text_yellow, .Bold)
		ui_text(&app.media, fmt_money(0),     cx + cw * 0.84, ty + 2, 14, th.text_yellow, .Bold)

	case 4: // Expenditure breakdown
		w_m := wage_all * 4
		gr_m := i64(150_000)
		tot := w_m + gr_m
		draw_fin_table_hdr(app, cx, cw, py + 42)
		exp_rows := [7]struct{lbl: string, v: i64}{
			{"Player Wages", w_m}, {"Staff Wages", 85_000}, {"Players Bought", 0},
			{"Ground Maintenance", gr_m}, {"Match Day Expenses", 0}, {"Tax", 0}, {"Other", 0},
		}
		for er, idx in exp_rows {
			ry := py + 72 + f32(idx * 26)
			ui_text(&app.media, er.lbl, cx + 22, ry, 15, rl.WHITE, .Bold, true)
			ui_text(&app.media, fmt_money(er.v), cx + cw * 0.42, ry + 2, 13, th.text_yellow, .Narrow_Bold)
			ui_text(&app.media, fmt_money(0),    cx + cw * 0.56, ry + 2, 13, th.text_yellow, .Narrow_Bold)
			ui_text(&app.media, fmt_money(er.v), cx + cw * 0.70, ry + 2, 13, th.text_yellow, .Narrow_Bold)
			ui_text(&app.media, fmt_money(0),    cx + cw * 0.84, ry + 2, 13, th.text_yellow, .Narrow_Bold)
		}
		ty := py + 72 + 7 * 26 + 14
		ui_text(&app.media, "Total", cx + 22, ty, 16, rl.WHITE, .Bold, true)
		ui_text(&app.media, fmt_money(tot + 85_000), cx + cw * 0.42, ty + 2, 14, th.text_yellow, .Bold)
		ui_text(&app.media, fmt_money(0),            cx + cw * 0.56, ty + 2, 14, th.text_yellow, .Bold)
		ui_text(&app.media, fmt_money(tot + 85_000), cx + cw * 0.70, ty + 2, 14, th.text_yellow, .Bold)
		ui_text(&app.media, fmt_money(0),            cx + cw * 0.84, ty + 2, 14, th.text_yellow, .Bold)
	}

	draw_club_bottom_tabs(app, cx, cw, bot_tab_y, bot_tab_h, sw.competition_name)
}

@(private)
draw_fin_table_hdr :: proc(app: ^App_State, cx, cw, y: f32) {
	orange := rl.Color{255, 148, 32, 255}
	ui_text(&app.media, "Item", cx + 22, y, 16, orange, .Bold, true)
	cols := [4]string{"This Month", "Last Month", "This Year", "Last Year"}
	for c, ci in cols {
		ui_text(&app.media, c, cx + cw * 0.42 + f32(ci) * (cw * 0.14), y + 2, 13, orange, .Narrow_Bold, true)
	}
	rl.DrawLine(i32(cx + 18), i32(y + 21), i32(cx + cw - 18), i32(y + 21), orange)
}
