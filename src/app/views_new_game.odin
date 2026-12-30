package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import sim_db "../sim/db"
import save "../sim/save"
import season "../sim/season"

draw_new_game_wizard_view :: proc(app: ^App_State, W, H, sb_w: f32, banner_r: rl.Rectangle, tab_y, tab_h, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	_ = W
	_ = tab_y
	_ = tab_h
	ng_bg: Bg_Kind = .Setup_Pitch
	switch app.new_game_step {
	case 0, 1, 2: ng_bg = .Setup_Pitch
	case 3, 7, 8: ng_bg = .Default2
	case 4:       ng_bg = .Setup_Pitch
	case 5:       ng_bg = .Default_Pic
	case 6:       ng_bg = .Team
	}
	draw_cm_background(&app.media, ng_bg, sb_w, app.new_game_step == 5 ? 22 : 34)
	draw_cm_left_bar(&app.media, sb_w, H, false)

	// Left game.mbr (identical to CrossOver New Game setup!)
	bx: f32 = 5
	bw := sb_w - 11
	_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
	if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, app.new_game_step != 2) && !app.confirm_quit {
		if app.new_game_step == 3 {app.new_game_step = 0}
		else if app.new_game_step > 0 {app.new_game_step -= 1; app.list_scroll = 0}
		else {switch_view(app, .Main_Menu)}
	}
	_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
	_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
	if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !app.confirm_quit {
		app.new_game_step = 0
		switch_view(app, .Main_Menu)
	}
	if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {
		app.confirm_quit = true
	}

	chosen_div := &app.mw.divisions[app.selected_div]
	chosen := chosen_div.teams[app.selected_team]
	chosen_kit := club_kit_colors(&app.media, chosen.club_id)
	cx_ng := banner_r.x
	cw_ng := banner_r.width

	switch app.new_game_step {
	case 0:
		// STEP 1: Select League(s) — 1:1 CrossOver screen_03_newgame.png (with SELECTED & BACKGROUND columns!)
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
		draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select League(s)")

		// Count selected & background countries
		sel_cnt := 0
		bg_cnt := 0
		for nm in app.nation_modes {
			if nm == .Selected {sel_cnt += 1} else if nm == .Background {bg_cnt += 1}
		}

		// Interactive top option bar: Use Real Players [Yes/No], Attribute Masking [Yes/No], Select All, De-Select All
		opt_y: f32 = 132
		rl.DrawRectangle(i32(cx_ng), i32(opt_y), i32(cw_ng), 26, rl.Color{24, 28, 34, 185})
		ui_text(&app.media, "Use Real Players:", cx_ng + 10, opt_y + 5, 13, rl.WHITE, .Narrow_Bold, true)
		rp_y_r := rl.Rectangle{cx_ng + 132, opt_y + 2, 40, 22}
		rp_n_r := rl.Rectangle{cx_ng + 176, opt_y + 2, 36, 22}
		if app.opt_real_players {rl.DrawRectangleLinesEx(rp_y_r, 1, th.text_yellow)} else {rl.DrawRectangleLinesEx(rp_n_r, 1, th.text_yellow)}
		ui_text_center(&app.media, "Yes", rp_y_r.x + 20, opt_y + 5, 13, app.opt_real_players ? rl.Color{255, 168, 24, 255} : th.text_muted, .Narrow_Bold, true)
		ui_text_center(&app.media, "No", rp_n_r.x + 18, opt_y + 5, 13, !app.opt_real_players ? rl.Color{255, 168, 24, 255} : th.text_muted, .Narrow_Bold, true)
		if !app.confirm_quit && rl.IsMouseButtonPressed(.LEFT) {
			if rl.CheckCollisionPointRec(rl.GetMousePosition(), rp_y_r) {app.opt_real_players = true}
			if rl.CheckCollisionPointRec(rl.GetMousePosition(), rp_n_r) {app.opt_real_players = false}
		}

		ui_text(&app.media, "Attribute Masking:", cx_ng + 236, opt_y + 5, 13, rl.WHITE, .Narrow_Bold, true)
		am_y_r := rl.Rectangle{cx_ng + 368, opt_y + 2, 40, 22}
		am_n_r := rl.Rectangle{cx_ng + 412, opt_y + 2, 36, 22}
		if app.opt_attr_masking {rl.DrawRectangleLinesEx(am_y_r, 1, th.text_yellow)} else {rl.DrawRectangleLinesEx(am_n_r, 1, th.text_yellow)}
		ui_text_center(&app.media, "Yes", am_y_r.x + 20, opt_y + 5, 13, app.opt_attr_masking ? rl.Color{255, 168, 24, 255} : th.text_muted, .Narrow_Bold, true)
		ui_text_center(&app.media, "No", am_n_r.x + 18, opt_y + 5, 13, !app.opt_attr_masking ? rl.Color{255, 168, 24, 255} : th.text_muted, .Narrow_Bold, true)
		if !app.confirm_quit && rl.IsMouseButtonPressed(.LEFT) {
			if rl.CheckCollisionPointRec(rl.GetMousePosition(), am_y_r) {app.opt_attr_masking = true}
			if rl.CheckCollisionPointRec(rl.GetMousePosition(), am_n_r) {app.opt_attr_masking = false}
		}

		if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng - 278, opt_y + 1, 136, 24}, "Select All", true, 13) && !app.confirm_quit {
			// Select top 4 major European countries (England Selected + Italy, Spain, Germany Background)
			for _, ni in app.nation_modes {app.nation_modes[ni] = .None}
			for nat, ni in app.playable_nations {
				if nat.name == "England" {app.nation_modes[ni] = .Selected; app.selected_nation_i = ni}
				else if nat.name == "Italy" || nat.name == "Spain" || nat.name == "Germany" {app.nation_modes[ni] = .Background}
			}
		}
		if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng - 138, opt_y + 1, 136, 24}, "De-Select All", true, 13) && !app.confirm_quit {
			for _, ni in app.nation_modes {app.nation_modes[ni] = .None}
		}

		// Database & Start Year bar (multi-database abstraction + arbitrary start year!)
		db_bar_y := opt_y + 30
		rl.DrawRectangle(i32(cx_ng), i32(db_bar_y), i32(cw_ng), 26, rl.Color{18, 24, 34, 195})
		cur_db_meta := sim_db.meta(app.db_handle)
		n_dbs := len(app.db_catalog.entries)
		ui_text(&app.media, "Database:", cx_ng + 10, db_bar_y + 5, 13, rl.WHITE, .Narrow_Bold, true)
		if n_dbs > 1 {
			if draw_cm_grey_btn(&app.media, {cx_ng + 82, db_bar_y + 2, 24, 22}, "<", true, 12) && !app.confirm_quit {
				next_i := (app.active_db_idx - 1 + n_dbs) % n_dbs
				_ = switch_active_database(app, next_i)
			}
			db_lbl := fmt.tprintf("%s (%d/%d)", cur_db_meta.name, app.active_db_idx + 1, n_dbs)
			ui_text(&app.media, db_lbl, cx_ng + 112, db_bar_y + 5, 13, th.text_yellow, .Narrow_Bold, true)
			if draw_cm_grey_btn(&app.media, {cx_ng + 370, db_bar_y + 2, 24, 22}, ">", true, 12) && !app.confirm_quit {
				next_i := (app.active_db_idx + 1) % n_dbs
				_ = switch_active_database(app, next_i)
			}
		} else {
			ui_text(&app.media, cur_db_meta.name, cx_ng + 84, db_bar_y + 5, 13, th.text_yellow, .Narrow_Bold, true)
		}

		// Start Year stepper (allows starting from any year 1980..2050)
		sy_x := cx_ng + cw_ng - 230
		ui_text(&app.media, "Start Year:", sy_x, db_bar_y + 5, 13, rl.WHITE, .Narrow_Bold, true)
		if draw_cm_grey_btn(&app.media, {sy_x + 78, db_bar_y + 2, 24, 22}, "-", app.selected_start_year > 1980, 13) && !app.confirm_quit {
			if app.selected_start_year > 1980 {app.selected_start_year -= 1}
		}
		ui_text_center(&app.media, fmt_season_label(app.selected_start_year), sy_x + 148, db_bar_y + 5, 13, th.text_cyan, .Bold, true)
		if draw_cm_grey_btn(&app.media, {sy_x + 194, db_bar_y + 2, 24, 22}, "+", app.selected_start_year < 2050, 13) && !app.confirm_quit {
			if app.selected_start_year < 2050 {app.selected_start_year += 1}
		}

		// Translucent dark Country list with SELECTED + BACKGROUND columns & authentic scrollbar!
		lp_y := db_bar_y + 30
		lp_h := bot_bar_y - lp_y - 10
		rl.DrawRectangle(i32(cx_ng), i32(lp_y), i32(cw_ng), i32(lp_h), rl.Color{10, 14, 20, 178})
		vis_l := max(10, int((lp_h - 14) / 28))
		draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, lp_y + 2, lp_h - 4, &app.list_scroll, len(app.playable_nations), vis_l, app.confirm_quit)
		max_l := max(0, len(app.playable_nations) - vis_l)
		l_off := clamp(app.list_scroll, 0, max_l)
		for idx in 0..<min(vis_l, len(app.playable_nations) - l_off) {
			ni := l_off + idx
			nat := app.playable_nations[ni]
			mode := app.nation_modes[ni]
			ry := lp_y + 6 + f32(idx * 28)

			// Country Name (yellow when Selected, cyan when Background, crisp white otherwise)
			name_col := mode == .Selected ? th.text_yellow : (mode == .Background ? th.text_cyan : th.text_white)
			ui_text(&app.media, nat.name, cx_ng + 16, ry + 4, 16, name_col, .Narrow_Bold, true)

			// Column 2: SELECTED clickable box
			sel_box := rl.Rectangle{cx_ng + cw_ng * 0.38, ry + 1, 118, 23}
			sel_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), sel_box)
			if mode == .Selected {
				rl.DrawRectangleLinesEx(sel_box, 1.5, th.text_yellow)
				ui_text_center(&app.media, "SELECTED", sel_box.x + sel_box.width * 0.5, ry + 5, 13, rl.Color{255, 148, 24, 255}, .Narrow_Bold, true)
			} else {
				if sel_hov {rl.DrawRectangleLinesEx(sel_box, 1, th.text_muted)}
				ui_text_center(&app.media, "SELECTED", sel_box.x + sel_box.width * 0.5, ry + 5, 13, sel_hov ? th.text_white : rl.Color{116, 122, 130, 185}, .Narrow_Bold)
			}
			if sel_hov && rl.IsMouseButtonPressed(.LEFT) {
				if mode == .Selected {
					app.nation_modes[ni] = .None
				} else if sel_cnt + bg_cnt < 4 || mode == .Background {
					app.nation_modes[ni] = .Selected
					app.selected_nation_i = ni
				} else {
					set_status(app, "Maximum 4 active countries (Selected + Background) reached.")
				}
			}

			// Column 3: BACKGROUND clickable box
			bg_box := rl.Rectangle{cx_ng + cw_ng * 0.53, ry + 1, 126, 23}
			bg_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), bg_box)
			if mode == .Background {
				rl.DrawRectangleLinesEx(bg_box, 1.5, th.text_yellow)
				ui_text_center(&app.media, "BACKGROUND", bg_box.x + bg_box.width * 0.5, ry + 5, 13, rl.Color{255, 148, 24, 255}, .Narrow_Bold, true)
			} else {
				if bg_hov {rl.DrawRectangleLinesEx(bg_box, 1, th.text_muted)}
				ui_text_center(&app.media, "BACKGROUND", bg_box.x + bg_box.width * 0.5, ry + 5, 13, bg_hov ? th.text_white : rl.Color{116, 122, 130, 185}, .Narrow_Bold)
			}
			if bg_hov && rl.IsMouseButtonPressed(.LEFT) {
				if mode == .Background {
					app.nation_modes[ni] = .None
				} else if sel_cnt + bg_cnt < 4 || mode == .Selected {
					app.nation_modes[ni] = .Background
				} else {
					set_status(app, "Maximum 4 active countries (Selected + Background) reached.")
				}
			}

			// Column 4: Country leagues summary
			info_s := len(nat.comp_ids) > 1 ? fmt.tprintf("%d divs (%s)", len(nat.comp_ids), nat.top_league_name) : nat.top_league_name
			ui_text(&app.media, info_s, cx_ng + cw_ng * 0.69, ry + 5, 13, mode != .None ? th.text_white : th.text_muted, .Narrow_Bold, true)
		}

		// Bottom Back | Next (requires >= 1 SELECTED country!)
		if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
			switch_view(app, .Main_Menu)
		}
		if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", sel_cnt > 0) && !app.confirm_quit {
			// Default start date country to the first SELECTED country
			for nm, ni in app.nation_modes {
				if nm == .Selected {app.start_date_nation_i = ni; break}
			}
			app.setup_progress = 0
			app.setup_world_done = false
			app.list_scroll = 0
			// If >1 active country selected -> show Select Start Date first (exact CM 01/02 flow!)
			if sel_cnt > 1 {
				app.new_game_step = 1
			} else {
				app.new_game_step = 2
			}
		}

	case 1:
		// STEP 2 (when >1 country selected): Select Start Date — pick which country starts the season!
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
		draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select Start Date")

		sp_y: f32 = 148
		sp_h := bot_bar_y - sp_y - 10
		rl.DrawRectangle(i32(cx_ng), i32(sp_y), i32(cw_ng), i32(sp_h), rl.Color{10, 14, 22, 178})
		ui_text_center(&app.media, "Please select which country's start date you wish to begin the game on:", cx_ng + cw_ng * 0.5, sp_y + 18, 16, th.text_yellow, .Narrow_Bold, true)

		row_i := 0
		for nm, ni in app.nation_modes {
			if nm != .Selected {continue}
			nat := app.playable_nations[ni]
			d_pre, _, d_lbl := nation_start_date(nat.name, app.selected_start_year)
			ry := sp_y + 62 + f32(row_i * 46)
			rr := rl.Rectangle{cx_ng + 80, ry, cw_ng - 160, 38}
			sel := ni == app.start_date_nation_i
			hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
			rl.DrawRectangleRec(rr, sel ? rl.Color{0, 0, 148, 220} : rl.Color{16, 20, 28, 175})
			rl.DrawRectangleLinesEx(rr, sel ? 2.0 : 1.0, sel || hov ? th.text_yellow : rl.Color{64, 78, 108, 200})
			if hov && rl.IsMouseButtonPressed(.LEFT) {app.start_date_nation_i = ni}
			ui_text(&app.media, nat.name, rr.x + 18, ry + 9, 18, sel ? th.text_yellow : rl.WHITE, .Bold, true)
			ui_text_right(&app.media, fmt.tprintf("%s  (%s)", d_lbl, fmt_cm_date(d_pre)), rr.x + rr.width - 18, ry + 11, 15, sel ? th.text_yellow : th.text_cyan, .Narrow_Bold, true)
			row_i += 1
		}

		if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
			app.new_game_step = 0
			app.list_scroll = 0
		}
		if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next") && !app.confirm_quit {
			app.setup_progress = 0
			app.setup_world_done = false
			app.new_game_step = 2
		}

	case 2:
		// STEP 3: Setting Up Game Database / Loading Competition History / Creating League Fixtures (BEFORE Add Manager!)
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
		draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Setting Up Game Database")

		pp_y: f32 = 160
		pp_h := bot_bar_y - pp_y - 20
		rl.DrawRectangle(i32(cx_ng), i32(pp_y), i32(cw_ng), i32(pp_h), rl.Color{10, 14, 22, 178})

		stage_lbl := "Initialising Game Database..."
		if app.setup_progress >= 25 && app.setup_progress < 55 {stage_lbl = "Loading Competition History..."}
		else if app.setup_progress >= 55 && app.setup_progress < 85 {stage_lbl = "Creating League Fixtures..."}
		else if app.setup_progress >= 85 {stage_lbl = "Setting Up Players & Staff..."}

		ui_text_center(&app.media, stage_lbl, cx_ng + cw_ng * 0.5, pp_y + pp_h * 0.36, 20, th.text_yellow, .Bold, true)

		// Authentic CM 01/02 beveled progress bar
		pb_w := cw_ng - 180
		pb_x := cx_ng + 90
		pb_y := pp_y + pp_h * 0.50
		draw_bevel_rect({pb_x, pb_y, pb_w, 28}, rl.Color{20, 24, 34, 255}, rl.Color{50, 56, 70, 255}, rl.Color{190, 196, 206, 255})
		fill_w := (pb_w - 6) * f32(clamp(app.setup_progress, 0, 100)) / 100.0
		if fill_w > 2 {
			rl.DrawRectangle(i32(pb_x + 3), i32(pb_y + 3), i32(fill_w), 22, rl.Color{0, 0, 212, 255})
		}
		ui_text_center(&app.media, fmt.tprintf("%d%%", clamp(app.setup_progress, 0, 100)), pb_x + pb_w * 0.5, pb_y + 6, 15, rl.WHITE, .Narrow_Bold, true)

		// Perform actual world initialization once progress reaches 55%
		if app.setup_progress >= 55 && !app.setup_world_done {
			app.setup_world_done = true
			cids := make([dynamic]i32, 0, season.MAX_DIVISIONS, context.temp_allocator)
			app.bg_div_flags = {}
			for i in 0..<season.MAX_DIVISIONS {
				app.div_nation_idx[i] = -1
				app.div_tier_idx[i] = 0
			}
			// Load up to 4 tiers of EVERY SELECTED country (England: Premier + Div 1-3; Italy: Serie A/B/C; Poland: 1/2 Liga; etc.)!
			for nm, ni in app.nation_modes {
				if nm != .Selected {continue}
				nat := app.playable_nations[ni]
				if nat.name == "England" {
					for cid, tier in ([4]i32{7, 8, 9, 10}) {
						if len(cids) >= season.MAX_DIVISIONS {break}
						app.div_nation_idx[len(cids)] = ni
						app.div_tier_idx[len(cids)] = tier
						append(&cids, cid)
					}
				} else {
					for k in 0..<min(4, len(nat.comp_ids)) {
						if len(cids) >= season.MAX_DIVISIONS {break}
						app.div_nation_idx[len(cids)] = ni
						app.div_tier_idx[len(cids)] = k
						append(&cids, nat.comp_ids[k])
					}
				}
			}
			// Also load top division of each BACKGROUND country into remaining slots
			for nm, ni in app.nation_modes {
				if nm == .Background && len(cids) < season.MAX_DIVISIONS && len(app.playable_nations[ni].comp_ids) > 0 {
					app.bg_div_flags[len(cids)] = true
					app.div_nation_idx[len(cids)] = ni
					app.div_tier_idx[len(cids)] = 0
					append(&cids, app.playable_nations[ni].comp_ids[0])
				}
			}
			sd_name := app.start_date_nation_i >= 0 && app.start_date_nation_i < len(app.playable_nations) ? app.playable_nations[app.start_date_nation_i].name : "England"
			chosen_pre, chosen_league, _ := nation_start_date(sd_name, app.selected_start_year)
			new_mw, ok_new := season.init_custom_leagues_world(&app.database, cids[:], chosen_league, 20010818)
			if ok_new {
				cur_db_m := sim_db.meta(app.db_handle)
				season.set_world_db_meta(&new_mw, app.selected_start_year, cur_db_m.id, cur_db_m.fingerprint)
				for d in 0..<new_mw.active_divisions {
					new_mw.divisions[d].today = chosen_pre
				}
				if app.mw_loaded {save.destroy_loaded_multi_league_world(&app.mw)} else {season.destroy_multi_league_world(&app.mw)}
				app.mw = new_mw
				app.mw_loaded = false
				for _, v in app.name_map {delete(v)}
				delete(app.name_map)
				app.name_map = build_name_map(&app.database, &app.mw)
				// Apply Day-1 injuries, loans, squad assessment, and international duty immediately
				// so Club Squad Preview (Step 6) reflects authentic starting availability!
				psetup_path, _ := find_child_path(app.data_dir, "player_setup.cfg", context.temp_allocator)
				_, _ = season.apply_player_setup_cfg(&app.mw, &app.database, &app.player_setup, psetup_path)
				season.assess_all_club_squads(&app.mw, &app.database, &app.player_setup)
				app.intl_state.active_window_key = -1
				clear(&app.intl_state.duty)
				_, _ = season.step_international_duty(&app.mw, &app.intl_state, &app.player_setup, chosen_pre, app_player_name_cb, app, post_news = false)
				app.team_pick_nation_i = app.start_date_nation_i
				init_div := 0
				for d in 0..<app.mw.active_divisions {
					if !app.bg_div_flags[d] && app.div_nation_idx[d] == app.team_pick_nation_i {
						init_div = d
						break
					}
				}
				app.view_div = init_div; app.selected_div = init_div; app.selected_team = 0
			}
		}
		app.setup_progress += 5
		if app.setup_progress >= 100 {
			app.mgr_first_len = 0
			app.mgr_second_len = 0
			app.mgr_active_field = 0
			app.mgr_nat_idx = -1
			app.new_game_step = 3
			app.list_scroll = 0
		}

		_ = draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back", false)
		_ = draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", false)

	case 3:
		// STEP 4: Enter Name (EMPTY by default — exact CrossOver screen_05_add_manager.png!)
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
		draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Enter Name")

		if !app.confirm_quit {
			if rl.IsKeyPressed(.TAB) {app.mgr_active_field = (app.mgr_active_field + 1) % 4}
			switch app.mgr_active_field {
			case 0: poll_text_input(app.mgr_first_buf[:], &app.mgr_first_len)
			case 1: poll_text_input(app.mgr_second_buf[:], &app.mgr_second_len)
			case 2: poll_text_input(app.mgr_pass_buf[:], &app.mgr_pass_len)
			case 3: poll_text_input(app.mgr_repass_buf[:], &app.mgr_repass_len)
			}
		}

		fw := cw_ng - 130
		fx := cx_ng + 65
		fy: f32 = 216
		fh: f32 = 64

		r1 := rl.Rectangle{fx, fy, fw, fh}
		rl.DrawRectangleRec(r1, rl.Color{10, 14, 22, 152})
		rl.DrawRectangleLinesEx(r1, 1.5, app.mgr_active_field == 0 ? th.text_yellow : rl.Color{0, 0, 212, 235})
		if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), r1) && rl.IsMouseButtonPressed(.LEFT) {app.mgr_active_field = 0}
		ui_text(&app.media, "First Name", fx + 22, fy + 22, 18, rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, ":", fx + 260, fy + 22, 18, rl.WHITE, .Narrow_Bold, true)
		f_txt := string(app.mgr_first_buf[:app.mgr_first_len])
		ui_text(&app.media, app.mgr_active_field == 0 ? fmt.tprintf("%s|", f_txt) : f_txt, fx + 286, fy + 22, 18, th.text_yellow, .Narrow_Bold, true)

		r2 := rl.Rectangle{fx, fy + fh + 2, fw, fh}
		rl.DrawRectangleRec(r2, rl.Color{10, 14, 22, 152})
		rl.DrawRectangleLinesEx(r2, 1.5, app.mgr_active_field == 1 ? th.text_yellow : rl.Color{0, 0, 212, 235})
		if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), r2) && rl.IsMouseButtonPressed(.LEFT) {app.mgr_active_field = 1}
		ui_text(&app.media, "Second Name", fx + 22, fy + fh + 24, 18, rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, ":", fx + 260, fy + fh + 24, 18, rl.WHITE, .Narrow_Bold, true)
		s_txt := string(app.mgr_second_buf[:app.mgr_second_len])
		ui_text(&app.media, app.mgr_active_field == 1 ? fmt.tprintf("%s|", s_txt) : s_txt, fx + 286, fy + fh + 24, 18, th.text_yellow, .Narrow_Bold, true)

		r3 := rl.Rectangle{fx, fy + (fh + 2)*2, fw, fh}
		rl.DrawRectangleRec(r3, rl.Color{10, 14, 22, 140})
		rl.DrawRectangleLinesEx(r3, 1.5, app.mgr_active_field == 2 ? th.text_yellow : rl.Color{0, 0, 196, 210})
		if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), r3) && rl.IsMouseButtonPressed(.LEFT) {app.mgr_active_field = 2}
		ui_text(&app.media, "Password (Optional)", fx + 22, fy + (fh + 2)*2 + 22, 18, rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, ":", fx + 260, fy + (fh + 2)*2 + 22, 18, rl.WHITE, .Narrow_Bold, true)
		p_stars := strings.repeat("*", app.mgr_pass_len, context.temp_allocator)
		ui_text(&app.media, app.mgr_active_field == 2 ? fmt.tprintf("%s|", p_stars) : p_stars, fx + 286, fy + (fh + 2)*2 + 22, 18, th.text_yellow, .Narrow_Bold, true)

		r4 := rl.Rectangle{fx, fy + (fh + 2)*3, fw, fh}
		rl.DrawRectangleRec(r4, rl.Color{10, 14, 22, 130})
		rl.DrawRectangleLinesEx(r4, 1.5, app.mgr_active_field == 3 ? th.text_yellow : rl.Color{0, 0, 180, 195})
		if !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), r4) && rl.IsMouseButtonPressed(.LEFT) {app.mgr_active_field = 3}
		ui_text(&app.media, "Re-Type", fx + 22, fy + (fh + 2)*3 + 22, 18, app.mgr_pass_len > 0 ? rl.WHITE : th.text_muted, .Narrow_Bold, true)
		ui_text(&app.media, ":", fx + 260, fy + (fh + 2)*3 + 22, 18, app.mgr_pass_len > 0 ? rl.WHITE : th.text_muted, .Narrow_Bold, true)
		rp_stars := strings.repeat("*", app.mgr_repass_len, context.temp_allocator)
		ui_text(&app.media, app.mgr_active_field == 3 ? fmt.tprintf("%s|", rp_stars) : rp_stars, fx + 286, fy + (fh + 2)*3 + 22, 18, th.text_yellow, .Narrow_Bold, true)

		can_next_name := app.mgr_first_len > 0 || app.mgr_second_len > 0
		if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Cancel") && !app.confirm_quit {
			app.new_game_step = 0
		}
		if (draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", can_next_name) || (can_next_name && rl.IsKeyPressed(.ENTER))) && !app.confirm_quit {
			app.new_game_step = 4
			app.list_scroll = 0
		}

	case 4:
		// STEP 5: Select Nationality — full scrollable list from game/Data/nation.dat!
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
		draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select Nationality")

		np_y: f32 = 148
		np_h := bot_bar_y - np_y - 10
		rl.DrawRectangle(i32(cx_ng), i32(np_y), i32(cw_ng), i32(np_h), rl.Color{10, 14, 20, 168})
		rows_n := max(12, int((np_h - 14) / 29))
		vis_n_pairs := rows_n * 2
		draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, np_y + 2, np_h - 4, &app.list_scroll, (len(app.all_nations) + 1) / 2, rows_n, app.confirm_quit)
		max_no := max(0, (len(app.all_nations) - vis_n_pairs + 1) / 2)
		n_off := clamp(app.list_scroll, 0, max_no) * 2
		col_w := (cw_ng - 44) * 0.5
		for k in 0..<min(vis_n_pairs, len(app.all_nations) - n_off) {
			ni := n_off + k
			nt := app.all_nations[ni]
			col := k % 2
			row := k / 2
			rx := cx_ng + 14 + f32(col) * (col_w + 10)
			ry := np_y + 8 + f32(row * 29)
			rr := rl.Rectangle{rx, ry, col_w - 6, 26}
			sel := ni == app.mgr_nat_idx
			hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
			if sel {rl.DrawRectangleRec(rr, rl.Color{0, 0, 148, 210}); rl.DrawRectangleLinesEx(rr, 1.5, th.text_yellow)}
			else if hover {rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)}
			if hover && rl.IsMouseButtonPressed(.LEFT) {app.mgr_nat_idx = ni}
			ui_text(&app.media, nt.name, rx + 8, ry + 4, 16, sel ? th.text_yellow : th.text_white, .Narrow_Bold, true)
			ui_text_right(&app.media, nt.short_tag, rx + col_w - 10, ry + 6, 13, th.text_yellow, .Narrow_Bold, true)
		}

		can_next_nat := app.mgr_nat_idx >= 0 && app.mgr_nat_idx < len(app.all_nations)
		if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
			app.new_game_step = 3
		}
		if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", can_next_nat) && !app.confirm_quit {
			app.new_game_step = 5
			app.list_scroll = 0
		}

	case 5:
		// STEP 6: Select Team — filtered by active country (defaulting to the selected start-date country, with country tabs if >1 country active!)
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
		draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Select Team")

		// Collect distinct foreground (SELECTED) nations present in loaded divisions
		active_nats := make([dynamic]int, 0, 4, context.temp_allocator)
		for d in 0..<app.mw.active_divisions {
			if app.bg_div_flags[d] {continue}
			ni := app.div_nation_idx[d]
			if ni < 0 || ni >= len(app.playable_nations) {continue}
			exists := false
			for an in active_nats {if an == ni {exists = true; break}}
			if !exists {append(&active_nats, ni)}
		}

		tp_y: f32 = 134
		if len(active_nats) > 1 {
			// Ensure team_pick_nation_i is valid
			valid_pick := false
			for an in active_nats {if an == app.team_pick_nation_i {valid_pick = true; break}}
			if !valid_pick {app.team_pick_nation_i = active_nats[0]}

			nt_w := (cw_ng - f32((len(active_nats) - 1) * 3)) / f32(len(active_nats))
			for an, idx in active_nats {
				if draw_cm_purple_tab(&app.media, {cx_ng + f32(idx) * (nt_w + 3), 128, nt_w, 30}, app.playable_nations[an].name, an == app.team_pick_nation_i) && !app.confirm_quit {
					app.team_pick_nation_i = an
					app.list_scroll = 0
					for d in 0..<app.mw.active_divisions {
						if !app.bg_div_flags[d] && app.div_nation_idx[d] == an {
							app.selected_div = d
							app.selected_team = 0
							app.view_div = d
							break
						}
					}
				}
			}
			tp_y = 164
		}

		Club_Entry :: struct {div: int, idx: int, name: string, tag: string}
		clubs := make([dynamic]Club_Entry, 0, 128, context.temp_allocator)
		div_tags := [4]string{"PRM", "D1", "D2", "D3"}
		for d in 0..<app.mw.active_divisions {
			if app.bg_div_flags[d] {continue} // Background leagues are view-only, just like original CM 01/02!
			if len(active_nats) > 1 && app.div_nation_idx[d] != app.team_pick_nation_i {continue}
			tier := clamp(app.div_tier_idx[d], 0, 3)
			dtag := div_tags[tier]
			for t, ti in app.mw.divisions[d].teams {
				append(&clubs, Club_Entry{div = d, idx = ti, name = t.name, tag = dtag})
			}
		}
		for i := 1; i < len(clubs); i += 1 {
			key := clubs[i]
			j := i - 1
			for j >= 0 && clubs[j].name > key.name {clubs[j + 1] = clubs[j]; j -= 1}
			clubs[j + 1] = key
		}

		tp_h := bot_bar_y - tp_y - 10
		rl.DrawRectangle(i32(cx_ng), i32(tp_y), i32(cw_ng), i32(tp_h), rl.Color{10, 12, 16, 148})
		rows_per_col := max(12, int((tp_h - 14) / 29))
		vis_pairs := rows_per_col * 2
		draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, tp_y + 2, tp_h - 4, &app.list_scroll, (len(clubs) + 1) / 2, rows_per_col, app.confirm_quit)
		max_c_off := max(0, (len(clubs) - vis_pairs + 1) / 2)
		c_off := clamp(app.list_scroll, 0, max_c_off) * 2
		col_w := (cw_ng - 40) * 0.5
		for k in 0..<min(vis_pairs, len(clubs) - c_off) {
			ce := clubs[c_off + k]
			col := k % 2
			row := k / 2
			rx := cx_ng + 10 + f32(col) * (col_w + 8)
			ry := tp_y + 8 + f32(row * 29)
			rr := rl.Rectangle{rx, ry, col_w, 26}
			sel := app.selected_div == ce.div && app.selected_team == ce.idx
			hover := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
			if sel {rl.DrawRectangleLinesEx(rr, 1.5, th.text_yellow)}
			else if hover {rl.DrawRectangleLinesEx(rr, 1, th.text_yellow)}
			if hover && rl.IsMouseButtonPressed(.LEFT) {
				app.selected_div = ce.div
				app.selected_team = ce.idx
				app.view_div = ce.div
			}
			ui_text(&app.media, ce.name, rx + 6, ry + 4, 16, sel ? th.text_yellow : th.text_white, .Narrow_Bold, true)
			ui_text_right(&app.media, "DIV", rx + col_w - 52, ry + 6, 13, th.text_yellow, .Narrow_Bold, true)
			ui_text_right(&app.media, ce.tag, rx + col_w - 8, ry + 6, 13, rl.Color{255, 148, 24, 255}, .Narrow_Bold, true)
		}

		if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
			app.new_game_step = 4
		}
		if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next") && !app.confirm_quit {
			app.new_game_step = 6
			app.list_scroll = 0
		}

	case 6:
		// STEP 7: Club Squad Preview with white "Take Control" button top-right (exact User Screen 1!)
		draw_cm_floating_banner(&app.media, banner_r, chosen_kit.bg, chosen_kit.fg, chosen.name)
		tc_r := rl.Rectangle{banner_r.x + banner_r.width - 154, banner_r.y + 3, 148, 26}
		tc_hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), tc_r)
		draw_bevel_rect(tc_r, tc_hov ? th.text_yellow : rl.WHITE, rl.WHITE, rl.Color{80, 80, 80, 255})
		ui_text_center(&app.media, "Take Control", tc_r.x + tc_r.width * 0.5, tc_r.y + 5, 14, rl.Color{210, 0, 0, 255}, .Narrow_Bold)
		if tc_hov && rl.IsMouseButtonPressed(.LEFT) {app.new_game_step = 7}

		// Top 5 purple tabs matching Screen 1: Squad | Transfers | Next Match | Fixtures | General Info
		t5 := (cw_ng - 12) / 5
		_ = draw_cm_purple_tab(&app.media, {cx_ng, tab_y, t5, tab_h}, "Squad", true)
		_ = draw_cm_purple_tab(&app.media, {cx_ng + t5 + 3, tab_y, t5, tab_h}, "Transfers")
		_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*2, tab_y, t5, tab_h}, "Next Match")
		_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures")
		_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*4, tab_y, t5, tab_h}, "General Info")

		// Grey dropdown strip: View ▼ | Sort By ▼ | Filter ▼
		tb_y := tab_y + tab_h + 6
		_ = draw_cm_dropdown_btn(&app.media, {cx_ng, tb_y, 144, 24}, "View")
		_ = draw_cm_dropdown_btn(&app.media, {cx_ng + 148, tb_y, 144, 24}, "Sort By")
		_ = draw_cm_dropdown_btn(&app.media, {cx_ng + cw_ng - 144, tb_y, 144, 24}, "Filter")

		bot_t_h: f32 = 30
		bot_t_y := bot_bar_y - bot_t_h - 6
		sp_y := tb_y + 28
		sp_h := bot_t_y - sp_y - 6
		rl.DrawRectangle(i32(cx_ng), i32(sp_y), i32(cw_ng), i32(sp_h), rl.Color{10, 14, 20, 178})
		ui_text_center(&app.media, "Position(s)", cx_ng + cw_ng * 0.5, sp_y + 6, 18, th.text_yellow, .Bold, true)

		sq_list := make([dynamic]int, 0, 48, context.temp_allocator)
		for pr, g in chosen_div.profiles {
			if !pr.retired && pr.team_idx == app.selected_team {append(&sq_list, g)}
		}
		rows_pc := max(10, int((sp_h - 40) / 27))
		draw_cm_scrollbar(&app.media, cx_ng + cw_ng - 22, sp_y + 34, sp_h - 38, &app.list_scroll, (len(sq_list) + 1) / 2, rows_pc, app.confirm_quit)
		max_sq_o := max(0, (len(sq_list) - rows_pc * 2 + 1) / 2)
		sq_o := clamp(app.list_scroll, 0, max_sq_o) * 2
		col_w := (cw_ng - 44) * 0.5
		for idx in 0..<min(rows_pc * 2, len(sq_list) - sq_o) {
			g := sq_list[sq_o + idx]
			pr := chosen_div.profiles[g]
			ps := chosen_div.players[g]
			pos := player_pos_str(app, pr)
			col := idx % 2
			row := idx / 2
			rx := cx_ng + 10 + f32(col) * (col_w + 10)
			ry := sp_y + 36 + f32(row * 27)
			draw_cm_blue_badge(&app.media, {rx, ry + 1, 34, 21}, "")
			_, on_loan := season.is_player_on_loan_out(&app.player_setup, pr.staff_id)
			_, on_intl := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id)
			nx := rx + 42
			if ps.injury_idx >= 0 {
				draw_bevel_rect({rx + 40, ry + 2, 28, 20}, rl.Color{198, 24, 24, 255}, rl.Color{255, 110, 110, 255}, rl.Color{90, 0, 0, 255})
				ui_text_center(&app.media, "Inj", rx + 54, ry + 5, 11, rl.WHITE, .Narrow_Bold)
				nx = rx + 72
			} else if on_loan {
				draw_bevel_rect({rx + 40, ry + 2, 28, 20}, rl.Color{0, 128, 176, 255}, rl.Color{110, 224, 255, 255}, rl.Color{0, 56, 86, 255})
				ui_text_center(&app.media, "Loa", rx + 54, ry + 5, 11, rl.WHITE, .Narrow_Bold)
				nx = rx + 72
			} else if on_intl {
				draw_bevel_rect({rx + 40, ry + 2, 28, 20}, rl.Color{20, 74, 198, 255}, rl.Color{110, 170, 255, 255}, rl.Color{10, 32, 96, 255})
				ui_text_center(&app.media, "Int", rx + 54, ry + 5, 11, rl.WHITE, .Narrow_Bold)
				nx = rx + 72
			} else if ps.condition < 8200 {
				draw_bevel_rect({rx + 40, ry + 2, 28, 20}, rl.Color{196, 86, 0, 255}, rl.Color{255, 170, 64, 255}, rl.Color{96, 40, 0, 255})
				ui_text_center(&app.media, "Tir", rx + 54, ry + 5, 11, rl.WHITE, .Narrow_Bold)
				nx = rx + 72
			}
			nm_col := rl.WHITE
			if on_loan {
				nm_col = rl.Color{48, 176, 255, 255}
			} else if ps.injury_idx >= 0 || on_intl {
				nm_col = rl.Color{146, 152, 162, 235}
			}
			ui_text(&app.media, player_name(app, pr.staff_id), nx, ry + 3, 15, nm_col, .Narrow_Bold, true)
			ui_text(&app.media, pos, rx + col_w - 64, ry + 4, 13, th.text_yellow, .Narrow_Bold, true)
		}

		// Bottom 5 purple tabs matching Screen 1: Tactics | Training | Last Match | <League> | History
		_ = draw_cm_purple_tab(&app.media, {cx_ng, bot_t_y, t5, bot_t_h}, "Tactics")
		_ = draw_cm_purple_tab(&app.media, {cx_ng + t5 + 3, bot_t_y, t5, bot_t_h}, "Training")
		_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*2, bot_t_y, t5, bot_t_h}, "Last Match")
		_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*3, bot_t_y, t5, bot_t_h}, chosen_div.competition_name)
		_ = draw_cm_purple_tab(&app.media, {cx_ng + (t5 + 3)*4, bot_t_y, t5, bot_t_h}, "History")

		if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
			app.new_game_step = 5
			app.list_scroll = 0
		}
		_ = draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Next", false)

	case 7:
		// STEP 8: Please Confirm — exact CrossOver screen_09_career.png!
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, manager_full_name(app))
		draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Please Confirm")
		cp_y: f32 = 136
		cp_h := bot_bar_y - cp_y - 10
		rl.DrawRectangle(i32(cx_ng), i32(cp_y), i32(cw_ng), i32(cp_h), rl.Color{10, 14, 20, 138})
		ui_text_center(&app.media, fmt.tprintf("Take control of %s ?", chosen.name), cx_ng + cw_ng * 0.5, cp_y + cp_h * 0.45, 22, rl.WHITE, .Bold, true)

		if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "No") && !app.confirm_quit {
			app.new_game_step = 6
		}
		if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Yes") && !app.confirm_quit {
			app.new_game_step = 8
		}

	case 8:
		// STEP 9: Manager Status — exact CM 01/02 screen before entering the game via "Finish"!
		draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
		draw_cm_sub_banner(&app.media, {cx_ng, 78, cw_ng, 44}, "Manager Status")

		ms_y: f32 = 140
		ms_h := bot_bar_y - ms_y - 10
		rl.DrawRectangle(i32(cx_ng), i32(ms_y), i32(cw_ng), i32(ms_h), rl.Color{10, 14, 22, 178})

		// Grey column headers
		hy := ms_y + 10
		draw_cm_col_hdr(&app.media, {cx_ng + 10, hy, 250, 24}, "Manager Name")
		draw_cm_col_hdr(&app.media, {cx_ng + 264, hy, 260, 24}, "Club")
		draw_cm_col_hdr(&app.media, {cx_ng + 528, hy, 180, 24}, "Competition")
		draw_cm_col_hdr(&app.media, {cx_ng + 712, hy, cw_ng - 722, 24}, "Status")

		// Active human manager row
		ry := hy + 32
		rl.DrawRectangle(i32(cx_ng + 10), i32(ry), i32(cw_ng - 20), 32, rl.Color{0, 0, 144, 195})
		rl.DrawRectangleLinesEx({cx_ng + 10, ry, cw_ng - 20, 32}, 1.5, th.text_yellow)
		ui_text(&app.media, manager_full_name(app), cx_ng + 20, ry + 7, 16, th.text_yellow, .Bold, true)
		ui_text(&app.media, chosen.name, cx_ng + 274, ry + 7, 16, rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, chosen_div.competition_name, cx_ng + 538, ry + 7, 14, th.text_cyan, .Narrow_Bold, true)
		ui_text(&app.media, "Ready", cx_ng + 722, ry + 7, 15, rl.Color{136, 240, 168, 255}, .Narrow_Bold, true)

		// Start date & summary
		ui_text_center(&app.media, fmt.tprintf("Game Start Date: %s  •  %d Active Division(s)  •  Fixtures Generated",
			fmt_cm_date(chosen_div.today), app.mw.active_divisions), cx_ng + cw_ng * 0.5, ms_y + ms_h - 46, 15, th.text_white, .Narrow_Bold, true)

		if draw_cm_grey_btn(&app.media, {cx_ng, bot_bar_y, cw_ng * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {
			app.new_game_step = 6
		}
		if draw_cm_grey_btn(&app.media, {cx_ng + cw_ng * 0.72, bot_bar_y, cw_ng * 0.28, bot_bar_h}, "Finish") && !app.confirm_quit {
			start_career_with_selected(app)
		}
	}

}
