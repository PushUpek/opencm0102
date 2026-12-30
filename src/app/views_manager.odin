package main

import "core:fmt"
import "core:slice"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import vfs "../platform/vfs"
import season "../sim/season"

// Authentic CM 01/02 Manager Menu subviews (1:1 against CrossOver screenshots):
//   - Confirm_Action:      Please Confirm (Control Reserve Team, Resign from Club, Retire)
//   - Board_Confidence:    Board Confidence + Board Request / FA Request buttons
//   - Board_Request:       Meet with Board (5 authentic board requests)
//   - FA_Request:          Meet with the Football Association (2 authentic FA requests)
//   - Manager_History:     <Manager> (<ShortClub>) History (Achievements + Manager Stats + Action)
//   - Manager_Stats:       Reputation in <Nation> ranking table with pagination
//   - Job_Information:     Available / Insecure club & international positions
//   - Transfers_History:   Monthly global/nation transfer log (< Month Year >)
//   - Compare_Players:     Can not compare players notice OR side-by-side 2-player comparison
//   - Go_On_Holiday:       Dedicated holiday duration & assistant instructions screen

Confirm_Action_Kind :: enum {
	None,
	Control_Reserves,
	Resign_Club,
	Resign_Nation,
	Retire_Manager,
}

Compare_Slot :: struct {
	valid:    bool,
	div_idx:  int,
	player_g: int,
	staff_id: i32,
}

Manager_Rank_Row :: struct {
	name:       string,
	club_name:  string,
	nation_id:  i32,
	rep_score:  int,
	is_human:   bool,
	div_idx:    int,
	team_idx:   int,
}

Staff_Search_Row :: struct {
	staff_idx: int,
	staff_id:  i32,
	name:      string,
	club_name: string,
	role:      string,
	age:       int,
}

@(private="file")
club_short_name :: proc(app: ^App_State, club_id: i32, fallback: string) -> string {
	det := lookup_club_detail(&app.database, club_id)
	return len(det.short_name) > 0 ? det.short_name : fallback
}

@(private="file")
draw_purple_badge :: proc(ms: ^Media_State, r: rl.Rectangle, text: string, txt_col := rl.WHITE) {
	draw_bevel_rect(r, rl.Color{92, 0, 88, 240}, rl.Color{164, 62, 160, 255}, rl.Color{40, 0, 40, 255})
	ui_text_center(ms, text, r.x + r.width * 0.5, r.y + (r.height - 13) * 0.5, 13, txt_col, .Narrow_Bold, true)
}

@(private="file")
reputation_tier_label :: proc(rep: int) -> string {
	if rep >= 8800 {return "World Class"}
	if rep >= 7600 {return "Superb"}
	if rep >= 6400 {return "Good"}
	if rep >= 5000 {return "Fair"}
	if rep >= 3500 {return "Average"}
	if rep >= 2000 {return "Poor"}
	return "Unproven"
}

@(private="file")
month_name_full :: proc(m: int) -> string {
	names := [12]string{
		"January", "February", "March", "April", "May", "June",
		"July", "August", "September", "October", "November", "December",
	}
	if m < 1 || m > 12 {return "July"}
	return names[m - 1]
}

staff_job_role_name :: proc(job_code: u8) -> string {
	switch job_code {
	case 1: return "Chairman"
	case 2: return "Managing Dir."
	case 3: return "General Mgr"
	case 4: return "Dir. Football"
	case 5: return "Manager"
	case 6: return "Asst. Manager"
	case 7: return "Coach"
	case 8: return "Scout"
	case 9: return "Physio"
	case 11: return "Player/Mgr"
	case 12: return "Player/Asst"
	case 13: return "Player/Coach"
	}
	return "Staff"
}

// Helper: draw CM 01/02 pagination widget  [<<][<] Pg X/Y [>][>>]
draw_cm_pager :: proc(ms: ^Media_State, rx_right, y: f32, page: ^int, total_pages: int, blocked: bool) {
	tp := max(1, total_pages)
	page^ = clamp(page^, 0, tp - 1)
	bw: f32 = 22
	bh: f32 = 22
	mid_w: f32 = 66
	x0 := rx_right - (bw * 4 + mid_w + 8)

	b_first := rl.Rectangle{x0, y, bw, bh}
	b_prev  := rl.Rectangle{x0 + bw + 2, y, bw, bh}
	mid_r   := rl.Rectangle{x0 + (bw + 2) * 2, y, mid_w, bh}
	b_next  := rl.Rectangle{mid_r.x + mid_w + 2, y, bw, bh}
	b_last  := rl.Rectangle{b_next.x + bw + 2, y, bw, bh}

	draw_pg_btn :: proc(ms: ^Media_State, r: rl.Rectangle, lbl: string, enabled, blocked: bool) -> bool {
		hov := enabled && !blocked && rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
		bg := enabled ? (hov ? rl.Color{0, 48, 200, 250} : rl.Color{0, 0, 148, 245}) : rl.Color{24, 30, 68, 210}
		draw_bevel_rect(r, bg, rl.Color{96, 130, 240, 255}, rl.Color{0, 0, 48, 255})
		ui_text_center(ms, lbl, r.x + r.width * 0.5, r.y + 4, 12, enabled ? rl.WHITE : rl.Color{110, 120, 150, 255}, .Narrow_Bold, true)
		return hov && rl.IsMouseButtonPressed(.LEFT)
	}

	if draw_pg_btn(ms, b_first, "<<", page^ > 0, blocked) {page^ = 0}
	if draw_pg_btn(ms, b_prev,  "<",  page^ > 0, blocked) {page^ = max(0, page^ - 1)}
	rl.DrawRectangleRec(mid_r, rl.Color{12, 16, 22, 200})
	ui_text_center(ms, fmt.tprintf("Pg %d/%d", page^ + 1, tp), mid_r.x + mid_w * 0.5, mid_r.y + 4, 13, rl.Color{255, 242, 0, 255}, .Narrow_Bold, true)
	if draw_pg_btn(ms, b_next,  ">",  page^ + 1 < tp, blocked) {page^ = min(tp - 1, page^ + 1)}
	if draw_pg_btn(ms, b_last,  ">>", page^ + 1 < tp, blocked) {page^ = tp - 1}
}

// =========================================================================
// 1. Please Confirm (Control Reserve Team, Resign from Club, Retire)
// =========================================================================

draw_confirm_action_view :: proc(app: ^App_State, cx, cw, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	short_club := club_short_name(app, mt.club_id, mt.name)

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, manager_full_name(app))
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 44}, "Please Confirm")

	py: f32 = 132
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	prompt := ""
	switch app.confirm_kind {
	case .Control_Reserves:
		if app.mw.board.control_reserves {
			prompt = fmt.tprintf("Allow your assistant manager to control the %s reserve team ?", short_club)
		} else {
			prompt = fmt.tprintf("Control the %s reserve team ?", short_club)
		}
	case .Resign_Club:
		prompt = fmt.tprintf("Are you sure you wish to resign as manager of %s ?", mt.name)
	case .Resign_Nation:
		prompt = fmt.tprintf("Are you sure you wish to resign as manager of %s ?", app.mw.board.intl_nation_name)
	case .Retire_Manager:
		prompt = "Are you sure you wish to retire from football management ?"
	case .None:
		prompt = "Confirm action ?"
	}
	ui_text_center(&app.media, prompt, cx + cw * 0.5, py + ph * 0.44, 19, rl.WHITE, .Bold, true)

	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "No", true) && modal_ok {
		ret := app.confirm_return_view != .Confirm_Action ? app.confirm_return_view : .Squad
		app.confirm_kind = .None
		switch_view(app, ret, false)
	}
	if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Yes", true) && modal_ok {
		kind := app.confirm_kind
		app.confirm_kind = .None
		switch kind {
		case .Control_Reserves:
			app.mw.board.control_reserves = !app.mw.board.control_reserves
			if app.mw.board.control_reserves {
				set_status(app, fmt.tprintf("You are now in control of the %s reserve team.", short_club))
			} else {
				set_status(app, fmt.tprintf("Assistant manager now controls the %s reserve team.", short_club))
			}
			ret := app.confirm_return_view != .Confirm_Action ? app.confirm_return_view : .Squad
			switch_view(app, ret, false)
		case .Resign_Club:
			season.resign_from_current_club(&app.mw)
			set_status(app, fmt.tprintf("Resigned from %s. Visit Job Information to apply for a new club.", mt.name))
			switch_view(app, .Inbox)
		case .Resign_Nation:
			nname := app.mw.board.intl_nation_name
			season.resign_from_international_job(&app.mw)
			set_status(app, fmt.tprintf("Resigned as manager of %s.", nname))
			switch_view(app, .Inbox)
		case .Retire_Manager:
			season.retire_manager(&app.mw)
			set_status(app, "You have retired from football management.")
			switch_view(app, .Manager_History)
		case .None:
			switch_view(app, .Inbox)
		}
	}
	_ = th
}

// =========================================================================
// 2. Board Confidence (dedicated screen) + Meet with Board + FA Request
// =========================================================================

draw_board_confidence_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	b := &app.mw.board

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, mt.name)
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 44}, "Board Confidence")

	// Exact CrossOver 04_board_confidence.png: [Board Request] [FA Request] grey buttons
	btn_y: f32 = 128
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	if draw_cm_grey_btn(&app.media, {cx + 10, btn_y, 148, 26}, "Board Request", !app.has_live_match, 13) && modal_ok && !app.has_live_match {
		app.board_req_sel = -1
		switch_view(app, .Board_Request)
		return
	}
	if draw_cm_grey_btn(&app.media, {cx + 164, btn_y, 148, 26}, "FA Request", !app.has_live_match, 13) && modal_ok && !app.has_live_match {
		app.fa_req_sel = -1
		switch_view(app, .FA_Request)
		return
	}

	py := btn_y + 32
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	// Authentic narrative board & fan assessment
	trow := mw_div.table[app.mw.managed_team]
	board_msg := ""
	if trow.played == 0 {
		board_msg = fmt.tprintf("The %s directors are looking forward to a long and successful era under your management.", mt.name)
	} else if b.confidence >= 80 {
		board_msg = fmt.tprintf("The %s board are delighted with your leadership and fully back your plans for the club.", mt.name)
	} else if b.confidence >= 60 {
		board_msg = fmt.tprintf("The %s directors are pleased with your overall management of the team so far.", mt.name)
	} else if b.confidence >= 45 {
		board_msg = fmt.tprintf("The %s board feel results have been mixed and hope to see steady improvement soon.", mt.name)
	} else {
		board_msg = fmt.tprintf("The %s directors are very disappointed with recent results and your position is under serious review.", mt.name)
	}
	_ = ui_text_wrapped(&app.media, board_msg, cx + 16, py + 16, cw - 32, 24, 18, rl.WHITE, .Bold, true, 4)

	// Competition expectations & club status breakdown
	exp_msg := fmt.tprintf("Board Expectation: %s in %s.", season.board_expectation_name(b.expectation), mw_div.competition_name)
	ui_text(&app.media, exp_msg, cx + 16, py + 104, 16, th.text_yellow, .Narrow_Bold, true)

	fin_msg := mt.balance >= 5_000_000 ? "The board are pleased with the healthy financial state of the club." :
		(mt.balance >= 0 ? "The club's financial position is currently stable." : "The board are concerned about the club's financial deficit.")
	ui_text(&app.media, fin_msg, cx + 16, py + 136, 15, rl.WHITE, .Narrow_Bold, true)

	fan_msg := trow.played == 0 ? "The supporters are excited to see how your side performs this season." :
		(b.confidence >= 65 ? "The fans are right behind you and delighted with the team's progress." :
		"Some sections of the support are growing restless with the team's current form.")
	ui_text(&app.media, fan_msg, cx + 16, py + 168, 15, rl.Color{190, 210, 230, 255}, .Narrow_Bold, true)

	// Confidence meter at bottom of panel
	my := py + ph - 58
	rl.DrawLine(i32(cx + 14), i32(my - 10), i32(cx + cw - 14), i32(my - 10), th.line_col)
	conf_col := b.confidence >= 70 ? rl.Color{110, 240, 140, 255} : (b.confidence >= 45 ? th.text_yellow : rl.Color{255, 90, 90, 255})
	ui_text(&app.media, fmt.tprintf("Overall Board Confidence: %d%%   |   Warnings: %d   |   Trophies: %d", b.confidence, b.warnings, b.trophies_won),
		cx + 16, my, 14, conf_col, .Narrow_Bold, true)
	ui_text(&app.media, fmt.tprintf("Club Balance: %s   |   Transfer Budget: %s", fmt_money(mt.balance), fmt_money(mt.transfer_budget)),
		cx + 16, my + 24, 13, th.text_muted, .Narrow_Bold, true)
}

draw_board_request_view :: proc(app: ^App_State, cx, cw, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, manager_full_name(app))
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 44}, "Meet with Board")

	py: f32 = 132
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	ui_text(&app.media, "Specify the details of requests from board:", cx + 18, py + 16, 17, rl.WHITE, .Bold, true)

	opts := [5]struct{label: string, kind: season.Board_Request_Kind, enabled: bool}{
		{"Expand the Stadium",                  .Expand_Stadium,       true},
		{"Invest in youth development",         .Youth_Development,    mt.reputation < 9000},
		{"Make extra transfer funds available", .Extra_Transfer_Funds, true},
		{"Make extra funds for wages available",.Extra_Wage_Funds,     true},
		{"Extra time to rebuild the squad",     .Extra_Rebuild_Time,   true},
	}

	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	for opt, idx in opts {
		ry := py + 58 + f32(idx * 30)
		rr := rl.Rectangle{cx + 56, ry, cw - 112, 26}
		sel := app.board_req_sel == idx
		hov := opt.enabled && modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if sel {
			rl.DrawRectangleRec(rr, rl.Color{0, 0, 148, 220})
			rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)
		} else if hov {
			rl.DrawRectangleRec(rr, th.row_hover)
		}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			app.board_req_sel = idx
		}
		col := !opt.enabled ? rl.Color{115, 122, 132, 220} : (sel || hov ? th.text_yellow : rl.WHITE)
		ui_text(&app.media, opt.label, rr.x + 12, ry + 4, 16, col, .Bold, true)
	}

	if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Cancel", true) && modal_ok {
		switch_view(app, .Board_Confidence)
	}
	can_confirm := app.board_req_sel >= 0 && app.board_req_sel < len(opts) && opts[app.board_req_sel].enabled
	if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Confirm", can_confirm) && modal_ok && can_confirm {
		_, msg := season.submit_board_request(&app.mw, opts[app.board_req_sel].kind)
		set_status(app, msg)
		app.board_req_sel = -1
		switch_view(app, .Board_Confidence)
	}
}

draw_fa_request_view :: proc(app: ^App_State, cx, cw, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, manager_full_name(app))
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 44}, "Meet with the Football Association")

	py: f32 = 132
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	ui_text(&app.media, "Specify the details of requests from the Football Association:", cx + 18, py + 16, 17, rl.WHITE, .Bold, true)

	played_any := mw_div.table[app.mw.managed_team].played > 0
	opts := [2]struct{label: string, kind: season.FA_Request_Kind, enabled: bool}{
		{"Complain about a referee",    .Complain_Referee, played_any},
		{"Request match postponement",  .Postpone_Match,   true},
	}

	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	for opt, idx in opts {
		ry := py + 58 + f32(idx * 30)
		rr := rl.Rectangle{cx + 56, ry, cw - 112, 26}
		sel := app.fa_req_sel == idx
		hov := opt.enabled && modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if sel {
			rl.DrawRectangleRec(rr, rl.Color{0, 0, 148, 220})
			rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)
		} else if hov {
			rl.DrawRectangleRec(rr, th.row_hover)
		}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			app.fa_req_sel = idx
		}
		col := !opt.enabled ? rl.Color{115, 122, 132, 220} : (sel || hov ? th.text_yellow : rl.WHITE)
		ui_text(&app.media, opt.label, rr.x + 12, ry + 4, 16, col, .Bold, true)
	}

	if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Cancel", true) && modal_ok {
		switch_view(app, .Board_Confidence)
	}
	can_confirm := app.fa_req_sel >= 0 && app.fa_req_sel < len(opts) && opts[app.fa_req_sel].enabled
	if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Confirm", can_confirm) && modal_ok && can_confirm {
		_, msg := season.submit_fa_request(&app.mw, opts[app.fa_req_sel].kind)
		set_status(app, msg)
		app.fa_req_sel = -1
		switch_view(app, .Board_Confidence)
	}
}

// =========================================================================
// 3. Manager History (Achievements + 12-stat Manager Stats + Action ▼)
// =========================================================================

draw_manager_history_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_bar_y: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	short_club := club_short_name(app, mt.club_id, mt.name)
	b := &app.mw.board

	mgr_title := len(b.manager_nickname) > 0 ? b.manager_nickname : manager_full_name(app)
	banner_lbl := b.unemployed ? fmt.tprintf("%s (Unemployed)", mgr_title) : fmt.tprintf("%s (%s)", mgr_title, short_club)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, banner_lbl)

	// Authentic top-right white/red Action ▼ dropdown button inside banner (exact CrossOver 12_history.png!)
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None && app.history_input_mode == 0
	act_r := rl.Rectangle{cx + cw - 128, 12, 124, 22}
	hov_a := modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), act_r)
	draw_bevel_rect(act_r, hov_a ? rl.Color{255, 255, 210, 255} : rl.WHITE, rl.WHITE, rl.Color{90, 90, 90, 255})
	ui_text_center(&app.media, "Action", act_r.x + act_r.width * 0.45, act_r.y + 4, 13, rl.Color{196, 0, 0, 255}, .Narrow_Bold)
	// Small downward arrow
	ax := act_r.x + act_r.width - 14
	ay := act_r.y + 8
	rl.DrawTriangle({ax, ay}, {ax + 4, ay + 6}, {ax + 8, ay}, rl.BLACK)
	if hov_a && rl.IsMouseButtonPressed(.LEFT) {
		act_items := [2]string{"Set Nickname", "Create Manager Note"}
		open_dropdown(&app.dropdown, .History_Action, act_r, act_items[:])
	}

	// 4 top purple tabs (Injuries & Bans, Contract, Transfer disabled for human manager; History active!)
	t4 := (cw - 9) / 4
	_ = draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "Injuries & Bans", false)
	_ = draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Contract", false)
	_ = draw_cm_purple_tab(&app.media, {cx + (t4 + 3) * 2, tab_y, t4, tab_h}, "Transfer", false)
	_ = draw_cm_purple_tab(&app.media, {cx + (t4 + 3) * 3, tab_y, t4, tab_h}, "History", true)

	// Sub-toolbar: View ▼ (Achievements / Manager Stats) + Filter ▼ (when Achievements)
	tb_y := tab_y + tab_h + 6
	vr := rl.Rectangle{cx + 6, tb_y, 132, 22}
	if draw_cm_dropdown_btn(&app.media, vr, "View") && modal_ok {
		v_opts := [2]string{"Achievements", "Manager Stats"}
		open_dropdown(&app.dropdown, .History_View, vr, v_opts[:], app.history_view_mode)
	}
	if app.history_view_mode == 0 {
		fr := rl.Rectangle{cx + 142, tb_y, 132, 22}
		if draw_cm_dropdown_btn(&app.media, fr, "Filter") && modal_ok {
			f_opts := [5]string{"All Records", "Competitions", "Awards", "Transfers", "Jobs"}
			open_dropdown(&app.dropdown, .History_Filter, fr, f_opts[:], app.history_filter_mode)
		}
	}

	// Main grid panel
	sub_y := tb_y + 28
	draw_cm_sub_banner(&app.media, {cx, sub_y, cw, 34}, app.history_view_mode == 0 ? "Achievements" : "Manager Stats")

	py := sub_y + 36
	footer_h: f32 = 30
	ph := bot_bar_y - py - footer_h - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 180})

	row_h: f32 = 22
	vis_rows := max(8, int(ph / row_h))

	// Draw subtle horizontal CM grid lines
	for i in 0..<vis_rows {
		ly := i32(py + f32(i + 1) * row_h)
		rl.DrawLine(i32(cx), ly, i32(cx + cw), ly, rl.Color{80, 96, 80, 90})
	}

	if app.history_view_mode == 0 {
		// Achievements table: Date badge | Club | Achievement (yellow) + Manager Notes
		rl.DrawLine(i32(cx + 98), i32(py), i32(cx + 98), i32(py + ph), rl.Color{80, 96, 80, 90})
		rl.DrawLine(i32(cx + 252), i32(py), i32(cx + 252), i32(py + ph), rl.Color{80, 96, 80, 90})

		Row_Item :: struct {dt: date.CM_Date, club: string, text: string, is_note: bool}
		rows := make([dynamic]Row_Item, 0, len(b.achievements) + len(b.notes), context.temp_allocator)
		for ach in b.achievements {
			keep := true
			switch app.history_filter_mode {
			case 1: keep = ach.kind == .Competition
			case 2: keep = ach.kind == .Award
			case 3: keep = ach.kind == .Transfer
			case 4: keep = ach.kind == .Job
			}
			if keep {
				append(&rows, Row_Item{dt = ach.ach_date, club = ach.club_name, text = ach.text})
			}
		}
		if app.history_filter_mode == 0 {
			for nt in b.notes {
				append(&rows, Row_Item{dt = nt.note_date, club = "Note", text = nt.text, is_note = true})
			}
		}

		max_sc := max(0, len(rows) - vis_rows)
		off := clamp(app.list_scroll, 0, max_sc)
		for idx in 0..<min(vis_rows, len(rows) - off) {
			r := rows[off + idx]
			ry := py + f32(idx) * row_h
			y_dt, m_dt, d_dt, _ := date.to_ymd(r.dt)
			dt_s := fmt.tprintf("%d.%d.%02d", d_dt, m_dt, int(y_dt) % 100)
			draw_cm_blue_badge(&app.media, {cx + 2, ry + 1, 92, row_h - 2}, dt_s)
			ui_text(&app.media, r.club, cx + 104, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, r.text, cx + 260, ry + 3, 14, r.is_note ? th.text_cyan : th.text_yellow, .Narrow_Bold, true)
		}
	} else {
		// Exact CrossOver 12f_history_manager_stats.png: 12 career statistics!
		rl.DrawLine(i32(cx + 188), i32(py), i32(cx + 188), i32(py + ph), rl.Color{80, 96, 80, 90})
		trow := mw_div.table[app.mw.managed_team]
		cs := b.career_stats
		gp := cs.games_played + int(trow.played)
		gw := cs.games_won + int(trow.won)
		gd := cs.games_drawn + int(trow.drawn)
		gl := cs.games_lost + int(trow.lost)
		gf := cs.goals_scored + int(trow.goals_for)
		ga := cs.goals_conceded + int(trow.goals_against)
		pts := cs.manager_points + b.trophies_won * 50 + gw * 3 + gd

		stats := [12]struct{lbl: string, val: int}{
			{"Leagues won",    cs.leagues_won},
			{"Cups won",       cs.cups_won},
			{"Awards won",     cs.awards_won},
			{"Manager points", pts},
			{"Games played",   gp},
			{"Games won",      gw},
			{"Games drawn",    gd},
			{"Games lost",     gl},
			{"Goals scored",   gf},
			{"Goals conceded", ga},
			{"Players bought", cs.players_bought},
			{"Players sold",   cs.players_sold},
		}
		for st, idx in stats {
			ry := py + f32(idx) * row_h
			ui_text(&app.media, st.lbl, cx + 8, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, fmt.tprintf("%d", st.val), cx + 196, ry + 3, 14, th.text_yellow, .Narrow_Bold, true)
		}
	}

	// Footer strip: cyan "Manager" (or "Retired Manager")
	fy := bot_bar_y - footer_h - 6
	rl.DrawRectangle(i32(cx), i32(fy), i32(cw), i32(footer_h), rl.Color{10, 14, 20, 185})
	role_lbl := b.retired ? "Retired Manager" : "Manager"
	ui_text_center(&app.media, role_lbl, cx + cw * 0.5, fy + 5, 18, th.text_cyan, .Bold, true)

	// Inline Nickname / Manager Note input modal when triggered from Action ▼
	if app.history_input_mode != 0 {
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{0, 0, 0, 150})
		mw: f32 = 420
		mh: f32 = 136
		mx := cx + (cw - mw) * 0.5
		my := py + (ph - mh) * 0.5
		draw_bevel_rect({mx, my, mw, mh}, rl.Color{132, 132, 132, 252}, rl.Color{236, 236, 236, 255}, rl.Color{28, 28, 28, 255})
		title := app.history_input_mode == 1 ? "Set Manager Nickname" : "Create Manager Note"
		ui_text_center(&app.media, title, mx + mw * 0.5, my + 12, 16, rl.BLACK, .Bold)
		ir := rl.Rectangle{mx + 18, my + 44, mw - 36, 28}
		rl.DrawRectangleRec(ir, rl.Color{16, 20, 28, 245})
		rl.DrawRectangleLinesEx(ir, 1.5, th.text_yellow)
		poll_text_input(app.history_input_buf[:], &app.history_input_len)
		cur_s := string(app.history_input_buf[:app.history_input_len])
		ui_text(&app.media, fmt.tprintf("%s|", cur_s), ir.x + 8, ir.y + 6, 14, th.text_yellow, .Narrow_Bold, true)
		if draw_cm_grey_btn(&app.media, {mx + 18, my + 90, 180, 28}, "Cancel", true, 13) || rl.IsKeyPressed(.ESCAPE) {
			app.history_input_mode = 0
		}
		if draw_cm_grey_btn(&app.media, {mx + mw - 198, my + 90, 180, 28}, "Save", true, 13) || rl.IsKeyPressed(.ENTER) {
			if app.history_input_mode == 1 {
				season.set_manager_nickname(&app.mw, cur_s)
				set_status(app, len(cur_s) > 0 ? fmt.tprintf("Manager nickname set to '%s'.", cur_s) : "Manager nickname cleared.")
			} else {
				season.add_manager_note(&app.mw, mw_div.today, cur_s)
				set_status(app, "Saved manager note to History.")
			}
			app.history_input_mode = 0
		}
	}
}

// =========================================================================
// 4. Manager Stats (Reputation Ranking Table — exact CrossOver 09_manager_stats.png)
// =========================================================================

draw_manager_stats_ranking_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	mt_det := lookup_club_detail(&app.database, mt.club_id)
	nat_filter_name := app.mgr_stats_nation_mode == 0 ? "All Nations" : (len(mt_det.nation_name) > 0 ? mt_det.nation_name : "England")

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 0, 148, 255}, rl.WHITE, "Manager Stats")
	sub_title := app.mgr_stats_nation_mode == 0 ? "Reputation — All Nations" : fmt.tprintf("Reputation in %s", nat_filter_name)
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 42}, sub_title)

	// Build ranking list from active clubs + O(1) indexed managers in staff.dat + human manager
	rows := make([dynamic]Manager_Rank_Row, 0, 160, context.temp_allocator)

	user_nat_name := mt_det.nation_name
	for d in 0..<app.mw.active_divisions {
		dw := &app.mw.divisions[d]
		for t, ti in dw.teams {
			det := lookup_club_detail(&app.database, t.club_id)
			if app.mgr_stats_nation_mode == 1 && len(user_nat_name) > 0 && det.nation_name != user_nat_name {continue}
			short_c := len(det.short_name) > 0 ? det.short_name : t.name
			is_u := !app.mw.board.unemployed && d == app.mw.managed_div && ti == app.mw.managed_team
			if is_u {
				u_rep := clamp(5200 + app.mw.board.trophies_won * 650 + int(dw.table[ti].won) * 45, 3000, 9800)
				append(&rows, Manager_Rank_Row{
					name      = manager_full_name(app),
					club_name = short_c,
					rep_score = u_rep,
					is_human  = true,
					div_idx   = d,
					team_idx  = ti,
				})
			} else {
				st, ok_m := db.club_manager_staff_at(&app.database, t.club_id)
				if !ok_m {continue}
				fn, _ := db.first_name(&app.database, st.first_name_id)
				sn, _ := db.second_name(&app.database, st.second_name_id)
				fn_u := latin1_to_utf8(fn, context.temp_allocator)
				sn_u := latin1_to_utf8(sn, context.temp_allocator)
				mn := fmt.tprintf("%s %s", fn_u, sn_u)
				if len(mn) <= 1 {continue}
				rep := int(det.reputation) + int(dw.table[ti].won) * 25
				append(&rows, Manager_Rank_Row{
					name      = mn,
					club_name = short_c,
					rep_score = rep,
					is_human  = false,
					div_idx   = d,
					team_idx  = ti,
				})
			}
		}
	}

	slice.sort_by(rows[:], proc(a, b: Manager_Rank_Row) -> bool {
		if a.rep_score != b.rep_score {return a.rep_score > b.rep_score}
		return a.name < b.name
	})

	per_page := 16
	total_pages := max(1, (len(rows) + per_page - 1) / per_page)
	tb_y: f32 = 126
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	nr := rl.Rectangle{cx + 6, tb_y, 134, 22}
	if draw_cm_dropdown_btn(&app.media, nr, "Nation") && modal_ok {
		n_opts := [2]string{"All Nations", len(mt_det.nation_name) > 0 ? mt_det.nation_name : "England"}
		open_dropdown(&app.dropdown, .Mgr_Stats_Nation, nr, n_opts[:], app.mgr_stats_nation_mode)
	}
	draw_cm_pager(&app.media, cx + cw - 6, tb_y, &app.mgr_stats_page, total_pages, !modal_ok)

	py := tb_y + 28
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	row_h := min(f32(23), (ph - 8) / f32(per_page))
	start := app.mgr_stats_page * per_page
	for i in 0..<per_page {
		idx := start + i
		if idx >= len(rows) {break}
		r := rows[idx]
		ry := py + 4 + f32(i) * row_h
		rr := rl.Rectangle{cx + 6, ry, cw - 12, row_h}
		hov_r := modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov_r {rl.DrawRectangleRec(rr, th.row_hover)}
		draw_cm_blue_badge(&app.media, {cx + 6, ry + 1, 52, row_h - 2}, fmt_ordinal(idx + 1))
		ui_text(&app.media, r.name, cx + 68, ry + 3, 15, (r.is_human || hov_r) ? th.text_yellow : rl.WHITE, .Bold, true)
		ui_text(&app.media, r.club_name, cx + cw * 0.52, ry + 3, 14, hov_r ? th.text_cyan : th.text_yellow, .Narrow_Bold, true)
		draw_purple_badge(&app.media, {cx + cw - 116, ry + 1, 108, row_h - 2}, reputation_tier_label(r.rep_score))
		if hov_r && rl.IsMouseButtonPressed(.LEFT) {
			app.selected_div = r.div_idx
			app.selected_team = r.team_idx
			app.squad_reserves_mode = false
			switch_view(app, .Squad)
			return
		}
	}
}

// =========================================================================
// 5. Job Information (dedicated screen — exact CrossOver 10_job_information.png)
// =========================================================================

draw_job_information_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	mt_det := lookup_club_detail(&app.database, mt.club_id)
	nat_lbl := len(mt_det.nation_name) > 0 ? mt_det.nation_name : "England"

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 0, 148, 255}, rl.WHITE, "Job Information")
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 42}, app.job_info_view_mode == 0 ? "International" : nat_lbl)

	tb_y: f32 = 126
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	vr := rl.Rectangle{cx + 6, tb_y, 134, 22}
	if draw_cm_dropdown_btn(&app.media, vr, "View") && modal_ok {
		v_opts := [2]string{"International", nat_lbl}
		open_dropdown(&app.dropdown, .Job_Info_View, vr, v_opts[:], app.job_info_view_mode)
	}

	py := tb_y + 28
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	// Active direct rival offer banner if present
	cur_y := py + 6
	b := &app.mw.board
	if b.job_offer_club_id >= 0 {
		rl.DrawRectangle(i32(cx + 8), i32(cur_y), i32(cw - 16), 34, rl.Color{0, 96, 24, 215})
		ui_text(&app.media, fmt.tprintf("DIRECT JOB OFFER: %s", b.job_offer_club_name), cx + 18, cur_y + 8, 15, th.text_yellow, .Bold, true)
		if draw_cm_small_btn(&app.media, {cx + cw - 154, cur_y + 5, 138, 24}, "Accept Offer", false, true) && modal_ok && !app.has_live_match {
			if season.accept_job_offer(&app.mw) {
				app.mw.board.unemployed = false
				app.view_div = app.mw.managed_div
				app.selected_div = app.mw.managed_div
				app.selected_team = app.mw.managed_team
				set_status(app, fmt.tprintf("Accepted job at %s!", managed_world(app).teams[app.mw.managed_team].name))
			}
		}
		cur_y += 42
	}

	if app.job_info_view_mode == 0 {
		// Real national team positions loaded from nation.dat (with ability to apply & take charge!)
		Intl_Job :: struct {
			nation_id: i32,
			nation:    string,
			mgr:       string,
			status:    string,
			available: bool,
			is_mine:   bool,
		}
		ijobs := make([dynamic]Intl_Job, 0, 32, context.temp_allocator)
		for ni in 0..<db.nation_count(&app.database) {
			n, ok := db.nation_at(&app.database, ni)
			if !ok || len(n.name) == 0 {continue}
			// Show realistic pool of available / insecure national teams (deterministic selection + currently managed nation)
			is_mine := b.intl_nation_id == n.id
			h := (u32(n.id) * 2654435761) >> 24
			if !is_mine && (h % 9 != 0) {continue}
			avail := !is_mine && (h % 2 == 0)
			append(&ijobs, Intl_Job{
				nation_id = n.id,
				nation    = latin1_to_utf8(n.name, context.temp_allocator),
				mgr       = is_mine ? manager_full_name(app) : (avail ? "No Manager" : "National Manager"),
				status    = is_mine ? "Your Team" : (avail ? "Available" : "Insecure"),
				available = avail,
				is_mine   = is_mine,
			})
			if len(ijobs) >= 24 {break}
		}
		vis_i := max(8, int((bot_bar_y - cur_y - 14) / 26))
		off_i := clamp(app.list_scroll, 0, max(0, len(ijobs) - vis_i))
		for idx in 0..<min(vis_i, len(ijobs) - off_i) {
			ij := ijobs[off_i + idx]
			ry := cur_y + f32(idx * 26)
			rr := rl.Rectangle{cx + 6, ry, cw - 12, 24}
			hov := modal_ok && !app.has_live_match && !ij.is_mine && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
			if hov {rl.DrawRectangleRec(rr, th.row_hover)}
			mgr_col := ij.is_mine ? th.text_yellow : (ij.available ? rl.Color{136, 142, 152, 235} : rl.WHITE)
			ui_text(&app.media, ij.mgr, cx + 14, ry + 4, 15, mgr_col, .Bold, true)
			ui_text(&app.media, ij.nation, cx + cw * 0.36, ry + 4, 14, th.text_cyan, .Narrow_Bold, true)
			ui_text(&app.media, "International", cx + cw * 0.60, ry + 4, 14, th.text_yellow, .Narrow_Bold, true)
			draw_purple_badge(&app.media, {cx + cw - 124, ry + 1, 114, 22}, hov ? "Apply / Take" : ij.status, hov || ij.is_mine ? th.text_yellow : rl.WHITE)
			if hov && rl.IsMouseButtonPressed(.LEFT) {
				_, msg := season.apply_for_international_job(&app.mw, ij.nation_id, ij.nation)
				set_status(app, msg)
			}
		}
		return
	}

	// Domestic club positions: scan clubs without managers or bottom 4 struggling clubs across active divisions
	Job_Row :: struct {
		div_idx:   int,
		team_idx:  int,
		mgr_name:  string,
		club_name: string,
		nation:    string,
		div_tag:   string,
		status:    string,
		available: bool,
	}
	jobs := make([dynamic]Job_Row, 0, 32, context.temp_allocator)
	for d in 0..<app.mw.active_divisions {
		if app.bg_div_flags[d] {continue}
		dw := &app.mw.divisions[d]
		stand := season.standings(dw, context.temp_allocator)
		div_tag := d == 0 ? "PRM" : fmt.tprintf("D%d", d)
		for k := max(0, len(stand) - 3); k < len(stand); k += 1 {
			sr := stand[k]
			if !b.unemployed && d == app.mw.managed_div && sr.team_idx == app.mw.managed_team {continue}
			det := lookup_club_detail(&app.database, sr.club_id)
			short_c := len(det.short_name) > 0 ? det.short_name : sr.name
			avail := k == len(stand) - 1
			append(&jobs, Job_Row{
				div_idx   = d,
				team_idx  = sr.team_idx,
				mgr_name  = avail ? "No Manager" : "AI Manager",
				club_name = short_c,
				nation    = len(det.nation_name) > 0 ? det.nation_name : nat_lbl,
				div_tag   = div_tag,
				status    = avail ? "Available" : "Insecure",
				available = avail,
			})
		}
	}

	vis := max(8, int((bot_bar_y - cur_y - 14) / 26))
	off := clamp(app.list_scroll, 0, max(0, len(jobs) - vis))
	for i in 0..<min(vis, len(jobs) - off) {
		jr := jobs[off + i]
		ry := cur_y + f32(i * 26)
		rr := rl.Rectangle{cx + 6, ry, cw - 12, 24}
		hov := modal_ok && !app.has_live_match && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		ui_text(&app.media, jr.mgr_name, cx + 14, ry + 4, 15, jr.available ? rl.Color{140, 146, 156, 235} : rl.WHITE, .Bold, true)
		ui_text(&app.media, jr.club_name, cx + cw * 0.34, ry + 4, 14, th.text_cyan, .Narrow_Bold, true)
		ui_text(&app.media, jr.nation, cx + cw * 0.56, ry + 4, 14, th.text_yellow, .Narrow_Bold, true)
		ui_text(&app.media, jr.div_tag, cx + cw * 0.72, ry + 4, 14, rl.Color{255, 132, 32, 255}, .Narrow_Bold, true)
		draw_purple_badge(&app.media, {cx + cw - 124, ry + 1, 114, 22}, hov ? "Apply / Take" : jr.status, hov ? th.text_yellow : rl.WHITE)
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			ok_j, msg := season.apply_for_club_job(&app.mw, jr.div_idx, jr.team_idx)
			set_status(app, msg)
			if ok_j {
				app.view_div = app.mw.managed_div
				app.selected_div = app.mw.managed_div
				app.selected_team = app.mw.managed_team
				switch_view(app, .Squad)
				return
			}
		}
	}
}

// =========================================================================
// 6. Transfers History (Monthly Feed — exact CrossOver 11_transfers.png)
// =========================================================================

draw_transfers_history_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	mt_det := lookup_club_detail(&app.database, mt.club_id)
	nat_lbl := len(mt_det.nation_name) > 0 ? mt_det.nation_name : "England"

	if app.transfers_hist_month < 1 || app.transfers_hist_month > 12 {
		ty, tm, _, _ := date.to_ymd(mw_div.today)
		app.transfers_hist_month = tm
		app.transfers_hist_year = int(ty)
	}

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 0, 148, 255}, rl.WHITE, "Transfers")
	sub_r := rl.Rectangle{cx, 78, cw, 42}
	draw_cm_sub_banner(&app.media, sub_r, fmt.tprintf("%s %d", month_name_full(app.transfers_hist_month), app.transfers_hist_year))

	// Month < > arrows on right of sub-banner (exact CrossOver 11_transfers.png!)
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	m_prev := rl.Rectangle{cx + cw - 52, 87, 22, 22}
	m_next := rl.Rectangle{cx + cw - 28, 87, 22, 22}
	draw_bevel_rect(m_prev, rl.Color{0, 0, 148, 245}, rl.Color{96, 130, 240, 255}, rl.Color{0, 0, 48, 255})
	ui_text_center(&app.media, "<", m_prev.x + 11, m_prev.y + 4, 12, rl.WHITE, .Narrow_Bold, true)
	draw_bevel_rect(m_next, rl.Color{0, 0, 148, 245}, rl.Color{96, 130, 240, 255}, rl.Color{0, 0, 48, 255})
	ui_text_center(&app.media, ">", m_next.x + 11, m_next.y + 4, 12, rl.WHITE, .Narrow_Bold, true)
	if modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), m_prev) && rl.IsMouseButtonPressed(.LEFT) {
		app.transfers_hist_month -= 1
		if app.transfers_hist_month < 1 {app.transfers_hist_month = 12; app.transfers_hist_year -= 1}
		app.transfers_hist_page = 0
	}
	if modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), m_next) && rl.IsMouseButtonPressed(.LEFT) {
		app.transfers_hist_month += 1
		if app.transfers_hist_month > 12 {app.transfers_hist_month = 1; app.transfers_hist_year += 1}
		app.transfers_hist_page = 0
	}

	// Collect all completed transfers across active divisions matching month/year & nation filter
	Tr_Row :: struct {
		dt:        date.CM_Date,
		player:    string,
		from_club: string,
		to_club:   string,
		fee:       i64,
		div_idx:   int,
		to_team:   int,
		staff_id:  i32,
	}
	rows := make([dynamic]Tr_Row, 0, 128, context.temp_allocator)
	for d in 0..<app.mw.active_divisions {
		dw := &app.mw.divisions[d]
		for tr in dw.transfers {
			try_y, try_m, _, _ := date.to_ymd(tr.transfer_date)
			if try_m != app.transfers_hist_month || int(try_y) != app.transfers_hist_year {
				continue
			}
			from_s := "Free"
			if tr.from_team_idx >= 0 && tr.from_team_idx < len(dw.teams) {
				from_s = club_short_name(app, dw.teams[tr.from_team_idx].club_id, dw.teams[tr.from_team_idx].name)
			}
			to_s := "Club"
			if tr.to_team_idx >= 0 && tr.to_team_idx < len(dw.teams) {
				to_s = club_short_name(app, dw.teams[tr.to_team_idx].club_id, dw.teams[tr.to_team_idx].name)
			}
			append(&rows, Tr_Row{
				dt        = tr.transfer_date,
				player    = player_name(app, tr.staff_id),
				from_club = from_s,
				to_club   = to_s,
				fee       = tr.fee,
				div_idx   = d,
				to_team   = tr.to_team_idx,
				staff_id  = tr.staff_id,
			})
		}
	}

	per_page := 16
	total_pages := max(1, (len(rows) + per_page - 1) / per_page)
	tb_y: f32 = 126
	vr := rl.Rectangle{cx + 6, tb_y, 134, 22}
	if draw_cm_dropdown_btn(&app.media, vr, "View") && modal_ok {
		v_opts := [2]string{"All Transfers", nat_lbl}
		open_dropdown(&app.dropdown, .Transfers_View, vr, v_opts[:], app.transfers_hist_view)
	}
	draw_cm_pager(&app.media, cx + cw - 6, tb_y, &app.transfers_hist_page, total_pages, !modal_ok)

	py := tb_y + 28
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	if len(rows) == 0 {
		ui_text_center(&app.media, fmt.tprintf("No transfers recorded in %s %d.", month_name_full(app.transfers_hist_month), app.transfers_hist_year),
			cx + cw * 0.5, py + 60, 16, th.text_muted, .Narrow_Bold, true)
		return
	}

	row_h := min(f32(23), (ph - 8) / f32(per_page))
	start := app.transfers_hist_page * per_page
	for i in 0..<per_page {
		idx := start + i
		if idx >= len(rows) {break}
		r := rows[idx]
		ry := py + 4 + f32(i) * row_h
		rr := rl.Rectangle{cx + 6, ry, cw - 12, row_h}
		hov_t := modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov_t {rl.DrawRectangleRec(rr, th.row_hover)}
		draw_cm_blue_badge(&app.media, {cx + 6, ry + 1, 108, row_h - 2}, fmt_cm_short_date(r.dt))
		ui_text(&app.media, r.player, cx + 122, ry + 3, 14, hov_t ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, r.from_club, cx + cw * 0.45, ry + 3, 14, th.text_yellow, .Narrow_Bold, true)
		ui_text(&app.media, fmt.tprintf("to %s", r.to_club), cx + cw * 0.66, ry + 3, 14, rl.Color{255, 132, 32, 255}, .Narrow_Bold, true)
		fee_lbl := r.fee == 0 ? "Free" : fmt_money(r.fee)
		draw_purple_badge(&app.media, {cx + cw - 98, ry + 1, 90, row_h - 2}, fee_lbl)
		if hov_t && rl.IsMouseButtonPressed(.LEFT) {
			dw := &app.mw.divisions[r.div_idx]
			found_p := false
			for pr, pg in dw.profiles {
				if !pr.retired && pr.staff_id == r.staff_id {
					app.selected_div = r.div_idx
					app.selected_team = pr.team_idx
					app.selected_player_g = pg
					switch_view(app, .Player_Profile)
					found_p = true
					break
				}
			}
			if !found_p && r.to_team >= 0 && r.to_team < len(dw.teams) {
				app.selected_div = r.div_idx
				app.selected_team = r.to_team
				switch_view(app, .Squad)
			}
			return
		}
	}
}

// =========================================================================
// 7. Compare Two Chosen Players (exact CrossOver 08_compare_players.png + 1v1)
// =========================================================================

draw_compare_players_view :: proc(app: ^App_State, cx, cw, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None

	// If fewer than 2 players selected -> exact CrossOver 08_compare_players.png notice!
	if !app.compare_slots[0].valid || !app.compare_slots[1].valid {
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{216, 0, 0, 255}, rl.WHITE, "Can not compare players")
		py: f32 = 110
		ph := bot_bar_y - py - 14
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})
		ui_text_center(&app.media, "Two players must be selected to compare against each other",
			cx + cw * 0.5, py + ph * 0.46, 18, rl.WHITE, .Bold, true)
		chosen_cnt := (app.compare_slots[0].valid ? 1 : 0) + (app.compare_slots[1].valid ? 1 : 0)
		ui_text_center(&app.media, fmt.tprintf("Currently selected: %d / 2 (open any Player Profile and click 'Select for Compare')", chosen_cnt),
			cx + cw * 0.5, py + ph * 0.58, 13, th.text_muted, .Narrow_Bold, true)

		if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw, bot_bar_h}, "Okay", true) && modal_ok {
			ret := app.confirm_return_view != .Compare_Players ? app.confirm_return_view : .Squad
			switch_view(app, ret, false)
		}
		return
	}

	// Both players chosen -> authentic CrossOver delta comparison ("Laurent Blanc ~ Wes Brown")!
	s0 := app.compare_slots[0]
	s1 := app.compare_slots[1]
	d0 := &app.mw.divisions[clamp(s0.div_idx, 0, max(0, app.mw.active_divisions - 1))]
	d1 := &app.mw.divisions[clamp(s1.div_idx, 0, max(0, app.mw.active_divisions - 1))]
	if s0.player_g < 0 || s0.player_g >= len(d0.profiles) || s1.player_g < 0 || s1.player_g >= len(d1.profiles) {
		app.compare_slots[0].valid = false
		app.compare_slots[1].valid = false
		return
	}
	p0 := d0.profiles[s0.player_g]; ps0 := d0.players[s0.player_g]; t0 := d0.teams[p0.team_idx]
	p1 := d1.profiles[s1.player_g]; ps1 := d1.players[s1.player_g]
	a0 := lookup_player_full_attrs(&app.database, p0.staff_id, p0.current_ability)
	a1 := lookup_player_full_attrs(&app.database, p1.staff_id, p1.current_ability)
	n0 := player_display_name(app, p0.staff_id)
	n1 := player_display_name(app, p1.staff_id)
	kit := club_kit_colors(&app.media, t0.club_id)

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, fmt.tprintf("%s ~ %s", n0, n1))

	py: f32 = 78
	ph := bot_bar_y - py - 8
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 195})

	// Yellow subtitle: "Age 35. French ~ Age 21. English"
	ui_text_center(&app.media, fmt.tprintf("Age %d. %s ~ Age %d. %s",
		season.player_age(p0, d0.today), a0.nation_name, season.player_age(p1, d1.today), a1.nation_name),
		cx + cw * 0.5, py + 6, 15, th.text_yellow, .Bold, true)

	col_p1 := rl.Color{86, 224, 96, 255}
	col_eq := th.text_yellow
	col_p2 := rl.Color{236, 56, 56, 255}

	Cmp_Row :: struct {lbl: string, v0, v1: int, custom_val: string, custom_col: rl.Color}
	foot_c :: proc(fa: Player_Full_Attrs) -> string {
		if fa.right_foot >= 15 && fa.left_foot >= 15 {return "E"}
		return fa.left_foot > fa.right_foot ? "L" : "R"
	}
	mor_s := ps0.morale == ps1.morale ? "Same" : (ps0.morale > ps1.morale ? player_morale_label(ps0.morale) : player_morale_label(ps1.morale))
	mor_c := ps0.morale == ps1.morale ? col_eq : (ps0.morale > ps1.morale ? col_p1 : col_p2)

	col1 := [13]Cmp_Row{
		{lbl = "Acceleration",  v0 = a0.acceleration,  v1 = a1.acceleration},
		{lbl = "Aggression",    v0 = a0.aggression,    v1 = a1.aggression},
		{lbl = "Agility",       v0 = a0.agility,       v1 = a1.agility},
		{lbl = "Anticipation",  v0 = a0.anticipation,  v1 = a1.anticipation},
		{lbl = "Balance",       v0 = a0.balance,       v1 = a1.balance},
		{lbl = "Bravery",       v0 = a0.bravery,       v1 = a1.bravery},
		{lbl = "Creativity",    v0 = a0.creativity,    v1 = a1.creativity},
		{lbl = "Crossing",      v0 = a0.crossing,      v1 = a1.crossing},
		{lbl = "Decisions",     v0 = a0.decisions,     v1 = a1.decisions},
		{lbl = "Determination", v0 = a0.determination, v1 = a1.determination},
		{lbl = "Dribbling",     v0 = a0.dribbling,     v1 = a1.dribbling},
		{lbl = "Finishing",     v0 = a0.finishing,     v1 = a1.finishing},
		{lbl = "Flair",         v0 = a0.flair,         v1 = a1.flair},
	}
	col2 := [13]Cmp_Row{
		{lbl = "Handling",     v0 = a0.handling,     v1 = a1.handling},
		{lbl = "Heading",      v0 = a0.heading,      v1 = a1.heading},
		{lbl = "Influence",    v0 = a0.leadership,   v1 = a1.leadership},
		{lbl = "Jumping",      v0 = a0.jumping,      v1 = a1.jumping},
		{lbl = "Long Shots",   v0 = a0.long_shots,   v1 = a1.long_shots},
		{lbl = "Marking",      v0 = a0.marking,      v1 = a1.marking},
		{lbl = "Off The Ball", v0 = a0.off_the_ball, v1 = a1.off_the_ball},
		{lbl = "Pace",         v0 = a0.pace,         v1 = a1.pace},
		{lbl = "Passing",      v0 = a0.passing,      v1 = a1.passing},
		{lbl = "Positioning",  v0 = a0.positioning,  v1 = a1.positioning},
		{lbl = "Reflexes",     v0 = a0.reflexes,     v1 = a1.reflexes},
		{lbl = "Set Pieces",   v0 = a0.free_kicks,   v1 = a1.free_kicks},
		{lbl = "Stamina",      v0 = a0.stamina,      v1 = a1.stamina},
	}
	col3 := [13]Cmp_Row{
		{lbl = "Strength",       v0 = a0.strength,   v1 = a1.strength},
		{lbl = "Tackling",       v0 = a0.tackling,   v1 = a1.tackling},
		{lbl = "Teamwork",       v0 = a0.teamwork,   v1 = a1.teamwork},
		{lbl = "Technique",      v0 = a0.technique,  v1 = a1.technique},
		{lbl = "Work Rate",      v0 = a0.work_rate,  v1 = a1.work_rate},
		{lbl = "Preferred Foot", custom_val = fmt.tprintf("%s ~ %s", foot_c(a0), foot_c(a1)), custom_col = col_eq},
		{lbl = "Avg. Rating",    custom_val = "-", custom_col = col_eq},
		{lbl = "Morale",         custom_val = mor_s, custom_col = mor_c},
		{lbl = "",               custom_val = ""},
		{lbl = "Goals",          custom_val = fmt.tprintf("%d - %d", p0.goals, p1.goals), custom_col = p0.goals == p1.goals ? col_eq : (p0.goals > p1.goals ? col_p1 : col_p2)},
		{lbl = "Appearances",    custom_val = fmt.tprintf("%d - %d", p0.appearances, p1.appearances), custom_col = p0.appearances == p1.appearances ? col_eq : (p0.appearances > p1.appearances ? col_p1 : col_p2)},
		{lbl = "Assists",        custom_val = "0 - 0", custom_col = col_eq},
		{lbl = "Man of Match",   custom_val = "0 - 0", custom_col = col_eq},
	}

	c3_w := (cw - 36) / 3.0
	row_h: f32 = 19
	draw_cmp_cell :: proc(app: ^App_State, x, y, w: f32, r: Cmp_Row, c1, ce, c2: rl.Color) {
		if len(r.lbl) == 0 {return}
		ui_text(&app.media, r.lbl, x, y, 12, rl.WHITE, .Narrow_Bold, true)
		if len(r.custom_val) > 0 {
			ui_text_right(&app.media, r.custom_val, x + w - 14, y, 12, r.custom_col, .Narrow_Bold, true)
		} else {
			diff := r.v0 - r.v1
			col := diff > 0 ? c1 : (diff < 0 ? c2 : ce)
			ui_text_right(&app.media, fmt.tprintf("%d", abs(diff)), x + w - 14, y, 12, col, .Narrow_Bold, true)
		}
	}
	for i in 0..<13 {
		ry := py + 28 + f32(i) * row_h
		draw_cmp_cell(app, cx + 14, ry, c3_w, col1[i], col_p1, col_eq, col_p2)
		draw_cmp_cell(app, cx + 18 + c3_w, ry, c3_w, col2[i], col_p1, col_eq, col_p2)
		draw_cmp_cell(app, cx + 22 + c3_w * 2, ry, c3_w, col3[i], col_p1, col_eq, col_p2)
	}

	// Position suitability comparison grid (2 cols x 5 rows)
	pos_grid_y := py + 28 + 13 * row_h + 6
	Pos_Cmp :: struct {lbl: string, r0, r1: int}
	pos_l := [5]Pos_Cmp{
		{"Goalkeeper",  a0.pos_gk, a1.pos_gk},
		{"Full Back",   min(a0.pos_d, max(a0.left_side, a0.right_side)), min(a1.pos_d, max(a1.left_side, a1.right_side))},
		{"Centre Back", min(a0.pos_d, a0.central), min(a1.pos_d, a1.central)},
		{"Sweeper",     a0.pos_sw, a1.pos_sw},
		{"Wing Back",   a0.pos_wb, a1.pos_wb},
	}
	pos_r := [5]Pos_Cmp{
		{"Def. Mid.",   a0.pos_dm, a1.pos_dm},
		{"Midfielder",  a0.pos_m,  a1.pos_m},
		{"Att. Mid.",   a0.pos_am, a1.pos_am},
		{"Winger",      min(max(a0.pos_m, a0.pos_am), max(a0.left_side, a0.right_side)), min(max(a1.pos_m, a1.pos_am), max(a1.left_side, a1.right_side))},
		{"Striker",     a0.pos_f,  a1.pos_f},
	}
	draw_pos_cmp :: proc(app: ^App_State, x, y, w: f32, pc: Pos_Cmp, c1, ce, c2: rl.Color) {
		ui_text(&app.media, pc.lbl, x, y, 12, rl.WHITE, .Narrow_Bold, true)
		if pc.r0 < 10 && pc.r1 < 10 {
			ui_text_right(&app.media, "n/a", x + w - 18, y, 12, rl.Color{190, 198, 206, 255}, .Narrow_Bold)
		} else {
			diff := pc.r0 - pc.r1
			col := diff > 0 ? c1 : (diff < 0 ? c2 : ce)
			dots := clamp(abs(diff) / 4 + 1, 1, 4)
			all_dots := "...."
			dstr := all_dots[:dots]
			ui_text_right(&app.media, dstr, x + w - 18, y - 2, 16, col, .Bold)
		}
	}
	pw2 := (cw - 80) * 0.5
	for i in 0..<5 {
		ry := pos_grid_y + f32(i * 17)
		draw_pos_cmp(app, cx + 36, ry, pw2, pos_l[i], col_p1, col_eq, col_p2)
		draw_pos_cmp(app, cx + 44 + pw2, ry, pw2, pos_r[i], col_p1, col_eq, col_p2)
	}

	// Legend & bottom position summary
	leg_y := py + ph - 58
	ui_text_center(&app.media, "Legend:", cx + cw * 0.5, leg_y, 12, rl.WHITE, .Narrow_Bold, true)
	ui_text(&app.media, fmt.tprintf("%s's better", n0), cx + 32, leg_y + 18, 12, col_p1, .Narrow_Bold, true)
	ui_text_center(&app.media, "Both the same", cx + cw * 0.5, leg_y + 18, 12, col_eq, .Narrow_Bold, true)
	ui_text_right(&app.media, fmt.tprintf("%s's better", n1), cx + cw - 32, leg_y + 18, 12, col_p2, .Narrow_Bold, true)

	ui_text_center(&app.media, fmt.tprintf("%s ~ %s", player_short_pos(p0), player_short_pos(p1)),
		cx + cw * 0.5, py + ph - 22, 15, th.text_cyan, .Bold, true)
}

// =========================================================================
// 8. Go on Holiday (Dedicated CM 01/02 Holiday Configuration Screen)
// =========================================================================

draw_go_on_holiday_view :: proc(app: ^App_State, cx, cw, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, manager_full_name(app))
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 44}, "Go on Holiday")

	py: f32 = 132
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	ui_text(&app.media, "Return from holiday after:", cx + 22, py + 20, 16, th.text_yellow, .Bold, true)
	durs := [6]struct{lbl: string, days: int}{
		{"1 Day",          1},
		{"1 Week (7d)",    7},
		{"2 Weeks (14d)",  14},
		{"1 Month (30d)",  30},
		{"3 Months (90d)", 90},
		{"End of Season",  365},
	}
	for d, di in durs {
		col := di % 3
		row := di / 3
		bw := (cw - 64) / 3.0
		br := rl.Rectangle{cx + 22 + f32(col) * (bw + 10), py + 52 + f32(row * 38), bw, 28}
		if draw_cm_small_btn(&app.media, br, d.lbl, app.holiday_dur_idx == di) && modal_ok {
			app.holiday_dur_idx = di
		}
	}

	oy := py + 150
	rl.DrawLine(i32(cx + 16), i32(oy - 10), i32(cx + cw - 16), i32(oy - 10), th.line_col)
	ui_text(&app.media, "Assistant Manager Instructions while on holiday:", cx + 22, oy, 16, th.text_yellow, .Bold, true)

	draw_chk :: proc(ms: ^Media_State, x, y: f32, lbl: string, val: ^bool, ok: bool) {
		box := rl.Rectangle{x, y, 18, 18}
		row := rl.Rectangle{x, y, 420, 22}
		hov := ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), row)
		draw_bevel_rect(box, val^ ? rl.Color{0, 148, 0, 250} : rl.Color{24, 30, 42, 235}, rl.WHITE, rl.BLACK)
		if val^ {
			rl.DrawLineEx({x + 3, y + 9}, {x + 7, y + 14}, 2.0, rl.Color{255, 255, 0, 255})
			rl.DrawLineEx({x + 7, y + 14}, {x + 15, y + 4}, 2.0, rl.Color{255, 255, 0, 255})
		}
		ui_text(ms, lbl, x + 28, y + 1, 15, hov ? rl.Color{255, 242, 0, 255} : rl.WHITE, .Narrow_Bold, true)
		if hov && rl.IsMouseButtonPressed(.LEFT) {val^ = !val^}
	}

	draw_chk(&app.media, cx + 28, oy + 34, "Reject all incoming transfer offers", &app.holiday_reject_offers, modal_ok)
	draw_chk(&app.media, cx + 28, oy + 66, "Use current match tactics when possible", &app.holiday_use_tactics, modal_ok)
	draw_chk(&app.media, cx + 28, oy + 98, "Use current team selection when possible", &app.holiday_use_xi, modal_ok)

	if draw_cm_grey_btn(&app.media, {cx, bot_bar_y, cw * 0.72 - 4, bot_bar_h}, "Cancel", true) && modal_ok {
		ret := app.confirm_return_view != .Go_On_Holiday ? app.confirm_return_view : .Inbox
		switch_view(app, ret, false)
	}
	can_go := !app.has_live_match && !app.has_pre_match
	if draw_cm_grey_btn(&app.media, {cx + cw * 0.72, bot_bar_y, cw * 0.28, bot_bar_h}, "Confirm", can_go) && modal_ok && can_go {
		days := durs[clamp(app.holiday_dur_idx, 0, len(durs) - 1)].days
		lbl := durs[clamp(app.holiday_dur_idx, 0, len(durs) - 1)].lbl
		for _ in 0..<days {
			if season.is_multi_league_season_complete(&app.mw) {break}
			if !season.step_multi_league_day(&app.mw, app.random_table) {break}
		}
		app.selected_news_idx = max(0, len(app.mw.inbox) - 1)
		set_status(app, fmt.tprintf("Returned from holiday (%s) — %s", lbl, fmt_cm_date(managed_world(app).today)))
		switch_view(app, .Inbox)
	}
}

// =========================================================================
// 9. National Team Squad View (when managing a national team!)
// =========================================================================

nation_kit_colors :: proc(nname: string) -> (bg, fg: rl.Color) {
	switch nname {
	case "Poland", "England", "Germany", "Austria", "Denmark", "Switzerland", "Turkey", "Peru", "Japan", "U.S.A.":
		if nname == "England" || nname == "U.S.A." {return rl.Color{244, 244, 248, 255}, rl.Color{0, 42, 138, 255}}
		if nname == "Germany" {return rl.Color{244, 244, 248, 255}, rl.Color{16, 16, 16, 255}}
		if nname == "Japan" {return rl.Color{0, 46, 152, 255}, rl.WHITE}
		if nname == "Denmark" || nname == "Switzerland" || nname == "Turkey" {return rl.Color{206, 0, 0, 255}, rl.WHITE}
		return rl.Color{244, 244, 248, 255}, rl.Color{206, 0, 0, 255}
	case "Brazil", "Sweden", "Australia", "Colombia", "Ukraine", "Romania":
		if nname == "Sweden" || nname == "Ukraine" {return rl.Color{236, 200, 0, 255}, rl.Color{0, 56, 168, 255}}
		return rl.Color{238, 204, 0, 255}, rl.Color{0, 128, 36, 255}
	case "France", "Italy", "Scotland", "Greece", "Finland", "Israel", "Iceland":
		return rl.Color{0, 56, 168, 255}, rl.WHITE
	case "Spain", "Portugal", "Belgium", "Norway", "Russia", "Wales", "Czech Republic", "Croatia", "Hungary", "Chile", "South Korea":
		if nname == "Spain" {return rl.Color{206, 0, 0, 255}, rl.Color{245, 212, 0, 255}}
		return rl.Color{196, 0, 0, 255}, rl.WHITE
	case "Argentina", "Uruguay", "San Marino":
		return rl.Color{120, 186, 242, 255}, rl.Color{16, 16, 16, 255}
	case "Holland", "Ivory Coast":
		return rl.Color{238, 118, 0, 255}, rl.Color{16, 16, 16, 255}
	case "Republic of Ireland", "Northern Ireland", "Nigeria", "Cameroon", "Mexico", "Saudi Arabia", "South Africa", "Bulgaria":
		return rl.Color{0, 134, 48, 255}, rl.WHITE
	}
	return rl.Color{0, 56, 156, 255}, rl.WHITE
}

db_player_short_pos :: proc(pi: db.Player_Info) -> string {
	if pi.gk >= 15 {return "GK"}
	has_sw := pi.sweeper >= 15
	has_d := pi.defender >= 15 || pi.wing_back >= 15
	has_dm := pi.defensive_midfielder >= 15
	has_m := pi.midfielder >= 15
	has_am := pi.attacking_midfielder >= 15
	has_f := pi.attacker >= 15
	role := "M"
	if has_sw && has_d {role = "SW/D"}
	else if has_sw {role = "SW"}
	else if has_d && has_dm {role = "D/DM"}
	else if has_d && has_m {role = "D/M"}
	else if has_d {role = "D"}
	else if has_dm {role = "DM"}
	else if has_am && has_f {role = "AM/F"}
	else if has_am {role = "AM"}
	else if has_f && (pi.left_side >= 15 || pi.right_side >= 15) {role = "F"}
	else if has_f {role = "S"}
	else if has_m {role = "M"}

	side_buf: [4]u8
	sn := 0
	if pi.right_side >= 15 {side_buf[sn] = 'R'; sn += 1}
	if pi.left_side >= 15 {side_buf[sn] = 'L'; sn += 1}
	if pi.central >= 15 || sn == 0 {side_buf[sn] = 'C'; sn += 1}
	return fmt.tprintf("%s %s", role, string(side_buf[:sn]))
}

db_player_pos_rank :: proc(pi: db.Player_Info) -> int {
	if pi.gk >= 15 {return 0}
	if pi.sweeper >= 15 || pi.defender >= 15 || pi.wing_back >= 15 {return 1}
	if pi.defensive_midfielder >= 15 || pi.midfielder >= 15 || pi.attacking_midfielder >= 15 {return 2}
	return 3
}

draw_national_squad_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None && app.dropdown.open_id == .None

	nid := app.selected_nation_id >= 0 ? app.selected_nation_id : app.mw.board.intl_nation_id
	nname := "England"
	cont_id: i32 = 2
	found_n := false
	for i in 0..<db.nation_count(&app.database) {
		if n, ok := db.nation_at(&app.database, i); ok && n.id == nid {
			nname = latin1_to_utf8(n.name, context.temp_allocator)
			cont_id = n.continent_id
			found_n = true
			break
		}
	}
	if !found_n && len(app.mw.board.intl_nation_name) > 0 {
		nname = app.mw.board.intl_nation_name
	}

	bg_col, fg_col := nation_kit_colors(nname)
	banner_r := rl.Rectangle{cx, 10, cw, 60}
	draw_cm_floating_banner(&app.media, banner_r, bg_col, fg_col, nname)

	// Left [▸] nation quick-switcher (same continent!) & Right Print ▼ (exact CrossOver Poland screen!)
	sw_r := rl.Rectangle{banner_r.x + 6, banner_r.y + 6, 18, 20}
	draw_bevel_rect(sw_r, rl.Color{240, 240, 240, 235}, rl.WHITE, rl.Color{80, 80, 80, 255})
	rl.DrawTriangle({sw_r.x + 6, sw_r.y + 5}, {sw_r.x + 6, sw_r.y + 15}, {sw_r.x + 13, sw_r.y + 10}, rl.BLACK)
	if modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), sw_r) && rl.IsMouseButtonPressed(.LEFT) {
		n_labels := make([dynamic]string, 0, 48, context.temp_allocator)
		checked_i := -1
		for i in 0..<db.nation_count(&app.database) {
			if n, ok := db.nation_at(&app.database, i); ok && n.continent_id == cont_id && len(n.name) > 0 {
				if len(n_labels) >= len(app.nat_switcher_ids) {break}
				app.nat_switcher_ids[len(n_labels)] = n.id
				if n.id == nid {checked_i = len(n_labels)}
				append(&n_labels, latin1_to_utf8(n.name, context.temp_allocator))
			}
		}
		open_dropdown(&app.dropdown, .Nation_Switcher, sw_r, n_labels[:], checked_i)
	}
	pr_r := rl.Rectangle{banner_r.x + banner_r.width - 82, banner_r.y + 6, 76, 20}
	draw_bevel_rect(pr_r, rl.Color{240, 240, 240, 235}, rl.WHITE, rl.Color{80, 80, 80, 255})
	ui_text_center(&app.media, "Print", pr_r.x + pr_r.width * 0.42, pr_r.y + 3, 12, rl.BLACK, .Narrow_Bold)
	rl.DrawTriangle({pr_r.x + pr_r.width - 14, pr_r.y + 7}, {pr_r.x + pr_r.width - 10, pr_r.y + 13}, {pr_r.x + pr_r.width - 6, pr_r.y + 7}, rl.BLACK)
	if modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), pr_r) && rl.IsMouseButtonPressed(.LEFT) {
		pr_items := [5]string{"Squad", "Stats", "Transfers", "Fixtures", "All"}
		open_dropdown(&app.dropdown, .Banner_Print, pr_r, pr_items[:])
	}

	// 5 Top Purple Tabs: Squad | Transfers | Next Match | Fixtures | General Info
	t5 := (cw - 12) / 5
	top_tabs := [5]string{"Squad", "Transfers", "Next Match", "Fixtures", "General Info"}
	for tn, ti in top_tabs {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t5 + 3), tab_y, t5, tab_h}, tn, app.nat_squad_tab == ti) && modal_ok {
			app.nat_squad_tab = ti
			app.list_scroll = 0
		}
	}

	// Grey Toolbar: View ▼ | Sort By ▼ | Filter ▼
	tb_y := tab_y + tab_h + 4
	vw_r := rl.Rectangle{cx, tb_y, 128, 22}
	sb_r := rl.Rectangle{cx + 132, tb_y, 128, 22}
	fl_r := rl.Rectangle{cx + cw - 128, tb_y, 128, 22}
	if draw_cm_dropdown_btn(&app.media, vw_r, "View") && modal_ok {
		v_items := [4]string{"Position(s)", "Stats", "Attributes", "Contract"}
		open_dropdown(&app.dropdown, .Nat_Squad_View, vw_r, v_items[:], 0)
	}
	if draw_cm_dropdown_btn(&app.media, sb_r, "Sort By") && modal_ok {
		s_items := [3]string{"Position(s)", "Name", "Ability"}
		open_dropdown(&app.dropdown, .Nat_Squad_Sort, sb_r, s_items[:], app.nat_squad_sort)
	}
	if draw_cm_dropdown_btn(&app.media, fl_r, "Filter") && modal_ok {
		f_items := [5]string{"All Players", "Goalkeepers", "Defenders", "Midfielders", "Attackers"}
		open_dropdown(&app.dropdown, .Nat_Squad_Filter, fl_r, f_items[:], app.nat_squad_filter)
	}

	py := tb_y + 26
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	if app.nat_squad_tab == 0 {
		// Gather national squad: active-division players first, then full staff.dat players of this nation!
		Nat_Row :: struct {
			name:     string,
			pos_str:  string,
			pos_rank: int,
			ca:       i16,
			active:   bool,
			div_idx:  int,
			team_idx: int,
			player_g: int,
			staff_id: i32,
		}
		seen := make(map[i32]bool, 64, context.temp_allocator)
		rows := make([dynamic]Nat_Row, 0, 64, context.temp_allocator)

		// 1. Active divisions
		for d in 0..<app.mw.active_divisions {
			dw := &app.mw.divisions[d]
			for pr, g in dw.profiles {
				if pr.retired {continue}
				snid, ok_n := app.intl_state.staff_nation_id[pr.staff_id]
				if !ok_n || snid != nid {continue}
				seen[pr.staff_id] = true
				pi_rank := 2
				if pr.gk >= 15 {pi_rank = 0}
				else if pr.defender >= 15 {pi_rank = 1}
				else if pr.attacker >= 15 && pr.midfielder < 15 {pi_rank = 3}
				// Format as "Surname, Initial*"
				full := player_name(app, pr.staff_id)
				disp := full
				if sp := strings.last_index(full, " "); sp > 0 && sp + 1 < len(full) {
					disp = fmt.tprintf("%s, %c*", full[sp+1:], full[0])
				}
				append(&rows, Nat_Row{
					name = disp, pos_str = player_short_pos(pr), pos_rank = pi_rank,
					ca = pr.current_ability, active = true, div_idx = d, team_idx = pr.team_idx,
					player_g = g, staff_id = pr.staff_id,
				})
			}
		}

		// 2. Full database staff.dat players for this nation (so Poland, Brazil, etc. always have full 26-man squads!)
		if len(rows) < 26 {
			// Cache top 48 DB staff indices for the active nation so we don't scan ~80k staff records at 60 FPS
			@(static) nat_cache_nid: i32 = -99999
			@(static) nat_cache_db_len: int = -1
			@(static) nat_cache_staff: [48]int
			@(static) nat_cache_n: int = 0
			if nat_cache_nid != nid || nat_cache_db_len != len(app.database.staff_raw) {
				Cand_Idx :: struct {staff_idx: int, ca: i16}
				cands := make([dynamic]Cand_Idx, 0, 128, context.temp_allocator)
				for si in 0..<db.staff_count(&app.database) {
					st, ok := db.staff_at(&app.database, si)
					if !ok || st.nation_id != nid || st.player_data_id < 0 {continue}
					pi, pok := db.player_at(&app.database, st.player_data_id)
					if !pok || pi.current_ability < 60 {continue}
					append(&cands, Cand_Idx{staff_idx = si, ca = pi.current_ability})
				}
				slice.sort_by(cands[:], proc(a, b: Cand_Idx) -> bool {return a.ca > b.ca})
				nat_cache_n = min(len(cands), len(nat_cache_staff))
				for ci in 0..<nat_cache_n {nat_cache_staff[ci] = cands[ci].staff_idx}
				nat_cache_nid = nid
				nat_cache_db_len = len(app.database.staff_raw)
			}
			for ci in 0..<nat_cache_n {
				if len(rows) >= 26 {break}
				st, ok := db.staff_at(&app.database, nat_cache_staff[ci])
				if !ok || seen[st.id] {continue}
				pi, pok := db.player_at(&app.database, st.player_data_id)
				if !pok {continue}
				fn, _ := db.first_name(&app.database, st.first_name_id)
				sn, _ := db.second_name(&app.database, st.second_name_id)
				sn_u := latin1_to_utf8(sn, context.temp_allocator)
				fn_u := latin1_to_utf8(fn, context.temp_allocator)
				disp := len(fn_u) > 0 ? fmt.tprintf("%s, %c", sn_u, fn_u[0]) : sn_u
				if pi.world_reputation >= 5000 || pi.current_ability >= 135 {
					disp = fmt.tprintf("%s*", disp)
				}
				append(&rows, Nat_Row{
					name = disp, pos_str = db_player_short_pos(pi), pos_rank = db_player_pos_rank(pi),
					ca = pi.current_ability, active = false, div_idx = -1, team_idx = -1,
					player_g = -1, staff_id = st.id,
				})
			}
		}

		// Filter by position
		filt_rows := make([dynamic]Nat_Row, 0, len(rows), context.temp_allocator)
		for r in rows {
			if app.nat_squad_filter > 0 && r.pos_rank != app.nat_squad_filter - 1 {continue}
			append(&filt_rows, r)
		}

		// Sort
		switch app.nat_squad_sort {
		case 0: // Position(s)
			slice.sort_by(filt_rows[:], proc(a, b: Nat_Row) -> bool {
				if a.pos_rank != b.pos_rank {return a.pos_rank < b.pos_rank}
				return a.ca > b.ca
			})
		case 1: // Name
			slice.sort_by(filt_rows[:], proc(a, b: Nat_Row) -> bool {return a.name < b.name})
		case 2: // Ability
			slice.sort_by(filt_rows[:], proc(a, b: Nat_Row) -> bool {return a.ca > b.ca})
		}

		ui_text_center(&app.media, "Position(s)", cx + cw * 0.5, py + 4, 15, th.text_yellow, .Bold, true)
		if len(filt_rows) == 0 {
			ui_text_center(&app.media, fmt.tprintf("No %s players found.", nname), cx + cw * 0.5, py + 60, 15, th.text_muted, .Narrow_Bold, true)
		} else {
			col_w := (cw - 24) * 0.5
			per_col := max(1, (len(filt_rows) + 1) / 2)
			max_vis_r := max(8, int((ph - 30) / 22))
			per_col = min(per_col, max_vis_r)
			mp := rl.GetMousePosition()
			for r, idx in filt_rows {
				ci := idx / per_col
				ri := idx % per_col
				if ci >= 2 {break}
				rx := cx + 8 + f32(ci) * (col_w + 8)
				ry := py + 26 + f32(ri * 22)
				rr := rl.Rectangle{rx, ry, col_w - 4, 20}
				hov := modal_ok && rl.CheckCollisionPointRec(mp, rr)
				if hov {rl.DrawRectangleRec(rr, th.row_hover)}
				draw_cm_blue_badge(&app.media, {rx + 2, ry, 28, 19}, "")
				nm_col := r.active ? (hov ? th.text_yellow : rl.WHITE) : rl.Color{160, 168, 178, 255}
				ui_text(&app.media, r.name, rx + 36, ry + 2, 13, nm_col, .Bold, true)
				ui_text(&app.media, r.pos_str, rx + col_w - 76, ry + 2, 12, th.text_yellow, .Narrow_Bold, true)
				if hov && rl.IsMouseButtonPressed(.LEFT) && r.active && r.player_g >= 0 {
					app.selected_div = r.div_idx
					app.selected_team = r.team_idx
					app.selected_player_g = r.player_g
					switch_view(app, .Player_Profile)
					return
				}
			}
		}
	} else if app.nat_squad_tab == 4 {
		// General Info
		ui_text_center(&app.media, fmt.tprintf("%s — General Info", nname), cx + cw * 0.5, py + 12, 17, th.text_yellow, .Bold, true)
		mgr_txt := (app.mw.board.intl_nation_id == nid) ? manager_full_name(app) : "National Team Manager"
		info := [4][2]string{
			{"Nation",        nname},
			{"Continent",     continent_name_by_id(cont_id)},
			{"Confederation", confed_by_continent(cont_id)},
			{"Manager",       mgr_txt},
		}
		for row, ri in info {
			ry := py + 48 + f32(ri * 28)
			draw_cm_blue_badge(&app.media, {cx + 24, ry, 140, 22}, row[0], th.text_yellow)
			ui_text(&app.media, row[1], cx + 176, ry + 3, 14, rl.WHITE, .Bold, true)
		}
	} else {
		sub_titles := [5]string{"Squad", "International Transfers", "Next International Match", "International Fixtures", "General Info"}
		ui_text_center(&app.media, fmt.tprintf("%s — %s", nname, sub_titles[app.nat_squad_tab % 5]), cx + cw * 0.5, py + 14, 17, th.text_yellow, .Bold, true)
		ui_text_center(&app.media, "No upcoming international fixtures scheduled yet.", cx + cw * 0.5, py + ph * 0.45, 15, rl.WHITE, .Narrow_Bold, true)
	}

	// 5 Bottom Purple Tabs: Tactics ▸ | Training | Last Match | Division | History ▸
	bot_tabs := [5]string{"Tactics", "Training", "Last Match", "Division", "History"}
	for bn, bi in bot_tabs {
		if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t5 + 3), bot_tab_y, t5, bot_tab_h}, bn, false) && modal_ok {
			switch bi {
			case 0: switch_view(app, .Tactics)
			case 3: switch_view(app, .Intl_Tournament)
			case 4: app.global_hist_tab = 0; switch_view(app, .Global_History)
			}
		}
	}
}

// =========================================================================
// 10. Staff Profile & Hiring View (from Player & Staff Search -> Staff)
// =========================================================================

draw_staff_profile_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	st, ok := db.staff_at(&app.database, app.selected_staff_idx)
	if !ok {
		switch_view(app, .Transfers)
		return
	}
	off := app.selected_staff_idx * db.STAFF_DISK_RECORD_SIZE
	job_code := (off + 61 < len(app.database.staff_raw)) ? app.database.staff_raw[off + 61] : 7
	role_s := staff_job_role_name(job_code)
	fn, _ := db.first_name(&app.database, st.first_name_id)
	sn, _ := db.second_name(&app.database, st.second_name_id)
	nm := fmt.tprintf("%s %s", latin1_to_utf8(fn, context.temp_allocator), latin1_to_utf8(sn, context.temp_allocator))
	det := st.club_id >= 0 ? lookup_club_detail(&app.database, st.club_id) : Club_Detail_Info{}
	cname := len(det.short_name) > 0 ? det.short_name : "Unemployed"
	nat_s := "Unknown"
	if nrec, ok_n := db.nation_at(&app.database, int(st.nation_id)); ok_n && len(nrec.name) > 0 {
		nat_s = latin1_to_utf8(nrec.name, context.temp_allocator)
	}

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 0, 148, 255}, rl.WHITE, nm, role_s)
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 40}, "Staff Profile")

	py: f32 = 126
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	rows := [5][2]string{
		{"Name",         nm},
		{"Role",         role_s},
		{"Current Club", cname},
		{"Nationality",  nat_s},
		{"Born",         fmt.tprintf("%d", st.dob.year)},
	}
	for r, ri in rows {
		ry := py + 24 + f32(ri * 34)
		draw_cm_blue_badge(&app.media, {cx + 22, ry, 140, 24}, r[0], th.text_yellow)
		ui_text(&app.media, r[1], cx + 174, ry + 4, 15, rl.WHITE, .Narrow_Bold, true)
	}

	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	can_hire := !app.mw.board.unemployed && !app.has_live_match
	if draw_cm_small_btn(&app.media, {cx + 22, py + 220, 240, 30}, fmt.tprintf("Hire as %s (£50K)", role_s), false, can_hire) && modal_ok && can_hire {
		_, msg := season.hire_staff_member(&app.mw, nm, role_s)
		set_status(app, msg)
	}
}

// =========================================================================
// 11. International & Continental Tournament Bracket View (Competitions ▸)
// =========================================================================

draw_intl_tournament_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	titles := [5]string{
		"FIFA World Cup 2002",
		"UEFA European Championship",
		"Copa America",
		"UEFA Cup",
		"Intercontinental Cup",
	}
	t_idx := clamp(app.intl_tourn_kind, 0, len(titles) - 1)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 64, 148, 255}, rl.WHITE, titles[t_idx])
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 40}, "Knockout Bracket & Fixtures")

	py: f32 = 126
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	// Build 16 authentic participants (nations for international tournaments, top clubs for UEFA/Intercontinental)
	teams := make([dynamic]string, 0, 16, context.temp_allocator)
	if t_idx <= 2 {
		wc := [16]string{"France", "Brazil", "Argentina", "England", "Italy", "Spain", "Germany", "Portugal", "Netherlands", "Sweden", "Denmark", "Ireland", "Uruguay", "Colombia", "Mexico", "Japan"}
		euro := [16]string{"France", "Italy", "Spain", "England", "Germany", "Portugal", "Netherlands", "Czech Rep.", "Sweden", "Denmark", "Croatia", "Turkey", "Belgium", "Poland", "Russia", "Norway"}
		copa := [16]string{"Brazil", "Argentina", "Colombia", "Uruguay", "Paraguay", "Chile", "Ecuador", "Peru", "Mexico", "Honduras", "Costa Rica", "Bolivia", "Venezuela", "USA", "Canada", "Jamaica"}
		src := t_idx == 0 ? wc : (t_idx == 1 ? euro : copa)
		for s in src {append(&teams, s)}
	} else {
		uefa := [16]string{"Inter Milan", "AC Milan", "Valencia", "Chelsea", "Leeds United", "Feyenoord", "Borussia Dortmund", "Parma", "Celtic", "Rangers", "PSV Eindhoven", "Sporting CP", "Bordeaux", "Paris SG", "AEK Athens", "Slavia Prague"}
		for s in uefa {append(&teams, s)}
	}

	ui_text(&app.media, "Round of 16", cx + 18, py + 12, 15, th.text_yellow, .Bold, true)
	ui_text(&app.media, "Quarter-Finals", cx + cw * 0.52, py + 12, 15, th.text_yellow, .Bold, true)
	rl.DrawLine(i32(cx + 12), i32(py + 34), i32(cx + cw - 12), i32(py + 34), th.line_col)

	mw_div := managed_world(app)
	yr := u32(mw_div.today.year)
	qf_teams: [8]string
	for m in 0..<8 {
		h := teams[m * 2]
		a := teams[m * 2 + 1]
		s := (yr * 31 + u32(t_idx * 17 + m * 13)) * 2654435761
		hg := int((s >> 16) % 4)
		ag := int((s >> 20) % 4)
		if hg == ag {hg += 1}
		qf_teams[m] = hg > ag ? h : a
		ry := py + 44 + f32(m * 32)
		draw_cm_blue_badge(&app.media, {cx + 16, ry, 44, 22}, fmt.tprintf("%d-%d", hg, ag))
		ui_text(&app.media, fmt.tprintf("%s vs %s", h, a), cx + 68, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
	}
	for m in 0..<4 {
		h := qf_teams[m * 2]
		a := qf_teams[m * 2 + 1]
		ry := py + 44 + f32(m * 48)
		draw_cm_blue_badge(&app.media, {cx + cw * 0.52, ry, 44, 22}, "QF")
		ui_text(&app.media, fmt.tprintf("%s vs %s", h, a), cx + cw * 0.52 + 52, ry + 3, 14, th.text_cyan, .Narrow_Bold, true)
	}
}

// =========================================================================
// 12. Selected Leagues View (Game Options -> Selected Leagues)
// =========================================================================

draw_selected_leagues_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 0, 148, 255}, rl.WHITE, "Selected Leagues")
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 40}, fmt.tprintf("%d Active Divisions Loaded", app.mw.active_divisions))

	py: f32 = 126
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	ui_text(&app.media, "Division", cx + 16, py + 8, 13, th.text_yellow, .Narrow_Bold, true)
	ui_text(&app.media, "Clubs", cx + 310, py + 8, 13, th.text_yellow, .Narrow_Bold, true)
	ui_text(&app.media, "Leader", cx + 380, py + 8, 13, th.text_yellow, .Narrow_Bold, true)
	ui_text_right(&app.media, "Mode", cx + cw - 20, py + 8, 13, th.text_yellow, .Narrow_Bold, true)
	rl.DrawLine(i32(cx + 10), i32(py + 26), i32(cx + cw - 10), i32(py + 26), th.line_col)

	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	for d in 0..<app.mw.active_divisions {
		dw := &app.mw.divisions[d]
		rows := season.standings(dw, context.temp_allocator)
		leader := len(rows) > 0 ? rows[0].name : "-"
		ry := py + 34 + f32(d * 30)
		rr := rl.Rectangle{cx + 10, ry, cw - 20, 26}
		hov := modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			app.view_div = d
			switch_view(app, .Table)
			return
		}
		ui_text(&app.media, dw.competition_name, cx + 16, ry + 5, 14, hov ? th.text_yellow : rl.WHITE, .Bold, true)
		ui_text(&app.media, fmt.tprintf("%d", len(dw.teams)), cx + 310, ry + 5, 14, th.text_cyan, .Narrow_Bold, true)
		ui_text(&app.media, leader, cx + 380, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
		draw_purple_badge(&app.media, {cx + cw - 116, ry + 2, 102, 22}, app.bg_div_flags[d] ? "Background" : "Foreground")
	}
}

// =========================================================================
// 13. Print / Export Helper (Banner Print ▼ -> opencm0102-export.txt)
// =========================================================================

export_current_view_to_txt :: proc(app: ^App_State) {
	b: strings.Builder
	strings.builder_init(&b, context.temp_allocator)
	if app.view == .Squad {
		sw := &app.mw.divisions[app.selected_div]
		t := sw.teams[app.selected_team]
		fmt.sbprintf(&b, "=== %s %s ===\n", t.name, app.squad_reserves_mode ? "Reserves" : "First Team")
		for pr in sw.profiles {
			if pr.retired || pr.team_idx != app.selected_team {continue}
			if pr.in_reserves != app.squad_reserves_mode {continue}
			fmt.sbprintf(&b, "%-26s %-10s Age:%2d CA:%3d Val:%s\n",
				player_name(app, pr.staff_id), player_pos_str(app, pr), season.player_age(pr, sw.today),
				pr.current_ability, fmt_money(season.estimate_player_value(pr, sw.today)))
		}
	} else {
		dw := &app.mw.divisions[app.view_div]
		fmt.sbprintf(&b, "=== %s Table ===\n", dw.competition_name)
		rows := season.standings(dw, context.temp_allocator)
		for r in rows {
			fmt.sbprintf(&b, "%2d. %-24s P:%2d W:%2d D:%2d L:%2d GD:%+3d Pts:%3d\n",
				r.position, r.name, r.played, r.won, r.drawn, r.lost, r.goals_for - r.goals_against, r.points)
		}
	}
	if vfs.write_entire_string("opencm0102-export.txt", strings.to_string(b)) {
		set_status(app, "Exported report to opencm0102-export.txt!")
	} else {
		set_status(app, "Failed to write opencm0102-export.txt.")
	}
}
