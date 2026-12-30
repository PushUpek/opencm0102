package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import season "../sim/season"

draw_inbox_view :: proc(app: ^App_State, banner_r: rl.Rectangle, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	mt := managed_world(app).teams[app.mw.managed_team]
	// Exact User Screen 2: Club-colored "<Manager> News" banner + All/Messages/Competitions/Injuries and Bans + blue date pills + Filter/Next Unread + reading pane + Contracts/Transfers/Jobs/Records!
	kit := club_kit_colors(&app.media, mt.club_id)
	draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, fmt.tprintf("%s News", manager_full_name(app)))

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
		open_next_unread_news(app)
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

}

draw_league_table_view :: proc(app: ^App_State, banner_r: rl.Rectangle, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	// Authentic CrossOver Division screen: Top 4 tabs (Table | Results | Fixtures | Schedule) + Bottom 5 tabs (Team Stats | Player Stats | Referee Stats | Awards > | History >)!
	dw := &app.mw.divisions[app.view_div]
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, dw.competition_name)

	t4_div := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t4_div, tab_h}, "Table", app.league_subtab == 0) && !app.confirm_quit {app.league_subtab = 0; app.list_scroll = 0}
	if draw_cm_purple_tab(&app.media, {cx + t4_div + 3, tab_y, t4_div, tab_h}, "Results", app.league_subtab == 1) && !app.confirm_quit {app.league_subtab = 1; app.list_scroll = 0}
	if draw_cm_purple_tab(&app.media, {cx + (t4_div + 3)*2, tab_y, t4_div, tab_h}, "Fixtures", app.league_subtab == 2) && !app.confirm_quit {
		app.fixtures_my_only = false
		switch_view(app, .Fixtures)
	}
	if draw_cm_purple_tab(&app.media, {cx + (t4_div + 3)*3, tab_y, t4_div, tab_h}, "Schedule", app.league_subtab == 3) && !app.confirm_quit {app.league_subtab = 3; app.list_scroll = 0}

	tp_y := tab_y + tab_h + 6
	tp_h := bot_tab_y - tp_y - 6

	if app.league_subtab == 3 || app.league_subtab == 4 || app.league_subtab == 6 {
		draw_division_extra_subtab(app, dw, cx, cw, tp_y, tp_h)
	} else if app.league_subtab == 1 {
		// Results subtab
		rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)
		played_f := make([dynamic]int, 0, 64, context.temp_allocator)
		for f, fi in dw.fixtures {if f.played {append(&played_f, fi)}}
		if len(played_f) == 0 {
			ui_text_center(&app.media, "No matches have been played.", cx + cw * 0.5, tp_y + tp_h * 0.45, 16, rl.WHITE, .Bold, true)
		} else {
			vis_r := max(10, int((tp_h - 14) / 24))
			draw_cm_scrollbar(&app.media, cx + cw - 22, tp_y + 6, tp_h - 12, &app.list_scroll, len(played_f), vis_r, app.confirm_quit)
			off_r := clamp(app.list_scroll, 0, max(0, len(played_f) - vis_r))
			for i in 0..<min(vis_r, len(played_f) - off_r) {
				f := dw.fixtures[played_f[len(played_f) - 1 - (off_r + i)]]
				ry := tp_y + 8 + f32(i * 24)
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 114, 21}, fmt_cm_short_date(f.match_date))
				ui_text_right(&app.media, dw.teams[f.home_idx].name, cx + 410, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
				draw_cm_pts_badge(&app.media, {cx + 420, ry, 72, 21}, fmt.tprintf("%d - %d", f.home_goals, f.away_goals))
				ui_text(&app.media, dw.teams[f.away_idx].name, cx + 504, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
			}
		}
	} else {
		// League Table (default)
		rl.DrawRectangle(i32(cx), i32(tp_y), i32(cw), i32(tp_h), th.panel_bg)
		ui_text_center(&app.media, "League Table", cx + cw * 0.5, tp_y + 4, 18, th.text_yellow, .Bold, true)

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
				switch_view(app, .Squad)
			}

			draw_cm_blue_badge(&app.media, {cx + 8, ry, 54, row_h - 2}, fmt_ordinal(int(row.position)))
			ty := ry + (row_h - fsz) * 0.5 - 1
			ui_text(&app.media, row.name, cx + 74, ty, fsz, is_managed ? th.text_yellow : th.text_white, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d", row.played), x_pld + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d", row.won), x_won + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d", row.drawn), x_drn + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d", row.lost), x_lst + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d", row.goals_for), x_for + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d", row.goals_against), x_ag + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
			gd := season.goal_difference(row)
			ui_text_center(&app.media, gd == 0 ? "0" : fmt.tprintf("%+d", gd), x_gd + col_w * 0.5, ty, fsz, th.text_white, .Narrow_Bold, true)
			draw_cm_pts_badge(&app.media, {x_pts, ry, pts_w, row_h - 2}, fmt.tprintf("%d", row.points))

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
	}

	// Authentic Bottom 5 purple tabs: Team Stats | Player Stats | Referee Stats | Awards > | History >
	t5 := (cw - 12) / 5
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Team Stats", app.league_subtab == 4) && !app.confirm_quit {app.league_subtab = 4; app.list_scroll = 0}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Player Stats") && !app.confirm_quit {switch_view(app, .League_Stats)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "Referee Stats", app.league_subtab == 6) && !app.confirm_quit {app.league_subtab = 6; app.list_scroll = 0}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, "Awards >") && !app.confirm_quit {switch_view(app, .Division_Awards)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "History >") && !app.confirm_quit {switch_view(app, .Division_History)}

}

draw_squad_view :: proc(app: ^App_State, W: f32, banner_r: rl.Rectangle, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	_ = W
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
		pr_items := [5]string{"Squad", "Stats", "Transfers", "Fixtures", "All"}
		open_dropdown(&app.dropdown, .Banner_Print, pr_r, pr_items[:])
	}

	draw_club_top_tabs(app, cx, cw, tab_y, tab_h, 0)

	// Authentic CrossOver grey beveled toolbar row with View ▼ | Sort By ▼ | Clear Squad | Filter ▼ (+ Reserves & Auto Pick)!
	tb_y := tab_y + tab_h + 4
	sq_view_dd := [9]string{"Traditional", "Contract", "Selection", "Stats", "More Stats", "Attributes", "Other", "---", "Penalty Takers"}
	sq_sort_dd := [18]string{
		"Name", "Position(s)", "Squad Number", "Form", "Morale", "Condition",
		"Nationality", "Age", "Int. Caps", "Int. Goals", "Basic Wage",
		"Contract Expiry", "Value", "---", "Goals", "Conceded", "Assists", "Av. Rating",
	}
	sq_filt_dd := [15]string{
		"All Positions", "Goalkeepers", "Defenders", "Midfielders", "Attackers", "---",
		"All Sides", "Left Sided", "Central", "Right Sided", "---",
		"Available Only", "Unavailable", "---", "Include Reserves",
	}
	sv_r := rl.Rectangle{cx, tb_y, 128, 22}
	ss_r := rl.Rectangle{cx + 132, tb_y, 120, 22}
	sf_r := rl.Rectangle{cx + cw - 118, tb_y, 118, 22}
	if draw_cm_dropdown_btn(&app.media, sv_r, "View") && !app.confirm_quit {
		chk_v := app.squad_view_mode == 2 ? 0 : (app.squad_view_mode == 1 ? 1 : (app.squad_view_mode == 0 ? 2 : 3))
		open_dropdown(&app.dropdown, .Squad_View, sv_r, sq_view_dd[:], chk_v)
	}
	if draw_cm_dropdown_btn(&app.media, ss_r, "Sort By") && !app.confirm_quit {
		open_dropdown(&app.dropdown, .Squad_Sort, ss_r, sq_sort_dd[:], app.squad_sort_mode)
	}
	if draw_cm_grey_btn(&app.media, {cx + 256, tb_y, 102, 22}, app.squad_reserves_mode ? "Reserves" : "First Team", true, 12) && !app.confirm_quit {
		app.squad_reserves_mode = !app.squad_reserves_mode
		app.list_scroll = 0
	}
	if draw_cm_grey_btn(&app.media, {cx + cw - 332, tb_y, 100, 22}, "Clear Squad", is_my_club, 12) && !app.confirm_quit && is_my_club {
		app.custom_xi.starter_n = 0
		app.custom_xi.bench_n = 0
		app.custom_xi_ready = true
		set_status(app, "Cleared squad selection — click blue slot boxes or Auto Pick XI.")
	}
	if draw_cm_grey_btn(&app.media, {cx + cw - 228, tb_y, 106, 22}, "Auto Pick XI", is_my_club, 12) && !app.confirm_quit && is_my_club {
		max_n := (app.pending.active && app.pending.kind == .Friendly) ? 9 : 5
		max_u := (app.pending.active && app.pending.kind == .Friendly) ? 9 : 3
		app.custom_xi = season.select_matchday_squad_subs(sw, app.selected_team, app.user_tactic, max_n, max_u)
		prune_and_fill_available_xi(app, &app.custom_xi, max_n)
		app.custom_xi_ready = true
		set_status(app, "Assistant picked strongest XI for current formation.")
	}
	if draw_cm_dropdown_btn(&app.media, sf_r, "Filter") && !app.confirm_quit {
		open_dropdown(&app.dropdown, .Squad_Filter, sf_r, sq_filt_dd[:], app.squad_filter_mode)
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

	// Filter & Sort squad by First Team/Reserves + full CrossOver Filter/Sort modes
	squad_idxs := make([dynamic]int, 0, 48, context.temp_allocator)
	for pr, g in sw.profiles {
		if pr.retired || pr.team_idx != app.selected_team {continue}
		in_first := !pr.in_reserves || selected_in_xi[g]
		if !app.squad_inc_reserves {
			if !app.squad_reserves_mode && !in_first {continue}
			if app.squad_reserves_mode && in_first {continue}
		}
		ps := sw.players[g]
		keep := true
		switch app.squad_filter_mode {
		case 1: keep = pr.gk >= 15
		case 2: keep = pr.gk < 15 && pr.defender >= 15
		case 3: keep = pr.gk < 15 && pr.defender < 15 && pr.midfielder >= 15
		case 4: keep = pr.gk < 15 && pr.defender < 15 && pr.midfielder < 15
		}
		if keep && app.squad_side_filter > 0 {
			pos_s := player_pos_str(app, pr)
			switch app.squad_side_filter {
			case 1: keep = strings.contains(pos_s, "L")
			case 2: keep = strings.contains(pos_s, "C") || pr.gk >= 15
			case 3: keep = strings.contains(pos_s, "R")
			}
		}
		if keep && app.squad_avail_filter > 0 {
			_, on_ln := season.is_player_on_loan_out(&app.player_setup, pr.staff_id)
			_, on_in := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id)
			unavail := ps.injury_idx >= 0 || on_ln || on_in
			if app.squad_avail_filter == 1 && unavail {keep = false}
			if app.squad_avail_filter == 2 && !unavail {keep = false}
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
		kps := sw.players[key]
		kr := pos_rank(kpr)
		kname := player_name(app, kpr.staff_id)
		kval := season.estimate_player_value(kpr, sw.today)
		kage := season.player_age(kpr, sw.today)
		knum := player_shirt_num(app, kpr.staff_id, 99)
		j := i - 1
		for j >= 0 {
			jg := squad_idxs[j]
			jpr := sw.profiles[jg]
			jps := sw.players[jg]
			swap_needed := false
			switch app.squad_sort_mode {
			case 0: // Name
				swap_needed = player_name(app, jpr.staff_id) > kname
			case 1: // Position(s)
				jr := pos_rank(jpr)
				swap_needed = jr > kr || (jr == kr && jpr.current_ability < kpr.current_ability)
			case 2: // Squad Number
				swap_needed = player_shirt_num(app, jpr.staff_id, 99) > knum
			case 3, 17: // Form / Av. Rating
				swap_needed = jpr.current_ability < kpr.current_ability
			case 4: // Morale
				swap_needed = jps.morale < kps.morale
			case 5: // Condition
				swap_needed = jps.condition < kps.condition
			case 6: // Nationality
				swap_needed = player_name(app, jpr.staff_id) > kname
			case 7: // Age
				swap_needed = season.player_age(jpr, sw.today) < kage
			case 8, 9: // Int. Caps / Goals
				swap_needed = jpr.appearances < kpr.appearances
			case 10: // Basic Wage
				swap_needed = jpr.weekly_wage < kpr.weekly_wage
			case 11: // Contract Expiry
				swap_needed = jpr.contract_years_left > kpr.contract_years_left
			case 12: // Value
				swap_needed = season.estimate_player_value(jpr, sw.today) < kval
			case 14: // Goals
				swap_needed = jpr.goals < kpr.goals
			case 15, 16: // Conceded / Assists
				swap_needed = jpr.current_ability < kpr.current_ability
			case:
				jr := pos_rank(jpr)
				swap_needed = jr > kr || (jr == kr && jpr.current_ability < kpr.current_ability)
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
				switch_view(app, .Player_Profile)
			}
			nm_col := rl.WHITE
			if hov {
				nm_col = th.text_yellow
			} else if on_loan {
				nm_col = rl.Color{48, 176, 255, 255}
			} else if ps.injury_idx >= 0 || on_intl {
				nm_col = rl.Color{146, 152, 162, 235}
			}
			ui_text(&app.media, player_name(app, pr.staff_id), nm_x + 2, ry + 3, 15, nm_col, .Bold, true)
			ui_text_right(&app.media, player_pos_str(app, pr), rx + col_w2 - 4, ry + 4, 13, th.text_yellow, .Narrow_Bold, true)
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
			pos := player_pos_str(app, pr)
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
				switch_view(app, .Player_Profile)
			}
			p_lbl := pick_badge[g]
			draw_cm_blue_badge(&app.media, {cx + 6, ry + 1, 30, 19}, p_lbl, len(p_lbl) > 0 && p_lbl[0] != 'S' ? th.text_yellow : th.text_white)

			col := ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : (pr.contract_years_left <= 1 ? th.text_yellow : th.text_white)
			ui_text(&app.media, player_name(app, pr.staff_id), c_name, ry + 3, 14, col, .Narrow_Bold, true)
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
						set_status(app, fmt.tprintf("Renewed contract for %s!", player_name(app, pr.staff_id)))
					}
				}
			}
		}
	}

	// Authentic 5 bottom purple tabs (Tactics > | Training > | Last Match > | <Division> > | History >)
	draw_club_bottom_tabs(app, cx, cw, bot_tab_y, bot_tab_h, sw.competition_name)

}

draw_cup_view :: proc(app: ^App_State, banner_r: rl.Rectangle, cx, cw, tab_y, tab_h, bot_bar_y: f32) {
	th := current_theme(&app.media)
	prem := &app.mw.divisions[0]
	cup := &prem.cup
	win_txt := cup.winner_team_idx >= 0 ? prem.teams[cup.winner_team_idx].name : "In Progress"
	cup_title := strings.has_prefix(prem.competition_name, "English") ? "English FA Cup" : fmt.tprintf("%s Cup", prem.competition_name)
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, cup_title,
		fmt.tprintf("Round %d/5  |  %s", min(5, cup.current_round), win_txt))
	t4 := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "League Table") && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}
	_ = draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Domestic Cup", true)
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(app, .Europe)}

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

}

draw_fixtures_view :: proc(app: ^App_State, H: f32, banner_r: rl.Rectangle, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	mt := managed_world(app).teams[app.mw.managed_team]
	_ = H
	// Exact User Screen 3: Club-colored banner + 5 purple tabs + grey season/filter toolbar + yellow "Season 2001/2" bar + blue date pills + white opponent + cyan H/A + yellow comp + purple score pill!
	fw := app.fixtures_my_only ? managed_world(app) : &app.mw.divisions[app.view_div]
	if app.fixtures_my_only {
		kit := club_kit_colors(&app.media, mt.club_id)
		draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, mt.name)
	} else {
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, fmt.tprintf("%s Fixtures", fw.competition_name))
	}

	draw_club_top_tabs(app, cx, cw, tab_y, tab_h, 3)

	// Authentic CrossOver toolbar: << Season | Season >> | Cancel | Arrange ▼
	tb_y := tab_y + tab_h + 4
	_ = draw_cm_grey_btn(&app.media, {cx, tb_y, 134, 22}, "<< Season", false, 12)
	_ = draw_cm_grey_btn(&app.media, {cx + 138, tb_y, 134, 22}, "Season >>", false, 12)
	can_cancel_fr := app.fixtures_my_only && app.fixtures_sel_friendly >= 0 && app.fixtures_sel_friendly < len(app.friendlies) && !app.friendlies[app.fixtures_sel_friendly].played
	if draw_cm_grey_btn(&app.media, {cx + cw - 280, tb_y, 136, 22}, "Cancel", can_cancel_fr, 12) && !app.confirm_quit && can_cancel_fr {
		ordered_remove(&app.friendlies, app.fixtures_sel_friendly)
		app.fixtures_sel_friendly = -1
		set_status(app, "Cancelled scheduled friendly match.")
	}
	arr_r := rl.Rectangle{cx + cw - 140, tb_y, 140, 22}
	if draw_cm_dropdown_btn(&app.media, arr_r, "Arrange") && !app.confirm_quit && app.fixtures_my_only {
		arr_items := [4]string{"Home Friendly", "Away Friendly", "Tour", "Tournament"}
		open_dropdown(&app.dropdown, .Fixtures_Arrange, arr_r, arr_items[:])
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
			fr_rr := rl.Rectangle{cx + 6, ry, cw - 36, 23}
			sel_fr := app.fixtures_sel_friendly == row_i
			hov_fr := !app.confirm_quit && !fr.played && rl.CheckCollisionPointRec(rl.GetMousePosition(), fr_rr)
			if sel_fr {rl.DrawRectangleRec(fr_rr, th.cm_crimson)}
			else if hov_fr {rl.DrawRectangleRec(fr_rr, th.row_hover)}
			if hov_fr && rl.IsMouseButtonPressed(.LEFT) {
				app.fixtures_sel_friendly = sel_fr ? -1 : row_i
			}
			draw_cm_blue_badge(&app.media, {cx + 6, ry, 128, 22}, fmt_cm_short_date(fr.match_date))
			ui_text(&app.media, fr.opponent, cx + 148, ry + 3, 16, sel_fr ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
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
						switch_view(app, .Match_Report)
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

	// Bottom 5 authentic CM 01/02 club tabs!
	draw_club_bottom_tabs(app, cx, cw, bot_tab_y, bot_tab_h, fw.competition_name)

}

draw_pre_match_view :: proc(app: ^App_State, banner_r: rl.Rectangle, cx, cw, tab_y, bot_bar_y: f32) {
	th := current_theme(&app.media)
	if !app.has_pre_match {switch_view(app, .Table); return}
	pw_div := managed_world(app)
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
		_ = launch_submitted_match(app)
		return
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
		ui_text(&app.media, player_name(app, pr.staff_id), cx + 76, ry + 3, 14, sel ? th.text_yellow : th.text_white, .Narrow_Bold, true)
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
		ui_text(&app.media, player_name(app, pr.staff_id), cx + 76, ry + 3, 13, sel ? th.text_yellow : th.text_muted, .Narrow_Bold, true)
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
		ui_text(&app.media, player_name(app, pr.staff_id), rx_pm + 36, ry + 3, 13, inj ? rl.Color{255, 100, 100, 255} : th.text_white, .Narrow_Bold, true)
		ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), rx_pm + half_w - 58, ry + 3, 12, th.text_yellow)
		ui_text_right(&app.media, inj ? "Inj" : fmt.tprintf("%d%%", int(ps.condition)/100), rx_pm + half_w - 18, ry + 3, 12, inj ? rl.Color{255, 100, 100, 255} : th.text_muted)
	}

}
