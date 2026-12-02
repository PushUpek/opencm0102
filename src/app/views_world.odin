package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import db "../legacy/db"
import season "../sim/season"

// =========================================================================
// Recording 2: Authentic CM 01/02 World, Search, Competitions, Find & History
//   Stage 1: Player & Staff Search (Short List | Player Search | Staff Search | Scout #1..#7 + Cancel|Ok)
//   Stage 2: FIFA World Rankings, World Cup (Qualifiers/Awards/History), European Champions Cup (Seedings/History)
//   Stage 3: Nations & Clubs 3+3 Browser (Nations | Under-21s | Major Clubs / League | Non-League | Other)
//   Stage 4: Find Database Browser (Nation | Club | Non-Player | Player + Search For + Pager)
//   Stage 5: Global History Encyclopedia (Nations | Competitions | Leagues | Clubs | Players)
// =========================================================================

@(private)
continent_name_by_id :: proc(cid: i32) -> string {
	switch cid {
	case 0: return "Africa"
	case 1: return "Asia"
	case 2: return "Europe"
	case 3: return "North America"
	case 4: return "Oceania"
	case 5: return "South America"
	}
	return "Europe"
}

@(private)
continent_tag_by_id :: proc(cid: i32) -> string {
	switch cid {
	case 0: return "AFR"
	case 1: return "ASI"
	case 2: return "EUR"
	case 3: return "NAM"
	case 4: return "OCE"
	case 5: return "SAM"
	}
	return "EUR"
}

@(private)
confed_by_continent :: proc(cid: i32) -> string {
	switch cid {
	case 0: return "CAF"
	case 1: return "AFC"
	case 2: return "UEFA"
	case 3: return "CONCACAF"
	case 4: return "OFC"
	case 5: return "CONMEBOL"
	}
	return "UEFA"
}

// =========================================================================
// Stage 1: Player & Staff Search (exact CrossOver 5+5 tabs + Scout #1..#7!)
// =========================================================================

draw_player_staff_search_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	tw := managed_world(app)
	mt := tw.teams[app.mw.managed_team]
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None

	// Authentic RED banner "Player & Staff Search" with "Funds - £X.XM" top-right!
	banner_r := rl.Rectangle{cx, 10, cw, 60}
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{178, 0, 0, 255}, rl.WHITE, "Player & Staff Search")
	ui_text_right(&app.media, fmt.tprintf("Funds - %s", fmt_money(mt.transfer_budget)), cx + cw - 12, 16, 13, th.text_yellow, .Narrow_Bold, true)

	// Top 5 tabs: Short List | Player Search | Staff Search | Scout #1 | Scout #2
	t5 := (cw - 12) / 5
	top_tabs := [5]struct{idx: int, lbl: string}{
		{0, "Short List"}, {1, "Player Search"}, {2, "Staff Search"}, {3, "Scout #1"}, {4, "Scout #2"},
	}
	for tt, ti in top_tabs {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t5 + 3), tab_y, t5, tab_h}, tt.lbl, app.search_scout_tab == tt.idx) && !ui_blocked {
			app.search_scout_tab = tt.idx
			app.search_page = 0
			app.list_scroll = 0
		}
	}

	// Toolbar: Search ▼ | View ▼ | Live Text Box | Filters | Delete
	tb_y := tab_y + tab_h + 4
	_ = draw_cm_dropdown_btn(&app.media, {cx, tb_y, 114, 22}, "Search")
	_ = draw_cm_dropdown_btn(&app.media, {cx + 118, tb_y, 114, 22}, "View")
	srch_r := rl.Rectangle{cx + 238, tb_y, cw - 472, 22}
	rl.DrawRectangleRec(srch_r, rl.Color{12, 16, 26, 235})
	rl.DrawRectangleLinesEx(srch_r, 1.2, app.search_typing ? th.text_yellow : rl.Color{72, 92, 138, 220})
	if !ui_blocked && rl.IsMouseButtonPressed(.LEFT) {
		app.search_typing = rl.CheckCollisionPointRec(rl.GetMousePosition(), srch_r)
	}
	if app.search_typing && !ui_blocked {
		poll_text_input(app.search_query_buf[:], &app.search_query_len)
	}
	q_str := string(app.search_query_buf[:app.search_query_len])
	if app.search_query_len == 0 && !app.search_typing {
		ui_text(&app.media, "Filter by name or club...", srch_r.x + 6, srch_r.y + 4, 12, th.text_muted, .Narrow)
	} else {
		ui_text(&app.media, app.search_typing ? fmt.tprintf("%s|", q_str) : q_str, srch_r.x + 6, srch_r.y + 4, 12, th.text_yellow, .Narrow_Bold)
	}
	if draw_cm_grey_btn(&app.media, {cx + cw - 228, tb_y, 112, 22}, "Filters", true, 12) && !ui_blocked {
		app.transfer_pos_filt = (app.transfer_pos_filt + 1) % 5
		app.search_page = 0
	}
	can_del := app.search_scout_tab == 0 && len(app.shortlist) > 0
	if draw_cm_grey_btn(&app.media, {cx + cw - 112, tb_y, 112, 22}, "Delete", can_del, 12) && !ui_blocked && can_del {
		clear(&app.shortlist)
		set_status(app, "Cleared Short List.")
	}

	// Gather club scouts from staff.dat (job == 8)
	scouts := make([dynamic]string, 0, 7, context.temp_allocator)
	for si in 0..<db.staff_count(&app.database) {
		off_s := si * db.STAFF_DISK_RECORD_SIZE
		if off_s + db.STAFF_DISK_RECORD_SIZE > len(app.database.staff_raw) {break}
		if app.database.staff_raw[off_s + 61] != 8 {continue}
		st, ok := db.staff_at(&app.database, si)
		if !ok || st.club_id != mt.club_id {continue}
		fn, _ := db.first_name(&app.database, st.first_name_id)
		sn, _ := db.second_name(&app.database, st.second_name_id)
		append(&scouts, fmt.tprintf("%s %s", latin1_to_utf8(fn, context.temp_allocator), latin1_to_utf8(sn, context.temp_allocator)))
		if len(scouts) >= 7 {break}
	}

	py := tb_y + 26
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
	mp := rl.GetMousePosition()
	q_low := strings.to_lower(q_str, context.temp_allocator)

	// SCOUT #1..#7 tabs (indices 3..9)
	if app.search_scout_tab >= 3 {
		sc_i := app.search_scout_tab - 3
		sc_nm := sc_i < len(scouts) ? scouts[sc_i] : fmt.tprintf("Scout #%d", sc_i + 1)
		reg := app.search_scout_region[sc_i]
		reg_names := [5]string{"not assigned", "scouting England", "scouting Europe", "scouting South America", "scouting Worldwide"}
		ui_text_center(&app.media, fmt.tprintf("Scout %s %s", sc_nm, reg_names[reg % 5]), cx + cw * 0.5, py + 6, 14, rl.Color{110, 235, 130, 255}, .Narrow_Bold, true)
		ui_text_center(&app.media, fmt.tprintf("Scout #%d", sc_i + 1), cx + cw * 0.5, py + 28, 18, th.text_yellow, .Bold, true)

		// Assign scout buttons
		assign_lbls := [5]string{"Unassign", "Scout England", "Scout Europe", "Scout S. America", "Scout Worldwide"}
		bw_a := (cw - 48) / 5
		for al, ai in assign_lbls {
			if draw_cm_small_btn(&app.media, {cx + 12 + f32(ai)*(bw_a + 6), py + 60, bw_a, 24}, al, reg == ai) && !ui_blocked {
				app.search_scout_region[sc_i] = ai
				set_status(app, fmt.tprintf("Scout %s: %s.", sc_nm, reg_names[ai]))
			}
		}
		if reg == 0 {
			ui_text_center(&app.media, "No players found", cx + cw * 0.5, py + ph - 32, 16, rl.Color{110, 235, 130, 255}, .Bold, true)
		} else {
			// Show top scouted prospects from loaded divisions
			shown := 0
			for d in 0..<app.mw.active_divisions {
				dw := &app.mw.divisions[d]
				for pr, g in dw.profiles {
					if pr.retired || pr.current_ability < 130 {continue}
					if d == app.mw.managed_div && pr.team_idx == app.mw.managed_team {continue}
					ry := py + 96 + f32(shown * 23)
					if ry + 26 > py + ph - 34 {break}
					rr := rl.Rectangle{cx + 8, ry, cw - 16, 21}
					hov := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)
					if hov {rl.DrawRectangleRec(rr, th.row_hover)}
					if hov && rl.IsMouseButtonPressed(.LEFT) {
						app.selected_div = d; app.selected_team = pr.team_idx; app.selected_player_g = g
						switch_view(app, .Player_Profile)
					}
					ui_text(&app.media, player_name(app, pr.staff_id), cx + 16, ry + 3, 13, hov ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
					ui_text(&app.media, dw.teams[pr.team_idx].name, cx + 240, ry + 3, 13, rl.Color{110, 235, 130, 255}, .Narrow_Bold)
					ui_text(&app.media, player_pos_str(app, pr), cx + cw - 200, ry + 3, 12, th.text_yellow, .Narrow_Bold)
					draw_cm_pts_badge(&app.media, {cx + cw - 102, ry, 90, 20}, fmt_money(season.estimate_player_value(pr, dw.today)))
					shown += 1
					if shown >= 14 {break}
				}
				if shown >= 14 {break}
			}
			ui_text_center(&app.media, fmt.tprintf("%d scouted players found", shown), cx + cw * 0.5, py + ph - 28, 15, rl.Color{110, 235, 130, 255}, .Bold, true)
		}
	} else if app.search_scout_tab == 2 {
		// Staff Search
		ui_text_center(&app.media, "Non-playing staff in your region", cx + cw * 0.5, py + 4, 13, rl.Color{110, 235, 130, 255}, .Narrow_Bold, true)
		ui_text_center(&app.media, "Staff Search", cx + cw * 0.5, py + 22, 17, th.text_yellow, .Bold, true)
		Staff_Hit :: struct {si: int, sid: i32, name, club, role: string}
		hits := make([dynamic]Staff_Hit, 0, 256, context.temp_allocator)
		for si in 0..<db.staff_count(&app.database) {
			off_s := si * db.STAFF_DISK_RECORD_SIZE
			if off_s + db.STAFF_DISK_RECORD_SIZE > len(app.database.staff_raw) {break}
			job := app.database.staff_raw[off_s + 61]
			if job < 1 || job > 9 {continue}
			st, ok := db.staff_at(&app.database, si)
			if !ok {continue}
			fn, _ := db.first_name(&app.database, st.first_name_id)
			sn, _ := db.second_name(&app.database, st.second_name_id)
			nm := fmt.tprintf("%s %s", latin1_to_utf8(fn, context.temp_allocator), latin1_to_utf8(sn, context.temp_allocator))
			det := st.club_id >= 0 ? lookup_club_detail(&app.database, st.club_id) : Club_Detail_Info{}
			cname := len(det.short_name) > 0 ? det.short_name : "Unemployed"
			if len(q_low) > 0 && !strings.contains(strings.to_lower(nm, context.temp_allocator), q_low) && !strings.contains(strings.to_lower(cname, context.temp_allocator), q_low) {continue}
			append(&hits, Staff_Hit{si = si, sid = st.id, name = nm, club = cname, role = staff_job_role_name(job)})
			if len(hits) >= 240 {break}
		}
		per_pg := max(10, int((ph - 96) / 22))
		tot_pg := max(1, (len(hits) + per_pg - 1) / per_pg)
		app.search_page = clamp(app.search_page, 0, tot_pg - 1)
		draw_cm_pager(&app.media, cx + cw - 8, py + 4, &app.search_page, tot_pg, ui_blocked)

		hy := py + 44
		draw_cm_col_hdr(&app.media, {cx + 8, hy, 250, 20}, "Name")
		draw_cm_col_hdr(&app.media, {cx + 260, hy, 220, 20}, "Club")
		draw_cm_col_hdr(&app.media, {cx + 482, hy, cw - 490, 20}, "Job")
		start := app.search_page * per_pg
		for i in 0..<min(per_pg, len(hits) - start) {
			h := hits[start + i]
			ry := hy + 22 + f32(i * 22)
			rr := rl.Rectangle{cx + 6, ry, cw - 12, 20}
			hov := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)
			if hov {rl.DrawRectangleRec(rr, th.row_hover)}
			if hov && rl.IsMouseButtonPressed(.LEFT) {
				app.selected_staff_idx = h.si
				switch_view(app, .Staff_Profile)
			}
			ui_text(&app.media, h.name, cx + 14, ry + 2, 13, hov ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, h.club, cx + 266, ry + 2, 13, rl.Color{110, 235, 130, 255}, .Narrow_Bold)
			ui_text(&app.media, h.role, cx + 488, ry + 2, 13, th.text_yellow, .Narrow_Bold)
		}
		ui_text_center(&app.media, fmt.tprintf("%d staff found", len(hits)), cx + cw * 0.5, py + ph - 26, 15, rl.Color{110, 235, 130, 255}, .Bold, true)
	} else {
		// Short List (tab 0) or Player Search (tab 1)
		sub_lbl := app.search_scout_tab == 0 ? "Players currently on your shortlist" : "Famous players in your region"
		hdr_lbl := app.search_scout_tab == 0 ? "Short List" : "Player Search"
		ui_text_center(&app.media, sub_lbl, cx + cw * 0.5, py + 4, 13, rl.Color{110, 235, 130, 255}, .Narrow_Bold, true)
		ui_text_center(&app.media, hdr_lbl, cx + cw * 0.5, py + 22, 17, th.text_yellow, .Bold, true)

		Search_Pl :: struct {div_i, g: int, val: i64, name, club, based, pos: string, inj: bool}
		hits := make([dynamic]Search_Pl, 0, 256, context.temp_allocator)
		for d in 0..<app.mw.active_divisions {
			dw := &app.mw.divisions[d]
			for pr, g in dw.profiles {
				if pr.retired {continue}
				if app.search_scout_tab == 0 && !app.shortlist[pr.staff_id] {continue}
				switch app.transfer_pos_filt {
				case 1: if pr.gk < 15 {continue}
				case 2: if pr.gk >= 15 || pr.defender < 15 {continue}
				case 3: if pr.gk >= 15 || pr.defender >= 15 || pr.midfielder < 15 {continue}
				case 4: if pr.gk >= 15 || pr.defender >= 15 || pr.midfielder >= 15 {continue}
				}
				nm := player_name(app, pr.staff_id)
				cn := dw.teams[pr.team_idx].name
				if len(q_low) > 0 && !strings.contains(strings.to_lower(nm, context.temp_allocator), q_low) && !strings.contains(strings.to_lower(cn, context.temp_allocator), q_low) {continue}
				append(&hits, Search_Pl{
					div_i = d, g = g, val = season.estimate_player_value(pr, dw.today),
					name = nm, club = cn, based = dw.competition_name,
					pos = player_pos_str(app, pr), inj = dw.players[g].injury_idx >= 0,
				})
				if len(hits) >= 400 {break}
			}
			if len(hits) >= 400 {break}
		}

		per_pg := max(10, int((ph - 96) / 22))
		tot_pg := max(1, (len(hits) + per_pg - 1) / per_pg)
		app.search_page = clamp(app.search_page, 0, tot_pg - 1)
		draw_cm_pager(&app.media, cx + cw - 8, py + 4, &app.search_page, tot_pg, ui_blocked)

		if len(hits) == 0 {
			ui_text_center(&app.media, "No players found", cx + cw * 0.5, py + ph - 32, 16, rl.Color{110, 235, 130, 255}, .Bold, true)
		} else {
			hy := py + 44
			draw_cm_col_hdr(&app.media, {cx + 6,   hy, 30, 20}, "Inf")
			draw_cm_col_hdr(&app.media, {cx + 38,  hy, 198, 20}, "Name")
			draw_cm_col_hdr(&app.media, {cx + 238, hy, 150, 20}, "Club")
			draw_cm_col_hdr(&app.media, {cx + 390, hy, 140, 20}, "Based")
			draw_cm_col_hdr(&app.media, {cx + 532, hy, 96, 20}, "Position")
			draw_cm_col_hdr(&app.media, {cx + 630, hy, cw - 638, 20}, "Value")

			start := app.search_page * per_pg
			for i in 0..<min(per_pg, len(hits) - start) {
				h := hits[start + i]
				ry := hy + 22 + f32(i * 22)
				rr := rl.Rectangle{cx + 6, ry, cw - 12, 20}
				hov := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)
				if hov {rl.DrawRectangleRec(rr, th.row_hover)}
				if hov && rl.IsMouseButtonPressed(.LEFT) {
					app.selected_div = h.div_i
					app.selected_team = app.mw.divisions[h.div_i].profiles[h.g].team_idx
					app.selected_player_g = h.g
					switch_view(app, .Player_Profile)
				}
				if h.inj {
					draw_bevel_rect({cx + 8, ry + 1, 26, 18}, rl.Color{198, 24, 24, 255}, rl.Color{255, 110, 110, 255}, rl.Color{90, 0, 0, 255})
					ui_text_center(&app.media, "Inj", cx + 21, ry + 3, 10, rl.WHITE, .Narrow_Bold)
				}
				ui_text(&app.media, h.name, cx + 42, ry + 2, 13, hov ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, h.club, cx + 242, ry + 2, 13, rl.Color{110, 235, 130, 255}, .Narrow_Bold)
				ui_text(&app.media, h.based, cx + 394, ry + 2, 12, th.text_yellow, .Narrow_Bold)
				ui_text(&app.media, h.pos, cx + 536, ry + 2, 12, th.text_yellow, .Narrow_Bold)
				draw_cm_pts_badge(&app.media, {cx + 630, ry, cw - 638, 20}, fmt_money(h.val))
			}
			ui_text_center(&app.media, fmt.tprintf("%d players found", len(hits)), cx + cw * 0.5, py + ph - 26, 15, rl.Color{110, 235, 130, 255}, .Bold, true)
		}
	}

	// Bottom 5 tabs: Scout #3 | Scout #4 | Scout #5 | Scout #6 | Scout #7
	bot_tabs := [5]struct{idx: int, lbl: string}{
		{5, "Scout #3"}, {6, "Scout #4"}, {7, "Scout #5"}, {8, "Scout #6"}, {9, "Scout #7"},
	}
	for bt, bi in bot_tabs {
		if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t5 + 3), bot_tab_y, t5, bot_tab_h}, bt.lbl, app.search_scout_tab == bt.idx) && !ui_blocked {
			app.search_scout_tab = bt.idx
			app.search_page = 0
		}
	}
}

// =========================================================================
// Stage 2: FIFA World Rankings, World Cup & Champions Cup 1:1
// =========================================================================

draw_fifa_rankings_view :: proc(app: ^App_State, cx, cw, tab_y, bot_bar_y: f32) {
	th := current_theme(&app.media)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{232, 186, 12, 255}, rl.WHITE, "FIFA World Rankings")
	ui_text_center(&app.media, "June 2001", cx + cw * 0.5, tab_y + 4, 20, th.text_yellow, .Bold, true)

	Rank_Entry :: struct {name, cont: string, pts: f32}
	entries := make([dynamic]Rank_Entry, 0, 210, context.temp_allocator)
	top16 := [16]Rank_Entry{
		{"Brazil", "South America", 819.00}, {"France", "Europe", 807.96},
		{"Argentina", "South America", 748.98}, {"Czech Republic", "Europe", 744.96},
		{"Spain", "Europe", 742.98}, {"Italy", "Europe", 728.96},
		{"Portugal", "Europe", 715.98}, {"Holland", "Europe", 709.95},
		{"Norway", "Europe", 704.97}, {"Yugoslavia", "Europe", 703.97},
		{"Germany", "Europe", 699.98}, {"Romania", "Europe", 694.98},
		{"England", "Europe", 688.95}, {"Mexico", "North America", 687.97},
		{"Croatia", "Europe", 686.96}, {"Paraguay", "South America", 654.99},
	}
	seen := make(map[string]bool, 32, context.temp_allocator)
	for e in top16 {append(&entries, e); seen[e.name] = true}
	pts_cur: f32 = 645.0
	for i in 0..<db.nation_count(&app.database) {
		n, ok := db.nation_at(&app.database, i)
		if !ok || len(n.name) == 0 {continue}
		nm := latin1_to_utf8(n.name, context.temp_allocator)
		if seen[nm] {continue}
		append(&entries, Rank_Entry{name = nm, cont = continent_name_by_id(n.continent_id), pts = max(f32(15.0), pts_cur)})
		pts_cur -= 3.1
	}

	py := tab_y + 34
	ph := bot_bar_y - py - 8
	per_pg := max(12, int((ph - 12) / 24))
	tot_pg := max(1, (len(entries) + per_pg - 1) / per_pg)
	app.fifa_rank_page = clamp(app.fifa_rank_page, 0, tot_pg - 1)
	draw_cm_pager(&app.media, cx + cw - 4, tab_y + 4, &app.fifa_rank_page, tot_pg, app.confirm_quit)

	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
	start := app.fifa_rank_page * per_pg
	for i in 0..<min(per_pg, len(entries) - start) {
		e := entries[start + i]
		ry := py + 6 + f32(i * 24)
		draw_cm_blue_badge(&app.media, {cx + 8, ry, 54, 21}, fmt_ordinal(start + i + 1))
		ui_text(&app.media, e.name, cx + 74, ry + 3, 15, rl.WHITE, .Bold, true)
		ui_text(&app.media, e.cont, cx + cw * 0.50, ry + 3, 13, th.text_yellow, .Narrow_Bold, true)
		draw_cm_pts_badge(&app.media, {cx + cw - 118, ry, 108, 21}, fmt.tprintf("%.2f", e.pts))
	}
}

draw_intl_tournament_v2_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None

	// Authentic CrossOver tournament banner colors & draw dates
	bg_col := rl.Color{232, 186, 12, 255}
	fg_col := rl.WHITE
	tname := "FIFA World Cup"
	draw_msg := "The draw will be made on Thursday 27th December 2001."
	switch app.intl_tourn_kind {
	case 0: tname = "FIFA World Cup"; bg_col = rl.Color{232, 186, 12, 255}
	case 1: tname = "European Championship"; bg_col = rl.Color{16, 62, 168, 255}; draw_msg = "The draw will be made on Saturday 2nd February 2002."
	case 2: tname = "Copa America"; bg_col = rl.Color{22, 118, 42, 255}; draw_msg = "The draw will be made on Sunday 15th July 2001."
	case 3: tname = "UEFA Cup"; bg_col = rl.Color{18, 28, 86, 255}; draw_msg = "The draw will be made on Friday 24th August 2001."
	case 4: tname = "FIFA Club World Championship"; bg_col = rl.Color{12, 22, 148, 255}; draw_msg = "The draw will be made on Saturday 8th February 2003."
	case 5: tname = "Olympic Games"; bg_col = rl.Color{212, 16, 16, 255}; draw_msg = "The draw will be made on Saturday 20th March 2004."
	case 6: tname = "African Cup of Nations"; bg_col = rl.Color{24, 178, 36, 255}; draw_msg = "The draw will be made on Saturday 6th October 2001."
	case 7: tname = "World Cup African Qualifying Section"; bg_col = rl.Color{232, 186, 12, 255}; draw_msg = "The draw has not yet been made."
	}

	if app.intl_subtab == 7 { // Awards
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, bg_col, fg_col, "World Cup Awards")
		ui_text_center(&app.media, "World Cup Golden Boot", cx + cw * 0.5, tab_y + 4, 20, th.text_yellow, .Bold, true)
		_ = draw_cm_dropdown_btn(&app.media, {cx, tab_y + 32, 140, 22}, "View")
		py := tab_y + 60
		ph := bot_tab_y - py + bot_tab_h
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		ui_text_center(&app.media, "No awards have been made.", cx + cw * 0.5, py + ph * 0.45, 16, rl.WHITE, .Bold, true)
		return
	}
	if app.intl_subtab == 8 { // World Cup History (1930-1998, exact CrossOver!)
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, bg_col, fg_col, "World Cup History")
		t4 := (cw - 9) / 4
		htabs := [4]string{"Winners", "Records", "Attendances", "Results"}
		for tn, ti in htabs {
			if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t4 + 3), tab_y, t4, tab_h}, tn, app.intl_hist_tab == ti) && !ui_blocked {
				app.intl_hist_tab = ti
			}
		}
		py := tab_y + tab_h + 8
		ph := bot_tab_y - py - 6
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		if app.intl_hist_tab == 0 {
			col_w := (cw - 76) / 4
			draw_cm_col_hdr(&app.media, {cx + 68, py + 4, col_w, 20}, "Winners")
			draw_cm_col_hdr(&app.media, {cx + 70 + col_w, py + 4, col_w, 20}, "Runners-up")
			draw_cm_col_hdr(&app.media, {cx + 72 + col_w*2, py + 4, col_w, 20}, "Third Place")
			draw_cm_col_hdr(&app.media, {cx + 74 + col_w*3, py + 4, col_w, 20}, "Hosts")
			WC_Win :: struct {yr, w, r, t, h: string}
			wc := [16]WC_Win{
				{"1998", "France", "Brazil", "Croatia", "France"}, {"1994", "Brazil", "Italy", "Sweden", "U.S.A."},
				{"1990", "W Germany", "Argentina", "Italy", "Italy"}, {"1986", "Argentina", "W Germany", "France", "Mexico"},
				{"1982", "Italy", "W Germany", "Poland", "Spain"}, {"1978", "Argentina", "Holland", "Brazil", "Argentina"},
				{"1974", "W Germany", "Holland", "Poland", "W Germany"}, {"1970", "Brazil", "Italy", "W Germany", "Mexico"},
				{"1966", "England", "W Germany", "Portugal", "England"}, {"1962", "Brazil", "Czechoslovakia", "Chile", "Chile"},
				{"1958", "Brazil", "Sweden", "France", "Sweden"}, {"1954", "W Germany", "Hungary", "Austria", "Switzerland"},
				{"1950", "Uruguay", "Brazil", "Sweden", "Brazil"}, {"1938", "Italy", "Hungary", "Brazil", "France"},
				{"1934", "Italy", "Czechoslovakia", "Germany", "Italy"}, {"1930", "Uruguay", "Argentina", "-", "Uruguay"},
			}
			for w, wi in wc {
				ry := py + 28 + f32(wi * 22)
				if ry + 20 > py + ph {break}
				draw_cm_blue_badge(&app.media, {cx + 6, ry, 56, 20}, w.yr)
				ui_text(&app.media, w.w, cx + 74, ry + 2, 13, rl.WHITE, .Bold, true)
				ui_text(&app.media, w.r, cx + 76 + col_w, ry + 2, 13, rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, w.t, cx + 78 + col_w*2, ry + 2, 13, rl.WHITE, .Narrow_Bold, true)
				ui_text(&app.media, w.h, cx + 80 + col_w*3, ry + 2, 13, rl.Color{255, 168, 42, 255}, .Narrow_Bold, true)
			}
		} else {
			ui_text_center(&app.media, "All Time", cx + cw * 0.5, py + 8, 17, th.text_yellow, .Bold, true)
			ui_text(&app.media, "Most Times Winner", cx + 24, py + 42, 14, rl.WHITE, .Bold, true)
			ui_text(&app.media, "Brazil - 4", cx + cw * 0.45, py + 42, 14, th.text_yellow, .Bold, true)
		}
		t3 := (cw - 6) / 3
		for bn, bi in ([3]string{"Sequences", "Teams", "Players"}) {
			if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t3 + 3), bot_tab_y, t3, bot_tab_h}, bn, app.intl_hist_tab == 4 + bi) && !ui_blocked {
				app.intl_hist_tab = 4 + bi
			}
		}
		return
	}

	banner_r := rl.Rectangle{cx, 10, cw, 60}
	draw_cm_floating_banner(&app.media, banner_r, bg_col, fg_col, tname)
	// Authentic CrossOver [▸] competition quick-switcher (top-left) & Print ▼ (top-right)
	sw_r := rl.Rectangle{banner_r.x + 6, banner_r.y + 6, 18, 20}
	draw_bevel_rect(sw_r, rl.Color{240, 240, 240, 235}, rl.WHITE, rl.Color{80, 80, 80, 255})
	rl.DrawTriangle({sw_r.x + 6, sw_r.y + 5}, {sw_r.x + 6, sw_r.y + 15}, {sw_r.x + 13, sw_r.y + 10}, rl.BLACK)
	if !ui_blocked && rl.CheckCollisionPointRec(rl.GetMousePosition(), sw_r) && rl.IsMouseButtonPressed(.LEFT) {
		c_items := [8]string{
			"FIFA World Cup", "European Championship", "Copa America", "UEFA Cup",
			"FIFA Club World Championship", "Olympic Games", "African Cup of Nations", "World Cup Qualifiers",
		}
		open_dropdown(&app.dropdown, .Comp_Switcher, sw_r, c_items[:], app.intl_tourn_kind)
	}
	pr_r := rl.Rectangle{banner_r.x + banner_r.width - 82, banner_r.y + 6, 76, 20}
	draw_bevel_rect(pr_r, rl.Color{240, 240, 240, 235}, rl.WHITE, rl.Color{80, 80, 80, 255})
	ui_text_center(&app.media, "Print", pr_r.x + pr_r.width * 0.42, pr_r.y + 3, 12, rl.BLACK, .Narrow_Bold)
	rl.DrawTriangle({pr_r.x + pr_r.width - 14, pr_r.y + 7}, {pr_r.x + pr_r.width - 10, pr_r.y + 13}, {pr_r.x + pr_r.width - 6, pr_r.y + 7}, rl.BLACK)
	if !ui_blocked && rl.CheckCollisionPointRec(rl.GetMousePosition(), pr_r) && rl.IsMouseButtonPressed(.LEFT) {
		pr_items := [5]string{"Squad", "Stats", "Transfers", "Fixtures", "All"}
		open_dropdown(&app.dropdown, .Banner_Print, pr_r, pr_items[:])
	}
	t4 := (cw - 9) / 4
	top_l := [4]string{"Table", "Results", "Fixtures", "Schedule"}
	for tn, ti in top_l {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t4 + 3), tab_y, t4, tab_h}, tn, app.intl_subtab == ti) && !ui_blocked {
			app.intl_subtab = ti
		}
	}
	py := tab_y + tab_h + 8
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	if app.intl_subtab == 4 { // Qualifiers (exact CrossOver!)
		quals := [11][2]string{
			{"France", "Previous winner"}, {"South Korea", "Host nation"}, {"Japan", "Host nation"},
			{"Costa Rica", ""}, {"Honduras", ""}, {"Mexico", ""},
			{"Cameroon", ""}, {"Nigeria", ""}, {"Senegal", ""}, {"Tunisia", ""}, {"South Africa", ""},
		}
		for q, qi in quals {
			ry := py + 14 + f32(qi * 23)
			ui_text(&app.media, q[0], cx + 22, ry, 15, rl.WHITE, .Bold, true)
			if len(q[1]) > 0 {
				ui_text(&app.media, q[1], cx + 220, ry + 2, 13, th.text_yellow, .Narrow_Bold, true)
			}
		}
	} else {
		ui_text_center(&app.media, "Group Stage", cx + cw * 0.5, py + 10, 18, th.text_yellow, .Bold, true)
		ui_text_center(&app.media, draw_msg, cx + cw * 0.5, py + ph * 0.45, 16, rl.WHITE, .Bold, true)
	}

	t5 := (cw - 12) / 5
	bot_l := [5]struct{idx: int, lbl: string}{{4, "Qualifiers"}, {5, "Team Stats"}, {6, "Player Stats"}, {7, "Awards >"}, {8, "History >"}}
	for bl, bi in bot_l {
		if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t5 + 3), bot_tab_y, t5, bot_tab_h}, bl.lbl, app.intl_subtab == bl.idx) && !ui_blocked {
			app.intl_subtab = bl.idx
		}
	}
}

draw_europe_champions_cup_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None

	if app.euro_subtab == 7 { // Champions Cup History (1986-2001, exact CrossOver!)
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{10, 10, 14, 255}, rl.Color{224, 28, 28, 255}, "Champions Cup History")
		t4 := (cw - 9) / 4
		for tn, ti in ([4]string{"Winners", "Records", "Attendances", "Results"}) {
			if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t4 + 3), tab_y, t4, tab_h}, tn, app.euro_hist_tab == ti) && !ui_blocked {
				app.euro_hist_tab = ti
			}
		}
		py := tab_y + tab_h + 8
		ph := bot_tab_y - py - 6
		rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
		col_w := (cw - 80) * 0.5
		draw_cm_col_hdr(&app.media, {cx + 70, py + 4, col_w, 20}, "Winners")
		draw_cm_col_hdr(&app.media, {cx + 74 + col_w, py + 4, col_w, 20}, "Runners-up")
		CC_Win :: struct {yr, w, r: string}
		cc := [16]CC_Win{
			{"2001", "FC Bayern", "Valencia"}, {"2000", "Real Madrid", "Valencia"},
			{"1999", "Man Utd", "FC Bayern"}, {"1998", "Real Madrid", "Juventus"},
			{"1997", "Dortmund", "Juventus"}, {"1996", "Juventus", "Ajax"},
			{"1995", "Ajax", "Milan"}, {"1994", "Milan", "Barcelona"},
			{"1993", "Marseille", "Milan"}, {"1992", "Barcelona", "Sampdoria"},
			{"1991", "Red Star", "Marseille"}, {"1990", "Milan", "Benfica"},
			{"1989", "Milan", "Steaua"}, {"1988", "PSV", "Benfica"},
			{"1987", "Porto", "FC Bayern"}, {"1986", "Steaua", "Barcelona"},
		}
		for w, wi in cc {
			ry := py + 28 + f32(wi * 22)
			if ry + 20 > py + ph {break}
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 56, 20}, w.yr)
			ui_text(&app.media, w.w, cx + 76, ry + 2, 14, w.w == "Man Utd" ? th.text_yellow : rl.WHITE, .Bold, true)
			ui_text(&app.media, w.r, cx + 80 + col_w, ry + 2, 14, rl.WHITE, .Bold, true)
		}
		t3 := (cw - 6) / 3
		for bn, bi in ([3]string{"Sequences", "Teams", "Players"}) {
			if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t3 + 3), bot_tab_y, t3, bot_tab_h}, bn, app.euro_hist_tab == 4 + bi) && !ui_blocked {
				app.euro_hist_tab = 4 + bi
			}
		}
		return
	}

	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{10, 10, 14, 255}, rl.Color{224, 28, 28, 255}, "European Champions Cup")
	t4 := (cw - 9) / 4
	for tn, ti in ([4]string{"Rounds", "Results", "Fixtures", "Schedule"}) {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t4 + 3), tab_y, t4, tab_h}, tn, app.euro_subtab == ti) && !ui_blocked {
			app.euro_subtab = ti
		}
	}
	py := tab_y + tab_h + 8
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	switch app.euro_subtab {
	case 4: // Seedings (exact 2-column CrossOver First/Second seeds!)
		col_w := (cw - 24) * 0.5
		left_s := [16]string{
			"Arsenal", "Boavista", "Deportivo", "FC Bayern", "Feyenoord", "Juventus", "Lyon", "Man Utd",
			"Nantes", "Olympiakos", "PSV", "Real Madrid", "Roma", "Schalke 04", "Sparta Prague", "Spartak Moscow",
		}
		right_s := [16]string{
			"Lokomotiv", "Mallorca", "PAO", "Parma", "Rosenborg", "Slavia Prague", "Tirol Innsbruck", "Anderlecht",
			"Brann", "Dunaferr", "FC København", "Galatasaray", "Gorica", "Hajduk", "Inter Bratislava", "Levski",
		}
		for i in 0..<16 {
			ry := py + 10 + f32(i * 23)
			if ry + 20 > py + ph {break}
			ui_text(&app.media, left_s[i], cx + 14, ry, 14, left_s[i] == "Man Utd" ? th.text_yellow : rl.WHITE, .Bold, true)
			ui_text_right(&app.media, "First seeds", cx + col_w - 6, ry + 2, 12, th.text_yellow, .Narrow_Bold)
			ui_text(&app.media, right_s[i], cx + col_w + 16, ry, 14, rl.WHITE, .Bold, true)
			ui_text_right(&app.media, "Second seeds", cx + cw - 14, ry + 2, 12, th.text_yellow, .Narrow_Bold)
		}
	case 3: // Schedule
		sched := [12][2]string{
			{"Wed 11th Jul 2001", "First Qualifying Phase First Leg"}, {"Wed 18th Jul 2001", "First Qualifying Phase Second Leg"},
			{"Wed 25th Jul 2001", "Second Qualifying Phase First Leg"}, {"Wed 1st Aug 2001", "Second Qualifying Phase Second Leg"},
			{"Wed 8th Aug 2001", "Third Qualifying Phase First Leg"}, {"Wed 22nd Aug 2001", "Third Qualifying Phase Second Leg"},
			{"Tue 11th Sep 2001", "Phase 1 Group Stage"}, {"Wed 12th Sep 2001", "Phase 1 Group Stage"},
			{"Tue 18th Sep 2001", "Phase 1 Group Stage"}, {"Wed 19th Sep 2001", "Phase 1 Group Stage"},
			{"Tue 25th Sep 2001", "Phase 1 Group Stage"}, {"Wed 26th Sep 2001", "Phase 1 Group Stage"},
		}
		for sc, si in sched {
			ry := py + 10 + f32(si * 24)
			draw_cm_blue_badge(&app.media, {cx + 8, ry, 134, 21}, sc[0])
			ui_text(&app.media, sc[1], cx + 154, ry + 3, 14, rl.WHITE, .Narrow_Bold, true)
		}
	case: // Rounds / Results / Fixtures — render live Champions Cup ties
		ui_text_center(&app.media, "Champions Cup Ties", cx + cw * 0.5, py + 8, 17, th.text_yellow, .Bold, true)
		ec := &app.mw.euro_cup
		if len(ec.ties) == 0 {
			ui_text_center(&app.media, "Second Qualifying Phase draw pending.", cx + cw * 0.5, py + ph * 0.45, 15, rl.WHITE, .Bold, true)
		} else {
			for tie, ti in ec.ties {
				ry := py + 36 + f32(ti * 25)
				if ry + 24 > py + ph {break}
				hc := ec.clubs[tie.home_idx]
				ac := ec.clubs[tie.away_idx]
				draw_cm_blue_badge(&app.media, {cx + 8, ry, 108, 21}, fmt_cm_short_date(tie.match_date))
				ui_text_right(&app.media, hc.name, cx + cw * 0.46, ry + 3, 14, rl.WHITE, .Bold, true)
				sc := tie.played ? fmt.tprintf("%d - %d", tie.home_goals, tie.away_goals) : "v"
				draw_cm_pts_badge(&app.media, {cx + cw * 0.48, ry, 68, 21}, sc)
				ui_text(&app.media, ac.name, cx + cw * 0.58, ry + 3, 14, rl.WHITE, .Bold, true)
			}
		}
	}

	// Bottom 4 tabs: Seedings | Team Stats | Player Stats | History >
	bot_e := [4]struct{idx: int, lbl: string}{{4, "Seedings"}, {5, "Team Stats"}, {6, "Player Stats"}, {7, "History >"}}
	for be, bi in bot_e {
		if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t4 + 3), bot_tab_y, t4, bot_tab_h}, be.lbl, app.euro_subtab == be.idx) && !ui_blocked {
			app.euro_subtab = be.idx
		}
	}
}

// =========================================================================
// Stage 3: Nations & Clubs 3+3 Browser (exact CrossOver!)
// =========================================================================

draw_nations_clubs_v2_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{210, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")

	// Top 3 tabs: Nations | Under-21s | Major Clubs
	t3 := (cw - 6) / 3
	for tn, ti in ([3]string{"Nations", "Under-21s", "Major Clubs"}) {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t3 + 3), tab_y, t3, tab_h}, tn, app.nc_tab == ti) && !ui_blocked {
			app.nc_tab = ti; app.list_scroll = 0
		}
	}

	tb_y := tab_y + tab_h + 4
	cont_lbl := continent_name_by_id(i32(app.nc_continent))
	cont_r := rl.Rectangle{cx, tb_y, 160, 22}
	if draw_cm_dropdown_btn(&app.media, cont_r, "Continent") && !ui_blocked {
		conts := [6]string{"Africa", "Asia", "Europe", "North America", "Oceania", "South America"}
		open_dropdown(&app.dropdown, .NC_Continent, cont_r, conts[:], app.nc_continent)
	}

	py := tb_y + 26
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	NC_Row :: struct {name, tag: string, club_id: i32, nation_id: i32}
	rows := make([dynamic]NC_Row, 0, 128, context.temp_allocator)
	hdr := ""
	if app.nc_tab == 0 || app.nc_tab == 1 {
		hdr = app.nc_tab == 0 ? fmt.tprintf("%s Nations", cont_lbl) : fmt.tprintf("%s Under-21s", cont_lbl)
		ctag := continent_tag_by_id(i32(app.nc_continent))
		for i in 0..<db.nation_count(&app.database) {
			n, ok := db.nation_at(&app.database, i)
			if !ok || n.continent_id != i32(app.nc_continent) || len(n.name) == 0 {continue}
			append(&rows, NC_Row{name = latin1_to_utf8(n.name, context.temp_allocator), tag = ctag, nation_id = n.id, club_id = -1})
		}
	} else if app.nc_tab == 3 {
		hdr = "English League Clubs"
		for d in 0..<app.mw.active_divisions {
			dw := &app.mw.divisions[d]
			dtag := fmt.tprintf("ENG  %s", div_short_tag(dw.competition_name, d))
			for tm in dw.teams {
				append(&rows, NC_Row{name = tm.name, tag = dtag, club_id = tm.club_id, nation_id = -1})
			}
		}
	} else {
		hdr = app.nc_tab == 2 ? fmt.tprintf("Major %s Clubs", cont_lbl) : (app.nc_tab == 4 ? "Non-League Clubs" : fmt.tprintf("Other %s Clubs", cont_lbl))
		// Map nation_id -> continent_id
		nat_cont := make(map[i32]i32, 256, context.temp_allocator)
		for i in 0..<db.nation_count(&app.database) {
			if n, ok := db.nation_at(&app.database, i); ok {nat_cont[n.id] = n.continent_id}
		}
		for i in 0..<db.club_count(&app.database) {
			c, ok := db.club_at(&app.database, i)
			if !ok || len(c.name) == 0 {continue}
			if app.nc_tab == 2 && (nat_cont[c.nation_id] != i32(app.nc_continent) || c.reputation < 5500) {continue}
			if app.nc_tab == 4 && c.reputation >= 4000 {continue}
			if app.nc_tab == 5 && nat_cont[c.nation_id] != i32(app.nc_continent) {continue}
			append(&rows, NC_Row{name = latin1_to_utf8(c.name, context.temp_allocator), tag = continent_tag_by_id(nat_cont[c.nation_id]), club_id = c.id, nation_id = c.nation_id})
			if len(rows) >= 160 {break}
		}
	}

	ui_text_center(&app.media, hdr, cx + cw * 0.5, py + 6, 17, th.text_yellow, .Bold, true)
	col_w := (cw - 36) * 0.5
	max_r := max(8, int((ph - 36) / 23))
	vis := max_r * 2
	draw_cm_scrollbar(&app.media, cx + cw - 22, py + 30, ph - 36, &app.list_scroll, len(rows), vis, ui_blocked)
	off := clamp(app.list_scroll, 0, max(0, len(rows) - vis))
	shown := min(vis, len(rows) - off)
	rpc := max(1, min(max_r, (shown + 1) / 2))
	mp := rl.GetMousePosition()

	for i in 0..<shown {
		r := rows[off + i]
		ci := i / rpc
		ri := i % rpc
		rx := cx + 8 + f32(ci) * (col_w + 8)
		ry := py + 32 + f32(ri * 23)
		rr := rl.Rectangle{rx, ry, col_w - 4, 21}
		hov := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		ui_text(&app.media, r.name, rx + 6, ry + 2, 13, hov ? th.text_yellow : rl.WHITE, .Bold, true)
		ui_text_right(&app.media, r.tag, rx + col_w - 8, ry + 3, 11, th.text_yellow, .Narrow_Bold)
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			if r.club_id >= 0 {
				for d in 0..<app.mw.active_divisions {
					for tm, ti in app.mw.divisions[d].teams {
						if tm.club_id == r.club_id {
							app.selected_div = d; app.selected_team = ti
							switch_view(app, .Squad)
							break
						}
					}
				}
			} else if r.nation_id >= 0 {
				app.selected_nation_id = r.nation_id
				app.nat_squad_tab = 0
				app.list_scroll = 0
				switch_view(app, .National_Squad)
			}
		}
	}

	// Bottom 3 tabs: League | Non-League | Other
	for bn, bi in ([3]string{"League", "Non-League", "Other"}) {
		if draw_cm_purple_tab(&app.media, {cx + f32(bi)*(t3 + 3), bot_tab_y, t3, bot_tab_h}, bn, app.nc_tab == 3 + bi) && !ui_blocked {
			app.nc_tab = 3 + bi; app.list_scroll = 0
		}
	}
}

// =========================================================================
// Stage 4: Find 4-Tab Database Browser (Nation | Club | Non-Player | Player)
// =========================================================================

draw_find_browser_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_bar_y: f32) {
	th := current_theme(&app.media)
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{210, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")

	t4 := (cw - 9) / 4
	for tn, ti in ([4]string{"Nation", "Club", "Non-Player", "Player"}) {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t4 + 3), tab_y, t4, tab_h}, tn, app.find_tab == ti) && !ui_blocked {
			app.find_tab = ti; app.find_page = 0
		}
	}

	tb_y := tab_y + tab_h + 4
	ui_text(&app.media, "Search For", cx + 6, tb_y + 4, 13, rl.WHITE, .Narrow_Bold, true)
	inp_r := rl.Rectangle{cx + 88, tb_y, 240, 22}
	rl.DrawRectangleRec(inp_r, rl.Color{12, 16, 26, 235})
	rl.DrawRectangleLinesEx(inp_r, 1.2, app.find_typing ? th.text_yellow : rl.Color{72, 92, 138, 220})
	mp := rl.GetMousePosition()
	if !ui_blocked && rl.IsMouseButtonPressed(.LEFT) {
		app.find_typing = rl.CheckCollisionPointRec(mp, inp_r)
	}
	if app.find_typing && !ui_blocked {
		old_l := app.find_query_len
		poll_text_input(app.find_query_buf[:], &app.find_query_len)
		if app.find_query_len != old_l {app.find_page = 0}
	}
	q_s := string(app.find_query_buf[:app.find_query_len])
	q_low := strings.to_lower(q_s, context.temp_allocator)
	ui_text(&app.media, app.find_typing ? fmt.tprintf("%s|", q_s) : q_s, inp_r.x + 6, inp_r.y + 4, 12, th.text_yellow, .Narrow_Bold)

	py := tb_y + 26
	ph := bot_bar_y - py - 8
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	Find_Row :: struct {c1, c2, c3: string, hi: bool, div_i, team_i, pl_g, st_idx: int, nat_id: i32}
	rows := make([dynamic]Find_Row, 0, 256, context.temp_allocator)
	hdr := ""
	switch app.find_tab {
	case 0: // All Nations
		hdr = "All Nations"
		for i in 0..<db.nation_count(&app.database) {
			n, ok := db.nation_at(&app.database, i)
			if !ok || len(n.name) == 0 {continue}
			nm := latin1_to_utf8(n.name, context.temp_allocator)
			if len(q_low) > 0 && !strings.contains(strings.to_lower(nm, context.temp_allocator), q_low) {continue}
			append(&rows, Find_Row{c1 = nm, c2 = continent_name_by_id(n.continent_id), c3 = confed_by_continent(n.continent_id), div_i = -1, team_i = -1, pl_g = -1, st_idx = -1, nat_id = n.id})
		}
	case 1: // All Clubs
		hdr = "All Clubs"
		nat_names := make(map[i32]string, 256, context.temp_allocator)
		for i in 0..<db.nation_count(&app.database) {
			if n, ok := db.nation_at(&app.database, i); ok {nat_names[n.id] = latin1_to_utf8(n.name, context.temp_allocator)}
		}
		for i in 0..<db.club_count(&app.database) {
			c, ok := db.club_at(&app.database, i)
			if !ok || len(c.name) == 0 {continue}
			nm := latin1_to_utf8(c.name, context.temp_allocator)
			if len(q_low) > 0 && !strings.contains(strings.to_lower(nm, context.temp_allocator), q_low) {continue}
			nn := nat_names[c.nation_id]
			if len(nn) == 0 {nn = "Unknown"}
			div_s := c.reputation >= 7000 ? "Premier Division" : (c.reputation >= 5000 ? "First Division" : "Lower Division")
			append(&rows, Find_Row{c1 = nm, c2 = nn, c3 = div_s, div_i = -1, team_i = -1, pl_g = -1, st_idx = -1, nat_id = -1})
			if len(rows) >= 500 {break}
		}
	case 2: // All Non-Players
		hdr = "All Non-Players"
		mt_id := managed_world(app).teams[app.mw.managed_team].club_id
		for si in 0..<db.staff_count(&app.database) {
			off_s := si * db.STAFF_DISK_RECORD_SIZE
			if off_s + db.STAFF_DISK_RECORD_SIZE > len(app.database.staff_raw) {break}
			job := app.database.staff_raw[off_s + 61]
			if job < 1 || job > 9 {continue}
			st, ok := db.staff_at(&app.database, si)
			if !ok {continue}
			fn, _ := db.first_name(&app.database, st.first_name_id)
			sn, _ := db.second_name(&app.database, st.second_name_id)
			nm := fmt.tprintf("%s, %s", latin1_to_utf8(sn, context.temp_allocator), latin1_to_utf8(fn, context.temp_allocator))
			if len(q_low) > 0 && !strings.contains(strings.to_lower(nm, context.temp_allocator), q_low) {continue}
			det := st.club_id >= 0 ? lookup_club_detail(&app.database, st.club_id) : Club_Detail_Info{}
			cn := len(det.short_name) > 0 ? det.short_name : "Unemployed"
			append(&rows, Find_Row{c1 = nm, c2 = cn, c3 = staff_job_role_name(job), hi = (st.club_id == mt_id), div_i = -1, team_i = -1, pl_g = -1, st_idx = si, nat_id = -1})
			if len(rows) >= 500 {break}
		}
	case 3: // All Players
		hdr = "All Players"
		for d in 0..<app.mw.active_divisions {
			dw := &app.mw.divisions[d]
			for pr, g in dw.profiles {
				if pr.retired {continue}
				nm := player_name(app, pr.staff_id)
				if len(q_low) > 0 && !strings.contains(strings.to_lower(nm, context.temp_allocator), q_low) {continue}
				append(&rows, Find_Row{
					c1 = nm, c2 = dw.teams[pr.team_idx].name, c3 = player_pos_str(app, pr),
					hi = (d == app.mw.managed_div && pr.team_idx == app.mw.managed_team),
					div_i = d, team_i = pr.team_idx, pl_g = g, st_idx = -1, nat_id = -1,
				})
				if len(rows) >= 500 {break}
			}
			if len(rows) >= 500 {break}
		}
	}

	per_pg := max(12, int((ph - 36) / 23))
	tot_pg := max(1, (len(rows) + per_pg - 1) / per_pg)
	app.find_page = clamp(app.find_page, 0, tot_pg - 1)
	draw_cm_pager(&app.media, cx + cw - 4, tb_y, &app.find_page, tot_pg, ui_blocked)

	ui_text_center(&app.media, hdr, cx + cw * 0.5, py + 6, 17, th.text_yellow, .Bold, true)
	start := app.find_page * per_pg
	for i in 0..<min(per_pg, len(rows) - start) {
		r := rows[start + i]
		ry := py + 32 + f32(i * 23)
		rr := rl.Rectangle{cx + 6, ry, cw - 12, 21}
		hov := !ui_blocked && rl.CheckCollisionPointRec(mp, rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		ui_text(&app.media, r.c1, cx + 14, ry + 2, 14, (r.hi || hov) ? th.text_yellow : rl.WHITE, .Bold, true)
		ui_text(&app.media, r.c2, cx + cw * 0.42, ry + 3, 13, th.text_yellow, .Narrow_Bold, true)
		ui_text(&app.media, r.c3, cx + cw * 0.68, ry + 3, 13, rl.Color{255, 148, 32, 255}, .Narrow_Bold, true)
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			if r.pl_g >= 0 {
				app.selected_div = r.div_i; app.selected_team = r.team_i; app.selected_player_g = r.pl_g
				switch_view(app, .Player_Profile)
			} else if r.st_idx >= 0 {
				app.selected_staff_idx = r.st_idx
				switch_view(app, .Staff_Profile)
			} else if r.nat_id >= 0 {
				app.selected_nation_id = r.nat_id
				app.nat_squad_tab = 0
				app.list_scroll = 0
				switch_view(app, .National_Squad)
			}
		}
	}
}

// =========================================================================
// Stage 5: Global History Encyclopedia (Nations | Competitions | Leagues | Clubs | Players)
// =========================================================================

draw_global_history_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_bar_y: f32) {
	th := current_theme(&app.media)
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{16, 22, 132, 255}, rl.WHITE, "History")

	t5 := (cw - 12) / 5
	for tn, ti in ([5]string{"Nations", "Competitions", "Leagues", "Clubs", "Players"}) {
		if draw_cm_purple_tab(&app.media, {cx + f32(ti)*(t5 + 3), tab_y, t5, tab_h}, tn, app.global_hist_tab == ti) && !ui_blocked {
			app.global_hist_tab = ti; app.list_scroll = 0
		}
	}

	py := tab_y + tab_h + 6
	ph := bot_bar_y - py - 8
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	items := make([dynamic]string, 0, 128, context.temp_allocator)
	switch app.global_hist_tab {
	case 0: // Nations
		for i in 0..<db.nation_count(&app.database) {
			if n, ok := db.nation_at(&app.database, i); ok && len(n.name) > 0 {
				append(&items, latin1_to_utf8(n.name, context.temp_allocator))
			}
		}
	case 1: // Competitions
		append(&items, "FIFA World Cup", "European Championship", "Copa America", "African Cup of Nations",
			"European Champions Cup", "UEFA Cup", "European Super Cup", "Intercontinental Cup",
			"English FA Cup", "English League Cup", "Charity Shield")
	case 2: // Leagues (exact CrossOver list!)
		append(&items, "Argentine Premier Division", "Belgian League", "Brazilian League", "Danish League",
			"Dutch KPN-Telecompetition", "English Premier Division", "French League", "German First Division",
			"Italian Serie A", "Japanese J-League", "Scottish Premier Division", "Spanish First Division")
	case 3: // Clubs
		for d in 0..<app.mw.active_divisions {
			for tm in app.mw.divisions[d].teams {append(&items, tm.name)}
		}
	case 4: // Legendary Players (exact CrossOver!)
		append(&items, "Alan Shearer", "Alex James", "Ally McCoist", "Andoni Zubizarreta", "Antonio Rattin",
			"Billy Bingham", "Billy Wright", "Bobby Charlton", "Bryan Robson", "Chris Waddle",
			"Danny McGrain", "Denis Law", "Diego Maradona", "Dino Zoff", "Dixie Dean",
			"Dragan Dzajic", "Duncan Edwards", "Emilio Butragueno", "Enzo Francescoli", "Eusebio",
			"Franz Beckenbauer", "Gerd Muller", "George Best", "Johan Cruyff", "Marco van Basten",
			"Michel Platini", "Pele", "Zinedine Zidane")
	}

	vis := max(12, int((ph - 14) / 23))
	draw_cm_scrollbar(&app.media, cx + cw - 22, py + 6, ph - 12, &app.list_scroll, len(items), vis, ui_blocked)
	off := clamp(app.list_scroll, 0, max(0, len(items) - vis))
	for i in 0..<min(vis, len(items) - off) {
		ry := py + 8 + f32(i * 23)
		ui_text(&app.media, items[off + i], cx + 16, ry + 2, 15, rl.WHITE, .Bold, true)
	}
}
