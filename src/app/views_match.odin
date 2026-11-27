package main

import "core:fmt"
import rl "vendor:raylib"
import season "../sim/season"

// Etap 4: Authentic CM 01/02 Match Day 1:1 presentation
//   - Dedicated match.mbr left sidebar (Clock/Score, Overview, Match Stats, Home/Away Ratings, Latest Scores, Live Table, Tactics, Speed)
//   - Classic Flashing GOAL!! banner (honors app.opt_flash_goals)
//   - 2D Pitch + Live Commentary + Split Stats/Ratings/Scores/Live Table + In-Match Substitutions

Match_Sub_View :: enum {
	Overview,
	Stats,
	Home_Ratings,
	Away_Ratings,
	Latest_Scores,
	Live_Table,
}

draw_match_day_sidebar :: proc(app: ^App_State, sb_w, H: f32) {
	th := current_theme(&app.media)
	lm := &app.live_match
	bx: f32 = 5
	bw := sb_w - 11

	// Box 1: Live Match Clock & Score in Yellow
	_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 46}, fmt.tprintf("%d'", lm.minute), fmt.tprintf("%d - %d", lm.goals[0], lm.goals[1]), th.text_yellow)

	// Box 2: Play/Pause or Kick Off / 2nd Half / Finish
	act_l1 := app.match_playing ? "Pause" : "Play"
	act_l2 := "Match"
	if lm.phase == .Pre_Match {act_l1 = "Kick"; act_l2 = "Off"}
	else if lm.phase == .Half_Time {act_l1 = "Start"; act_l2 = "2nd Half"}
	else if lm.phase == .Full_Time {act_l1 = "Finish"; act_l2 = "Match"}
	if draw_cm_sidebar_box(&app.media, {bx, 60, bw, 46}, act_l1, act_l2, th.text_yellow) && !app.confirm_quit {
		lw := &app.mw.divisions[app.live_match_div]
		if lm.phase == .Pre_Match || lm.phase == .Half_Time {
			_ = season.step_live_match_minute(lw, lm, app.random_table)
			app.match_playing = true
		} else if lm.phase == .Full_Time {
			app.report_div = app.live_match_div
			app.report_fixture = lm.fixture_idx
			_ = season.commit_live_match(lw, lm)
			season.destroy_live_match(lm)
			app.has_live_match = false
			_ = season.step_multi_league_day(&app.mw, app.random_table)
			switch_view(app, .Match_Report)
			return
		} else {
			app.match_playing = !app.match_playing
		}
	}

	// Boxes 3..8: Authentic CM 01/02 Match View switchers!
	if draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Match", "Overview", th.text_white, app.match_sub_view == .Overview) && !app.confirm_quit {
		app.match_sub_view = .Overview
	}
	if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Match", "Stats", th.text_white, app.match_sub_view == .Stats) && !app.confirm_quit {
		app.match_sub_view = .Stats
	}
	if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Home", "Ratings", th.text_cyan, app.match_sub_view == .Home_Ratings) && !app.confirm_quit {
		app.match_sub_view = .Home_Ratings
	}
	if draw_cm_sidebar_box(&app.media, {bx, 260, bw, 46}, "Away", "Ratings", th.text_cyan, app.match_sub_view == .Away_Ratings) && !app.confirm_quit {
		app.match_sub_view = .Away_Ratings
	}
	if draw_cm_sidebar_box(&app.media, {bx, 310, bw, 46}, "Latest", "Scores", th.text_white, app.match_sub_view == .Latest_Scores) && !app.confirm_quit {
		app.match_sub_view = .Latest_Scores
	}
	if draw_cm_sidebar_box(&app.media, {bx, 360, bw, 46}, "Live", "Table", th.text_white, app.match_sub_view == .Live_Table) && !app.confirm_quit {
		app.match_sub_view = .Live_Table
	}

	// Bottom speed indicator
	sp_names := [5]string{"V.Slow", "Slow", "Normal", "Fast", "V.Fast"}
	if draw_cm_sidebar_box(&app.media, {bx, H - 56, bw, 46}, "Speed:", sp_names[clamp(app.match_speed_idx, 0, 4)], th.text_yellow) && !app.confirm_quit {
		app.match_speed_idx = (app.match_speed_idx + 1) % 5
	}
}

@(private)
compute_live_rating :: proc(lm: ^season.Live_Match_State, side: int, staff_id: i32, slot: int) -> int {
	base := 6
	if lm.goals[side] > lm.goals[1 - side] {base = 7}
	else if lm.goals[side] < lm.goals[1 - side] {base = 6}
	for ev in lm.events {
		if ev.player_staff_id == staff_id {
			switch ev.kind {
			case .Goal:        base += 2
			case .Shot_Saved:  base += 1
			case .Yellow_Card: base -= 1
			case .Kick_Off, .Shot_Wide, .Corner, .Foul, .Injury, .Substitution, .Half_Time, .Full_Time:
			}
		} else if ev.other_staff_id == staff_id && ev.kind == .Shot_Saved {
			base += 1
		}
	}
	_ = slot
	return clamp(base, 4, 10)
}

draw_match_day_view :: proc(app: ^App_State, cx, cw, tab_y, bot_bar_y: f32) {
	if !app.has_live_match {
		switch_view(app, .Table)
		return
	}
	th := current_theme(&app.media)
	lw := &app.mw.divisions[app.live_match_div]
	lm := &app.live_match
	user_side := lm.home_idx == app.mw.managed_team ? 0 : 1
	home_team := lw.teams[lm.home_idx]
	away_team := lw.teams[lm.away_idx]
	h_kit := club_kit_colors(&app.media, home_team.club_id)
	a_kit := club_kit_colors(&app.media, away_team.club_id)

	// Floating dual club-colored Match Day Scoreboard!
	score_w: f32 = 156
	side_w := (cw - score_w) * 0.5
	draw_bevel_rect({cx, 10, side_w, 60}, h_kit.bg, rl.WHITE, rl.BLACK)
	ui_text_center(&app.media, home_team.name, cx + side_w * 0.5, 25, 24, h_kit.fg, .Bold, true)
	draw_bevel_rect({cx + side_w, 10, score_w, 60}, rl.Color{0, 0, 112, 252}, rl.Color{90, 120, 240, 255}, rl.BLACK)
	phase_txt := "PRE-MATCH"
	switch lm.phase {
	case .Pre_Match:   phase_txt = "PRE-MATCH"
	case .First_Half:  phase_txt = "1ST HALF"
	case .Half_Time:   phase_txt = "HALF TIME"
	case .Second_Half: phase_txt = "2ND HALF"
	case .Full_Time:   phase_txt = "FULL TIME"
	}
	ui_text_center(&app.media, fmt.tprintf("%d - %d", lm.goals[0], lm.goals[1]), cx + side_w + score_w * 0.5, 14, 30, th.text_yellow, .Bold, true)
	ui_text_center(&app.media, fmt.tprintf("%d'  %s", lm.minute, phase_txt), cx + side_w + score_w * 0.5, 48, 12, rl.Color{136, 242, 168, 255}, .Narrow_Bold)
	draw_bevel_rect({cx + side_w + score_w, 10, side_w, 60}, a_kit.bg, rl.WHITE, rl.BLACK)
	ui_text_center(&app.media, away_team.name, cx + side_w + score_w + side_w * 0.5, 25, 24, a_kit.fg, .Bold, true)

	// Classic CM 01/02 Flashing GOAL!! banner when a goal just happened (honors opt_flash_goals!)
	flash_goal := false
	goal_banner_txt := ""
	if len(lm.events) > 0 {
		last_ev := lm.events[len(lm.events) - 1]
		if last_ev.kind == .Goal && lm.minute - last_ev.minute <= 2 {
			flash_goal = true
			scorer := player_name(app, last_ev.player_staff_id)
			club := last_ev.side == 0 ? home_team.name : away_team.name
			goal_banner_txt = fmt.tprintf("GOAL!!  %d'  %s (%s)!", last_ev.minute, scorer, club)
		}
	}

	tot_poss := max(1, lm.possession_ticks[0] + lm.possession_ticks[1])
	h_poss := lm.possession_ticks[0] * 100 / tot_poss
	if flash_goal {
		blink_on := !app.opt_flash_goals || (int(rl.GetTime() * 6.0) % 2 == 0)
		rl.DrawRectangle(i32(cx), i32(tab_y), i32(cw), 24, blink_on ? th.cm_crimson : rl.Color{24, 28, 36, 220})
		ui_text_center(&app.media, goal_banner_txt, cx + cw * 0.5, tab_y + 4, 15, blink_on ? th.text_yellow : rl.WHITE, .Bold, true)
	} else {
		rl.DrawRectangle(i32(cx), i32(tab_y), i32(cw), 24, rl.Color{24, 28, 36, 195})
		stats := fmt.tprintf("Shots: %d-%d  |  On Target: %d-%d  |  Possession: %d%%-%d%%  |  Corners: %d-%d  |  Yellows: %d-%d",
			lm.shots[0], lm.shots[1], lm.shots_on_target[0], lm.shots_on_target[1],
			h_poss, 100 - h_poss, lm.corners[0], lm.corners[1], lm.yellows[0], lm.yellows[1])
		ui_text_center(&app.media, stats, cx + cw * 0.5, tab_y + 4, 13, th.text_yellow, .Narrow_Bold, true)
	}

	// Controls bar
	ctrl_y := tab_y + 28
	space_pressed := !app.confirm_quit && rl.IsKeyPressed(.SPACE)
	if lm.phase == .Pre_Match {
		if (draw_cm_small_btn(&app.media, {cx, ctrl_y, 136, 26}, "Kick Off (SPACE)", false, true) && !app.confirm_quit) || space_pressed {
			_ = season.step_live_match_minute(lw, lm, app.random_table); app.match_playing = true
		}
	} else if lm.phase == .Half_Time {
		if (draw_cm_small_btn(&app.media, {cx, ctrl_y, 148, 26}, "2nd Half (SPACE)", false, true) && !app.confirm_quit) || space_pressed {
			_ = season.step_live_match_minute(lw, lm, app.random_table); app.match_playing = true
		}
	} else if lm.phase == .Full_Time {
		if (draw_cm_small_btn(&app.media, {cx, ctrl_y, 172, 26}, "Finish & Report (SPACE)", false, true) && !app.confirm_quit) || space_pressed {
			app.report_div = app.live_match_div
			app.report_fixture = lm.fixture_idx
			_ = season.commit_live_match(lw, lm)
			season.destroy_live_match(lm)
			app.has_live_match = false
			_ = season.step_multi_league_day(&app.mw, app.random_table)
			switch_view(app, .Match_Report)
			set_status(app, fmt.tprintf("Full Time — %s (%d/%d played)", lw.competition_name, lw.matches_played, len(lw.fixtures)))
			return
		}
	} else {
		if (draw_cm_small_btn(&app.media, {cx, ctrl_y, 136, 26}, app.match_playing ? "Pause (SPACE)" : "Resume (SPACE)", app.match_playing) && !app.confirm_quit) || space_pressed {
			app.match_playing = !app.match_playing
		}
	}
	for sp_lbl, sidx in ([3]string{"Slow", "Normal", "Fast"}) {
		if draw_cm_small_btn(&app.media, {cx + 180 + f32(sidx * 58), ctrl_y, 54, 26}, sp_lbl, app.match_speed_idx == sidx + 1) && !app.confirm_quit {
			app.match_speed_idx = sidx + 1
		}
	}
	if lm.phase != .Full_Time {
		if draw_cm_small_btn(&app.media, {cx + 360, ctrl_y, 76, 26}, "Instant FT") && !app.confirm_quit {
			for lm.phase != .Full_Time {if !season.step_live_match_minute(lw, lm, app.random_table) {break}}
			app.match_playing = false
		}
	}
	if draw_cm_small_btn(&app.media, {cx + 442, ctrl_y, 92, 26}, app.match_show_pitch ? "View: 2D" : "View: Classic", app.match_show_pitch) && !app.confirm_quit {
		app.match_show_pitch = !app.match_show_pitch
	}
	for mn, midx in ([3]season.Mentality_Kind{.Defensive, .Normal, .Attacking}) {
		if draw_cm_small_btn(&app.media, {cx + cw - 234 + f32(midx * 78), ctrl_y, 74, 26}, season.mentality_name(mn), lm.squads[user_side].tactic.mentality == mn) && !app.confirm_quit {
			lm.squads[user_side].tactic.mentality = mn
			season.apply_tactic_to_arena(lm.full_engine, user_side, lm.squads[user_side].tactic)
		}
	}

	top_y := ctrl_y + 32
	body_h := bot_bar_y - top_y - 8

	switch app.match_sub_view {
	case .Overview:
		left_w := cw * 0.56
		pitch_h: f32 = 205
		if app.match_show_pitch && lm.pitch.active {
			px := i32(cx); py := i32(top_y); pw := i32(left_w); ph := i32(pitch_h)
			rl.DrawRectangle(px, py, pw, ph, rl.Color{0, 74, 0, 245})
			stripe_w := pw / 10
			for st in 0..<10 {if st % 2 == 1 {rl.DrawRectangle(px + i32(st)*stripe_w, py, stripe_w, ph, rl.Color{0, 88, 0, 245})}}
			pln := rl.Color{0, 186, 0, 235}
			rl.DrawRectangleLinesEx({f32(px), f32(py), f32(pw), f32(ph)}, 1, pln)
			rl.DrawLine(px + pw/2, py, px + pw/2, py + ph, pln)
			rl.DrawCircleLines(px + pw/2, py + ph/2, 24, pln)
			rl.DrawRectangleLines(px, py + 42, 58, ph - 84, pln)
			rl.DrawRectangleLines(px + pw - 58, py + 42, 58, ph - 84, pln)
			for side in 0..<2 {
				pcol := side == 0 ? h_kit.bg : a_kit.bg
				pring := side == 0 ? h_kit.fg : a_kit.fg
				for slot in 0..<11 {
					pp := lm.pitch.players[side][slot]
					if !pp.active {continue}
					sx := px + 20 + i32(clamp(int(pp.y), 0, 11)) * (pw - 40) / 11
					sy := py + 16 + i32(clamp(int(pp.x), 0, 8)) * (ph - 32) / 8
					if pp.has_ball {rl.DrawCircle(sx, sy, 9, th.text_yellow)}
					rl.DrawCircle(sx, sy, 6, pcol)
					rl.DrawCircleLines(sx, sy, 6, pring)
				}
			}
			bx_p := px + 20 + i32(clamp(int(lm.pitch.ball_y), 0, 11)) * (pw - 40) / 11
			by_p := py + 16 + i32(clamp(int(lm.pitch.ball_x), 0, 8)) * (ph - 32) / 8
			rl.DrawCircle(bx_p, by_p, 4, rl.RAYWHITE)
			rl.DrawCircleLines(bx_p, by_p, 4, rl.BLACK)
		}

		comm_y := (app.match_show_pitch && lm.pitch.active) ? top_y + pitch_h + 8 : top_y
		comm_h := bot_bar_y - comm_y - 8
		rl.DrawRectangle(i32(cx), i32(comm_y), i32(left_w), i32(comm_h), th.panel_bg)
		ui_text(&app.media, "Live Commentary", cx + 8, comm_y + 4, 14, th.text_yellow, .Narrow_Bold, true)
		rl.DrawLine(i32(cx + 4), i32(comm_y + 22), i32(cx + left_w - 4), i32(comm_y + 22), th.line_col)
		max_lines := max(5, int((comm_h - 28) / 22))
		ev_start := max(0, len(lm.events) - max_lines)
		for i in ev_start..<len(lm.events) {
			line, col, is_goal := format_event_line(app, lm.events[i])
			ry := comm_y + 26 + f32((i - ev_start) * 22)
			if is_goal {rl.DrawRectangle(i32(cx + 4), i32(ry - 1), i32(left_w - 8), 21, th.cm_crimson)}
			ui_text(&app.media, line, cx + 10, ry + 2, 13, col, .Narrow_Bold, true)
		}

		rx := cx + left_w + 10
		rw := cw - left_w - 10
		sq := &lm.squads[user_side]
		rl.DrawRectangle(i32(rx), i32(top_y), i32(rw), i32(body_h), th.panel_bg)
		ui_text(&app.media, fmt.tprintf("Your XI (Subs %d/3 — click to sub)", sq.subs_made), rx + 8, top_y + 4, 13, th.text_yellow, .Narrow_Bold, true)
		for s in 0..<sq.starter_n {
			g := sq.starters[s]; ps := lw.players[g]; pr := lw.profiles[g]
			ry := top_y + 24 + f32(s * 23)
			rr := rl.Rectangle{rx + 4, ry, rw - 8, 22}
			if app.sub_out_slot == s {rl.DrawRectangleRec(rr, th.cm_crimson)}
			if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr) && rl.IsMouseButtonPressed(.LEFT) && lm.phase != .Full_Time {
				app.sub_out_slot = app.sub_out_slot == s ? -1 : s
			}
			draw_cm_blue_badge(&app.media, {rx + 6, ry + 1, 24, 19}, fmt.tprintf("%d", s + 1))
			st_txt := ps.injury_idx >= 0 ? "Inj" : fmt.tprintf("%d%%", int(ps.condition)/100)
			col := ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : th.text_white
			ui_text(&app.media, player_name(app, pr.staff_id), rx + 36, ry + 3, 13, col, .Narrow_Bold, true)
			rat := compute_live_rating(lm, user_side, pr.staff_id, s)
			ui_text_right(&app.media, fmt.tprintf("[%d]", rat), rx + rw - 48, ry + 3, 12, th.text_yellow, .Narrow_Bold)
			ui_text_right(&app.media, st_txt, rx + rw - 8, ry + 3, 12, ps.injury_idx >= 0 ? rl.Color{255, 100, 100, 255} : rl.Color{136, 240, 168, 255})
		}
		bench_y := top_y + 24 + f32(sq.starter_n * 23) + 10
		ui_text(&app.media, "Substitutes", rx + 8, bench_y, 13, th.text_yellow, .Narrow_Bold, true)
		for b in 0..<sq.bench_n {
			g := sq.bench[b]; ps := lw.players[g]; pr := lw.profiles[g]
			ry := bench_y + 20 + f32(b * 23)
			br := rl.Rectangle{rx + 4, ry, rw - 8, 22}
			can_sub := !sq.bench_used[b] && sq.subs_made < 3 && app.sub_out_slot >= 0 && lm.phase != .Full_Time && !app.confirm_quit
			if can_sub {rl.DrawRectangleRec(br, rl.Color{0, 108, 36, 190})}
			if can_sub && rl.CheckCollisionPointRec(rl.GetMousePosition(), br) && rl.IsMouseButtonPressed(.LEFT) {
				if season.make_substitution(lw, lm, user_side, app.sub_out_slot, b) {app.sub_out_slot = -1}
			}
			draw_cm_blue_badge(&app.media, {rx + 6, ry + 1, 24, 19}, fmt.tprintf("S%d", b + 1), th.text_muted)
			tag := sq.bench_used[b] ? "USED" : fmt.tprintf("%d%%", int(ps.condition)/100)
			col := sq.bench_used[b] ? rl.GRAY : th.text_white
			ui_text(&app.media, player_name(app, pr.staff_id), rx + 36, ry + 3, 13, col, .Narrow_Bold, true)
			ui_text_right(&app.media, tag, rx + rw - 8, ry + 3, 12, col)
		}

	case .Stats:
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		ui_text_center(&app.media, "Match Statistics", cx + cw * 0.5, top_y + 10, 18, th.text_yellow, .Bold, true)
		Stat_Pair :: struct {lbl: string, h, a: int}
		pairs := [6]Stat_Pair{
			{"Possession (%)", h_poss, 100 - h_poss},
			{"Total Shots", lm.shots[0], lm.shots[1]},
			{"Shots On Target", lm.shots_on_target[0], lm.shots_on_target[1]},
			{"Corners", lm.corners[0], lm.corners[1]},
			{"Yellow Cards", lm.yellows[0], lm.yellows[1]},
			{"Goals", int(lm.goals[0]), int(lm.goals[1])},
		}
		for sp, si in pairs {
			ry := top_y + 52 + f32(si * 54)
			ui_text_center(&app.media, sp.lbl, cx + cw * 0.5, ry, 14, th.text_yellow, .Narrow_Bold, true)
			bar_x := cx + 84
			bar_w := cw - 168
			tot := max(1, sp.h + sp.a)
			hw := bar_w * f32(sp.h) / f32(tot)
			rl.DrawRectangle(i32(bar_x), i32(ry + 20), i32(hw), 20, h_kit.bg)
			rl.DrawRectangle(i32(bar_x + hw), i32(ry + 20), i32(bar_w - hw), 20, a_kit.bg)
			rl.DrawRectangleLinesEx({bar_x, ry + 20, bar_w, 20}, 1, rl.WHITE)
			draw_cm_blue_badge(&app.media, {cx + 16, ry + 18, 58, 24}, fmt.tprintf("%d", sp.h))
			draw_cm_pts_badge(&app.media, {cx + cw - 74, ry + 18, 58, 24}, fmt.tprintf("%d", sp.a))
		}

	case .Home_Ratings, .Away_Ratings:
		side := app.match_sub_view == .Home_Ratings ? 0 : 1
		sq := &lm.squads[side]
		tname := side == 0 ? home_team.name : away_team.name
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		ui_text_center(&app.media, fmt.tprintf("%s — Live Player Ratings", tname), cx + cw * 0.5, top_y + 8, 18, th.text_yellow, .Bold, true)
		hy := top_y + 36
		draw_cm_col_hdr(&app.media, {cx + 10, hy, 44, 22}, "No")
		draw_cm_col_hdr(&app.media, {cx + 58, hy, 280, 22}, "Player")
		draw_cm_col_hdr(&app.media, {cx + 342, hy, 80, 22}, "Pos")
		draw_cm_col_hdr(&app.media, {cx + 426, hy, 90, 22}, "Cond")
		draw_cm_col_hdr(&app.media, {cx + 520, hy, 90, 22}, "Ability")
		draw_cm_col_hdr(&app.media, {cx + 614, hy, cw - 624, 22}, "Rating")
		for s in 0..<sq.starter_n {
			g := sq.starters[s]; pr := lw.profiles[g]; ps := lw.players[g]
			ry := hy + 26 + f32(s * 28)
			rat := compute_live_rating(lm, side, pr.staff_id, s)
			draw_cm_blue_badge(&app.media, {cx + 10, ry, 44, 23}, fmt.tprintf("%d", s + 1))
			ui_text(&app.media, player_name(app, pr.staff_id), cx + 64, ry + 4, 15, rl.WHITE, .Narrow_Bold, true)
			ui_text_center(&app.media, player_short_pos(pr), cx + 382, ry + 4, 13, th.text_yellow, .Narrow_Bold)
			ui_text_center(&app.media, fmt.tprintf("%d%%", int(ps.condition)/100), cx + 471, ry + 4, 13, rl.Color{136, 240, 168, 255}, .Narrow_Bold)
			ui_text_center(&app.media, fmt.tprintf("%d", pr.current_ability), cx + 565, ry + 4, 13, th.text_cyan, .Narrow_Bold)
			draw_cm_pts_badge(&app.media, {cx + 618, ry, cw - 632, 23}, fmt.tprintf("%d / 10", rat))
		}

	case .Latest_Scores:
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		ui_text_center(&app.media, fmt.tprintf("%s — Latest Scores (%s)", lw.competition_name, fmt_cm_date(lw.today)),
			cx + cw * 0.5, top_y + 10, 17, th.text_yellow, .Bold, true)
		row_i := 0
		for f, fi in lw.fixtures {
			if f.match_date != lw.today {continue}
			ry := top_y + 42 + f32(row_i * 28)
			if ry + 26 > top_y + body_h {break}
			is_mine := fi == lm.fixture_idx
			hg := is_mine ? lm.goals[0] : f.home_goals
			ag := is_mine ? lm.goals[1] : f.away_goals
			col := is_mine ? th.text_yellow : rl.WHITE
			ui_text_right(&app.media, lw.teams[f.home_idx].name, cx + cw * 0.44, ry + 4, 15, col, .Narrow_Bold, true)
			draw_cm_pts_badge(&app.media, {cx + cw * 0.455, ry, cw * 0.09, 23}, fmt.tprintf("%d - %d", hg, ag))
			ui_text(&app.media, lw.teams[f.away_idx].name, cx + cw * 0.56, ry + 4, 15, col, .Narrow_Bold, true)
			row_i += 1
		}

	case .Live_Table:
		rl.DrawRectangle(i32(cx), i32(top_y), i32(cw), i32(body_h), th.panel_bg)
		ui_text_center(&app.media, fmt.tprintf("%s — As It Stands", lw.competition_name), cx + cw * 0.5, top_y + 6, 17, th.text_yellow, .Bold, true)
		rows := season.standings(lw, context.temp_allocator)
		row_h := min(f32(22), (body_h - 36) / f32(max(1, len(rows))))
		for r, i in rows {
			ry := top_y + 30 + f32(i) * row_h
			is_in := r.team_idx == lm.home_idx || r.team_idx == lm.away_idx
			draw_cm_blue_badge(&app.media, {cx + 10, ry, 46, row_h - 2}, fmt_ordinal(int(r.position)))
			ui_text(&app.media, r.name, cx + 64, ry + 2, 13, is_in ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
			ui_text_right(&app.media, fmt.tprintf("P%d", r.played), cx + cw - 150, ry + 2, 13, th.text_muted)
			draw_cm_pts_badge(&app.media, {cx + cw - 72, ry, 58, row_h - 2}, fmt.tprintf("%d", r.points))
		}
	}
}
