package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import season "../sim/season"

// =========================================================================
// Authentic CrossOver CM 01/02 Tactics View & Penalty Takers (Stage 1)
// =========================================================================

TACTICS_VIEW_STAT_COUNT :: 5
TACTICS_INST_COUNT      :: 14

tactics_view_dropdown_items :: proc() -> [20]string {
	return {
		"Position(s)",
		"Condition",
		"Goals",
		"Form",
		"Average Rating",
		"---",
		"Passing",
		"Tackling",
		"Pressing",
		"Pass To",
		"Set Pieces (A)",
		"Set Pieces (D)",
		"Free Role",
		"Forward Runs",
		"Run With Ball",
		"Hold Up Ball",
		"Long Shots",
		"Try Through Balls",
		"Cross Ball",
		"Marking",
	}
}

tactics_inst_idx_from_view :: proc(view_mode: int) -> int {
	// View modes 0..4 = stats; 5 = separator; 6..19 = 14 individual instructions
	if view_mode >= 6 && view_mode < 20 {return view_mode - 6}
	return -1
}

tactics_inst_col_name :: proc(inst_idx: int) -> string {
	names := [TACTICS_INST_COUNT]string{
		"Passing", "Tackling", "Pressing", "Pass To",
		"Set Pieces (A)", "Set Pieces (D)", "Free Role", "Forward Runs",
		"Run With Ball", "Hold Up Ball", "Long Shots", "Try Through Balls",
		"Cross Ball", "Marking",
	}
	if inst_idx >= 0 && inst_idx < TACTICS_INST_COUNT {return names[inst_idx]}
	return ""
}

tactics_inst_value_str :: proc(inst_idx: int, val: u8) -> string {
	if val == 0 {return "Team"}
	switch inst_idx {
	case 0: // Passing
		opts := [4]string{"Mixed", "Short", "Direct", "Long"}
		return opts[(int(val) - 1) % 4]
	case 1: // Tackling
		opts := [3]string{"Normal", "Easy", "Hard"}
		return opts[(int(val) - 1) % 3]
	case 3: // Pass To
		opts := [4]string{"Left", "Right", "Centre", "Mixed"}
		return opts[(int(val) - 1) % 4]
	case 4: // Set Pieces (A)
		opts := [4]string{"Back", "Forward", "Near Post", "Far Post"}
		return opts[(int(val) - 1) % 4]
	case 5: // Set Pieces (D)
		opts := [3]string{"Back", "Forward", "Man Mark"}
		return opts[(int(val) - 1) % 3]
	case 13: // Marking
		opts := [3]string{"None", "Zonal", "Man"}
		return opts[(int(val) - 1) % 3]
	case: // Yes/No instructions (Pressing, Free Role, Forward Runs, Run With Ball, Hold Up Ball, Long Shots, Try Through Balls, Cross Ball)
		return val == 1 ? "Yes" : "No"
	}
}

tactics_inst_cycle :: proc(inst_idx: int, cur: u8) -> u8 {
	max_v: u8 = 2 // 0=Team, 1=Yes, 2=No
	switch inst_idx {
	case 0, 3, 4: max_v = 4
	case 1, 5, 13: max_v = 3
	}
	return (cur + 1) % (max_v + 1)
}

@(private)
draw_dashed_rect :: proc(r: rl.Rectangle, col: rl.Color) {
	dash: f32 = 5
	gap: f32 = 3
	step := dash + gap
	for x := r.x; x < r.x + r.width; x += step {
		x2 := min(x + dash, r.x + r.width)
		rl.DrawLineEx({x, r.y}, {x2, r.y}, 1.5, col)
		rl.DrawLineEx({x, r.y + r.height}, {x2, r.y + r.height}, 1.5, col)
	}
	for y := r.y; y < r.y + r.height; y += step {
		y2 := min(y + dash, r.y + r.height)
		rl.DrawLineEx({r.x, y}, {r.x, y2}, 1.5, col)
		rl.DrawLineEx({r.x + r.width, y}, {r.x + r.width, y2}, 1.5, col)
	}
}

open_team_instructions_modal :: proc(app: ^App_State) {
	app.tinst_bk_tactic = app.user_tactic
	app.tinst_bk_passing = app.tactic_passing
	app.tinst_bk_pressing = app.tactic_pressing
	app.tinst_bk_offside = app.tactic_offside
	app.tinst_bk_counter = app.tactic_counter
	app.tinst_bk_men_behind = app.tactic_men_behind
	app.tinst_bk_roles = app.tactic_roles
	app.tactic_team_inst_open = true
}

draw_team_instructions_modal :: proc(app: ^App_State, W, H: f32) {
	if !app.tactic_team_inst_open {return}
	th := current_theme(&app.media)
	tw := managed_world(app)
	sq := &app.custom_xi

	rl.DrawRectangle(0, 0, i32(W), i32(H), rl.Color{0, 0, 0, 145})
	mw: f32 = 560
	mh: f32 = 438
	mx := (W - mw) * 0.5
	my := (H - mh) * 0.5
	mr := rl.Rectangle{mx, my, mw, mh}
	draw_bevel_rect(mr, rl.Color{0, 62, 0, 250}, rl.Color{40, 178, 40, 255}, rl.Color{0, 26, 0, 255})
	rl.DrawRectangle(i32(mx + 2), i32(my + 2), i32(mw - 4), 34, rl.Color{0, 0, 0, 210})
	ui_text_center(&app.media, "Team Instructions", mx + mw * 0.5, my + 8, 18, rl.WHITE, .Bold, true)

	y := my + 48
	row_step: f32 = 28
	opt_x0 := mx + 204

	// Helper to draw a selectable green/yellow toggle option box
	draw_tinst_opt :: proc(ms: ^Media_State, r: rl.Rectangle, lbl: string, active: bool) -> bool {
		hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
		if active {
			rl.DrawRectangleRec(r, rl.Color{0, 96, 0, 240})
			rl.DrawRectangleLinesEx(r, 1.5, rl.Color{255, 255, 64, 255})
		} else if hov {
			rl.DrawRectangleRec(r, rl.Color{0, 82, 0, 220})
		}
		col := active ? rl.Color{255, 255, 96, 255} : rl.Color{132, 224, 132, 255}
		ui_text_center(ms, lbl, r.x + r.width * 0.5, r.y + 4, 13, col, .Narrow_Bold, true)
		return hov && rl.IsMouseButtonPressed(.LEFT)
	}

	// 1. Mentality
	ui_text(&app.media, "Mentality", mx + 22, y + 4, 15, rl.WHITE, .Bold, true)
	m_names := [3]string{"Normal", "Defensive", "Attacking"}
	m_vals := [3]season.Mentality_Kind{.Normal, .Defensive, .Attacking}
	for i in 0..<3 {
		if draw_tinst_opt(&app.media, {opt_x0 + f32(i)*88, y, 84, 24}, m_names[i], app.user_tactic.mentality == m_vals[i]) {
			app.user_tactic.mentality = m_vals[i]
		}
	}
	y += row_step

	// 2. Passing
	ui_text(&app.media, "Passing", mx + 22, y + 4, 15, rl.WHITE, .Bold, true)
	p_names := [4]string{"Mixed", "Short", "Direct", "Long"}
	for i in 0..<4 {
		if draw_tinst_opt(&app.media, {opt_x0 + f32(i)*82, y, 78, 24}, p_names[i], (app.tactic_passing % 4) == i) {
			app.tactic_passing = i
		}
	}
	y += row_step

	// 3. Tackling
	ui_text(&app.media, "Tackling", mx + 22, y + 4, 15, rl.WHITE, .Bold, true)
	t_names := [3]string{"Normal", "Easy", "Hard"}
	t_vals := [3]season.Tackling_Kind{.Normal, .Easy, .Hard}
	for i in 0..<3 {
		if draw_tinst_opt(&app.media, {opt_x0 + f32(i)*88, y, 84, 24}, t_names[i], app.user_tactic.tackling == t_vals[i]) {
			app.user_tactic.tackling = t_vals[i]
		}
	}
	y += row_step

	// 4. Pressing / Offside Trap / Counter Attack / Men Behind Ball
	bool_rows := [4]struct{lbl: string, ptr: ^bool}{
		{"Pressing",        &app.tactic_pressing},
		{"Offside Trap",    &app.tactic_offside},
		{"Counter Attack",  &app.tactic_counter},
		{"Men Behind Ball", &app.tactic_men_behind},
	}
	for br in bool_rows {
		ui_text(&app.media, br.lbl, mx + 22, y + 4, 15, rl.WHITE, .Bold, true)
		if draw_tinst_opt(&app.media, {opt_x0, y, 84, 24}, "No", !br.ptr^) {br.ptr^ = false}
		if draw_tinst_opt(&app.media, {opt_x0 + 88, y, 84, 24}, "Yes", br.ptr^) {br.ptr^ = true}
		y += row_step
	}

	// 5. Role selectors (Free Kicks L/R, Corners L/R, Playmaker)
	role_names := [5]string{"Free Kicks (L)", "Free Kicks (R)", "Corners (L)", "Corners (R)", "Playmaker"}
	for rn, ri in role_names {
		ui_text(&app.media, rn, mx + 22, y + 4, 15, rl.WHITE, .Bold, true)
		cur_slot := app.tactic_roles[ri]
		val_str := "Auto"
		if cur_slot >= 0 && cur_slot < sq.starter_n {
			g := sq.starters[cur_slot]
			if g >= 0 && g < len(tw.profiles) {
				val_str = player_name(app, tw.profiles[g].staff_id)
			}
		}
		box_r := rl.Rectangle{opt_x0, y + 1, 240, 22}
		hov_r := rl.CheckCollisionPointRec(rl.GetMousePosition(), box_r)
		draw_bevel_rect(box_r, hov_r ? rl.Color{0, 108, 0, 240} : rl.Color{0, 44, 0, 235}, rl.Color{60, 168, 60, 240}, rl.BLACK)
		ui_text(&app.media, val_str, box_r.x + 8, box_r.y + 3, 13, cur_slot >= 0 ? th.text_yellow : rl.Color{170, 210, 170, 255}, .Narrow_Bold, true)
		draw_bevel_rect({box_r.x + box_r.width - 20, box_r.y, 20, 22}, rl.Color{0, 18, 86, 255}, rl.Color{92, 132, 230, 255}, rl.BLACK)
		rl.DrawTriangle({box_r.x + box_r.width - 13, box_r.y + 11}, {box_r.x + box_r.width - 7, box_r.y + 6}, {box_r.x + box_r.width - 7, box_r.y + 16}, rl.WHITE)
		if hov_r && rl.IsMouseButtonPressed(.LEFT) {
			if sq.starter_n > 0 {
				if cur_slot < 0 {app.tactic_roles[ri] = 0}
				else if cur_slot + 1 < sq.starter_n {app.tactic_roles[ri] = cur_slot + 1}
				else {app.tactic_roles[ri] = -1}
			}
		}
		y += row_step
	}

	// Bottom Cancel | Ok
	bw := (mw - 24) * 0.5
	by := my + mh - 36
	if draw_cm_grey_btn(&app.media, {mx + 8, by, bw, 28}, "Cancel", true, 15) {
		app.user_tactic = app.tinst_bk_tactic
		app.tactic_passing = app.tinst_bk_passing
		app.tactic_pressing = app.tinst_bk_pressing
		app.tactic_offside = app.tinst_bk_offside
		app.tactic_counter = app.tinst_bk_counter
		app.tactic_men_behind = app.tinst_bk_men_behind
		app.tactic_roles = app.tinst_bk_roles
		app.tactic_team_inst_open = false
	}
	if draw_cm_grey_btn(&app.media, {mx + 16 + bw, by, bw, 28}, "Ok", true, 15) {
		app.tactic_team_inst_open = false
		set_status(app, fmt.tprintf("Updated Team Instructions (%s, %s passing).", season.mentality_name(app.user_tactic.mentality), p_names[app.tactic_passing % 4]))
	}
}

handle_tactics_dropdown :: proc(app: ^App_State, dd_id: Dropdown_Id, dd_i: int) {
	#partial switch dd_id {
	case .Tactics_Pct:
		// 0=Team Instructions, 1=Penalty Takers, 2=Set To Default, 3=---, 4=Load, 5=Save, 6=---, 7+=PCT formations
		switch dd_i {
		case 0:
			open_team_instructions_modal(app)
		case 1:
			switch_view(app, .Penalty_Takers)
		case 2:
			app.user_tactic = {formation = .F_442, mentality = .Normal, tackling = .Normal}
			app.tactic_passing = 0
			app.tactic_pressing = false
			app.tactic_offside = false
			app.tactic_counter = false
			app.tactic_men_behind = false
			app.tactic_roles = {-1, -1, -1, -1, -1}
			app.tactic_player_inst = {}
			for pt, pi in app.pct_tactics {
				if pt.filename == "442_default.pct" {app.selected_pct_idx = pi; break}
			}
			set_status(app, "Tactics reset to default 4-4-2.")
		case 4:
			set_status(app, "Select any formation below to load an original CM 01/02 .pct tactic.")
		case 5:
			set_status(app, fmt.tprintf("Saved current %s tactic to club profile.", season.formation_name(app.user_tactic.formation)))
		case:
			pct_i := dd_i - 7
			if pct_i >= 0 && pct_i < len(app.pct_tactics) {
				app.selected_pct_idx = pct_i
				fn := app.pct_tactics[pct_i].filename
				if strings.has_prefix(fn, "433") || strings.has_prefix(fn, "343") {app.user_tactic.formation = .F_433}
				else if strings.has_prefix(fn, "352") {app.user_tactic.formation = .F_352}
				else if strings.has_prefix(fn, "451") {app.user_tactic.formation = .F_451}
				else if strings.has_prefix(fn, "532") || strings.has_prefix(fn, "sweeper") {app.user_tactic.formation = .F_532}
				else {app.user_tactic.formation = .F_442}
				set_status(app, fmt.tprintf("Loaded original CM 01/02 tactic: %s", app.pct_tactics[pct_i].name))
			}
		}
	case .Tactics_View:
		if dd_i != 5 {
			app.tactics_view_mode = dd_i
		}
	case .Tactics_Edit:
		switch dd_i {
		case 0:
			open_team_instructions_modal(app)
		case 1:
			switch_view(app, .Penalty_Takers)
		case 2:
			app.custom_xi = season.select_matchday_squad(managed_world(app), app.mw.managed_team, app.user_tactic)
			prune_and_fill_available_xi(app, &app.custom_xi, 5)
			app.custom_xi_ready = true
			set_status(app, "Assistant picked strongest XI for current formation.")
		case 3:
			app.custom_xi.starter_n = 0
			app.custom_xi.bench_n = 0
			app.custom_xi_ready = true
			set_status(app, "Cleared squad selection.")
		}
	case:
	}
}

draw_tactics_view :: proc(app: ^App_State, cx, cw, tab_y, bot_bar_y: f32) {
	th := current_theme(&app.media)
	tw := managed_world(app)
	mt := tw.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	banner_r := rl.Rectangle{cx, 10, cw, 60}
	draw_cm_floating_banner(&app.media, banner_r, kit.bg, kit.fg, fmt.tprintf("%s Tactics", mt.name))

	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None || app.tactic_team_inst_open

	opt_y := tab_y
	tac_r := rl.Rectangle{cx, opt_y, 146, 24}
	view_r := rl.Rectangle{cx + 150, opt_y, 146, 24}
	lm_r := rl.Rectangle{cx + cw - 296, opt_y, 144, 24}
	ed_r := rl.Rectangle{cx + cw - 148, opt_y, 148, 24}

	if draw_cm_dropdown_btn(&app.media, tac_r, "Tactics") && !ui_blocked {
		tac_items := make([dynamic]string, 0, 44, context.temp_allocator)
		append(&tac_items, "Team Instructions", "Penalty Takers", "Set To Default", "---", "Load", "Save", "---")
		max_pct := min(40, len(app.pct_tactics))
		for i in 0..<max_pct {append(&tac_items, app.pct_tactics[i].name)}
		chk := app.selected_pct_idx >= 0 ? (7 + app.selected_pct_idx) : -1
		open_dropdown(&app.dropdown, .Tactics_Pct, tac_r, tac_items[:], chk)
	}
	tv_items := tactics_view_dropdown_items()
	if draw_cm_dropdown_btn(&app.media, view_r, "View") && !ui_blocked {
		open_dropdown(&app.dropdown, .Tactics_View, view_r, tv_items[:], app.tactics_view_mode)
	}
	if draw_cm_grey_btn(&app.media, lm_r, "Last Match", true, 13) && !ui_blocked {
		if app.last_match_report.valid {switch_view(app, .Match_Report)}
		else {switch_view(app, .No_Recent_Matches)}
	}
	if draw_cm_dropdown_btn(&app.media, ed_r, "Edit") && !ui_blocked {
		ed_items := [4]string{"Team Instructions...", "Penalty Takers...", "Auto Pick Best XI", "Clear Squad"}
		open_dropdown(&app.dropdown, .Tactics_Edit, ed_r, ed_items[:])
	}

	app.custom_xi_ready = true
	sq := &app.custom_xi
	body_y := opt_y + 30
	body_h := bot_bar_y - body_y - 8
	left_w := cw * 0.50 - 6
	hdr_h: f32 = 30
	rx_p := cx + left_w + 12
	rw_p := cw - left_w - 12
	px := i32(rx_p)
	py := i32(body_y + hdr_h + 2)
	pw := i32(rw_p)
	ph := i32(body_h - hdr_h - 2)
	pitch_r := rl.Rectangle{f32(px), f32(py), f32(pw), f32(ph)}

	// Compute pitch coordinates (using active ball_zone in With/Without Ball!)
	coords := formation_coords(app.user_tactic.formation)
	if app.tactics_tab > 0 && app.selected_pct_idx >= 0 && app.selected_pct_idx < len(app.pct_tactics) {
		pt := app.pct_tactics[app.selected_pct_idx]
		z := clamp(app.tactic_ball_zone, 0, 11)
		if app.tactics_tab == 1 {coords = pt.with_ball_zones[z]}
		else if app.tactics_tab == 2 {coords = pt.without_ball_zones[z]}
	}
	f_lbls := formation_slot_labels(app.user_tactic.formation)
	circle_pts: [11]rl.Vector2
	for s in 0..<11 {
		circle_pts[s] = {f32(px + 14) + coords[s][0] * f32(pw - 28), f32(py + 14) + coords[s][1] * f32(ph - 36)}
	}

	// Build unified left-panel list: Starters -> Bench -> (1 Empty Bench slot if XI full) -> Unselected First Team
	Tactics_Row_Kind :: enum {
		Starter,
		Bench,
		Empty_Bench,
		Unselected,
	}
	Tactics_Row :: struct {
		kind:      Tactics_Row_Kind,
		slot:      int,
		player_g:  int,
		available: bool,
		on_loan:   bool,
		on_intl:   bool,
	}
	max_subs_show := (app.pending.active && app.pending.kind == .Friendly) ? 9 : 5
	selected_in_tac := make(map[int]bool, 32, context.temp_allocator)
	rows := make([dynamic]Tactics_Row, 0, 48, context.temp_allocator)

	for s in 0..<sq.starter_n {
		g := sq.starters[s]
		if g < 0 || g >= len(tw.profiles) {continue}
		selected_in_tac[g] = true
		append(&rows, Tactics_Row{kind = .Starter, slot = s, player_g = g, available = true})
	}
	for b in 0..<sq.bench_n {
		g := sq.bench[b]
		if g < 0 || g >= len(tw.profiles) {continue}
		selected_in_tac[g] = true
		append(&rows, Tactics_Row{kind = .Bench, slot = b, player_g = g, available = true})
	}
	if sq.starter_n == 11 && sq.bench_n < max_subs_show {
		append(&rows, Tactics_Row{kind = .Empty_Bench, slot = sq.bench_n, player_g = -1, available = true})
	}

	unsel_idxs := make([dynamic]int, 0, 40, context.temp_allocator)
	for pr, g in tw.profiles {
		if pr.retired || pr.team_idx != app.mw.managed_team {continue}
		if pr.in_reserves || selected_in_tac[g] {continue}
		append(&unsel_idxs, g)
	}
	tac_pos_rank :: proc(pr: season.Player_Profile) -> int {
		if pr.gk >= 15 {return 0}
		if pr.defender >= 15 {return 1}
		if pr.midfielder >= 15 {return 2}
		return 3
	}
	for i := 1; i < len(unsel_idxs); i += 1 {
		key := unsel_idxs[i]
		kpr := tw.profiles[key]
		kr := tac_pos_rank(kpr)
		j := i - 1
		for j >= 0 {
			jpr := tw.profiles[unsel_idxs[j]]
			jr := tac_pos_rank(jpr)
			if jr > kr || (jr == kr && jpr.current_ability < kpr.current_ability) {
				unsel_idxs[j + 1] = unsel_idxs[j]
				j -= 1
			} else {break}
		}
		unsel_idxs[j + 1] = key
	}
	for g in unsel_idxs {
		pr := tw.profiles[g]
		ps := tw.players[g]
		_, on_loan := season.is_player_on_loan_out(&app.player_setup, pr.staff_id)
		_, on_intl := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id)
		avail := ps.injury_idx < 0 && !on_loan && !on_intl
		append(&rows, Tactics_Row{kind = .Unselected, slot = -1, player_g = g, available = avail, on_loan = on_loan, on_intl = on_intl})
	}

	rl.DrawRectangle(i32(cx), i32(body_y), i32(left_w), i32(hdr_h), rl.Color{74, 78, 84, 185})
	ui_text_center(&app.media, season.formation_name(app.user_tactic.formation), cx + left_w * 0.5, body_y + 5, 18, th.text_yellow, .Bold, true)
	rl.DrawRectangle(i32(cx), i32(body_y + hdr_h + 2), i32(left_w), i32(body_h - hdr_h - 2), th.panel_bg)

	inst_idx := tactics_inst_idx_from_view(app.tactics_view_mode)
	sub_hdr_h: f32 = inst_idx >= 0 ? 20 : 0
	if inst_idx >= 0 {
		rl.DrawRectangle(i32(cx), i32(body_y + hdr_h + 2), i32(left_w), i32(sub_hdr_h), rl.Color{46, 52, 60, 220})
		ui_text_right(&app.media, tactics_inst_col_name(inst_idx), cx + left_w - 28, body_y + hdr_h + 4, 12, rl.WHITE, .Narrow_Bold, true)
	}

	row_t: f32 = 23
	list_y0 := body_y + hdr_h + 6 + sub_hdr_h
	list_h := body_h - hdr_h - 10 - sub_hdr_h
	vis_rows := max(1, int(list_h / row_t))
	need_sb := len(rows) > vis_rows
	list_right_x := need_sb ? (cx + left_w - 24) : (cx + left_w - 6)
	row_w := list_right_x - (cx + 6)
	if need_sb {
		draw_cm_scrollbar(&app.media, cx + left_w - 22, body_y + hdr_h + 4 + sub_hdr_h, body_h - hdr_h - 8 - sub_hdr_h, &app.list_scroll, len(rows), vis_rows, ui_blocked)
	} else {
		app.list_scroll = 0
	}
	mp := rl.GetMousePosition()
	if need_sb && !ui_blocked && rl.CheckCollisionPointRec(mp, {cx, body_y + hdr_h + 2, left_w, body_h - hdr_h - 2}) {
		wheel := rl.GetMouseWheelMove()
		if wheel != 0 {
			app.list_scroll = clamp(app.list_scroll - int(wheel * 2), 0, max(0, len(rows) - vis_rows))
		}
	}
	tac_off := clamp(app.list_scroll, 0, max(0, len(rows) - vis_rows))
	shown_rows := min(vis_rows, len(rows) - tac_off)

	is_dragging := !ui_blocked && app.tactic_drag_slot >= 0 && rl.IsMouseButtonDown(.LEFT) &&
		(abs(mp.x - app.tactic_drag_start.x) > 4 || abs(mp.y - app.tactic_drag_start.y) > 4)
	if app.tactic_drag_slot >= 0 && rl.IsMouseButtonReleased(.LEFT) {
		dragged_dist := abs(mp.x - app.tactic_drag_start.x) > 4 || abs(mp.y - app.tactic_drag_start.y) > 4
		if dragged_dist && !ui_blocked {
			src := app.tactic_drag_slot
			src_g := app.tactic_drag_player_g
			handled := false

			for i in 0..<shown_rows {
				ry := list_y0 + f32(i) * row_t
				rr := rl.Rectangle{cx + 6, ry, row_w, row_t - 1}
				if !rl.CheckCollisionPointRec(mp, rr) {continue}
				dst := rows[tac_off + i]
				switch dst.kind {
				case .Starter:
					if src < 11 {
						if src != dst.slot {sq.starters[src], sq.starters[dst.slot] = sq.starters[dst.slot], sq.starters[src]}
					} else if src < 20 {
						bi := src - 11
						if bi < sq.bench_n {sq.bench[bi], sq.starters[dst.slot] = sq.starters[dst.slot], sq.bench[bi]}
					} else if src == 20 && src_g >= 0 {
						sq.starters[dst.slot] = src_g
					}
				case .Bench:
					if src < 11 {
						sq.starters[src], sq.bench[dst.slot] = sq.bench[dst.slot], sq.starters[src]
					} else if src < 20 {
						bi := src - 11
						if bi < sq.bench_n && bi != dst.slot {sq.bench[bi], sq.bench[dst.slot] = sq.bench[dst.slot], sq.bench[bi]}
					} else if src == 20 && src_g >= 0 {
						sq.bench[dst.slot] = src_g
					}
				case .Empty_Bench:
					if src == 20 && src_g >= 0 && sq.bench_n < max_subs_show {
						sq.bench[sq.bench_n] = src_g
						sq.bench_n += 1
					}
				case .Unselected:
					if dst.available {
						if src < 11 {
							sq.starters[src] = dst.player_g
						} else if src < 20 {
							bi := src - 11
							if bi < sq.bench_n {sq.bench[bi] = dst.player_g}
						}
					}
				}
				handled = true
				break
			}

			if !handled {
				best_c := -1
				best_d2: f32 = 26 * 26
				for s in 0..<11 {
					dx := mp.x - circle_pts[s].x
					dy := mp.y - circle_pts[s].y
					d2 := dx*dx + dy*dy
					if d2 <= best_d2 {
						best_d2 = d2
						best_c = s
					}
				}
				if best_c >= 0 {
					if best_c < sq.starter_n {
						if src < 11 {
							if src != best_c {sq.starters[src], sq.starters[best_c] = sq.starters[best_c], sq.starters[src]}
						} else if src < 20 {
							bi := src - 11
							if bi < sq.bench_n {sq.bench[bi], sq.starters[best_c] = sq.starters[best_c], sq.bench[bi]}
						} else if src == 20 && src_g >= 0 {
							sq.starters[best_c] = src_g
						}
					} else if sq.starter_n < 11 {
						if src == 20 && src_g >= 0 {
							sq.starters[sq.starter_n] = src_g
							sq.starter_n += 1
						} else if src >= 11 && src < 20 {
							bi := src - 11
							if bi < sq.bench_n {
								sq.starters[sq.starter_n] = sq.bench[bi]
								sq.starter_n += 1
								for k := bi; k + 1 < sq.bench_n; k += 1 {sq.bench[k] = sq.bench[k + 1]}
								sq.bench_n -= 1
							}
						}
					}
					handled = true
				}
			}

			if !handled && sq.starter_n < 11 && rl.CheckCollisionPointRec(mp, pitch_r) {
				if src == 20 && src_g >= 0 {
					sq.starters[sq.starter_n] = src_g
					sq.starter_n += 1
				} else if src >= 11 && src < 20 {
					bi := src - 11
					if bi < sq.bench_n {
						sq.starters[sq.starter_n] = sq.bench[bi]
						sq.starter_n += 1
						for k := bi; k + 1 < sq.bench_n; k += 1 {sq.bench[k] = sq.bench[k + 1]}
						sq.bench_n -= 1
					}
				}
			}
		}
		app.tactic_drag_slot = -1
		app.tactic_drag_player_g = -1
		is_dragging = false
	}

	stat_right_x := list_right_x - 4
	for i in 0..<shown_rows {
		row := rows[tac_off + i]
		ry := list_y0 + f32(i) * row_t
		rr := rl.Rectangle{cx + 6, ry, row_w, row_t - 1}
		hov := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)

		is_src := is_dragging && (
			(row.kind == .Starter && app.tactic_drag_slot == row.slot) ||
			(row.kind == .Bench && app.tactic_drag_slot == 11 + row.slot) ||
			(row.kind == .Unselected && app.tactic_drag_slot == 20 && app.tactic_drag_player_g == row.player_g))
		valid_drop := is_dragging && !is_src && hov && (
			row.kind == .Starter ||
			row.kind == .Bench ||
			(row.kind == .Empty_Bench && app.tactic_drag_slot == 20) ||
			(row.kind == .Unselected && row.available && app.tactic_drag_slot < 20))

		if is_src {
			rl.DrawRectangleRec(rr, th.cm_crimson)
		} else if valid_drop {
			rl.DrawRectangleRec(rr, rl.Color{0, 128, 48, 200})
			rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)
		} else if hov && row.kind != .Empty_Bench {
			rl.DrawRectangleRec(rr, th.row_hover)
		}

		// Right-hand cell click for individual instructions (when inst_idx >= 0 on a starter)
		inst_cell_r := rl.Rectangle{stat_right_x - 86, ry, 86, row_t - 1}
		clicked_inst := false
		if inst_idx >= 0 && row.kind == .Starter && !ui_blocked && !is_dragging && rl.CheckCollisionPointRec(mp, inst_cell_r) && rl.IsMouseButtonPressed(.LEFT) {
			app.tactic_player_inst[row.slot][inst_idx] = tactics_inst_cycle(inst_idx, app.tactic_player_inst[row.slot][inst_idx])
			clicked_inst = true
		}

		if hov && !clicked_inst && rl.IsMouseButtonPressed(.LEFT) {
			switch row.kind {
			case .Starter:
				app.tactic_drag_slot = row.slot
				app.tactic_drag_player_g = -1
				app.tactic_drag_start = mp
			case .Bench:
				app.tactic_drag_slot = 11 + row.slot
				app.tactic_drag_player_g = -1
				app.tactic_drag_start = mp
			case .Unselected:
				if row.available {
					app.tactic_drag_slot = 20
					app.tactic_drag_player_g = row.player_g
					app.tactic_drag_start = mp
				}
			case .Empty_Bench:
			}
		}

		switch row.kind {
		case .Starter:
			pr := tw.profiles[row.player_g]
			ps := tw.players[row.player_g]
			sh_num := player_shirt_num(app, pr.staff_id, row.slot + 1)
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, row_t - 2}, fmt.tprintf("%d", sh_num))
			ui_text(&app.media, player_name(app, pr.staff_id), cx + 48, ry + 2, 13, is_src ? th.text_yellow : th.text_white, .Narrow_Bold, true)
			cap_r := rl.Rectangle{stat_right_x - 118, ry + 2, 34, row_t - 4}
			if row.slot == app.captain_slot {
				ui_text(&app.media, "capt", cap_r.x, ry + 3, 12, th.text_yellow, .Narrow_Bold)
			} else if hov && !is_dragging {
				ui_text(&app.media, "set C", cap_r.x, ry + 3, 11, th.text_muted, .Narrow)
			}
			if !ui_blocked && rl.CheckCollisionPointRec(mp, cap_r) && rl.IsMouseButtonPressed(.RIGHT) {
				app.captain_slot = row.slot
			}
			if inst_idx >= 0 {
				v := app.tactic_player_inst[row.slot][inst_idx]
				ui_text_right(&app.media, tactics_inst_value_str(inst_idx, v), stat_right_x, ry + 2, 12, v == 0 ? th.text_muted : th.text_yellow, .Narrow_Bold)
			} else {
				switch app.tactics_view_mode {
				case 0: ui_text_right(&app.media, player_pos_str(app, pr), stat_right_x, ry + 2, 12, th.text_yellow, .Narrow_Bold)
				case 1: ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), stat_right_x, ry + 2, 13, rl.Color{136, 240, 168, 255})
				case 2: ui_text_right(&app.media, fmt.tprintf("%d", pr.goals), stat_right_x, ry + 2, 13, th.text_yellow, .Bold)
				case 3: ui_text_right(&app.media, pr.appearances > 0 ? fmt.tprintf("%.1f", f32(pr.current_ability)/24.0) : "-", stat_right_x, ry + 2, 12, th.text_cyan, .Narrow_Bold)
				case 4: ui_text_right(&app.media, pr.appearances > 0 ? fmt.tprintf("%.2f", 6.5 + f32(pr.current_ability)/120.0) : "-", stat_right_x, ry + 2, 12, th.text_cyan, .Bold)
				}
			}
		case .Bench:
			pr := tw.profiles[row.player_g]
			ps := tw.players[row.player_g]
			sh_num := player_shirt_num(app, pr.staff_id, 12 + row.slot)
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, row_t - 2}, fmt.tprintf("%d", sh_num), th.text_white)
			ui_text(&app.media, player_name(app, pr.staff_id), cx + 48, ry + 2, 13, is_src ? th.text_yellow : rl.Color{205, 212, 224, 255}, .Narrow_Bold, true)
			if inst_idx >= 0 {
				ui_text_right(&app.media, "Team", stat_right_x, ry + 2, 12, th.text_muted, .Narrow)
			} else {
				switch app.tactics_view_mode {
				case 0: ui_text_right(&app.media, player_pos_str(app, pr), stat_right_x, ry + 2, 12, th.text_yellow, .Narrow_Bold)
				case 1: ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), stat_right_x, ry + 2, 13, rl.Color{136, 240, 168, 255})
				case 2: ui_text_right(&app.media, fmt.tprintf("%d", pr.goals), stat_right_x, ry + 2, 13, th.text_yellow, .Bold)
				case 3, 4: ui_text_right(&app.media, "-", stat_right_x, ry + 2, 12, th.text_muted, .Narrow_Bold)
				}
			}
		case .Empty_Bench:
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, row_t - 2}, fmt.tprintf("SB%d", row.slot + 1), th.text_muted)
			ui_text(&app.media, "Drag player here for Sub", cx + 48, ry + 3, 12, th.text_muted, .Narrow)
		case .Unselected:
			pr := tw.profiles[row.player_g]
			ps := tw.players[row.player_g]
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, row_t - 2}, "", th.text_muted)
			nm_x := cx + 48
			if ps.injury_idx >= 0 {
				draw_bevel_rect({cx + 46, ry + 2, 26, row_t - 5}, rl.Color{198, 24, 24, 255}, rl.Color{255, 110, 110, 255}, rl.Color{90, 0, 0, 255})
				ui_text_center(&app.media, "Inj", cx + 59, ry + 4, 10, rl.WHITE, .Narrow_Bold)
				nm_x = cx + 76
			} else if row.on_loan {
				draw_bevel_rect({cx + 46, ry + 2, 26, row_t - 5}, rl.Color{16, 138, 178, 255}, rl.Color{110, 224, 255, 255}, rl.Color{0, 62, 86, 255})
				ui_text_center(&app.media, "Loa", cx + 59, ry + 4, 10, rl.WHITE, .Narrow_Bold)
				nm_x = cx + 76
			} else if row.on_intl {
				draw_bevel_rect({cx + 46, ry + 2, 26, row_t - 5}, rl.Color{24, 68, 188, 255}, rl.Color{110, 168, 255, 255}, rl.Color{8, 24, 92, 255})
				ui_text_center(&app.media, "Int", cx + 59, ry + 4, 10, rl.WHITE, .Narrow_Bold)
				nm_x = cx + 76
			}
			nm_col := !row.available ? rl.Color{132, 138, 150, 255} : (is_src ? th.text_yellow : th.text_muted)
			ui_text(&app.media, player_name(app, pr.staff_id), nm_x, ry + 2, 13, nm_col, .Narrow_Bold, true)
			if inst_idx < 0 {
				switch app.tactics_view_mode {
				case 0: ui_text_right(&app.media, player_pos_str(app, pr), stat_right_x, ry + 2, 12, th.text_yellow, .Narrow_Bold)
				case 1: ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), stat_right_x, ry + 2, 13, rl.Color{136, 240, 168, 255})
				case 2: ui_text_right(&app.media, fmt.tprintf("%d", pr.goals), stat_right_x, ry + 2, 13, th.text_yellow, .Bold)
				case 3, 4: ui_text_right(&app.media, "-", stat_right_x, ry + 2, 12, th.text_muted, .Narrow_Bold)
				}
			}
		}
	}

	// Right half: 3 purple tabs (Overview | With Ball | Without Ball)
	pt3 := (rw_p - 4) / 3
	t_tab_names := [3]string{"Overview", "With Ball", "Without Ball"}
	for tn, ti in t_tab_names {
		if draw_cm_purple_tab(&app.media, {rx_p + f32(ti)*(pt3 + 2), body_y, pt3, hdr_h}, tn, app.tactics_tab == ti) && !ui_blocked {
			app.tactics_tab = ti
		}
	}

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

	// In With Ball / Without Ball: interactive 3x4 ball-zone grid with authentic yellow dashed zone box!
	if app.tactics_tab > 0 {
		zw := f32(pw - 16) / 3.0
		zh := f32(ph - 16) / 4.0
		for z in 0..<12 {
			zcol := z % 3
			zrow := 3 - (z / 3) // cell 0..2 = own defense (bottom), 9..11 = attack (top)
			zr := rl.Rectangle{f32(px + 8) + f32(zcol)*zw, f32(py + 8) + f32(zrow)*zh, zw, zh}
			if z == app.tactic_ball_zone {
				rl.DrawRectangleRec(zr, rl.Color{255, 255, 0, 22})
				draw_dashed_rect(zr, th.text_yellow)
			} else if !ui_blocked && !is_dragging && rl.CheckCollisionPointRec(mp, zr) {
				rl.DrawRectangleRec(zr, rl.Color{255, 255, 255, 14})
				if rl.IsMouseButtonPressed(.LEFT) {
					// Only switch zone if not clicking a player circle
					on_circle := false
					for s in 0..<sq.starter_n {
						dx := mp.x - circle_pts[s].x
						dy := mp.y - circle_pts[s].y
						if dx*dx + dy*dy <= 18*18 {on_circle = true; break}
					}
					if !on_circle {app.tactic_ball_zone = z}
				}
			}
		}
	}

	for s in 0..<11 {
		sx := circle_pts[s].x
		sy := circle_pts[s].y
		dx := mp.x - sx
		dy := mp.y - sy
		hov_c := !ui_blocked && (dx*dx + dy*dy) <= 22*22
		is_src_c := is_dragging && app.tactic_drag_slot == s
		can_drop_c := is_dragging && !is_src_c && hov_c && (s < sq.starter_n || sq.starter_n < 11)

		if hov_c && s < sq.starter_n && rl.IsMouseButtonPressed(.LEFT) {
			app.tactic_drag_slot = s
			app.tactic_drag_player_g = -1
			app.tactic_drag_start = mp
		}

		if can_drop_c {
			rl.DrawCircle(i32(sx), i32(sy), 18, rl.Color{0, 180, 64, 170})
			rl.DrawCircleLines(i32(sx), i32(sy), 18, th.text_yellow)
		} else if is_src_c {
			rl.DrawCircle(i32(sx), i32(sy), 17, rl.Color{198, 24, 24, 170})
			rl.DrawCircleLines(i32(sx), i32(sy), 17, th.text_yellow)
		}

		c_fill := s == 0 ? rl.Color{0, 148, 0, 255} : kit.bg
		c_ring := s == 0 ? rl.BLACK : kit.fg
		sh_num := s + 1
		if s < sq.starter_n && sq.starters[s] >= 0 && sq.starters[s] < len(tw.profiles) {
			sh_num = player_shirt_num(app, tw.profiles[sq.starters[s]].staff_id, s + 1)
		}
		rl.DrawCircle(i32(sx), i32(sy), 13, c_fill)
		rl.DrawCircleLines(i32(sx), i32(sy), 13, c_ring)
		ui_text_center(&app.media, fmt.tprintf("%d", sh_num), sx, sy - 6, 12, c_ring, .Narrow_Bold, false)
		if s < sq.starter_n {
			g_pl := sq.starters[s]
			if g_pl >= 0 && g_pl < len(tw.profiles) {
				ui_text_center(&app.media, player_surname(app, tw.profiles[g_pl].staff_id), sx, sy + 14, 11, th.text_yellow, .Narrow_Bold, true)
			}
		} else {
			ui_text_center(&app.media, f_lbls[s], sx, sy + 14, 10, rl.Color{190, 224, 190, 220}, .Narrow_Bold, true)
		}
	}

	// Floating drag ghost pill rendered LAST above both list and pitch
	if is_dragging {
		drag_g := -1
		if app.tactic_drag_slot >= 0 && app.tactic_drag_slot < sq.starter_n {
			drag_g = sq.starters[app.tactic_drag_slot]
		} else if app.tactic_drag_slot >= 11 && app.tactic_drag_slot - 11 < sq.bench_n {
			drag_g = sq.bench[app.tactic_drag_slot - 11]
		} else if app.tactic_drag_slot == 20 {
			drag_g = app.tactic_drag_player_g
		}
		if drag_g >= 0 && drag_g < len(tw.profiles) {
			dp := tw.profiles[drag_g]
			lbl := fmt.tprintf("%s (%s)", player_name(app, dp.staff_id), player_pos_str(app, dp))
			gw := max(f32(150), ui_measure(&app.media, lbl, 13, .Narrow_Bold) + 20)
			gr := rl.Rectangle{mp.x + 12, mp.y - 12, gw, 24}
			draw_bevel_rect(gr, rl.Color{0, 0, 148, 240}, th.text_yellow, rl.BLACK)
			ui_text(&app.media, lbl, gr.x + 10, gr.y + 4, 13, th.text_yellow, .Narrow_Bold, true)
		}
	}
}

// =========================================================================
// Authentic CrossOver "<Club> Penalty Takers" screen (1..25 top, 26..50 bottom)
// =========================================================================

draw_penalty_takers_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	tw := managed_world(app)
	mt := tw.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, fmt.tprintf("%s Penalty Takers", mt.name))

	t5 := (cw - 12) / 5
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad", true) && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "Transfers") && !app.confirm_quit {switch_view(app, .Club_Transfers)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Next Match") && !app.confirm_quit {switch_view(app, .Next_Match)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, "Finances & Info") && !app.confirm_quit {switch_view(app, .Finances)}

	tb_y := tab_y + tab_h + 4
	if draw_cm_grey_btn(&app.media, {cx, tb_y, 128, 22}, "Back to Tactics", true, 12) && !app.confirm_quit {
		switch_view(app, .Tactics)
	}
	if draw_cm_grey_btn(&app.media, {cx + cw - 242, tb_y, 118, 22}, "Clear Order", true, 12) && !app.confirm_quit {
		app.penalty_takers_n = 0
	}
	if draw_cm_grey_btn(&app.media, {cx + cw - 120, tb_y, 120, 22}, "Auto Pick", true, 12) && !app.confirm_quit {
		app.penalty_takers_n = 0
		for s in 0..<app.custom_xi.starter_n {
			g := app.custom_xi.starters[s]
			if g >= 0 && g < len(tw.profiles) && app.penalty_takers_n < 50 {
				app.penalty_takers[app.penalty_takers_n] = tw.profiles[g].staff_id
				app.penalty_takers_n += 1
			}
		}
	}

	hdr_y := tb_y + 26
	ui_text_center(&app.media, "Position(s) - Click blue box to assign penalty order", cx + cw * 0.5, hdr_y, 15, th.text_yellow, .Bold, true)

	// Top purple-crimson strip 1..25
	strip1_y := hdr_y + 22
	sw25 := cw / 25.0
	for n in 0..<25 {
		filled := n < app.penalty_takers_n
		bg := filled ? rl.Color{148, 24, 96, 245} : rl.Color{74, 18, 78, 220}
		draw_bevel_rect({cx + f32(n)*sw25, strip1_y, sw25 - 1, 20}, bg, rl.Color{180, 96, 170, 230}, rl.Color{32, 0, 36, 240})
		ui_text_center(&app.media, fmt.tprintf("%d", n + 1), cx + f32(n)*sw25 + sw25 * 0.5, strip1_y + 3, 10, filled ? th.text_yellow : rl.WHITE, .Narrow_Bold)
	}

	// Bottom purple-crimson strip 26..50
	strip2_y := bot_tab_y - 26
	for n in 0..<25 {
		ord := 25 + n
		filled := ord < app.penalty_takers_n
		bg := filled ? rl.Color{148, 24, 96, 245} : rl.Color{74, 18, 78, 220}
		draw_bevel_rect({cx + f32(n)*sw25, strip2_y, sw25 - 1, 20}, bg, rl.Color{180, 96, 170, 230}, rl.Color{32, 0, 36, 240})
		ui_text_center(&app.media, fmt.tprintf("%d", ord + 1), cx + f32(n)*sw25 + sw25 * 0.5, strip2_y + 3, 10, filled ? th.text_yellow : rl.WHITE, .Narrow_Bold)
	}

	// 2-column squad panel
	sp_y := strip1_y + 24
	sp_h := strip2_y - sp_y - 4
	rl.DrawRectangle(i32(cx), i32(sp_y), i32(cw), i32(sp_h), th.panel_bg)

	order_map := make(map[i32]int, 50, context.temp_allocator)
	for i in 0..<app.penalty_takers_n {order_map[app.penalty_takers[i]] = i + 1}

	sq_list := make([dynamic]int, 0, 48, context.temp_allocator)
	for pr, g in tw.profiles {
		if !pr.retired && pr.team_idx == app.mw.managed_team {append(&sq_list, g)}
	}
	col_w2 := (cw - 36) * 0.5
	max_rows_col := max(8, int((sp_h - 12) / 24))
	vis_total := max_rows_col * 2
	draw_cm_scrollbar(&app.media, cx + cw - 22, sp_y + 4, sp_h - 8, &app.list_scroll, len(sq_list), vis_total, app.confirm_quit)
	off := clamp(app.list_scroll, 0, max(0, len(sq_list) - vis_total))
	shown := min(vis_total, len(sq_list) - off)
	rows_per_col := max(1, min(max_rows_col, (shown + 1) / 2))
	row_step := min(f32(25), (sp_h - 12) / f32(rows_per_col))
	mp := rl.GetMousePosition()

	for i in 0..<shown {
		g := sq_list[off + i]
		pr := tw.profiles[g]
		ps := tw.players[g]
		ci := i / rows_per_col
		ri := i % rows_per_col
		rx := cx + 6 + f32(ci) * (col_w2 + 8)
		ry := sp_y + 6 + f32(ri) * row_step
		pick_r := rl.Rectangle{rx, ry + 1, 36, 20}
		ord := order_map[pr.staff_id]
		lbl := ord > 0 ? fmt.tprintf("%d", ord) : ""
		draw_cm_blue_badge(&app.media, pick_r, lbl, ord > 0 ? th.text_yellow : th.text_muted)
		if !app.confirm_quit && rl.CheckCollisionPointRec(mp, pick_r) && rl.IsMouseButtonPressed(.LEFT) {
			if ord > 0 {
				// Remove from order
				for k := ord - 1; k + 1 < app.penalty_takers_n; k += 1 {
					app.penalty_takers[k] = app.penalty_takers[k + 1]
				}
				app.penalty_takers_n -= 1
			} else if app.penalty_takers_n < 50 {
				app.penalty_takers[app.penalty_takers_n] = pr.staff_id
				app.penalty_takers_n += 1
			}
		}
		nm_x := rx + 42
		if ps.injury_idx >= 0 {
			draw_bevel_rect({rx + 40, ry + 2, 26, 18}, rl.Color{198, 24, 24, 255}, rl.Color{255, 110, 110, 255}, rl.Color{90, 0, 0, 255})
			ui_text_center(&app.media, "Inj", rx + 53, ry + 4, 10, rl.WHITE, .Narrow_Bold)
			nm_x = rx + 70
		}
		ui_text(&app.media, player_name(app, pr.staff_id), nm_x, ry + 2, 13, rl.WHITE, .Narrow_Bold, true)
		ui_text_right(&app.media, player_pos_str(app, pr), rx + col_w2 - 6, ry + 2, 12, th.text_yellow, .Narrow_Bold)
	}

	// Bottom 5 club tabs
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Tactics >") && !app.confirm_quit {switch_view(app, .Tactics)}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Training >") && !app.confirm_quit {switch_view(app, .Training)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "Last Match >") && !app.confirm_quit {
		if app.last_match_report.valid {switch_view(app, .Match_Report)} else {switch_view(app, .No_Recent_Matches)}
	}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, tw.competition_name) && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "History >") && !app.confirm_quit {switch_view(app, .Club_History)}
}
