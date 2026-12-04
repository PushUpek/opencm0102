package main

import "core:fmt"
import rl "vendor:raylib"
import season "../sim/season"

// Stages 2 & 3: Authentic CM 01/02 Match Day 1:1 presentation (verified against CrossOver)
//   - Dedicated 6-box match.mbr left sidebar:
//       1. Big Yellow Minute (supports stoppage time 45+/90+)
//       2. <- | -> arrows
//       3. Kick Off Match / Pause Match / Resume Match / Re-start Match / Continue Game
//       4. <Home> Tactics (opens full Tactics view, auto-pauses match)
//       5. <Away> Tactics (opens full Tactics view, auto-pauses match)
//       6. Commentary Speed (green 5-speed flyout popup)
//   - 2-part club-colored Scoreboard with grey beveled score boxes
//   - 4 Top Purple Tabs: Match Overview | Match Stats | Action Zones | Match Report
//   - 4 Bottom Purple Tabs: <Home> Stats | Player Ratings | Latest Scores | <Away> Stats
//   - Iconic central club-colored commentary bar on Match Overview + Last 5 Mins bar +
//     Referee | Attendance | Weather footer + stadium bar (which transforms into live
//     club-colored commentary ticker on all non-Overview tabs!)
//   - Optional 2D Pitch toggle (P key) preserved
//   - Auto-pause + open Tactics on Red Card or Injury for user's team

Match_Sub_View :: enum {
	Overview,
	Stats,
	Action_Zones,
	Match_Report_Tab,
	Home_Stats,
	Player_Ratings,
	Latest_Scores,
	Away_Stats,
}

draw_match_day_sidebar :: proc(app: ^App_State, sb_w, H: f32) {
	th := current_theme(&app.media)
	lm := &app.live_match
	bx: f32 = 5
	bw := sb_w - 11
	in_tac := app.in_match_tactics_side >= 0

	// Box 1: Big Yellow Minute ONLY (authentic match.mbr!)
	_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 46}, fmt.tprintf("%d", lm.minute), "", th.text_yellow)

	// Box 2: Split <- | -> arrows
	_ = draw_cm_arrow_box(&app.media, {bx, 60, bw * 0.5 - 1, 42}, false, false)
	_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 60, bw * 0.5 - 1, 42}, true, false)

	// Box 3: Kick Off Match / Pause Match / Resume Match / Re-start Match / Continue Game
	act_l1 := "Pause"
	act_l2 := "Match"
	if in_tac {
		act_l1 = "Paused"; act_l2 = ""
	} else if lm.phase == .Pre_Match {
		act_l1 = "Kick Off"; act_l2 = "Match"
	} else if lm.phase == .Half_Time {
		act_l1 = "Re-start"; act_l2 = "Match"
	} else if lm.phase == .Full_Time {
		act_l1 = "Continue"; act_l2 = "Game"
	} else if !app.match_playing {
		act_l1 = "Resume"; act_l2 = "Match"
	}
	if draw_cm_sidebar_box(&app.media, {bx, 106, bw, 46}, act_l1, act_l2, th.text_white, false, !in_tac) && !app.confirm_quit && !in_tac {
		app.match_speed_popup = false
		lw := &app.mw.divisions[app.live_match_div]
		if lm.phase == .Pre_Match || lm.phase == .Half_Time {
			_ = season.step_live_match_minute(lw, lm, app.random_table)
			app.match_playing = true
		} else if lm.phase == .Full_Time {
			finish_live_match_to_results(app)
			return
		} else {
			app.match_playing = !app.match_playing
		}
	}

	// Box 4: <Home> Tactics (queued until next stoppage in play when match is running — authentic CM 01/02!)
	dis_col := rl.Color{92, 108, 168, 255}
	h_nm := season.ctx_home(&lm.ctx)
	h_short := len(h_nm) > 12 ? h_nm[:12] : h_nm
	h_pend := app.pending_tactics_side == 0
	if draw_cm_sidebar_box(&app.media, {bx, 156, bw, 46}, h_pend ? "Tactics" : h_short, h_pend ? "Pending..." : "Tactics", !in_tac ? (h_pend ? th.text_yellow : th.text_white) : dis_col, h_pend, !in_tac) && !app.confirm_quit && !in_tac {
		app.match_speed_popup = false
		if app.match_playing && (lm.phase == .First_Half || lm.phase == .Second_Half) {
			if app.pending_tactics_side == 0 {
				app.pending_tactics_side = -1
			} else {
				app.pending_tactics_side = 0
				app.pending_tactics_since_min = lm.minute
			}
		} else {
			app.match_playing = false
			app.in_match_tactics_side = 0
			app.pending_tactics_side = -1
			app.sub_out_slot = -1
		}
	}

	// Box 5: <Away> Tactics
	a_nm := season.ctx_away(&lm.ctx)
	a_short := len(a_nm) > 12 ? a_nm[:12] : a_nm
	a_pend := app.pending_tactics_side == 1
	if draw_cm_sidebar_box(&app.media, {bx, 206, bw, 46}, a_pend ? "Tactics" : a_short, a_pend ? "Pending..." : "Tactics", !in_tac ? (a_pend ? th.text_yellow : th.text_white) : dis_col, a_pend, !in_tac) && !app.confirm_quit && !in_tac {
		app.match_speed_popup = false
		if app.match_playing && (lm.phase == .First_Half || lm.phase == .Second_Half) {
			if app.pending_tactics_side == 1 {
				app.pending_tactics_side = -1
			} else {
				app.pending_tactics_side = 1
				app.pending_tactics_since_min = lm.minute
			}
		} else {
			app.match_playing = false
			app.in_match_tactics_side = 1
			app.pending_tactics_side = -1
			app.sub_out_slot = -1
		}
	}

	// Box 6: Commentary Speed (opens authentic green 5-speed flyout + optional 2D Pitch toggle!)
	if draw_cm_sidebar_box(&app.media, {bx, 256, bw, 46}, "Commentary", "Speed", !in_tac ? th.text_white : dis_col, app.match_speed_popup, !in_tac) && !app.confirm_quit && !in_tac {
		app.match_speed_popup = !app.match_speed_popup
	}
	_ = H
}

compute_live_rating :: proc(lm: ^season.Live_Match_State, side: int, staff_id: i32, slot: int) -> int {
	base := 6
	if slot >= 0 && slot < 11 && lm.pstats[side][slot].rating >= 4 {
		base = lm.pstats[side][slot].rating
	}
	if lm.goals[side] > lm.goals[1 - side] && base < 7 {base = 7}
	_ = staff_id
	return clamp(base, 4, 10)
}

@(private)
latest_commentary_bar :: proc(app: ^App_State) -> (text: string, side: int, is_goal: bool) {
	lm := &app.live_match
	if len(lm.events) == 0 {
		return season.ctx_venue(&lm.ctx), -1, false
	}
	ev := lm.events[len(lm.events) - 1]
	if ev.kind == .Half_Time || ev.kind == .Full_Time || ev.kind == .Kick_Off {
		return season.ctx_venue(&lm.ctx), -1, false
	}
	line, _, goal := format_event_line(app, ev)
	// Strip leading minute prefix for clean central CM 01/02 banner
	if len(line) > 5 && line[2] == '\'' {
		line = line[5:]
	}
	return line, ev.side, goal
}

// In-Match Tactics overlay (1:1 CrossOver CM 01/02: 4-button grey toolbar, aligned 4-4-2 header
// + Overview/With Ball/Without Ball tabs, real shirt numbers, yellow surnames, Cancel | Ok!)
@(private)
draw_in_match_tactics_view :: proc(app: ^App_State, cx, cw, tab_y, bot_bar_y: f32) {
	th := current_theme(&app.media)
	lw := &app.mw.divisions[app.live_match_div]
	lm := &app.live_match
	side := clamp(app.in_match_tactics_side, 0, 1)
	sq := &lm.squads[side]
	tname := side == 0 ? season.ctx_home(&lm.ctx) : season.ctx_away(&lm.ctx)
	club_id := side == 0 ? lm.ctx.home_club_id : lm.ctx.away_club_id
	kit := club_kit_colors(&app.media, club_id)
	is_user := side == lm.user_side

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, side == 1 ? rl.Color{244, 244, 248, 255} : kit.bg, side == 1 ? rl.BLACK : kit.fg, fmt.tprintf("%s Tactics", tname))

	// Classic 4-button grey beveled toolbar (Tactics ▼ | View ▼ | Last Match | Edit ▼) — exact CrossOver!
	opt_y := tab_y
	tac_r := rl.Rectangle{cx, opt_y, 146, 24}
	view_r := rl.Rectangle{cx + 150, opt_y, 146, 24}
	lm_r := rl.Rectangle{cx + cw - 296, opt_y, 144, 24}
	ed_r := rl.Rectangle{cx + cw - 148, opt_y, 148, 24}

	if draw_cm_dropdown_btn(&app.media, tac_r, "Tactics") && !app.confirm_quit && is_user {
		names_pct := make([]string, min(24, len(app.pct_tactics)), context.temp_allocator)
		for i in 0..<len(names_pct) {names_pct[i] = app.pct_tactics[i].name}
		open_dropdown(&app.dropdown, .Tactics_Pct, tac_r, names_pct)
	}
	tv_names := [4]string{"Ratings", "Condition", "Ability", "Position"}
	if draw_cm_dropdown_btn(&app.media, view_r, fmt.tprintf("View: %s", tv_names[app.tactics_view_mode % 4])) && !app.confirm_quit {
		open_dropdown(&app.dropdown, .Tactics_View, view_r, tv_names[:])
	}
	_ = draw_cm_grey_btn(&app.media, lm_r, "Last Match", false, 13)
	if draw_cm_dropdown_btn(&app.media, ed_r, "Edit") && !app.confirm_quit && is_user {
		pass_arr := [4]string{"Mixed", "Short", "Direct", "Long Ball"}
		inst_items := [7]string{
			fmt.tprintf("Mentality: %s", season.mentality_name(sq.tactic.mentality)),
			sq.tactic.tackling == .Hard ? "Tackling: Hard" : "Tackling: Normal",
			fmt.tprintf("Passing: %s", pass_arr[app.tactic_passing % 4]),
			app.tactic_pressing ? "Pressing: ON" : "Pressing: OFF",
			app.tactic_offside ? "Offside Trap: ON" : "Offside Trap: OFF",
			app.tactic_counter ? "Counter Attack: ON" : "Counter Attack: OFF",
			"Auto Pick Best XI",
		}
		open_dropdown(&app.dropdown, .Tactics_Edit, ed_r, inst_items[:])
	}

	if len(lm.auto_pause_reason) > 0 && is_user {
		rl.DrawRectangle(i32(cx), i32(opt_y + 28), i32(cw), 22, th.cm_crimson)
		ui_text_center(&app.media, lm.auto_pause_reason, cx + cw * 0.5, opt_y + 31, 13, th.text_yellow, .Bold, true)
	}

	// Sync user tactic if edited from dropdown
	if is_user && (sq.tactic.formation != app.user_tactic.formation || sq.tactic.mentality != app.user_tactic.mentality || sq.tactic.tackling != app.user_tactic.tackling) {
		sq.tactic = app.user_tactic
		season.apply_tactic_to_arena(lm.full_engine, side, sq.tactic)
	}

	body_y := opt_y + (len(lm.auto_pause_reason) > 0 && is_user ? f32(54) : f32(30))
	body_h := bot_bar_y - body_y - 8
	left_w := cw * 0.50 - 6
	hdr_h: f32 = 30

	rx_p := cx + left_w + 12
	rw_p := cw - left_w - 12
	px := i32(rx_p); py := i32(body_y + hdr_h + 2); pw := i32(rw_p); ph := i32(body_h - hdr_h - 2)
	coords := formation_coords(sq.tactic.formation)
	if is_user && app.tactics_tab > 0 && app.selected_pct_idx >= 0 && app.selected_pct_idx < len(app.pct_tactics) {
		pt := app.pct_tactics[app.selected_pct_idx]
		if app.tactics_tab == 1 {coords = pt.with_ball}
		else if app.tactics_tab == 2 {coords = pt.without_ball}
	}
	circle_pts: [11]rl.Vector2
	for s in 0..<11 {
		circle_pts[s] = {f32(px + 14) + coords[s][0] * f32(pw - 28), f32(py + 14) + coords[s][1] * f32(ph - 36)}
	}

	// Left half: aligned grey formation header ("4-4-2") + player list with REAL shirt numbers!
	rl.DrawRectangle(i32(cx), i32(body_y), i32(left_w), i32(hdr_h), rl.Color{74, 78, 84, 185})
	ui_text_center(&app.media, season.formation_name(sq.tactic.formation), cx + left_w * 0.5, body_y + 5, 18, th.text_yellow, .Bold, true)
	rl.DrawRectangle(i32(cx), i32(body_y + hdr_h + 2), i32(left_w), i32(body_h - hdr_h - 2), th.panel_bg)

	max_u := sq.max_subs_used > 0 ? sq.max_subs_used : 3
	max_named := sq.max_subs_named > 0 ? sq.max_subs_named : 5
	total_slots := 11 + max(max_named, sq.bench_n)
	row_h := min(f32(22), (body_h - hdr_h - 10) / f32(max(16, total_slots)))
	list_y0 := body_y + hdr_h + 6

	// Helper: find active pitch slot 0..10 currently occupied by original starter i (or -1 if subbed off)
	orig_active_slot :: proc(sq: ^season.Live_Squad, oi: int) -> int {
		if sq.orig_sub_off_min[oi] > 0 {return -1}
		g := sq.orig_starters[oi]
		for k in 0..<sq.starter_n {
			if sq.starters[k] == g {return k}
		}
		return -1
	}

	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None
	mp := rl.GetMousePosition()
	is_dragging := !ui_blocked && app.tactic_drag_slot >= 0 && rl.IsMouseButtonDown(.LEFT) &&
		(abs(mp.x - app.tactic_drag_start.x) > 4 || abs(mp.y - app.tactic_drag_start.y) > 4)
	drop_target := -1
	if app.tactic_drag_slot >= 0 && rl.IsMouseButtonReleased(.LEFT) {
		dragged_dist := abs(mp.x - app.tactic_drag_start.x) > 4 || abs(mp.y - app.tactic_drag_start.y) > 4
		if dragged_dist && !ui_blocked {
			// Find which active slot (0..10) or unused bench slot (11+b) the cursor was released over
			for oi in 0..<sq.starter_n {
				ry := list_y0 + f32(oi) * row_h
				if rl.CheckCollisionPointRec(mp, {cx + 4, ry, left_w - 8, row_h}) {
					aslot := orig_active_slot(sq, oi)
					if aslot >= 0 {drop_target = aslot}
					break
				}
			}
			if drop_target < 0 {
				for b in 0..<sq.bench_n {
					ry := list_y0 + f32(11 + b) * row_h
					if rl.CheckCollisionPointRec(mp, {cx + 4, ry, left_w - 8, row_h}) {
						if sq.bench_on_slot[b] >= 0 {
							drop_target = sq.bench_on_slot[b] // active sub on pitch
						} else if !sq.bench_used[b] {
							drop_target = 11 + b // unused substitute
						}
						break
					}
				}
			}
			// Also allow dropping directly onto a pitch circle!
			if drop_target < 0 {
				best_d2: f32 = 24 * 24
				for s in 0..<sq.starter_n {
					if sq.sent_off[s] {continue}
					dx := mp.x - circle_pts[s].x
					dy := mp.y - circle_pts[s].y
					d2 := dx*dx + dy*dy
					if d2 <= best_d2 {
						best_d2 = d2
						drop_target = s
					}
				}
			}
			src := app.tactic_drag_slot
			if drop_target >= 0 && drop_target != src && is_user && lm.phase != .Full_Time {
				if src < 11 && drop_target < 11 {
					// Active pitch slot <-> Active pitch slot positional swap!
					if !sq.sent_off[src] && !sq.sent_off[drop_target] {
						sq.starters[src], sq.starters[drop_target] = sq.starters[drop_target], sq.starters[src]
						if sq.captain_slot == src {sq.captain_slot = drop_target}
						else if sq.captain_slot == drop_target {sq.captain_slot = src}
						for b in 0..<sq.bench_n {
							if sq.bench_on_slot[b] == src {sq.bench_on_slot[b] = drop_target}
							else if sq.bench_on_slot[b] == drop_target {sq.bench_on_slot[b] = src}
						}
					}
				} else if src < 11 && drop_target >= 11 {
					// Drag active player -> unused bench (substitution!)
					bi := drop_target - 11
					if !sq.sent_off[src] && bi < sq.bench_n && !sq.bench_used[bi] && sq.subs_made < max_u {
						if season.make_substitution(lw, lm, side, src, bi) {
							app.sub_out_slot = -1
							lm.auto_pause_reason = ""
						}
					}
				} else if src >= 11 && drop_target < 11 {
					// Drag unused bench -> active player (substitution!)
					bi := src - 11
					if !sq.sent_off[drop_target] && bi < sq.bench_n && !sq.bench_used[bi] && sq.subs_made < max_u {
						if season.make_substitution(lw, lm, side, drop_target, bi) {
							app.sub_out_slot = -1
							lm.auto_pause_reason = ""
						}
					}
				}
			}
		}
		app.tactic_drag_slot = -1
		app.sub_out_slot = -1
		is_dragging = false
	}

	sub_amber := rl.Color{235, 160, 48, 255}
	sub_grey  := rl.Color{135, 140, 148, 255}

	// Rows 0..10: Original starting XI in kickoff order (subbed-off players stay greyed out with "sub <min>"!)
	for oi in 0..<sq.starter_n {
		g := sq.orig_starters[oi]
		pr := lw.profiles[g]
		ps := lw.players[g]
		ry := list_y0 + f32(oi) * row_h
		rr := rl.Rectangle{cx + 4, ry, left_w - 8, row_h - 1}
		hov_s := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)
		is_sub_off := sq.orig_sub_off_min[oi] > 0
		cur_slot := orig_active_slot(sq, oi)
		is_sent_off := cur_slot >= 0 && sq.sent_off[cur_slot]
		can_interact := is_user && !is_sub_off && cur_slot >= 0 && !is_sent_off && lm.phase != .Full_Time

		sel := can_interact && is_dragging && app.tactic_drag_slot == cur_slot
		if sel {rl.DrawRectangleRec(rr, th.cm_crimson)}
		else if is_dragging && hov_s && can_interact && app.tactic_drag_slot != cur_slot {
			rl.DrawRectangleRec(rr, rl.Color{0, 128, 48, 200})
			rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)
		} else if hov_s && can_interact {
			rl.DrawRectangleRec(rr, th.row_hover)
		}
		if can_interact && hov_s && rl.IsMouseButtonPressed(.LEFT) {
			app.tactic_drag_slot = cur_slot
			app.tactic_drag_start = mp
		}
		if can_interact && hov_s && rl.IsMouseButtonPressed(.RIGHT) {
			sq.captain_slot = cur_slot
		}

		sh_num := player_shirt_num(app, pr.staff_id, oi + 1)
		draw_cm_blue_badge(&app.media, {cx + 6, ry, 34, row_h - 2}, fmt.tprintf("%d", sh_num))
		if is_sent_off {
			rl.DrawRectangle(i32(cx + 43), i32(ry + 2), 10, i32(row_h - 5), rl.Color{225, 24, 24, 255})
		}
		nm_col := (is_sub_off || is_sent_off) ? sub_grey : (ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : rl.WHITE)
		ui_text(&app.media, player_name(app, pr.staff_id), cx + 56, ry + 2, 13, nm_col, .Narrow_Bold, true)

		if is_sub_off {
			ui_text(&app.media, fmt.tprintf("sub %d", sq.orig_sub_off_min[oi]), cx + left_w - 78, ry + 2, 12, sub_amber, .Narrow_Bold)
		} else if cur_slot >= 0 {
			if cur_slot == sq.captain_slot {
				ui_text(&app.media, "capt", cx + left_w - 86, ry + 2, 12, th.text_yellow, .Narrow_Bold)
			}
			if is_sent_off {
				ui_text(&app.media, fmt.tprintf("off %d", sq.sent_off_min[cur_slot]), cx + left_w - 64, ry + 2, 11, rl.WHITE, .Narrow_Bold)
			}
		}

		// Single clean right-hand stat column driven by View ▼ (default = Ratings in cyan, exact CrossOver!)
		switch app.tactics_view_mode % 4 {
		case 0:
			rat := is_sub_off ? (sq.orig_sub_off_rat[oi] > 0 ? sq.orig_sub_off_rat[oi] : 6) : compute_live_rating(lm, side, pr.staff_id, max(0, cur_slot))
			ui_text_right(&app.media, fmt.tprintf("%d", rat), cx + left_w - 8, ry + 2, 14, th.text_cyan, .Bold)
		case 1:
			ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + left_w - 8, ry + 2, 13, rl.Color{136, 240, 168, 255}, .Narrow_Bold)
		case 2:
			ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), cx + left_w - 8, ry + 2, 13, th.text_yellow, .Narrow_Bold)
		case 3:
			ui_text_right(&app.media, player_pos_str(app, pr), cx + left_w - 8, ry + 2, 12, th.text_yellow, .Narrow_Bold)
		}
	}

	// Rows 11..: Bench substitutes (on-pitch subs turn bright white with "on <min>" + live cyan rating!)
	for b in 0..<max(max_named, sq.bench_n) {
		ry := list_y0 + f32(11 + b) * row_h
		if b < sq.bench_n {
			g := sq.bench[b]
			pr := lw.profiles[g]
			ps := lw.players[g]
			br := rl.Rectangle{cx + 4, ry, left_w - 8, row_h - 1}
			hov_b := !ui_blocked && rl.CheckCollisionPointRec(mp, br)
			is_on_pitch := sq.bench_on_slot[b] >= 0
			is_sub_back_off := sq.bench_sub_off_min[b] > 0
			cur_slot := sq.bench_on_slot[b]
			is_sent_off := is_on_pitch && sq.sent_off[cur_slot]
			can_drag_unused := is_user && !sq.bench_used[b] && sq.subs_made < max_u && lm.phase != .Full_Time
			can_drag_active := is_user && is_on_pitch && !is_sent_off && lm.phase != .Full_Time
			row_drag_id := is_on_pitch ? cur_slot : (11 + b)

			if is_dragging && ((can_drag_active && app.tactic_drag_slot == cur_slot) || (can_drag_unused && app.tactic_drag_slot == 11 + b)) {
				rl.DrawRectangleRec(br, th.cm_crimson)
			} else if is_dragging && hov_b && ((can_drag_unused && app.tactic_drag_slot < 11) || (can_drag_active && app.tactic_drag_slot != cur_slot)) {
				rl.DrawRectangleRec(br, rl.Color{0, 148, 56, 220})
				rl.DrawRectangleLinesEx(br, 1, th.text_yellow)
			} else if hov_b && (can_drag_unused || can_drag_active) {
				rl.DrawRectangleRec(br, th.row_hover)
			}
			if hov_b && (can_drag_unused || can_drag_active) && rl.IsMouseButtonPressed(.LEFT) {
				app.tactic_drag_slot = row_drag_id
				app.tactic_drag_start = mp
			}
			if can_drag_active && hov_b && rl.IsMouseButtonPressed(.RIGHT) {
				sq.captain_slot = cur_slot
			}

			sh_num := player_shirt_num(app, pr.staff_id, 12 + b)
			draw_cm_blue_badge(&app.media, {cx + 6, ry, 34, row_h - 2}, fmt.tprintf("%d", sh_num), th.text_white)
			if is_sent_off {
				rl.DrawRectangle(i32(cx + 43), i32(ry + 2), 10, i32(row_h - 5), rl.Color{225, 24, 24, 255})
			}
			col := is_on_pitch ? (is_sent_off ? sub_grey : (ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : rl.WHITE)) : (is_sub_back_off ? sub_grey : th.text_muted)
			ui_text(&app.media, player_name(app, pr.staff_id), cx + 56, ry + 2, 13, col, .Narrow_Bold, true)

			if is_sub_back_off {
				ui_text(&app.media, fmt.tprintf("sub %d", sq.bench_sub_off_min[b]), cx + left_w - 78, ry + 2, 12, sub_amber, .Narrow_Bold)
			} else if is_on_pitch {
				if cur_slot == sq.captain_slot {
					ui_text(&app.media, "capt", cx + left_w - 112, ry + 2, 12, th.text_yellow, .Narrow_Bold)
				}
				ui_text(&app.media, fmt.tprintf("on %d", sq.bench_on_min[b]), cx + left_w - 78, ry + 2, 12, sub_amber, .Narrow_Bold)
			}

			switch app.tactics_view_mode % 4 {
			case 0:
				if is_on_pitch {
					rat := compute_live_rating(lm, side, pr.staff_id, cur_slot)
					ui_text_right(&app.media, fmt.tprintf("%d", rat), cx + left_w - 8, ry + 2, 14, th.text_cyan, .Bold)
				} else if is_sub_back_off {
					rat := sq.bench_sub_off_rat[b] > 0 ? sq.bench_sub_off_rat[b] : 6
					ui_text_right(&app.media, fmt.tprintf("%d", rat), cx + left_w - 8, ry + 2, 14, th.text_cyan, .Bold)
				}
			case 1:
				ui_text_right(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + left_w - 8, ry + 2, 13, rl.Color{136, 240, 168, 255}, .Narrow_Bold)
			case 2:
				ui_text_right(&app.media, fmt.tprintf("%d", pr.current_ability), cx + left_w - 8, ry + 2, 13, th.text_yellow, .Narrow_Bold)
			case 3:
				ui_text_right(&app.media, player_pos_str(app, pr), cx + left_w - 8, ry + 2, 12, th.text_yellow, .Narrow_Bold)
			}
		} else {
			// Empty dark-blue sub slots (exact CrossOver!)
			draw_cm_blue_badge(&app.media, {cx + 6, ry, 34, row_h - 2}, "", th.text_muted)
		}
	}

	// Right half: 3 purple tabs (Overview | With Ball | Without Ball) aligned with left header!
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
	pln := rl.Color{0, 178, 0, 240}
	rl.DrawRectangleLines(px + 8, py + 8, pw - 16, ph - 16, pln)
	rl.DrawLine(px + 8, py + ph/2, px + pw - 8, py + ph/2, pln)
	rl.DrawCircleLines(px + pw/2, py + ph/2, 42, pln)
	rl.DrawRectangleLines(px + pw/4, py + 8, pw/2, 62, pln)
	rl.DrawRectangleLines(px + pw/4, py + ph - 70, pw/2, 62, pln)
	rl.DrawRectangleLines(px + pw*3/8, py + 8, pw/4, 22, pln)
	rl.DrawRectangleLines(px + pw*3/8, py + ph - 30, pw/4, 22, pln)

	for s in 0..<sq.starter_n {
		if sq.sent_off[s] {continue} // Sent-off player removed from pitch!
		sx := circle_pts[s].x
		sy := circle_pts[s].y
		dx := mp.x - sx
		dy := mp.y - sy
		hov_c := !ui_blocked && (dx*dx + dy*dy) <= 22*22
		is_src_c := is_user && is_dragging && app.tactic_drag_slot == s
		can_drop_c := is_user && is_dragging && !is_src_c && hov_c && lm.phase != .Full_Time
		if is_user && hov_c && rl.IsMouseButtonPressed(.LEFT) && lm.phase != .Full_Time {
			app.tactic_drag_slot = s
			app.tactic_drag_start = mp
		}
		if can_drop_c {
			rl.DrawCircle(i32(sx), i32(sy), 18, rl.Color{0, 180, 64, 170})
			rl.DrawCircleLines(i32(sx), i32(sy), 18, th.text_yellow)
		} else if is_src_c {
			rl.DrawCircle(i32(sx), i32(sy), 17, rl.Color{198, 24, 24, 170})
			rl.DrawCircleLines(i32(sx), i32(sy), 17, th.text_yellow)
		}
		c_fill := s == 0 ? rl.Color{0, 148, 0, 255} : (side == 1 ? rl.WHITE : kit.bg)
		c_ring := s == 0 ? rl.BLACK : (side == 1 ? rl.BLACK : kit.fg)
		sh_num := player_shirt_num(app, lw.profiles[sq.starters[s]].staff_id, s + 1)
		rl.DrawCircle(i32(sx), i32(sy), 13, c_fill)
		rl.DrawCircleLines(i32(sx), i32(sy), 13, c_ring)
		ui_text_center(&app.media, fmt.tprintf("%d", sh_num), sx, sy - 6, 12, c_ring, .Narrow_Bold, false)
		// Crisp yellow SURNAME only underneath circle (exact CrossOver!)
		snm := player_surname(app, lw.profiles[sq.starters[s]].staff_id)
		ui_text_center(&app.media, snm, sx, sy + 14, 11, th.text_yellow, .Narrow_Bold, true)
	}

	// Floating drag ghost pill rendered LAST so it floats cleanly above both list and pitch!
	if is_dragging {
		drag_g := -1
		if app.tactic_drag_slot >= 0 && app.tactic_drag_slot < sq.starter_n {
			drag_g = sq.starters[app.tactic_drag_slot]
		} else if app.tactic_drag_slot >= 11 && app.tactic_drag_slot - 11 < sq.bench_n {
			drag_g = sq.bench[app.tactic_drag_slot - 11]
		}
		if drag_g >= 0 && drag_g < len(lw.profiles) {
			dp := lw.profiles[drag_g]
			lbl := fmt.tprintf("%s (%s)", player_name(app, dp.staff_id), player_pos_str(app, dp))
			gw := max(f32(150), ui_measure(&app.media, lbl, 13, .Narrow_Bold) + 20)
			gr := rl.Rectangle{mp.x + 12, mp.y - 12, gw, 24}
			draw_bevel_rect(gr, rl.Color{0, 0, 148, 240}, th.text_yellow, rl.BLACK)
			ui_text(&app.media, lbl, gr.x + 10, gr.y + 4, 13, th.text_yellow, .Narrow_Bold, true)
		}
	}
}

draw_match_day_view :: proc(app: ^App_State, cx, cw, tab_y, bot_bar_y: f32) {
	if !app.has_live_match {
		switch_view(app, .Table)
		return
	}
	th := current_theme(&app.media)
	lw := &app.mw.divisions[app.live_match_div]
	lm := &app.live_match

	// Auto-pause & open user Tactics on Red Card or Injury!
	if len(lm.auto_pause_reason) > 0 && app.in_match_tactics_side < 0 && lm.user_side >= 0 {
		app.match_playing = false
		app.in_match_tactics_side = lm.user_side
		app.sub_out_slot = -1
	}

	// Optional P key toggles 2D Pitch overlay on Overview
	if !app.confirm_quit && rl.IsKeyPressed(.P) {
		app.match_show_pitch = !app.match_show_pitch
	}

	if app.in_match_tactics_side >= 0 {
		draw_in_match_tactics_view(app, cx, cw, tab_y, bot_bar_y)
		return
	}

	h_kit := club_kit_colors(&app.media, lm.ctx.home_club_id)
	// Away team uses crisp white/black away strip if kit colors clash with home!
	a_kit := club_kit_colors(&app.media, lm.ctx.away_club_id)
	if abs(int(h_kit.bg.r) - int(a_kit.bg.r)) + abs(int(h_kit.bg.g) - int(a_kit.bg.g)) + abs(int(h_kit.bg.b) - int(a_kit.bg.b)) < 120 {
		a_kit.bg = rl.Color{244, 244, 248, 255}
		a_kit.fg = rl.BLACK
	}

	// SPACE shortcut for Kick Off / Pause / Resume / Re-start / Continue Game
	if !app.confirm_quit && rl.IsKeyPressed(.SPACE) {
		if lm.phase == .Pre_Match || lm.phase == .Half_Time {
			_ = season.step_live_match_minute(lw, lm, app.random_table)
			app.match_playing = true
		} else if lm.phase == .Full_Time {
			finish_live_match_to_results(app)
			return
		} else {
			app.match_playing = !app.match_playing
		}
	}

	// 1. AUTHENTIC 2-PART CM 01/02 SCOREBOARD (club-colored panels + grey beveled score boxes!)
	half_w := (cw - 4) * 0.5
	score_box: f32 = 46
	draw_bevel_rect({cx, 10, half_w, 58}, h_kit.bg, rl.WHITE, rl.BLACK)
	ui_text(&app.media, season.ctx_home(&lm.ctx), cx + 14, 24, 26, h_kit.fg, .Bold, true)
	draw_bevel_rect({cx + half_w - score_box - 5, 15, score_box, 48}, rl.Color{220, 222, 226, 255}, rl.WHITE, rl.Color{64, 64, 64, 255})
	ui_text_center(&app.media, fmt.tprintf("%d", lm.goals[0]), cx + half_w - score_box * 0.5 - 5, 24, 28, rl.BLACK, .Bold, false)

	rx_sc := cx + half_w + 4
	draw_bevel_rect({rx_sc, 10, half_w, 58}, a_kit.bg, rl.WHITE, rl.BLACK)
	ui_text(&app.media, season.ctx_away(&lm.ctx), rx_sc + 14, 24, 26, a_kit.fg, .Bold, true)
	draw_bevel_rect({rx_sc + half_w - score_box - 5, 15, score_box, 48}, rl.Color{220, 222, 226, 255}, rl.WHITE, rl.Color{64, 64, 64, 255})
	ui_text_center(&app.media, fmt.tprintf("%d", lm.goals[1]), rx_sc + half_w - score_box * 0.5 - 5, 24, 28, rl.BLACK, .Bold, false)

	// 2. TOP 4 PURPLE TABS (Match Overview | Match Stats | Action Zones | Match Report)
	t4 := (cw - 9) / 4
	tab_h: f32 = 32
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t4, tab_h}, "Match Overview", app.match_sub_view == .Overview) && !app.confirm_quit {app.match_sub_view = .Overview; app.list_scroll = 0}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, tab_y, t4, tab_h}, "Match Stats", app.match_sub_view == .Stats) && !app.confirm_quit {app.match_sub_view = .Stats}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, tab_y, t4, tab_h}, "Action Zones", app.match_sub_view == .Action_Zones) && !app.confirm_quit {app.match_sub_view = .Action_Zones}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, tab_y, t4, tab_h}, "Match Report", app.match_sub_view == .Match_Report_Tab) && !app.confirm_quit {app.match_sub_view = .Match_Report_Tab; app.list_scroll = 0}

	// Bottom 4 purple tabs sit right above the stadium/commentary bar!
	bot_tab_h: f32 = 30
	bot_tab_y := bot_bar_y - bot_tab_h - 6
	top_y := tab_y + tab_h + 6
	body_h := bot_tab_y - top_y - 6

	tot_poss := max(1, lm.possession_ticks[0] + lm.possession_ticks[1])
	h_poss := lm.possession_ticks[0] * 100 / tot_poss
	comm_txt, comm_side, comm_goal := latest_commentary_bar(app)

	switch app.match_sub_view {
	case .Overview:
		// Phase header ("Kick Off" / "First Half" / "Half Time" / "Second Half" / "Full Time")
		phase_lbl := "Kick Off"
		switch lm.phase {
		case .Pre_Match:   phase_lbl = "Kick Off"
		case .First_Half:  phase_lbl = "First Half"
		case .Half_Time:   phase_lbl = "Half Time"
		case .Second_Half: phase_lbl = "Second Half"
		case .Full_Time:   phase_lbl = "Full Time"
		}
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), 32, rl.Color{14, 18, 26, 175})
		ui_text_center(&app.media, phase_lbl, cx + cw * 0.5, top_y + 5, 22, th.text_yellow, .Bold, true)

		// Date (cyan left) + Competition / HT score (cyan right)
		meta_y := top_y + 34
		rl.DrawRectangle(i32(cx), i32(meta_y), 188, 22, rl.Color{10, 14, 22, 180})
		ui_text(&app.media, fmt_cm_date(lw.today), cx + 8, meta_y + 4, 13, th.text_cyan, .Narrow_Bold, true)
		comp_r_txt := season.ctx_comp(&lm.ctx)
		if lm.phase == .Half_Time || lm.phase == .Second_Half || lm.phase == .Full_Time {
			comp_r_txt = fmt.tprintf("%s / HT %d-%d", season.ctx_comp(&lm.ctx), lm.ht_goals[0], lm.ht_goals[1])
		}
		rl.DrawRectangle(i32(cx + cw - 208), i32(meta_y), 208, 22, rl.Color{10, 14, 22, 180})
		ui_text_right(&app.media, comp_r_txt, cx + cw - 8, meta_y + 4, 13, th.text_cyan, .Narrow_Bold, true)

		// Main translucent body panel
		panel_y := meta_y + 24
		panel_h := bot_tab_y - panel_y - 6
		rl.DrawRectangle(i32(cx), i32(panel_y), i32(cw), i32(panel_h), rl.Color{12, 16, 22, 165})

		// Goals & Red Cards list in left/right columns (authentic CM 01/02 Overview!)
		h_ev_y := panel_y + 8
		a_ev_y := panel_y + 8
		for ev in lm.events {
			if ev.kind != .Goal && ev.kind != .Red_Card {continue}
			nm := player_name(app, ev.player_staff_id)
			lbl := ev.kind == .Red_Card ? fmt.tprintf("%s sent off", nm) : nm
			col := ev.kind == .Red_Card ? rl.Color{255, 36, 36, 255} : rl.WHITE
			if ev.side == 0 {
				ui_text(&app.media, lbl, cx + 24, h_ev_y, 16, col, .Bold, true)
				ui_text(&app.media, fmt.tprintf("%d", ev.minute), cx + cw * 0.42, h_ev_y, 16, th.text_yellow, .Bold, true)
				h_ev_y += 22
			} else if ev.side == 1 {
				ui_text(&app.media, lbl, cx + cw * 0.54, a_ev_y, 16, col, .Bold, true)
				ui_text(&app.media, fmt.tprintf("%d", ev.minute), cx + cw - 54, a_ev_y, 16, th.text_yellow, .Bold, true)
				a_ev_y += 22
			}
		}

		// Optional 2D Pitch view (toggleable with Key P — auto-switches to 2D Pitch ONLY during key actions/highlights!)
		is_key_action := false
		if len(lm.events) > 0 && (lm.phase == .First_Half || lm.phase == .Second_Half) {
			last_ev := lm.events[len(lm.events) - 1]
			if lm.minute - last_ev.minute <= 1 {
				switch last_ev.kind {
				case .Goal, .Shot_Saved, .Shot_Wide, .Corner, .Free_Kick, .Red_Card, .Yellow_Card, .Injury, .Offside:
					is_key_action = true
				case .Kick_Off, .Half_Time, .Full_Time, .Foul, .Throw_In, .Substitution, .Commentary:
				}
			}
		}

		if app.match_show_pitch && lm.pitch.active && is_key_action {
			px := i32(cx + 42); py := i32(panel_y + 10); pw := i32(cw - 84); ph := i32(panel_h - 118)
			rl.DrawRectangle(px, py, pw, ph, rl.Color{0, 74, 0, 242})
			stripe_w := pw / 10
			for st in 0..<10 {if st % 2 == 1 {rl.DrawRectangle(px + i32(st)*stripe_w, py, stripe_w, ph, rl.Color{0, 88, 0, 242})}}
			pln := rl.Color{168, 232, 168, 225}
			// Outer touchlines, halfway line & center circle
			rl.DrawRectangleLinesEx({f32(px), f32(py), f32(pw), f32(ph)}, 1.5, pln)
			rl.DrawLine(px + pw/2, py, px + pw/2, py + ph, pln)
			rl.DrawCircleLines(px + pw/2, py + ph/2, min(f32(ph) * 0.17, 32), pln)
			rl.DrawCircle(px + pw/2, py + ph/2, 2.5, pln)

			// Left & Right Penalty Areas (Pola Karne)
			pen_w := i32(f32(pw) * 0.16)
			pen_h := i32(f32(ph) * 0.56)
			pen_y := py + (ph - pen_h) / 2
			rl.DrawRectangleLinesEx({f32(px), f32(pen_y), f32(pen_w), f32(pen_h)}, 1.5, pln)
			rl.DrawRectangleLinesEx({f32(px + pw - pen_w), f32(pen_y), f32(pen_w), f32(pen_h)}, 1.5, pln)

			// Left & Right 6-Yard Goal Areas (Pola Bramkowe)
			ga_w := i32(f32(pw) * 0.06)
			ga_h := i32(f32(ph) * 0.26)
			ga_y := py + (ph - ga_h) / 2
			rl.DrawRectangleLinesEx({f32(px), f32(ga_y), f32(ga_w), f32(ga_h)}, 1.5, pln)
			rl.DrawRectangleLinesEx({f32(px + pw - ga_w), f32(ga_y), f32(ga_w), f32(ga_h)}, 1.5, pln)

			// Penalty Spots & Goal Frames
			spot_dx := i32(f32(pw) * 0.11)
			rl.DrawCircle(px + spot_dx, py + ph/2, 2.5, pln)
			rl.DrawCircle(px + pw - spot_dx, py + ph/2, 2.5, pln)
			goal_h := i32(f32(ph) * 0.14)
			goal_y := py + (ph - goal_h) / 2
			rl.DrawRectangleLinesEx({f32(px - 6), f32(goal_y), 6, f32(goal_h)}, 1.5, rl.Color{235, 245, 235, 235})
			rl.DrawRectangleLinesEx({f32(px + pw), f32(goal_y), 6, f32(goal_h)}, 1.5, rl.Color{235, 245, 235, 235})

			for side in 0..<2 {
				pcol := side == 0 ? h_kit.bg : a_kit.bg
				pring := side == 0 ? h_kit.fg : a_kit.fg
				for slot in 0..<11 {
					pp := lm.pitch.players[side][slot]
					if !pp.active || lm.squads[side].sent_off[slot] {continue}
					// Small deterministic spread so players sharing a 9x12 engine cell remain individually visible
					jx := i32(((slot * 7 + side * 3) % 5) - 2) * 3
					jy := i32(((slot * 5 + side * 2) % 5) - 2) * 3
					sx := clamp(px + 20 + i32(clamp(int(pp.y), 0, 11)) * (pw - 40) / 11 + jx, px + 10, px + pw - 10)
					sy := clamp(py + 16 + i32(clamp(int(pp.x), 0, 8)) * (ph - 32) / 8 + jy, py + 10, py + ph - 10)
					if pp.has_ball {rl.DrawCircle(sx, sy, 9, th.text_yellow)}
					rl.DrawCircle(sx, sy, 6, pcol)
					rl.DrawCircleLines(sx, sy, 6, pring)
				}
			}
			bx_p := px + 20 + i32(clamp(int(lm.pitch.ball_y), 0, 11)) * (pw - 40) / 11
			by_p := py + 16 + i32(clamp(int(lm.pitch.ball_x), 0, 8)) * (ph - 32) / 8
			rl.DrawCircle(bx_p, by_p, 4, rl.RAYWHITE)

			// Compact live commentary strip directly under 2D pitch during key action
			if len(comm_txt) > 0 && comm_side >= 0 {
				strip_r := rl.Rectangle{f32(px), f32(py + ph + 4), f32(pw), 28}
				bg_c := comm_side == 0 ? h_kit.bg : a_kit.bg
				fg_c := comm_side == 0 ? h_kit.fg : a_kit.fg
				if comm_goal && (!app.opt_flash_goals || (int(rl.GetTime() * 6.0) % 2 == 0)) {
					bg_c = th.cm_crimson
					fg_c = th.text_yellow
				}
				draw_bevel_rect(strip_r, bg_c, rl.WHITE, rl.Color{32, 32, 32, 255})
				ui_text_center(&app.media, comm_txt, strip_r.x + strip_r.width * 0.5, strip_r.y + 6, 14, fg_c, .Bold, comm_side == 0 || comm_goal)
			}
		} else if (lm.phase == .First_Half || lm.phase == .Second_Half) && len(comm_txt) > 0 && comm_side >= 0 {
			// AUTHENTIC CM 01/02 CENTRAL CLUB-COLORED COMMENTARY BANNER!
			bar_r := rl.Rectangle{cx + 32, panel_y + panel_h * 0.34, cw - 64, 62}
			bg_c := comm_side == 0 ? h_kit.bg : a_kit.bg
			fg_c := comm_side == 0 ? h_kit.fg : a_kit.fg
			if comm_goal && (!app.opt_flash_goals || (int(rl.GetTime() * 6.0) % 2 == 0)) {
				bg_c = th.cm_crimson
				fg_c = th.text_yellow
			}
			draw_bevel_rect(bar_r, bg_c, rl.WHITE, rl.Color{32, 32, 32, 255})
			ui_text_center(&app.media, comm_txt, bar_r.x + bar_r.width * 0.5, bar_r.y + 19, 20, fg_c, .Bold, comm_side == 0 || comm_goal)
		}

		// Grey beveled "Last 5 Mins" possession momentum bar
		l5_y := panel_y + panel_h - 68
		l5_r := rl.Rectangle{cx + 42, l5_y, cw - 84, 34}
		draw_bevel_rect(l5_r, rl.Color{136, 138, 144, 245}, rl.Color{225, 225, 225, 255}, rl.Color{42, 42, 42, 255})
		ui_text(&app.media, "Last 5 Mins", l5_r.x + 26, l5_y + 9, 13, rl.WHITE, .Narrow_Bold, true)
		sum_h, sum_a := 0, 0
		for k in 0..<5 {sum_h += lm.recent_poss_h[k]; sum_a += lm.recent_poss_a[k]}
		l5_h_pct := (sum_h + sum_a) > 0 ? sum_h * 100 / (sum_h + sum_a) : 50
		bar_x := l5_r.x + 126
		bar_w := l5_r.width - 146
		hw := bar_w * f32(l5_h_pct) / 100.0
		rl.DrawRectangle(i32(bar_x), i32(l5_y + 7), i32(hw), 20, h_kit.bg)
		rl.DrawRectangle(i32(bar_x + hw), i32(l5_y + 7), i32(bar_w - hw), 20, a_kit.bg)
		rl.DrawRectangleLinesEx({bar_x, l5_y + 7, bar_w, 20}, 1, rl.Color{42, 42, 42, 255})
		if l5_h_pct >= 18 {ui_text_center(&app.media, fmt.tprintf("%d%%", l5_h_pct), bar_x + hw * 0.5, l5_y + 10, 12, h_kit.fg, .Narrow_Bold)}
		if 100 - l5_h_pct >= 18 {ui_text_center(&app.media, fmt.tprintf("%d%%", 100 - l5_h_pct), bar_x + hw + (bar_w - hw) * 0.5, l5_y + 10, 12, a_kit.fg, .Narrow_Bold)}

		// Footer info line: Referee (left) | Attendance (center cyan, appears after 20') | Weather (right)
		ft_y := panel_y + panel_h - 24
		ui_text(&app.media, fmt.tprintf("Referee - %s", season.ctx_referee(&lm.ctx)), cx + 12, ft_y, 13, th.text_yellow, .Narrow_Bold, true)
		if lm.minute >= 20 || lm.phase == .Half_Time || lm.phase == .Full_Time {
			ui_text_center(&app.media, fmt.tprintf("Attendance - %d", lm.ctx.attendance), cx + cw * 0.5, ft_y, 13, th.text_cyan, .Narrow_Bold, true)
		}
		ui_text_right(&app.media, fmt.tprintf("Weather - %s", season.ctx_weather(&lm.ctx)), cx + cw - 12, ft_y, 13, th.text_yellow, .Narrow_Bold, true)

	case .Stats:
		// Authentic CM 01/02 13-row Match Stats with blue side pills!
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		pass_h := lm.passes_att[0] > 0 ? lm.passes_cmp[0] * 100 / lm.passes_att[0] : 0
		pass_a := lm.passes_att[1] > 0 ? lm.passes_cmp[1] * 100 / lm.passes_att[1] : 0
		tck_h  := lm.tackles_att[0] > 0 ? lm.tackles_won[0] * 100 / lm.tackles_att[0] : 0
		tck_a  := lm.tackles_att[1] > 0 ? lm.tackles_won[1] * 100 / lm.tackles_att[1] : 0
		hea_h  := lm.headers_att[0] > 0 ? lm.headers_won[0] * 100 / lm.headers_att[0] : 0
		hea_a  := lm.headers_att[1] > 0 ? lm.headers_won[1] * 100 / lm.headers_att[1] : 0
		Stat_Row :: struct {lbl: string, h, a: string, col: rl.Color}
		rows := [13]Stat_Row{
			{"Shots On Goal",    fmt.tprintf("%d", lm.shots[0]), fmt.tprintf("%d", lm.shots[1]), rl.WHITE},
			{"On Target",        fmt.tprintf("%d", lm.shots_on_target[0]), fmt.tprintf("%d", lm.shots_on_target[1]), rl.WHITE},
			{"Off Target",       fmt.tprintf("%d", max(0, lm.shots[0] - lm.shots_on_target[0])), fmt.tprintf("%d", max(0, lm.shots[1] - lm.shots_on_target[1])), rl.WHITE},
			{"Corners",          fmt.tprintf("%d", lm.corners[0]), fmt.tprintf("%d", lm.corners[1]), rl.WHITE},
			{"Free Kicks",       fmt.tprintf("%d", lm.free_kicks[0]), fmt.tprintf("%d", lm.free_kicks[1]), rl.WHITE},
			{"Throw-Ins",        fmt.tprintf("%d", lm.throw_ins[0]), fmt.tprintf("%d", lm.throw_ins[1]), rl.WHITE},
			{"Fouls",            fmt.tprintf("%d", lm.fouls[0]), fmt.tprintf("%d", lm.fouls[1]), rl.WHITE},
			{"Offsides",         fmt.tprintf("%d", lm.offsides[0]), fmt.tprintf("%d", lm.offsides[1]), rl.WHITE},
			{"Passes Completed", fmt.tprintf("%d%%", pass_h), fmt.tprintf("%d%%", pass_a), rl.WHITE},
			{"Tackles Won",      fmt.tprintf("%d%%", tck_h), fmt.tprintf("%d%%", tck_a), rl.WHITE},
			{"Headers Won",      fmt.tprintf("%d%%", hea_h), fmt.tprintf("%d%%", hea_a), rl.WHITE},
			{"Yellow Cards",     fmt.tprintf("%d", lm.yellows[0]), fmt.tprintf("%d", lm.yellows[1]), th.text_yellow},
			{"Red Cards",        fmt.tprintf("%d", lm.reds[0]), fmt.tprintf("%d", lm.reds[1]), rl.Color{255, 36, 36, 255}},
		}
		rh := min(f32(28), (body_h - 14) / 13.0)
		for r, i in rows {
			ry := top_y + 8 + f32(i) * rh
			draw_cm_blue_badge(&app.media, {cx + 12, ry, 92, rh - 3}, r.h, th.text_cyan)
			ui_text_center(&app.media, r.lbl, cx + cw * 0.5, ry + 3, 16, r.col, .Bold, true)
			draw_cm_blue_badge(&app.media, {cx + cw - 104, ry, 92, rh - 3}, r.a, th.text_cyan)
		}

	case .Action_Zones:
		// Authentic CM 01/02 Action Zones (3-third horizontal green pitch + per-third bars + overall bar!)
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		px := i32(cx + 68); py := i32(top_y + 18); pw := i32(cw - 136); ph := i32(body_h - 76)
		rl.DrawRectangle(px, py, pw, ph, rl.Color{0, 68, 0, 245})
		pln := rl.Color{0, 172, 0, 235}
		rl.DrawRectangleLines(px + 6, py + 6, pw - 12, ph - 12, pln)
		rl.DrawLine(px + pw/2, py + 6, px + pw/2, py + ph - 6, pln)
		rl.DrawCircleLines(px + pw/2, py + ph/2, 34, pln)
		rl.DrawRectangleLines(px + 6, py + ph/4, 62, ph/2, pln)
		rl.DrawRectangleLines(px + pw - 68, py + ph/4, 62, ph/2, pln)

		// Yellow dashed vertical third dividers
		for t_div in 1..=2 {
			lx := px + pw * i32(t_div) / 3
			for dy := py + 6; dy < py + ph - 6; dy += 8 {
				rl.DrawLine(lx, dy, lx, min(dy + 4, py + ph - 6), th.text_yellow)
			}
		}

		ztot := max(1, lm.zone_ticks[0] + lm.zone_ticks[1] + lm.zone_ticks[2])
		z0 := lm.zone_ticks[0] * 100 / ztot
		z1 := lm.zone_ticks[1] * 100 / ztot
		z2 := max(0, 100 - z0 - z1)
		zpcts := [3]int{z0, z1, z2}

		ui_text_center(&app.media, "Overall", f32(px + pw/2), f32(py + 12), 14, rl.WHITE, .Narrow_Bold, true)
		bip_min := lm.ball_in_play_ticks / 60
		bip_sec := lm.ball_in_play_ticks % 60
		ui_text_center(&app.media, fmt.tprintf("Ball in play : %d' %d", bip_min, bip_sec), f32(px + pw*5/6), f32(py + 12), 13, th.text_yellow, .Narrow_Bold, true)

		tw3 := f32(pw) / 3.0
		for z in 0..<3 {
			zx := f32(px) + f32(z) * tw3
			ui_text_center(&app.media, fmt.tprintf("%d%%", zpcts[z]), zx + tw3 * 0.5, f32(py + ph/2 - 12), 20, th.text_yellow, .Bold, true)
			zp_tot := max(1, lm.zone_poss[z][0] + lm.zone_poss[z][1])
			zp_h := f32(lm.zone_poss[z][0]) / f32(zp_tot)
			bx_z := zx + 12
			bw_z := tw3 - 24
			by_z := f32(py + ph - 26)
			draw_bevel_rect({bx_z - 3, by_z - 3, bw_z + 6, 18}, rl.Color{136, 138, 144, 245}, rl.WHITE, rl.BLACK)
			rl.DrawRectangle(i32(bx_z), i32(by_z), i32(bw_z * zp_h), 12, h_kit.bg)
			rl.DrawRectangle(i32(bx_z + bw_z * zp_h), i32(by_z), i32(bw_z * (1.0 - zp_h)), 12, a_kit.bg)
		}

		// Overall possession bar below pitch
		ov_y := f32(py + ph + 12)
		ov_r := rl.Rectangle{f32(px), ov_y, f32(pw), 32}
		draw_bevel_rect(ov_r, rl.Color{136, 138, 144, 245}, rl.WHITE, rl.Color{42, 42, 42, 255})
		hw := (f32(pw) - 24) * f32(h_poss) / 100.0
		rl.DrawRectangle(px + 12, i32(ov_y + 6), i32(hw), 20, h_kit.bg)
		rl.DrawRectangle(px + 12 + i32(hw), i32(ov_y + 6), i32(f32(pw) - 24 - hw), 20, a_kit.bg)
		ui_text_center(&app.media, fmt.tprintf("%d%%", h_poss), f32(px + 12) + hw * 0.5, ov_y + 9, 13, h_kit.fg, .Narrow_Bold)
		ui_text_center(&app.media, fmt.tprintf("%d%%", 100 - h_poss), f32(px + 12) + hw + (f32(pw) - 24 - hw) * 0.5, ov_y + 9, 13, a_kit.fg, .Narrow_Bold)

	case .Match_Report_Tab:
		// Scrollable minute-by-minute CM 01/02 Match Report log!
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		vis := max(10, int((body_h - 14) / 20))
		draw_cm_scrollbar(&app.media, cx + cw - 22, top_y + 4, body_h - 8, &app.list_scroll, len(lm.events), vis, app.confirm_quit)
		off := clamp(app.list_scroll, 0, max(0, len(lm.events) - vis))
		for i in 0..<min(vis, len(lm.events) - off) {
			ev := lm.events[off + i]
			ry := top_y + 6 + f32(i * 20)
			line, col, is_goal := format_event_line(app, ev)
			if is_goal {rl.DrawRectangle(i32(cx + 4), i32(ry - 1), i32(cw - 30), 19, th.cm_crimson)}
			ui_text(&app.media, fmt.tprintf("%d min", ev.minute), cx + 14, ry + 2, 13, th.text_yellow, .Narrow_Bold, true)
			desc := (len(line) > 5 && line[2] == '\'') ? line[5:] : line
			ui_text(&app.media, desc, cx + 94, ry + 2, 13, col, .Narrow_Bold, true)
		}

	case .Home_Stats, .Away_Stats:
		// Authentic CM 01/02 <Team> Stats per-player breakdown table!
		side := app.match_sub_view == .Home_Stats ? 0 : 1
		sq := &lm.squads[side]
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		hy := top_y + 6
		cols := [13]string{"Pas", "Cmp", "Key", "Tck", "Won", "Key", "Hea", "Won", "Key", "Ast", "Sho", "On", "Con"}
		col_x0 := cx + 232
		col_w := (cw - 270) / 13.0
		for cl, ci in cols {
			draw_cm_col_hdr(&app.media, {col_x0 + f32(ci)*col_w, hy, col_w - 1, 20}, cl)
		}
		rh := min(f32(21), (body_h - 30) / f32(max(16, 11 + sq.bench_n)))
		for s in 0..<sq.starter_n {
			g := sq.starters[s]
			pr := lw.profiles[g]
			ps := lw.players[g]
			st := lm.pstats[side][s]
			ry := hy + 23 + f32(s) * rh
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, rh - 2}, fmt.tprintf("%d", player_shirt_num(app, pr.staff_id, s + 1)))
			nm := s == sq.captain_slot ? fmt.tprintf("%s (c)", player_name(app, pr.staff_id)) : player_name(app, pr.staff_id)
			ui_text(&app.media, nm, cx + 48, ry + 2, 13, sq.sent_off[s] ? rl.GRAY : rl.WHITE, .Narrow_Bold, true)
			vals := [13]int{st.passes_att, st.passes_cmp, st.passes_key, st.tackles_att, st.tackles_won, st.tackles_key, st.headers_att, st.headers_won, st.headers_key, st.assists, st.shots, st.shots_on, int(ps.condition)/100}
			for v, vi in vals {
				c := vi < 3 ? th.text_yellow : (vi < 6 ? rl.Color{255, 160, 64, 255} : (vi < 9 ? th.text_yellow : (vi < 12 ? rl.Color{255, 160, 64, 255} : th.text_cyan)))
				ui_text_center(&app.media, fmt.tprintf("%d", v), col_x0 + f32(vi)*col_w + col_w*0.5, ry + 2, 12, c, .Narrow_Bold)
			}
			ui_text_right(&app.media, fmt.tprintf("%d", compute_live_rating(lm, side, pr.staff_id, s)), cx + cw - 10, ry + 2, 13, th.text_cyan, .Bold)
		}
		for b in 0..<sq.bench_n {
			g := sq.bench[b]
			pr := lw.profiles[g]
			ry := hy + 23 + f32(11 + b) * rh
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 34, rh - 2}, fmt.tprintf("%d", player_shirt_num(app, pr.staff_id, 12 + b)), th.text_muted)
			ui_text(&app.media, player_name(app, pr.staff_id), cx + 48, ry + 2, 12, th.text_muted, .Narrow_Bold)
		}

	case .Player_Ratings:
		// Combined 2-column Player Ratings (Home left | Away right, with (c) & bench!)
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		hw_r := (cw - 16) * 0.5
		for side in 0..<2 {
			sq := &lm.squads[side]
			sx := cx + 6 + f32(side) * (hw_r + 6)
			rh := min(f32(21), (body_h - 14) / f32(max(16, 11 + sq.bench_n)))
			for s in 0..<sq.starter_n {
				g := sq.starters[s]
				pr := lw.profiles[g]
				ry := top_y + 6 + f32(s) * rh
				draw_cm_blue_badge(&app.media, {sx, ry, 34, rh - 2}, fmt.tprintf("%d", player_shirt_num(app, pr.staff_id, s + 1)))
				nm := s == sq.captain_slot ? fmt.tprintf("%s (c)", player_name(app, pr.staff_id)) : player_name(app, pr.staff_id)
				ui_text(&app.media, nm, sx + 42, ry + 2, 13, sq.sent_off[s] ? rl.GRAY : rl.WHITE, .Narrow_Bold, true)
				ui_text_right(&app.media, fmt.tprintf("%d", compute_live_rating(lm, side, pr.staff_id, s)), sx + hw_r - 8, ry + 2, 14, th.text_cyan, .Bold)
			}
			for b in 0..<sq.bench_n {
				g := sq.bench[b]
				pr := lw.profiles[g]
				ry := top_y + 6 + f32(11 + b) * rh
				draw_cm_blue_badge(&app.media, {sx, ry, 34, rh - 2}, fmt.tprintf("%d", player_shirt_num(app, pr.staff_id, 12 + b)), th.text_muted)
				ui_text(&app.media, player_name(app, pr.staff_id), sx + 42, ry + 2, 12, th.text_muted, .Narrow_Bold)
			}
		}

	case .Latest_Scores:
		// Live concurrent matches with scorers and phase tag (1ST / HT / 2ND / FT)!
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		ui_text_center(&app.media, fmt.tprintf("%s Latest", season.ctx_comp(&lm.ctx)), cx + cw * 0.5, top_y + 8, 18, th.text_yellow, .Bold, true)
		ph_tag := "1ST"
		switch lm.phase {
		case .Pre_Match:   ph_tag = "PRE"
		case .First_Half:  ph_tag = "1ST"
		case .Half_Time:   ph_tag = "HT"
		case .Second_Half: ph_tag = "2ND"
		case .Full_Time:   ph_tag = "FT"
		}
		for cm, ci in lm.concurrent {
			ry := top_y + 38 + f32(ci * 48)
			if ry + 42 > top_y + body_h {break}
			h_col := cm.is_user && lm.user_side == 0 ? th.text_yellow : th.text_cyan
			a_col := cm.is_user && lm.user_side == 1 ? th.text_yellow : th.text_cyan
			ui_text(&app.media, cm.home_name, cx + 18, ry, 16, h_col, .Bold, true)
			ui_text_center(&app.media, fmt.tprintf("%d : %d", cm.home_goals, cm.away_goals), cx + cw * 0.48, ry, 16, th.text_yellow, .Bold, true)
			ui_text(&app.media, cm.away_name, cx + cw * 0.54, ry, 16, a_col, .Bold, true)
			ui_text_right(&app.media, ph_tag, cx + cw - 16, ry + 2, 12, rl.WHITE, .Narrow_Bold)
			// Live scorers line underneath
			if !cm.is_user {
				sc_x := cx + 18
				for k in 0..<cm.scorer_h_n {
					if cm.goal_mins_h[k] <= lm.minute {
						ui_text(&app.media, fmt.tprintf("%s %d", cm.scorer_h[k], cm.goal_mins_h[k]), sc_x, ry + 20, 13, rl.WHITE, .Narrow_Bold, true)
						sc_x += 88
					}
				}
				sc_ax := cx + cw * 0.54
				for k in 0..<cm.scorer_a_n {
					if cm.goal_mins_a[k] <= lm.minute {
						ui_text(&app.media, fmt.tprintf("%s %d", cm.scorer_a[k], cm.goal_mins_a[k]), sc_ax, ry + 20, 13, rl.WHITE, .Narrow_Bold, true)
						sc_ax += 88
					}
				}
			}
		}
	}

	// 3. BOTTOM 4 PURPLE TABS (<Home> Stats | Player Ratings | Latest Scores | <Away> Stats)
	hn_t := season.ctx_home(&lm.ctx)
	an_t := season.ctx_away(&lm.ctx)
	h_st_lbl := fmt.tprintf("%s Stats", len(hn_t) > 10 ? hn_t[:10] : hn_t)
	a_st_lbl := fmt.tprintf("%s Stats", len(an_t) > 10 ? an_t[:10] : an_t)
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, h_st_lbl, app.match_sub_view == .Home_Stats) && !app.confirm_quit {app.match_sub_view = .Home_Stats}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Player Ratings", app.match_sub_view == .Player_Ratings) && !app.confirm_quit {app.match_sub_view = .Player_Ratings}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Latest Scores", app.match_sub_view == .Latest_Scores) && !app.confirm_quit {app.match_sub_view = .Latest_Scores}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, a_st_lbl, app.match_sub_view == .Away_Stats) && !app.confirm_quit {app.match_sub_view = .Away_Stats}

	// 4. BOTTOM STADIUM BAR — transforms into live club-colored commentary ticker on non-Overview tabs!
	bot_r := rl.Rectangle{cx, bot_bar_y, cw, 32}
	if app.match_sub_view != .Overview && (lm.phase == .First_Half || lm.phase == .Second_Half) && comm_side >= 0 {
		bg_c := comm_side == 0 ? h_kit.bg : a_kit.bg
		fg_c := comm_side == 0 ? h_kit.fg : a_kit.fg
		if comm_goal {bg_c = th.cm_crimson; fg_c = th.text_yellow}
		draw_bevel_rect(bot_r, bg_c, rl.WHITE, rl.Color{32, 32, 32, 255})
		ui_text_center(&app.media, comm_txt, cx + cw * 0.5, bot_bar_y + 7, 16, fg_c, .Bold, comm_side == 0 || comm_goal)
	} else {
		draw_bevel_rect(bot_r, rl.Color{140, 142, 148, 245}, rl.Color{225, 225, 225, 255}, rl.Color{42, 42, 42, 255})
		ui_text_center(&app.media, season.ctx_venue(&lm.ctx), cx + cw * 0.5, bot_bar_y + 7, 17, rl.Color{232, 234, 240, 255}, .Bold, true)
	}

	// 5. Commentary Speed green flyout popup (exact CrossOver + optional 2D Pitch toggle!)
	if app.match_speed_popup && !app.confirm_quit {
		sp_labels := [5]string{"Very Fast", "Fast", "Medium", "Slow", "Very Slow"}
		// Map display order (0=Very Fast..4=Very Slow) <-> match_speed_idx (4=V.Fast..0=V.Slow)
		pop_r := rl.Rectangle{cx - 8, 256, 148, f32(6 * 24 + 12)}
		draw_bevel_rect(pop_r, th.cm_green, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})
		for sl, si in sp_labels {
			mapped := 4 - si
			ir := rl.Rectangle{pop_r.x + 3, pop_r.y + 4 + f32(si * 24), pop_r.width - 6, 22}
			hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), ir)
			if hov {rl.DrawRectangleRec(ir, rl.Color{0, 168, 0, 255})}
			lbl := app.match_speed_idx == mapped ? fmt.tprintf("* %s", sl) : fmt.tprintf("  %s", sl)
			ui_text(&app.media, lbl, ir.x + 6, ir.y + 3, 13, hov ? th.text_yellow : rl.BLACK, .Narrow_Bold)
			if hov && rl.IsMouseButtonPressed(.LEFT) {
				app.match_speed_idx = mapped
				app.match_speed_popup = false
			}
		}
		// Separator + optional 2D Pitch toggle
		sep_y := pop_r.y + 4 + f32(5 * 24)
		rl.DrawLine(i32(pop_r.x + 6), i32(sep_y), i32(pop_r.x + pop_r.width - 6), i32(sep_y), rl.Color{0, 64, 0, 255})
		pr_btn := rl.Rectangle{pop_r.x + 3, sep_y + 3, pop_r.width - 6, 22}
		hov_p := rl.CheckCollisionPointRec(rl.GetMousePosition(), pr_btn)
		if hov_p {rl.DrawRectangleRec(pr_btn, rl.Color{0, 168, 0, 255})}
		ui_text(&app.media, app.match_show_pitch ? "* 2D Pitch (P)" : "  2D Pitch (P)", pr_btn.x + 6, pr_btn.y + 3, 13, hov_p ? th.text_yellow : rl.BLACK, .Narrow_Bold)
		if hov_p && rl.IsMouseButtonPressed(.LEFT) {
			app.match_show_pitch = !app.match_show_pitch
			app.match_speed_popup = false
		}
	}
}
