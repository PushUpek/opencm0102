package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import season "../sim/season"

// =========================================================================
// Stage 5: Friendly / Tour / Tournament Arranger (Fixtures -> Arrange ▼)
// Stage 6: Division Sub-Views (Schedule, Team Stats, Official Stats, Awards,
//          Division History) & Club History (<Club> History)
// =========================================================================

start_friendly_arrange :: proc(app: ^App_State, kind: int) {
	app.arrange_kind = kind
	app.arrange_step = 0
	app.arrange_page = 0
	app.arrange_date_n = 0
	app.arrange_team_tab = 1 // League default
	app.arrange_pick_club = ""
	app.arrange_pick_div = -1
	app.arrange_pick_team = -1
	app.arrange_nation_name = ""
	app.arrange_nation_tag = ""
	app.arrange_tour_modal = (kind == 3)
	if app.arrange_tour_name_len == 0 {
		def := "CM Cup"
		copy(app.arrange_tour_name_buf[:len(def)], def[:])
		app.arrange_tour_name_len = len(def)
	}
	switch_view(app, .Friendly_Arrange)
}

@(private)
is_date_busy_for_user :: proc(app: ^App_State, d: date.CM_Date) -> (bool, string, string, bool) {
	// Returns (busy, opp_name, comp_label, is_friendly)
	for fr in app.friendlies {
		if date.compare(fr.match_date, d) == 0 {
			return true, fr.opponent, "Friendly", true
		}
	}
	mw_div := managed_world(app)
	for f in mw_div.fixtures {
		if f.home_idx != app.mw.managed_team && f.away_idx != app.mw.managed_team {continue}
		if date.compare(f.match_date, d) == 0 {
			opp := f.home_idx == app.mw.managed_team ? mw_div.teams[f.away_idx].name : mw_div.teams[f.home_idx].name
			return true, opp, mw_div.competition_name, false
		}
	}
	return false, "", "", false
}

@(private)
is_date_selected_in_arrange :: proc(app: ^App_State, d: date.CM_Date) -> int {
	for i in 0..<app.arrange_date_n {
		if date.compare(app.arrange_dates[i], d) == 0 {return i}
	}
	return -1
}

@(private)
insert_friendly_sorted :: proc(app: ^App_State, fr: Preseason_Friendly) {
	append(&app.friendlies, fr)
	for i := len(app.friendlies) - 1; i > 0; i -= 1 {
		if date.compare(app.friendlies[i].match_date, app.friendlies[i - 1].match_date) < 0 {
			app.friendlies[i], app.friendlies[i - 1] = app.friendlies[i - 1], app.friendlies[i]
		} else {break}
	}
}

draw_configure_tournament_modal :: proc(app: ^App_State, W, H: f32) {
	if !app.arrange_tour_modal {return}
	th := current_theme(&app.media)

	rl.DrawRectangle(0, 0, i32(W), i32(H), rl.Color{0, 0, 0, 155})
	mw: f32 = 540
	mh: f32 = 310
	mx := (W - mw) * 0.5
	my := (H - mh) * 0.5
	draw_bevel_rect({mx, my, mw, mh}, rl.Color{0, 62, 0, 252}, rl.Color{48, 184, 48, 255}, rl.Color{0, 24, 0, 255})
	rl.DrawRectangle(i32(mx + 2), i32(my + 2), i32(mw - 4), 34, rl.Color{0, 0, 0, 215})
	ui_text_center(&app.media, "Configure Tournament", mx + mw * 0.5, my + 8, 18, rl.WHITE, .Bold, true)

	draw_opt :: proc(ms: ^Media_State, r: rl.Rectangle, lbl: string, active: bool) -> bool {
		hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
		if active {
			rl.DrawRectangleRec(r, rl.Color{0, 96, 0, 240})
			rl.DrawRectangleLinesEx(r, 1.5, rl.Color{255, 255, 64, 255})
		} else if hov {
			rl.DrawRectangleRec(r, rl.Color{0, 80, 0, 210})
		}
		ui_text_center(ms, lbl, r.x + r.width * 0.5, r.y + 4, 13, active ? rl.Color{255, 255, 96, 255} : rl.Color{132, 224, 132, 255}, .Narrow_Bold, true)
		return hov && rl.IsMouseButtonPressed(.LEFT)
	}

	y := my + 48
	ox := mx + 180
	// Name
	ui_text(&app.media, "Name", mx + 20, y + 3, 15, rl.WHITE, .Bold, true)
	poll_text_input(app.arrange_tour_name_buf[:], &app.arrange_tour_name_len)
	t_nm := string(app.arrange_tour_name_buf[:app.arrange_tour_name_len])
	rl.DrawRectangle(i32(ox), i32(y), 240, 22, rl.Color{0, 42, 0, 240})
	rl.DrawRectangleLinesEx({ox, y, 240, 22}, 1, th.text_yellow)
	ui_text(&app.media, fmt.tprintf("%s|", t_nm), ox + 6, y + 3, 13, th.text_yellow, .Narrow_Bold)
	y += 30

	ui_text(&app.media, "Type", mx + 20, y + 3, 15, rl.WHITE, .Bold, true)
	if draw_opt(&app.media, {ox, y, 96, 24}, "League", app.arrange_tour_type == 0) {app.arrange_tour_type = 0}
	if draw_opt(&app.media, {ox + 102, y, 96, 24}, "Cup", app.arrange_tour_type == 1) {app.arrange_tour_type = 1}
	y += 30

	ui_text(&app.media, "Points For Win", mx + 20, y + 3, 15, rl.WHITE, .Bold, true)
	if draw_opt(&app.media, {ox, y, 96, 24}, "Three", app.arrange_tour_pts == 0) {app.arrange_tour_pts = 0}
	if draw_opt(&app.media, {ox + 102, y, 96, 24}, "Two", app.arrange_tour_pts == 1) {app.arrange_tour_pts = 1}
	y += 30

	ui_text(&app.media, "Separator", mx + 20, y + 3, 15, rl.WHITE, .Bold, true)
	if draw_opt(&app.media, {ox, y, 96, 24}, "Goal Diff.", app.arrange_tour_sep == 0) {app.arrange_tour_sep = 0}
	if draw_opt(&app.media, {ox + 102, y, 96, 24}, "Goals For", app.arrange_tour_sep == 1) {app.arrange_tour_sep = 1}
	if draw_opt(&app.media, {ox + 204, y, 108, 24}, "Games Won", app.arrange_tour_sep == 2) {app.arrange_tour_sep = 2}
	y += 30

	ui_text(&app.media, "Extra Time", mx + 20, y + 3, 15, rl.WHITE, .Bold, true)
	if draw_opt(&app.media, {ox, y, 96, 24}, "None", app.arrange_tour_et == 0) {app.arrange_tour_et = 0}
	if draw_opt(&app.media, {ox + 102, y, 96, 24}, "30 Mins", app.arrange_tour_et == 1) {app.arrange_tour_et = 1}
	if draw_opt(&app.media, {ox + 204, y, 108, 24}, "Golden Goal", app.arrange_tour_et == 2) {app.arrange_tour_et = 2}
	y += 30

	ui_text(&app.media, "Decider", mx + 20, y + 3, 15, rl.WHITE, .Bold, true)
	if draw_opt(&app.media, {ox, y, 96, 24}, "None", app.arrange_tour_dec == 0) {app.arrange_tour_dec = 0}
	if draw_opt(&app.media, {ox + 102, y, 96, 24}, "Pens", app.arrange_tour_dec == 1) {app.arrange_tour_dec = 1}
	y += 30

	ui_text(&app.media, "Teams", mx + 20, y + 3, 15, rl.WHITE, .Bold, true)
	if draw_opt(&app.media, {ox, y, 96, 24}, "Four", app.arrange_tour_teams == 0) {app.arrange_tour_teams = 0}
	if draw_opt(&app.media, {ox + 102, y, 96, 24}, "Three", app.arrange_tour_teams == 1) {app.arrange_tour_teams = 1}

	bw := (mw - 24) * 0.5
	by := my + mh - 36
	if draw_cm_grey_btn(&app.media, {mx + 8, by, bw, 28}, "Cancel", true, 14) || rl.IsKeyPressed(.ESCAPE) {
		app.arrange_tour_modal = false
	}
	if draw_cm_grey_btn(&app.media, {mx + 16 + bw, by, bw, 28}, "Ok", true, 14) {
		app.arrange_tour_modal = false
	}
}

draw_friendly_arrange_view :: proc(app: ^App_State, cx, cw, tab_y, bot_bar_y: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	ui_blocked := app.confirm_quit || app.arrange_tour_modal

	// Determine banner title based on kind & step
	title := "Arrange Friendly At Home"
	if app.arrange_kind == 1 {title = "Arrange Friendly Away"}
	else if app.arrange_kind == 2 {
		title = app.arrange_step == 0 ? "Arrange Friendly Tour" : fmt.tprintf("Arrange Tour Of %s", app.arrange_nation_name)
	} else if app.arrange_kind == 3 {title = "Arrange Friendly League"}
	if (app.arrange_kind <= 1) && app.arrange_step == 1 {title = "Choose Friendly Teams"}
	if (app.arrange_kind <= 1) && app.arrange_step == 2 {title = "Invite For Friendly"}

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{178, 0, 0, 255}, rl.WHITE, title)

	mp := rl.GetMousePosition()
	py := tab_y + 34
	ph := bot_bar_y - py - 8

	// TOUR STEP 0: Select Nation
	if app.arrange_kind == 2 && app.arrange_step == 0 {
		ui_text_center(&app.media, "Select Nation", cx + cw * 0.5, tab_y + 4, 20, th.text_yellow, .Bold, true)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		Tour_Nation :: struct {name, tag, conf: string}
		nations := [24]Tour_Nation{
			{"Argentina", "ARG", "SAM"}, {"Belarus", "BLR", "EUR"},
			{"Belgium", "BEL", "EUR"}, {"Bolivia", "BOL", "SAM"},
			{"Bosnia-Herzegovina", "BIH", "EUR"}, {"Brazil", "BRA", "SAM"},
			{"Bulgaria", "BUL", "EUR"}, {"Cameroon", "CMR", "AFR"},
			{"Chile", "CHI", "SAM"}, {"China PR", "CHN", "ASI"},
			{"Colombia", "COL", "SAM"}, {"Croatia", "HRV", "EUR"},
			{"Czech Republic", "CZE", "EUR"}, {"Denmark", "DEN", "EUR"},
			{"France", "FRA", "EUR"}, {"Germany", "GER", "EUR"},
			{"Greece", "GRE", "EUR"}, {"Holland", "NED", "EUR"},
			{"Italy", "ITA", "EUR"}, {"Japan", "JPN", "ASI"},
			{"Norway", "NOR", "EUR"}, {"Poland", "POL", "EUR"},
			{"Portugal", "POR", "EUR"}, {"Spain", "ESP", "EUR"},
		}
		col_w := (cw - 24) * 0.5
		for nat, ni in nations {
			ci := ni % 2
			ri := ni / 2
			rx := cx + 10 + f32(ci) * (col_w + 8)
			ry := py + 10 + f32(ri * 26)
			rr := rl.Rectangle{rx, ry, col_w - 4, 24}
			hov := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)
			if hov {rl.DrawRectangleRec(rr, th.row_hover)}
			ui_text(&app.media, nat.name, rx + 8, ry + 4, 14, hov ? th.text_yellow : rl.WHITE, .Bold, true)
			ui_text_right(&app.media, nat.conf, rx + col_w - 10, ry + 5, 12, th.text_yellow, .Narrow_Bold)
			if hov && rl.IsMouseButtonPressed(.LEFT) {
				app.arrange_nation_name = nat.name
				app.arrange_nation_tag = nat.tag
				app.arrange_step = 1
				app.arrange_date_n = 0
				app.arrange_page = 0
			}
		}
		return
	}

	// HOME/AWAY STEP 1: Choose Friendly Teams
	if app.arrange_kind <= 1 && app.arrange_step == 1 {
		t4 := (cw - 9) / 4
		tabs := [4]string{"Major Clubs", "League", "Non-League", "Other"}
		for tn, ti in tabs {
			if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t4 + 3), tab_y, t4, 26}, tn, app.arrange_team_tab == ti) && !ui_blocked {
				app.arrange_team_tab = ti
				app.list_scroll = 0
			}
		}
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, "English League Clubs", cx + cw * 0.5, py + 6, 17, th.text_yellow, .Bold, true)

		Club_Pick :: struct {name, tag: string, div_i, team_i: int}
		picks := make([dynamic]Club_Pick, 0, 64, context.temp_allocator)
		for d in 0..<app.mw.active_divisions {
			dw := &app.mw.divisions[d]
			dtag := div_short_tag(dw.competition_name, d)
			for tm, ti in dw.teams {
				if d == app.mw.managed_div && ti == app.mw.managed_team {continue}
				append(&picks, Club_Pick{name = tm.name, tag = dtag, div_i = d, team_i = ti})
			}
		}
		col_w := (cw - 36) * 0.5
		max_rows := max(8, int((ph - 42) / 24))
		vis := max_rows * 2
		draw_cm_scrollbar(&app.media, cx + cw - 22, py + 32, ph - 38, &app.list_scroll, len(picks), vis, ui_blocked)
		off := clamp(app.list_scroll, 0, max(0, len(picks) - vis))
		shown := min(vis, len(picks) - off)
		rpc := max(1, min(max_rows, (shown + 1) / 2))
		for i in 0..<shown {
			pk := picks[off + i]
			ci := i / rpc
			ri := i % rpc
			rx := cx + 8 + f32(ci) * (col_w + 8)
			ry := py + 34 + f32(ri * 24)
			rr := rl.Rectangle{rx, ry, col_w - 4, 22}
			hov := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)
			if hov {rl.DrawRectangleRec(rr, th.row_hover)}
			ui_text(&app.media, pk.name, rx + 6, ry + 3, 14, hov ? th.text_yellow : rl.WHITE, .Bold, true)
			ui_text_right(&app.media, fmt.tprintf("ENG  %s", pk.tag), rx + col_w - 8, ry + 4, 12, th.text_yellow, .Narrow_Bold)
			if hov && rl.IsMouseButtonPressed(.LEFT) {
				app.arrange_pick_club = pk.name
				app.arrange_pick_div = pk.div_i
				app.arrange_pick_team = pk.team_i
				app.arrange_step = 2
			}
		}
		return
	}

	// HOME/AWAY STEP 2: Please Confirm Invitation
	if app.arrange_kind <= 1 && app.arrange_step == 2 {
		ui_text_center(&app.media, "Please Confirm", cx + cw * 0.5, tab_y + 6, 20, th.text_yellow, .Bold, true)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		d_str := app.arrange_date_n > 0 ? fmt_cm_date(app.arrange_dates[0]) : ""
		ui_text_center(&app.media, fmt.tprintf("Invite %s for a friendly match on %s ?", app.arrange_pick_club, d_str),
			cx + cw * 0.5, py + ph * 0.44, 16, rl.WHITE, .Bold, true)
		return
	}

	// SELECT DATE(S) CALENDAR (Home/Away step 0, Tour step 1, Tournament step 0)
	sub_hdr := (app.arrange_kind == 2 || app.arrange_kind == 3) ? "Select Dates" : "Select Date"
	ui_text_center(&app.media, sub_hdr, cx + cw * 0.5, tab_y + 4, 20, th.text_yellow, .Bold, true)
	if app.arrange_kind == 3 {
		if draw_cm_grey_btn(&app.media, {cx + cw - 252, tab_y + 2, 108, 22}, "Configure", true, 12) && !ui_blocked {
			app.arrange_tour_modal = true
		}
	}
	// Page controls Pg 1/20
	pg_x := cx + cw - 138
	if draw_cm_blue_badge_btn(&app.media, {pg_x, tab_y + 2, 24, 22}, "<") && !ui_blocked && app.arrange_page > 0 {
		app.arrange_page -= 1
	}
	draw_cm_blue_badge(&app.media, {pg_x + 26, tab_y + 2, 84, 22}, fmt.tprintf("Pg %d/20", app.arrange_page + 1), th.text_yellow)
	if draw_cm_blue_badge_btn(&app.media, {pg_x + 112, tab_y + 2, 24, 22}, ">") && !ui_blocked && app.arrange_page < 19 {
		app.arrange_page += 1
	}

	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
	days_per_page := max(12, int((ph - 12) / 24))
	base_d := date.add_days(mw_div.today, i16(app.arrange_page * days_per_page))
	max_dates := app.arrange_kind <= 1 ? 1 : 3

	for i in 0..<days_per_page {
		d := date.add_days(base_d, i16(i))
		ry := py + 6 + f32(i * 24)
		rr := rl.Rectangle{cx + 6, ry, cw - 12, 22}
		busy, opp, comp, is_fr := is_date_busy_for_user(app, d)
		// Also mark day right before/after a match as unavailable (CM 01/02 rest rule)
		prev_b, _, _, _ := is_date_busy_for_user(app, date.add_days(d, -1))
		next_b, _, _, _ := is_date_busy_for_user(app, date.add_days(d, 1))
		sel_i := is_date_selected_in_arrange(app, d)
		can_pick := !busy && !prev_b && !next_b && date.compare(d, mw_div.today) > 0

		hov := !ui_blocked && can_pick && rl.CheckCollisionPointRec(mp, rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		draw_cm_blue_badge(&app.media, {cx + 8, ry, 118, 21}, fmt_cm_short_date(d))
		if busy {
			ui_text(&app.media, opp, cx + 138, ry + 3, 14, rl.WHITE, .Bold, true)
			ui_text(&app.media, comp, cx + cw * 0.58, ry + 3, 13, is_fr ? rl.Color{72, 188, 255, 255} : th.text_yellow, .Narrow_Bold, true)
		} else if sel_i >= 0 {
			ui_text(&app.media, "Date Selected", cx + 138, ry + 3, 14, th.text_yellow, .Bold, true)
		} else if can_pick {
			ui_text(&app.media, "Date Available", cx + 138, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
		} else {
			ui_text(&app.media, "Date Unavailable", cx + 138, ry + 3, 14, rl.Color{120, 125, 136, 255}, .Narrow_Bold)
		}
		draw_cm_pts_badge(&app.media, {cx + cw - 92, ry, 76, 21}, "---")

		if hov && rl.IsMouseButtonPressed(.LEFT) {
			if sel_i >= 0 {
				for k := sel_i; k + 1 < app.arrange_date_n; k += 1 {app.arrange_dates[k] = app.arrange_dates[k + 1]}
				app.arrange_date_n -= 1
			} else if max_dates == 1 {
				app.arrange_dates[0] = d
				app.arrange_date_n = 1
			} else if app.arrange_date_n < max_dates {
				app.arrange_dates[app.arrange_date_n] = d
				app.arrange_date_n += 1
			}
		}
	}
}

@(private)
draw_cm_blue_badge_btn :: proc(ms: ^Media_State, r: rl.Rectangle, lbl: string) -> bool {
	hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
	draw_cm_blue_badge(ms, r, lbl, hov ? rl.Color{255, 255, 96, 255} : rl.WHITE)
	return hov && rl.IsMouseButtonPressed(.LEFT)
}

// =========================================================================
// Stage 6: Division Sub-Views (Schedule / Team Stats / Official Stats / Awards / History)
// =========================================================================

draw_division_extra_subtab :: proc(app: ^App_State, dw: ^season.Season_World, cx, cw, py, ph: f32) {
	th := current_theme(&app.media)
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None

	switch app.league_subtab {
	case 3: // Schedule (Game 1, Game 2, ... exact CrossOver!)
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		// Group distinct match dates from dw.fixtures
		dates := make([dynamic]date.CM_Date, 0, 48, context.temp_allocator)
		for f in dw.fixtures {
			dup := false
			for d in dates {if date.compare(d, f.match_date) == 0 {dup = true; break}}
			if !dup {append(&dates, f.match_date)}
		}
		vis := max(10, int((ph - 12) / 24))
		draw_cm_scrollbar(&app.media, cx + cw - 22, py + 6, ph - 12, &app.list_scroll, len(dates), vis, ui_blocked)
		off := clamp(app.list_scroll, 0, max(0, len(dates) - vis))
		for i in 0..<min(vis, len(dates) - off) {
			ry := py + 6 + f32(i * 24)
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 134, 21}, fmt_cm_short_date(dates[off + i]))
			ui_text(&app.media, fmt.tprintf("Game %d", off + i + 1), cx + 154, ry + 3, 14, rl.WHITE, .Bold, true)
		}

	case 4: // Team Stats (17 CrossOver View modes!)
		ts_views := [17]string{
			"Games", "Average Attendance", "Form", "Home Form", "Away Form",
			"Games Won in Row", "Games Lost in Row", "Games Without Losing", "Games Without Winning",
			"Goals", "Conceded", "Penalties", "Goals from Corners", "Goals from IFKs",
			"Goals from DFKs", "Yellow Cards", "Red Cards",
		}
		vr := rl.Rectangle{cx, py, 148, 22}
		if draw_cm_dropdown_btn(&app.media, vr, "View") && !ui_blocked {
			open_dropdown(&app.dropdown, .League_Team_Stats_View, vr, ts_views[:], app.league_team_stat_mode % 17)
		}
		mode := app.league_team_stat_mode % 17
		ui_text_center(&app.media, ts_views[mode], cx + cw * 0.5, py + 2, 18, th.text_yellow, .Bold, true)
		panel_y := py + 28
		panel_h := ph - 28
		rl.DrawRectangle(i32(cx), i32(panel_y), i32(cw), i32(panel_h), th.panel_bg)

		s_rows := season.standings(dw, context.temp_allocator)
		n_t := len(s_rows)
		vis := max(10, int((panel_h - 12) / 24))
		draw_cm_scrollbar(&app.media, cx + cw - 22, panel_y + 6, panel_h - 12, &app.list_scroll, n_t, vis, ui_blocked)
		off := clamp(app.list_scroll, 0, max(0, n_t - vis))
		for i in 0..<min(vis, n_t - off) {
			row := s_rows[off + i]
			tm := dw.teams[row.team_idx]
			ry := panel_y + 6 + f32(i * 24)
			is_u := app.view_div == app.mw.managed_div && row.team_idx == app.mw.managed_team
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 52, 21}, fmt_ordinal(off + i + 1))
			ui_text(&app.media, row.name, cx + 68, ry + 3, 14, is_u ? th.text_yellow : rl.WHITE, .Bold, true)
			val_s := "-"
			switch mode {
			case 0: val_s = fmt.tprintf("%d", row.played)
			case 1:
				det := lookup_club_detail(&app.database, tm.club_id)
				val_s = fmt.tprintf("%d", max(8000, int(det.capacity) * 85 / 100))
			case 2, 3, 4: val_s = row.played > 0 ? fmt.tprintf("%dW %dD %dL", row.won, row.drawn, row.lost) : "-"
			case 9: val_s = fmt.tprintf("%d", row.goals_for)
			case 10: val_s = fmt.tprintf("%d", row.goals_against)
			case: val_s = fmt.tprintf("%d", row.points)
			}
			draw_cm_pts_badge(&app.media, {cx + cw - 120, ry, 92, 21}, val_s)
		}

	case 6: // Referee Stats (Official Stats, exact CrossOver!)
		ui_text_center(&app.media, "Official Stats", cx + cw * 0.5, py + 2, 18, th.text_yellow, .Bold, true)
		panel_y := py + 28
		panel_h := ph - 28
		rl.DrawRectangle(i32(cx), i32(panel_y), i32(cw), i32(panel_h), th.panel_bg)
		hy := panel_y + 4
		draw_cm_col_hdr(&app.media, {cx + 62, hy, 250, 20}, "Name")
		draw_cm_col_hdr(&app.media, {cx + 314, hy, 74, 20}, "Games")
		draw_cm_col_hdr(&app.media, {cx + 390, hy, 74, 20}, "Red")
		draw_cm_col_hdr(&app.media, {cx + 466, hy, 74, 20}, "Yellow")
		draw_cm_col_hdr(&app.media, {cx + 542, hy, 110, 20}, "Harshness")
		draw_cm_col_hdr(&app.media, {cx + 654, hy, cw - 680, 20}, "Rating")

		Ref_Row :: struct {name, harsh: string, g, r, y: int, rat: f32}
		refs := [16]Ref_Row{
			{"Steve Dunn", "Fair", 1, 0, 2, 8.00}, {"Mark Halsey", "Fair", 1, 0, 0, 7.00},
			{"Steven Lodge", "Fair", 1, 0, 2, 7.00}, {"Alan Wiley", "Fair", 1, 0, 2, 7.00},
			{"Jeff Winter", "Strict", 1, 0, 2, 7.00}, {"Paul Alcock", "Fair", 0, 0, 0, 0},
			{"Gerald Ashby", "Fair", 0, 0, 0, 0}, {"Neale Barry", "Fair", 0, 0, 0, 0},
			{"John Beadle", "Strict", 0, 0, 0, 0}, {"Steve Bennett", "Fair", 0, 0, 0, 0},
			{"Martin Bodenham", "Fair", 0, 0, 0, 0}, {"Andy D'Urso", "Strict", 0, 0, 0, 0},
			{"Paul Durkin", "Strict", 0, 0, 0, 0}, {"David Elleray", "Strict", 0, 0, 0, 0},
			{"Graham Poll", "Strict", 0, 0, 0, 0}, {"Uriah Rennie", "Harsh", 0, 0, 0, 0},
		}
		vis := max(8, int((panel_h - 32) / 22))
		draw_cm_scrollbar(&app.media, cx + cw - 22, hy + 22, panel_h - 30, &app.list_scroll, len(refs), vis, ui_blocked)
		off := clamp(app.list_scroll, 0, max(0, len(refs) - vis))
		for i in 0..<min(vis, len(refs) - off) {
			rf := refs[off + i]
			ry := hy + 23 + f32(i * 22)
			draw_cm_blue_badge(&app.media, {cx + 6, ry, 52, 20}, fmt_ordinal(off + i + 1))
			ui_text(&app.media, rf.name, cx + 68, ry + 2, 13, rl.WHITE, .Narrow_Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d", rf.g), cx + 351, ry + 2, 12, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, fmt.tprintf("%d", rf.r), cx + 427, ry + 2, 12, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, fmt.tprintf("%d", rf.y), cx + 503, ry + 2, 12, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, rf.harsh, cx + 597, ry + 2, 12, rl.WHITE, .Narrow_Bold)
			rat_s := rf.rat > 0 ? fmt.tprintf("%.2f", rf.rat) : "---"
			draw_cm_pts_badge(&app.media, {cx + 654, ry, cw - 680, 20}, rat_s)
		}
	}
}

draw_division_awards_view :: proc(app: ^App_State, cx, cw, tab_y, bot_bar_y: f32) {
	th := current_theme(&app.media)
	dw := &app.mw.divisions[app.view_div]
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, fmt.tprintf("%s Awards", dw.competition_name))
	ui_text_center(&app.media, fmt.tprintf("%s Team of the Week", dw.competition_name), cx + cw * 0.5, tab_y + 4, 20, th.text_yellow, .Bold, true)
	_ = draw_cm_dropdown_btn(&app.media, {cx, tab_y + 32, 140, 22}, "View")
	py := tab_y + 60
	ph := bot_bar_y - py - 8
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
	ui_text_center(&app.media, "No awards have been made.", cx + cw * 0.5, py + ph * 0.45, 16, rl.WHITE, .Bold, true)
}

draw_division_history_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	dw := &app.mw.divisions[app.view_div]
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, fmt.tprintf("%s History", dw.competition_name))
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None

	// Top 4 tabs: Winners | Records | Attendances | Results
	t4 := (cw - 9) / 4
	top_h := [4]string{"Winners", "Records", "Attendances", "Results"}
	for tn, ti in top_h {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t4 + 3), tab_y, t4, tab_h}, tn, app.div_hist_tab == ti) && !ui_blocked {
			app.div_hist_tab = ti; app.list_scroll = 0
		}
	}

	tb_y := tab_y + tab_h + 4
	py := tb_y + 26
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	switch app.div_hist_tab {
	case 0: // Winners (authentic 1987-2002 English Premier Division!)
		draw_cm_col_hdr(&app.media, {cx + 70, py + 4, (cw - 98) * 0.5, 20}, "Winners")
		draw_cm_col_hdr(&app.media, {cx + 74 + (cw - 98) * 0.5, py + 4, (cw - 98) * 0.5, 20}, "Runners-up")
		Win_Row :: struct {yr, win, run: string}
		wins := [16]Win_Row{
			{"2002", "Arsenal", "Liverpool"}, {"2001", "Man Utd", "Arsenal"},
			{"2000", "Man Utd", "Arsenal"}, {"1999", "Man Utd", "Arsenal"},
			{"1998", "Arsenal", "Man Utd"}, {"1997", "Man Utd", "Newcastle"},
			{"1996", "Man Utd", "Newcastle"}, {"1995", "Blackburn", "Man Utd"},
			{"1994", "Man Utd", "Blackburn"}, {"1993", "Man Utd", "Aston Villa"},
			{"1992", "Leeds", "Man Utd"}, {"1991", "Arsenal", "Liverpool"},
			{"1990", "Liverpool", "Aston Villa"}, {"1989", "Arsenal", "Liverpool"},
			{"1988", "Liverpool", "Man Utd"}, {"1987", "Everton", "Liverpool"},
		}
		for w, wi in wins {
			ry := py + 28 + f32(wi * 22)
			if ry + 20 > py + ph {break}
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 56, 20}, w.yr)
			ui_text(&app.media, w.win, cx + 76, ry + 2, 14, w.win == "Man Utd" ? th.text_yellow : rl.WHITE, .Bold, true)
			ui_text(&app.media, w.run, cx + 80 + (cw - 98) * 0.5, ry + 2, 14, w.run == "Man Utd" ? th.text_yellow : rl.WHITE, .Bold, true)
		}
	case 1: // Records (All Time)
		ui_text_center(&app.media, "All Time", cx + cw * 0.5, py + 6, 17, th.text_yellow, .Bold, true)
		recs := [14][2]string{
			{"Most Times Winner", "Liverpool - 18"},
			{"Most Team Points", "-"}, {"Most Team Goals", "-"}, {"Most Team Conceded", "-"},
			{"Worst Team Discipline", "-"}, {"Highest Attendance", "-"}, {"Lowest Attendance", "-"},
			{"Highest Average Attendance", "-"}, {"Biggest Win", "-"}, {"Highest Scoring Game", "-"},
			{"Most Games Won in Row", "-"}, {"Most Games Lost in Row", "-"},
			{"Top Goalscorer", "-"}, {"Most Assists", "-"},
		}
		for r, ri in recs {
			ry := py + 34 + f32(ri * 22)
			if ry + 20 > py + ph {break}
			ui_text(&app.media, r[0], cx + 22, ry, 13, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, r[1], cx + cw * 0.48, ry, 13, th.text_yellow, .Narrow_Bold, true)
		}
	case 6: // Players (with View ▼ dropdown matching CrossOver!)
		pv := [8]string{"Top Goalscorer", "Most Goals in Match", "Most Assists", "Highest Average Rating", "Most Man of Match", "Worst Discipline", "Youngest Player", "Oldest Player"}
		vr := rl.Rectangle{cx, tb_y, 160, 22}
		if draw_cm_dropdown_btn(&app.media, vr, "View") && !ui_blocked {
			open_dropdown(&app.dropdown, .League_Hist_View, vr, pv[:], app.div_hist_view % 8)
		}
		ui_text_center(&app.media, pv[app.div_hist_view % 8], cx + cw * 0.5, py + 8, 17, th.text_yellow, .Bold, true)
		ui_text_center(&app.media, "No season player records yet.", cx + cw * 0.5, py + ph * 0.45, 14, th.text_muted, .Narrow_Bold)
	case:
		lbls := [7]string{"Winners", "Records", "Highest Attendance", "Results", "Most Games Won in Row", "Teams", "Players"}
		ui_text_center(&app.media, lbls[clamp(app.div_hist_tab, 0, 6)], cx + cw * 0.5, py + 8, 17, th.text_yellow, .Bold, true)
		draw_cm_blue_badge(&app.media, {cx + 12, py + 40, 74, 21}, "2001/2")
		ui_text(&app.media, "-", cx + 100, py + 43, 14, th.text_yellow, .Narrow_Bold)
	}

	// Bottom 3 tabs: Sequences | Teams | Players
	t3 := (cw - 6) / 3
	bot_h := [3]struct{idx: int, lbl: string}{{4, "Sequences"}, {5, "Teams"}, {6, "Players"}}
	for bh, bi in bot_h {
		if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t3 + 3), bot_tab_y, t3, bot_tab_h}, bh.lbl, app.div_hist_tab == bh.idx) && !ui_blocked {
			app.div_hist_tab = bh.idx; app.list_scroll = 0
		}
	}
}

// =========================================================================
// Stage 6: Club History View (<Club> History, exact CrossOver!)
// =========================================================================

draw_club_history_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	t := sw.teams[app.selected_team]
	kit := club_kit_colors(&app.media, t.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, fmt.tprintf("%s History", t.name))
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None

	// Top 5 tabs: Competitions | Landmarks | Records | Positions | Attendances
	t5 := (cw - 12) / 5
	top_c := [5]string{"Competitions", "Landmarks", "Records", "Positions", "Attendances"}
	for tn, ti in top_c {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t5 + 3), tab_y, t5, tab_h}, tn, app.club_hist_tab == ti) && !ui_blocked {
			app.club_hist_tab = ti; app.list_scroll = 0
		}
	}

	tb_y := tab_y + tab_h + 4
	_ = draw_cm_dropdown_btn(&app.media, {cx, tb_y, 140, 22}, "View")
	py := tb_y + 26
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	switch app.club_hist_tab {
	case 2: // Records (Modern Day — exact 16 rows from CrossOver!)
		ui_text_center(&app.media, "Modern Day", cx + cw * 0.5, py + 6, 18, th.text_yellow, .Bold, true)
		recs := [16]string{
			"Highest League Position", "Lowest League Position",
			"Highest Attendance", "Highest Gate Receipts",
			"Lowest Attendance", "Average Attendance",
			"Biggest Win", "Biggest Defeat",
			"Highest Scoring Game", "Highest Scoring League Game",
			"Most Games Won in Row", "Most Games Lost in Row",
			"Most Games Without Losing", "Most Games Without Winning",
			"Top Goalscorer", "Top League Goalscorer",
		}
		step := min(f32(22), (ph - 36) / 16.0)
		for r, ri in recs {
			ry := py + 32 + f32(ri) * step
			ui_text(&app.media, r, cx + 22, ry, 13, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, "-", cx + cw * 0.48, ry, 13, th.text_yellow, .Narrow_Bold)
		}
	case:
		all_names := [9]string{"Competitions", "Landmarks", "Records", "Positions", "Attendances", "Results", "Sequences", "Players", "Transfers"}
		ui_text_center(&app.media, all_names[clamp(app.club_hist_tab, 0, 8)], cx + cw * 0.5, py + 8, 18, th.text_yellow, .Bold, true)
		ui_text_center(&app.media, fmt.tprintf("No %s history recorded yet for %s.", strings.to_lower(all_names[clamp(app.club_hist_tab, 0, 8)], context.temp_allocator), t.name),
			cx + cw * 0.5, py + ph * 0.45, 14, th.text_muted, .Narrow_Bold)
	}

	// Bottom 4 tabs: Results | Sequences | Players | Transfers
	t4 := (cw - 9) / 4
	bot_c := [4]struct{idx: int, lbl: string}{{5, "Results"}, {6, "Sequences"}, {7, "Players"}, {8, "Transfers"}}
	for bc, bi in bot_c {
		if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t4 + 3), bot_tab_y, t4, bot_tab_h}, bc.lbl, app.club_hist_tab == bc.idx) && !ui_blocked {
			app.club_hist_tab = bc.idx; app.list_scroll = 0
		}
	}
}
