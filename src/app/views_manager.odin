package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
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

@(private="file")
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
@(private="file")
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

	// Build ranking list from active clubs + real managers in staff.dat + human manager
	rows := make([dynamic]Manager_Rank_Row, 0, 160, context.temp_allocator)

	// Map club_id -> manager name from staff.dat (job_for_club == 5 or 11)
	club_mgr := make(map[i32]string, 512, context.temp_allocator)
	for i in 0..<db.staff_count(&app.database) {
		off := i * db.STAFF_DISK_RECORD_SIZE
		if off + db.STAFF_DISK_RECORD_SIZE > len(app.database.staff_raw) {break}
		job := app.database.staff_raw[off + 61]
		if job != 5 && job != 11 {continue}
		st, ok := db.staff_at(&app.database, i)
		if !ok || st.club_id < 0 {continue}
		if _, exists := club_mgr[st.club_id]; exists {continue}
		fn, _ := db.first_name(&app.database, st.first_name_id)
		sn, _ := db.second_name(&app.database, st.second_name_id)
		fn_u := latin1_to_utf8(fn, context.temp_allocator)
		sn_u := latin1_to_utf8(sn, context.temp_allocator)
		club_mgr[st.club_id] = fmt.tprintf("%s %s", fn_u, sn_u)
	}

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
				mn, ok_m := club_mgr[t.club_id]
				if !ok_m || len(mn) == 0 {continue}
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

	// Both players chosen -> 1v1 side-by-side comparison!
	s0 := app.compare_slots[0]
	s1 := app.compare_slots[1]
	d0 := &app.mw.divisions[clamp(s0.div_idx, 0, max(0, app.mw.active_divisions - 1))]
	d1 := &app.mw.divisions[clamp(s1.div_idx, 0, max(0, app.mw.active_divisions - 1))]
	if s0.player_g < 0 || s0.player_g >= len(d0.profiles) || s1.player_g < 0 || s1.player_g >= len(d1.profiles) {
		app.compare_slots[0].valid = false
		app.compare_slots[1].valid = false
		return
	}
	p0 := d0.profiles[s0.player_g]; t0 := d0.teams[p0.team_idx]
	p1 := d1.profiles[s1.player_g]; t1 := d1.teams[p1.team_idx]
	a0 := lookup_player_full_attrs(&app.database, p0.staff_id, p0.current_ability)
	a1 := lookup_player_full_attrs(&app.database, p1.staff_id, p1.current_ability)

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 0, 148, 255}, rl.WHITE, "Player Comparison")

	tb_y: f32 = 78
	if draw_cm_grey_btn(&app.media, {cx + cw - 154, tb_y, 150, 24}, "Clear Comparison", true, 12) && modal_ok {
		app.compare_slots[0].valid = false
		app.compare_slots[1].valid = false
		return
	}
	ui_text(&app.media, fmt.tprintf("%s (%s)", player_name(app, p0.staff_id), t0.name), cx + 10, tb_y + 3, 16, th.text_yellow, .Bold, true)
	ui_text_right(&app.media, fmt.tprintf("%s (%s)", player_name(app, p1.staff_id), t1.name), cx + cw - 166, tb_y + 3, 16, th.text_cyan, .Bold, true)

	py: f32 = 110
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 190})

	// Summary bar
	v0 := season.estimate_player_value(p0, d0.today)
	v1 := season.estimate_player_value(p1, d1.today)
	ui_text(&app.media, fmt.tprintf("Pos: %s  |  Age: %d  |  Val: %s  |  Apps: %d  |  Gls: %d",
		player_pos_str(app, p0), season.player_age(p0, d0.today), fmt_money(v0), p0.appearances, p0.goals),
		cx + 12, py + 10, 13, rl.WHITE, .Narrow_Bold, true)
	ui_text_right(&app.media, fmt.tprintf("Pos: %s  |  Age: %d  |  Val: %s  |  Apps: %d  |  Gls: %d",
		player_pos_str(app, p1), season.player_age(p1, d1.today), fmt_money(v1), p1.appearances, p1.goals),
		cx + cw - 12, py + 10, 13, rl.WHITE, .Narrow_Bold, true)
	rl.DrawLine(i32(cx + 8), i32(py + 32), i32(cx + cw - 8), i32(py + 32), th.line_col)

	// 2-column attribute comparison (18 key attributes)
	Cmp_Attr :: struct {lbl: string, v0, v1: int}
	attrs := [18]Cmp_Attr{
		{"Crossing",     a0.crossing,     a1.crossing},
		{"Dribbling",    a0.dribbling,    a1.dribbling},
		{"Finishing",    a0.finishing,    a1.finishing},
		{"Heading",      a0.heading,      a1.heading},
		{"Long Shots",   a0.long_shots,   a1.long_shots},
		{"Marking",      a0.marking,      a1.marking},
		{"Passing",      a0.passing,      a1.passing},
		{"Tackling",     a0.tackling,     a1.tackling},
		{"Creativity",   a0.creativity,   a1.creativity},
		{"Decisions",    a0.decisions,    a1.decisions},
		{"Flair",        a0.flair,        a1.flair},
		{"Positioning",  a0.positioning,  a1.positioning},
		{"Work Rate",    a0.work_rate,    a1.work_rate},
		{"Acceleration", a0.acceleration, a1.acceleration},
		{"Pace",         a0.pace,         a1.pace},
		{"Stamina",      a0.stamina,      a1.stamina},
		{"Strength",     a0.strength,     a1.strength},
		{"Handling",     a0.handling,     a1.handling},
	}

	col_w := (cw - 24) * 0.5
	for at, idx in attrs {
		col := idx / 9
		row := idx % 9
		bx := cx + 10 + f32(col) * (col_w + 8)
		ry := py + 42 + f32(row * 28)
		c0 := at.v0 > at.v1 ? rl.Color{110, 245, 145, 255} : rl.WHITE
		c1 := at.v1 > at.v0 ? rl.Color{110, 245, 145, 255} : rl.WHITE
		draw_cm_blue_badge(&app.media, {bx, ry, 42, 22}, fmt.tprintf("%d", at.v0), c0)
		ui_text_center(&app.media, at.lbl, bx + col_w * 0.5, ry + 4, 14, th.text_yellow, .Narrow_Bold, true)
		draw_cm_blue_badge(&app.media, {bx + col_w - 42, ry, 42, 22}, fmt.tprintf("%d", at.v1), c1)
	}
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

draw_national_squad_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	b := &app.mw.board
	nname := len(b.intl_nation_name) > 0 ? b.intl_nation_name : "National Team"
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 48, 148, 255}, rl.WHITE, fmt.tprintf("%s National Squad", nname))
	draw_cm_sub_banner(&app.media, {cx, 78, cw, 40}, fmt.tprintf("Manager: %s", manager_full_name(app)))

	py: f32 = 126
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 185})

	Nat_Hit :: struct {div_idx, player_g: int, staff_id: i32, club_name: string, ca: i16}
	hits := make([dynamic]Nat_Hit, 0, 64, context.temp_allocator)
	for d in 0..<app.mw.active_divisions {
		dw := &app.mw.divisions[d]
		for pr, g in dw.profiles {
			if pr.retired {continue}
			nid, ok_n := app.intl_state.staff_nation_id[pr.staff_id]
			if !ok_n || nid != b.intl_nation_id {continue}
			cname := (pr.team_idx >= 0 && pr.team_idx < len(dw.teams)) ? dw.teams[pr.team_idx].name : "Club"
			append(&hits, Nat_Hit{div_idx = d, player_g = g, staff_id = pr.staff_id, club_name = cname, ca = pr.current_ability})
		}
	}
	slice.sort_by(hits[:], proc(a, b: Nat_Hit) -> bool {return a.ca > b.ca})

	if len(hits) == 0 {
		ui_text_center(&app.media, fmt.tprintf("No eligible %s players found in active divisions.", nname), cx + cw * 0.5, py + 60, 16, th.text_muted, .Narrow_Bold, true)
		return
	}
	modal_ok := !app.confirm_quit && app.save_dialog.mode == .None
	vis := max(10, int((ph - 34) / 24))
	draw_cm_scrollbar(&app.media, cx + cw - 22, py + 28, ph - 34, &app.list_scroll, len(hits), vis, !modal_ok)
	off := clamp(app.list_scroll, 0, max(0, len(hits) - vis))

	ui_text(&app.media, "Player", cx + 14, py + 6, 13, th.text_yellow, .Narrow_Bold, true)
	ui_text(&app.media, "Club", cx + 240, py + 6, 13, th.text_yellow, .Narrow_Bold, true)
	ui_text(&app.media, "Pos", cx + 470, py + 6, 13, th.text_yellow, .Narrow_Bold, true)
	ui_text_right(&app.media, "CA", cx + cw - 40, py + 6, 13, th.text_yellow, .Narrow_Bold, true)
	rl.DrawLine(i32(cx + 8), i32(py + 24), i32(cx + cw - 28), i32(py + 24), th.line_col)

	for i in 0..<min(vis, len(hits) - off) {
		h := hits[off + i]
		dw := &app.mw.divisions[h.div_idx]
		pr := dw.profiles[h.player_g]
		ry := py + 28 + f32(i * 24)
		rr := rl.Rectangle{cx + 8, ry, cw - 36, 22}
		hov := modal_ok && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			app.selected_div = h.div_idx
			app.selected_team = pr.team_idx
			app.selected_player_g = h.player_g
			switch_view(app, .Player_Profile)
			return
		}
		ui_text(&app.media, player_name(app, h.staff_id), cx + 14, ry + 3, 14, hov ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, h.club_name, cx + 240, ry + 3, 13, th.text_muted, .Narrow_Bold, true)
		ui_text(&app.media, player_pos_str(app, pr), cx + 470, ry + 3, 13, th.text_yellow, .Narrow_Bold, true)
		ui_text_right(&app.media, fmt.tprintf("%d", h.ca), cx + cw - 40, ry + 3, 13, th.text_cyan, .Narrow_Bold, true)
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
	if os.write_entire_file("opencm0102-export.txt", transmute([]u8)strings.to_string(b)) == nil {
		set_status(app, "Exported report to opencm0102-export.txt!")
	} else {
		set_status(app, "Failed to write opencm0102-export.txt.")
	}
}
