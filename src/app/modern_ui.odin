package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import season "../sim/season"

// Modern UI ("Carbon Gold") shell & dedicated hero screens (Layer 1).
// Classic CM 01/02 mode remains 100% untouched when app.media.ui_style == .Classic.

persist_ui_style_config :: proc(app: ^App_State) {
	_ = save_app_config(App_Config{
		game_root    = app.game_root,
		ui_style     = ui_style_config_str(app.media.ui_style),
		active_db_id = app.active_db_id,
	})
}

set_ui_style :: proc(app: ^App_State, style: UI_Style) {
	if app.media.ui_style == style {return}
	app.media.ui_style = style
	app.sidebar_popup = .None
	app.dropdown.open_id = .None
	persist_ui_style_config(app)
}

toggle_ui_style :: proc(app: ^App_State) {
	next: UI_Style
	switch app.media.ui_style {
	case .Classic:    next = .Classic_HD
	case .Classic_HD: next = .Modern
	case .Modern:     next = .Classic
	}
	set_ui_style(app, next)
}

@(private)
draw_modern_nav_item :: proc(ms: ^Media_State, r: rl.Rectangle, label: string, active := false, badge := "", badge_accent := false, blocked := false) -> bool {
	p := MODERN_CARBON_GOLD
	hov := !blocked && rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
	if active {
		draw_modern_rect(r, p.surface_2, p.border_strong, 0.24)
		rl.DrawRectangleRounded({r.x + 1, r.y + 4, 3, r.height - 8}, 0.8, 4, p.accent)
	} else if hov {
		draw_modern_rect(r, p.surface, p.border, 0.24)
	}
	tc := active ? p.text_primary : (hov ? p.text_primary : p.text_secondary)
	ui_text(ms, label, r.x + 12, r.y + (r.height - 13) * 0.5, 13, tc, active ? .Narrow_Bold : .Narrow, false)
	if len(badge) > 0 {
		bw := max(f32(22), ui_measure(ms, badge, 11, .Narrow_Bold) + 12)
		br := rl.Rectangle{r.x + r.width - bw - 6, r.y + (r.height - 18) * 0.5, bw, 18}
		bg := badge_accent ? p.accent_soft : rl.Color{239, 68, 68, 48}
		bd := badge_accent ? rl.Color{245, 158, 11, 120} : rl.Color{239, 68, 68, 120}
		btc := badge_accent ? p.accent : rl.Color{248, 113, 113, 255}
		draw_modern_rect(br, bg, bd, 0.5)
		ui_text_center(ms, badge, br.x + br.width * 0.5, br.y + 3, 11, btc, .Narrow_Bold, false)
	}
	return hov && rl.IsMouseButtonPressed(.LEFT)
}

draw_modern_career_sidebar :: proc(app: ^App_State, sb_w, H: f32) {
	p := MODERN_CARBON_GOLD
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	unread := season.unread_news_count(&app.mw)
	modal_blk := app.confirm_quit || app.save_dialog.mode != .None

	x: f32 = 10
	w := sb_w - 20
	y: f32 = 10

	// 1. Club + Manager Identity Card
	club_r := rl.Rectangle{x, y, w, 52}
	club_hov := !modal_blk && rl.CheckCollisionPointRec(rl.GetMousePosition(), club_r)
	draw_modern_rect(club_r, club_hov ? p.hover : p.surface, club_hov ? p.border_strong : p.border, 0.22)
	// Club crest square in kit colors
	crest_r := rl.Rectangle{x + 8, y + 9, 34, 34}
	draw_modern_rect(crest_r, kit.bg, rl.Color{255, 255, 255, 65}, 0.25)
	abbr := len(mt.name) >= 2 ? strings.to_upper(mt.name[:2], context.temp_allocator) : "CM"
	ui_text_center(&app.media, abbr, crest_r.x + crest_r.width * 0.5, crest_r.y + 10, 13, kit.fg, .Bold, false)
	club_short := len(mt.name) > 17 ? mt.name[:17] : mt.name
	ui_text(&app.media, club_short, x + 50, y + 10, 13, p.text_primary, .Bold, false)
	mgr_nm := manager_full_name(app)
	if len(mgr_nm) > 20 {mgr_nm = mgr_nm[:20]}
	ui_text(&app.media, mgr_nm, x + 50, y + 28, 11, p.text_secondary, .Narrow, false)
	if club_hov && rl.IsMouseButtonPressed(.LEFT) {
		app.selected_div = app.mw.managed_div
		app.selected_team = app.mw.managed_team
		switch_view(app, .Club_Info)
	}
	y += 64

	// 2. CLUB section
	ui_text(&app.media, "CLUB", x + 10, y, 10, p.text_muted, .Bold, false)
	y += 16
	row_h: f32 = 30
	gap: f32 = 2

	unread_s := unread > 0 ? fmt.tprintf("%d", unread) : ""
	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Inbox", app.view == .Inbox, unread_s, false, modal_blk) {
		switch_view(app, .Inbox)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Squad", app.view == .Squad || app.view == .Player_Profile, "", false, modal_blk) {
		app.selected_div = app.mw.managed_div
		app.selected_team = app.mw.managed_team
		switch_view(app, .Squad)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Tactics", app.view == .Tactics, "", false, modal_blk) {
		switch_view(app, .Tactics)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Training", app.view == .Training, "", false, modal_blk) {
		app.training_return_view = app.view
		switch_view(app, .Training)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Fixtures", app.view == .Fixtures || app.view == .Next_Match, "", false, modal_blk) {
		app.fixtures_my_only = true
		switch_view(app, .Fixtures)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Finances & Board", app.view == .Finances || app.view == .Board_Confidence || app.view == .Club_Info, "", false, modal_blk) {
		app.finances_info_view = 2
		switch_view(app, .Finances)
	}
	y += row_h + 12

	// 3. WORLD section
	ui_text(&app.media, "WORLD", x + 10, y, 10, p.text_muted, .Bold, false)
	y += 16

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "League Table", app.view == .Table || app.view == .League_Stats, "", false, modal_blk) {
		app.view_div = app.mw.managed_div
		switch_view(app, .Table)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Cups & Europe", app.view == .Cup || app.view == .Europe || app.view == .Intl_Tournament, "", false, modal_blk) {
		switch_view(app, .Cup)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Transfers & Scout", app.view == .Transfers || app.view == .Club_Transfers, "", false, modal_blk) {
		app.search_return_view = app.view
		switch_view(app, .Transfers)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Nations & Find", app.view == .Nations_Clubs || app.view == .Find_Browser || app.view == .FIFA_Rankings, "", false, modal_blk) {
		switch_view(app, .Nations_Clubs)
	}
	y += row_h + gap

	if draw_modern_nav_item(&app.media, {x, y, w, row_h}, "Manager Profile", app.view == .Manager_Profile || app.view == .Manager_History || app.view == .Manager_Stats, "", false, modal_blk) {
		switch_view(app, .Manager_Profile)
	}

	// 4. Bottom Footer: Next Match Mini-Card + Save / Options / Classic Switch
	foot_y := H - 142
	if foot_y > y + 10 {
		// Next Match mini card
		nm_r := rl.Rectangle{x, foot_y, w, 58}
		nm_hov := !modal_blk && rl.CheckCollisionPointRec(rl.GetMousePosition(), nm_r)
		draw_modern_rect(nm_r, nm_hov ? p.hover : p.surface, nm_hov ? p.accent : p.border, 0.22)
		ui_text(&app.media, "NEXT MATCH", x + 10, foot_y + 7, 10, p.text_muted, .Bold, false)

		opp_name := "No fixture"
		match_sub := "End of season"
		for f in mw_div.fixtures {
			if f.played {continue}
			if f.home_idx == app.mw.managed_team || f.away_idx == app.mw.managed_team {
				is_h := f.home_idx == app.mw.managed_team
				opp_idx := is_h ? f.away_idx : f.home_idx
				if opp_idx >= 0 && opp_idx < len(mw_div.teams) {
					opp_name = mw_div.teams[opp_idx].name
					if len(opp_name) > 18 {opp_name = opp_name[:18]}
					match_sub = fmt.tprintf("%s · %s", fmt_cm_short_date(f.match_date), is_h ? "Home" : "Away")
				}
				break
			}
		}
		ui_text(&app.media, opp_name, x + 10, foot_y + 22, 13, p.text_primary, .Bold, false)
		ui_text(&app.media, match_sub, x + 10, foot_y + 40, 11, p.accent, .Narrow_Bold, false)
		if nm_hov && rl.IsMouseButtonPressed(.LEFT) {
			switch_view(app, .Next_Match)
		}

		// Save + Options row
		btn_y := foot_y + 66
		half_w := (w - 6) * 0.5
		if draw_cm_small_btn(&app.media, {x, btn_y, half_w, 28}, "Save", false, false) && !modal_blk {
			open_save_dialog(&app.save_dialog, .Save, app.save_path)
		}
		if draw_cm_small_btn(&app.media, {x + half_w + 6, btn_y, half_w, 28}, "Settings", false, false) && !modal_blk {
			app.settings_return_view = app.view
			switch_view(app, .Game_Settings)
		}

		// Classic / Classic HD / Modern quick switch
		sw_y := btn_y + 34
		if draw_cm_small_btn(&app.media, {x, sw_y, w, 28}, "Cycle UI Style (U)", false, false) && !modal_blk {
			toggle_ui_style(app)
		}
	}
}

draw_modern_topbar :: proc(app: ^App_State, sb_w, W: f32, advance_one: bool) {
	p := MODERN_CARBON_GOLD
	mw_div := managed_world(app)
	modal_blk := app.confirm_quit || app.save_dialog.mode != .None
	bar_h: f32 = 48

	rl.DrawRectangle(i32(sb_w), 0, i32(W - sb_w), i32(bar_h), p.sidebar)
	rl.DrawLine(i32(sb_w), i32(bar_h) - 1, i32(W), i32(bar_h) - 1, p.border)

	// Left: Back / Forward nav buttons
	if draw_cm_arrow_box(&app.media, {sb_w + 12, 9, 30, 30}, false, nav_can_back(&app.nav)) && !modal_blk {
		if e, ok := nav_go_back(&app.nav); ok {apply_nav_entry(app, e)}
	}
	if draw_cm_arrow_box(&app.media, {sb_w + 46, 9, 30, 30}, true, nav_can_forward(&app.nav)) && !modal_blk {
		if e, ok := nav_go_forward(&app.nav); ok {apply_nav_entry(app, e)}
	}

	// Quick Find button
	find_r := rl.Rectangle{sb_w + 88, 9, 176, 30}
	find_hov := !modal_blk && rl.CheckCollisionPointRec(rl.GetMousePosition(), find_r)
	draw_modern_rect(find_r, find_hov ? p.hover : p.surface, find_hov ? p.border_strong : p.border, 0.25)
	ui_text(&app.media, "Find player, club...", find_r.x + 12, find_r.y + 8, 12, find_hov ? p.text_primary : p.text_muted, .Narrow, false)
	if find_hov && rl.IsMouseButtonPressed(.LEFT) {
		switch_view(app, .Find_Browser)
	}

	// Right: Prominent Carbon Gold Continue CTA
	can_cont := app.view != .Pre_Match_Confirm && app.view != .Confirm_Action && app.view != .Board_Request && app.view != .FA_Request && app.view != .Go_On_Holiday
	cont_w: f32 = 136
	cont_r := rl.Rectangle{W - cont_w - 14, 7, cont_w, 34}
	if app.has_live_match {
		if draw_cm_small_btn(&app.media, cont_r, "Match Live!", true, true) && !modal_blk {
			switch_view(app, .Match_Day)
		}
	} else {
		cont_hov := can_cont && !modal_blk && rl.CheckCollisionPointRec(rl.GetMousePosition(), cont_r)
		bg := !can_cont ? p.surface_2 : (cont_hov ? p.accent_hover : p.accent)
		tc := !can_cont ? p.text_muted : p.accent_text
		draw_modern_rect(cont_r, bg, !can_cont ? p.border : rl.Color{0, 0, 0, 0}, 0.25)
		ui_text_center(&app.media, "Continue  >", cont_r.x + cont_r.width * 0.5, cont_r.y + 10, 13, tc, .Bold, false)
		if (cont_hov && rl.IsMouseButtonPressed(.LEFT)) || (advance_one && can_cont) {
			app.sidebar_popup = .None
			continue_game_smart(app)
		}
	}

	// Date + Day Phase chip next to Continue
	day_str, date_short := fmt_cm_sidebar_date(mw_div.today)
	date_lbl := fmt.tprintf("%s %s · %s", day_str, date_short, season.day_phase_name(app.day_phase))
	date_w := max(f32(156), ui_measure(&app.media, date_lbl, 12, .Narrow_Bold) + 24)
	date_r := rl.Rectangle{cont_r.x - date_w - 10, 8, date_w, 32}
	draw_modern_rect(date_r, p.surface, p.border, 0.25)
	ui_text_center(&app.media, date_lbl, date_r.x + date_r.width * 0.5, date_r.y + 9, 12, p.text_primary, .Narrow_Bold, false)
}

draw_modern_main_menu :: proc(app: ^App_State, W, H: f32, do_load: bool) {
	p := MODERN_CARBON_GOLD
	draw_cm_background(&app.media, .Setup_Pitch, 0, 226)
	modal_blocked := app.confirm_quit || app.save_dialog.mode != .None

	// Centered 2-column hero container
	box_w := min(f32(900), W - 64)
	box_h: f32 = 470
	bx := (W - box_w) * 0.5
	by := (H - box_h) * 0.5

	// Left branding column
	lx := bx
	lw := box_w * 0.50
	pill_r := rl.Rectangle{lx, by + 44, 240, 26}
	draw_modern_rect(pill_r, p.accent_soft, rl.Color{245, 158, 11, 110}, 0.5)
	ui_text_center(&app.media, "SEASON 2001/02 · BIT-EXACT ENGINE", pill_r.x + pill_r.width * 0.5, pill_r.y + 7, 11, p.accent, .Bold, false)

	ui_text(&app.media, "OpenCM", lx, by + 88, 46, p.text_primary, .Bold, false)
	ocm_w := ui_measure(&app.media, "OpenCM", 46, .Bold)
	ui_text(&app.media, "0102", lx + ocm_w + 2, by + 88, 46, p.accent, .Bold, false)

	_ = ui_text_wrapped(&app.media, "Championship Manager 01/02 rebuilt natively in Odin & WebAssembly — 176 playable leagues, 3,564 clubs, and 1:1 match engine.", lx, by + 150, lw - 28, 22, 14, p.text_secondary, .Narrow, false, 4)

	// Interface Style 3-way live toggle on Main Menu!
	ui_text(&app.media, "INTERFACE STYLE", lx, by + 266, 11, p.text_muted, .Bold, false)
	sw_bg := rl.Rectangle{lx, by + 286, 316, 38}
	draw_modern_rect(sw_bg, p.sidebar, p.border_strong, 0.25)
	if draw_cm_small_btn(&app.media, {sw_bg.x + 4, sw_bg.y + 4, 98, 30}, "Classic", false, false) && !modal_blocked {
		set_ui_style(app, .Classic)
	}
	if draw_cm_small_btn(&app.media, {sw_bg.x + 106, sw_bg.y + 4, 104, 30}, "Classic HD", false, false) && !modal_blocked {
		set_ui_style(app, .Classic_HD)
	}
	_ = draw_cm_small_btn(&app.media, {sw_bg.x + 214, sw_bg.y + 4, 98, 30}, "Modern", true, true)

	ui_text(&app.media, "Press U anytime to cycle Classic / Classic HD / Modern", lx, by + 334, 12, p.text_muted, .Narrow, false)

	// Right Menu Card
	rx := bx + lw + 18
	rw := box_w - lw - 18
	card_r := rl.Rectangle{rx, by + 16, rw, box_h - 32}
	draw_modern_rect(card_r, p.surface, p.border_strong, 0.06)

	mx := card_r.x + 18
	mw := card_r.width - 36
	my := card_r.y + 20
	bh: f32 = 42
	bgap: f32 = 8

	// Primary CTA: Start New Game
	if draw_cm_small_btn(&app.media, {mx, my, mw, 46}, "Start New Game  (176 Leagues)", false, true) && !modal_blocked {
		for _, ni in app.nation_modes {app.nation_modes[ni] = .None}
		app.new_game_step = 0
		app.list_scroll = 0
		app.mgr_first_len = 0
		app.mgr_second_len = 0
		app.mgr_pass_len = 0
		app.mgr_repass_len = 0
		app.mgr_active_field = 0
		app.mgr_nat_idx = -1
		app.setup_progress = 0
		app.setup_world_done = false
		switch_view(app, .New_Game)
	}
	my += 46 + bgap

	when !IS_WASM {
		if draw_cm_glass_btn(&app.media, {mx, my, mw, bh}, "Quick Start Game") && !modal_blocked {
			switch_view(app, .Quick_Start)
		}
		my += bh + bgap
	}

	if (draw_cm_glass_btn(&app.media, {mx, my, mw, bh}, "Restore Saved Game") && !modal_blocked) || do_load {
		open_save_dialog(&app.save_dialog, .Load, app.save_path)
	}
	my += bh + bgap

	if draw_cm_glass_btn(&app.media, {mx, my, mw, bh}, "Game Settings & Appearance") && !modal_blocked {
		app.settings_return_view = .Main_Menu
		switch_view(app, .Game_Settings)
	}
	my += bh + bgap

	half := (mw - 8) * 0.5
	if draw_cm_glass_btn(&app.media, {mx, my, half, bh}, "Hall Of Fame") && !modal_blocked {
		app.list_scroll = 0
		switch_view(app, .Hall_Of_Fame)
	}
	if draw_cm_glass_btn(&app.media, {mx + half + 8, my, half, bh}, "Delete Save") && !modal_blocked {
		open_save_dialog(&app.save_dialog, .Delete, app.save_path)
	}
	my += bh + bgap

	if draw_cm_glass_btn(&app.media, {mx, my, half, bh}, "Game Data Files") && !modal_blocked {
		open_game_data_setup(app, app.game_root, false)
	}
	if draw_cm_glass_btn(&app.media, {mx + half + 8, my, half, bh}, "Credits") && !modal_blocked {
		switch_view(app, .Credits)
	}
	my += bh + bgap

	if draw_cm_glass_btn(&app.media, {mx, my, mw, 36}, "Quit Game") && !modal_blocked {
		if app.opt_confirm_exit {app.confirm_quit = true} else {app.should_quit = true}
	}

	// Status toast if needed
	st_msg := get_status(app)
	if strings.has_prefix(st_msg, "No saved") || strings.has_prefix(st_msg, "Failed") || strings.has_prefix(st_msg, "Deleted") {
		ui_text_center(&app.media, st_msg, W * 0.5, H - 36, 13, p.accent, .Narrow_Bold, false)
	}
}

draw_modern_game_settings :: proc(app: ^App_State, W, H: f32) {
	p := MODERN_CARBON_GOLD
	draw_cm_background(&app.media, .Default2, 0, 228)

	mw := min(f32(820), W - 64)
	mh := min(f32(620), H - 56)
	mx := (W - mw) * 0.5
	my := (H - mh) * 0.5
	draw_modern_rect({mx, my, mw, mh}, p.surface, p.border_strong, 0.04)

	// Header
	rl.DrawRectangle(i32(mx + 1), i32(my + 1), i32(mw - 2), 48, p.sidebar)
	rl.DrawLine(i32(mx), i32(my + 49), i32(mx + mw), i32(my + 49), p.border)
	ui_text(&app.media, "Game Settings & Appearance", mx + 20, my + 14, 18, p.text_primary, .Bold, false)

	langs := [6]string{"English", "Polish", "Spanish", "Italian", "French", "German"}
	curs  := [3]string{"£ GBP", "€ EUR", "$ USD"}
	autos := [3]string{"Never", "Monthly", "Season"}

	ry := my + 62
	row_h: f32 = 34
	lbl_x := mx + 24
	val_x := mx + mw * 0.48
	opt_w: f32 = 104
	blk := app.confirm_quit

	// Row 0: Interface Style (Classic vs Classic HD vs Modern)
	ui_text(&app.media, "Interface Style", lbl_x, ry + 8, 14, p.accent, .Bold, false)
	if draw_cm_small_btn(&app.media, {val_x, ry + 3, opt_w, 28}, "Classic", false, false) && !blk {
		set_ui_style(app, .Classic)
	}
	if draw_cm_small_btn(&app.media, {val_x + opt_w + 6, ry + 3, opt_w, 28}, "Classic HD", false, false) && !blk {
		set_ui_style(app, .Classic_HD)
	}
	if draw_cm_small_btn(&app.media, {val_x + (opt_w + 6) * 2, ry + 3, opt_w, 28}, "Modern", true, true) && !blk {
		set_ui_style(app, .Modern)
	}
	ry += row_h + 6
	rl.DrawLine(i32(mx + 20), i32(ry - 3), i32(mx + mw - 20), i32(ry - 3), p.border)

	// Row 1: Language
	ui_text(&app.media, "Language", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	if draw_cm_small_btn(&app.media, {val_x, ry + 3, 150, 28}, langs[app.opt_language_idx % 6], false, false) && !blk {
		app.opt_language_idx = (app.opt_language_idx + 1) % 6
	}
	ry += row_h

	// Row 2: Currency
	ui_text(&app.media, "Currency", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	for ci in 0..<3 {
		if draw_cm_small_btn(&app.media, {val_x + f32(ci) * (opt_w + 6), ry + 3, opt_w, 28}, curs[ci], app.opt_currency_idx == ci, false) && !blk {
			app.opt_currency_idx = ci
		}
	}
	ry += row_h

	// Row 3: Wages
	ui_text(&app.media, "Wages Display", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	w_lbls := [3]string{"Weekly", "Monthly", "Yearly"}
	for wi in 0..<3 {
		if draw_cm_small_btn(&app.media, {val_x + f32(wi) * (opt_w + 6), ry + 3, opt_w, 28}, w_lbls[wi], app.opt_wages_idx == wi, false) && !blk {
			app.opt_wages_idx = wi
		}
	}
	ry += row_h

	// Row 4: Screen Mode
	ui_text(&app.media, "Screen Mode", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	if draw_cm_small_btn(&app.media, {val_x, ry + 3, opt_w, 28}, "Fullscreen", app.opt_fullscreen, false) && !blk {
		if !app.opt_fullscreen {app.opt_fullscreen = true; rl.ToggleFullscreen()}
	}
	if draw_cm_small_btn(&app.media, {val_x + opt_w + 6, ry + 3, opt_w, 28}, "Windowed", !app.opt_fullscreen, false) && !blk {
		if app.opt_fullscreen {app.opt_fullscreen = false; rl.ToggleFullscreen()}
	}
	ry += row_h

	// Row 5: Background Artwork
	bg_on := app.media.bg_override <= int(Bg_Kind.Referee)
	ui_text(&app.media, "Background Artwork (.RGN)", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	if draw_cm_small_btn(&app.media, {val_x, ry + 3, opt_w, 28}, "Subtle", bg_on, false) && !blk {
		app.media.bg_override = -1
	}
	if draw_cm_small_btn(&app.media, {val_x + opt_w + 6, ry + 3, opt_w, 28}, "Off", !bg_on, false) && !blk {
		app.media.bg_override = int(Bg_Kind.Referee) + 1
	}
	ry += row_h

	// Row 6: Sound
	ui_text(&app.media, "Match Sound Effects", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	if draw_cm_small_btn(&app.media, {val_x, ry + 3, opt_w, 28}, "On", app.media.sfx_enabled, false) && !blk {
		app.media.sfx_enabled = true
	}
	if draw_cm_small_btn(&app.media, {val_x + opt_w + 6, ry + 3, opt_w, 28}, "Off", !app.media.sfx_enabled, false) && !blk {
		app.media.sfx_enabled = false
	}
	ry += row_h

	// Row 7: Database Size
	ui_text(&app.media, "Database Size", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	db_lbls := [3]string{"Normal", "Minimum", "Maximum"}
	for di in 0..<3 {
		if draw_cm_small_btn(&app.media, {val_x + f32(di) * (opt_w + 6), ry + 3, opt_w, 28}, db_lbls[di], app.opt_db_size_idx == di, false) && !blk {
			app.opt_db_size_idx = di
		}
	}
	ry += row_h

	// Row 8: Auto Save
	ui_text(&app.media, "Auto Save", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	for ai in 0..<3 {
		if draw_cm_small_btn(&app.media, {val_x + f32(ai) * (opt_w + 6), ry + 3, opt_w, 28}, autos[ai], app.opt_autosave_idx == ai, false) && !blk {
			app.opt_autosave_idx = ai
		}
	}
	ry += row_h

	// Row 9: Save Compressed / Safe
	ui_text(&app.media, "Save Compressed", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	if draw_cm_small_btn(&app.media, {val_x, ry + 3, opt_w, 28}, "Yes", app.opt_save_comp, false) && !blk {app.opt_save_comp = true}
	if draw_cm_small_btn(&app.media, {val_x + opt_w + 6, ry + 3, opt_w, 28}, "No", !app.opt_save_comp, false) && !blk {app.opt_save_comp = false}
	ry += row_h

	// Row 10: Background Matches
	ui_text(&app.media, "Background Matches", lbl_x, ry + 8, 14, p.text_primary, .Narrow_Bold, false)
	bgm := [3]string{"Normal", "Off", "High"}
	for bi in 0..<3 {
		if draw_cm_small_btn(&app.media, {val_x + f32(bi) * (opt_w + 6), ry + 3, opt_w, 28}, bgm[bi], app.opt_bg_matches_idx == bi, false) && !blk {
			app.opt_bg_matches_idx = bi
		}
	}

	// Footer Done / Back
	fy := my + mh - 50
	rl.DrawLine(i32(mx), i32(fy - 10), i32(mx + mw), i32(fy - 10), p.border)
	if draw_cm_small_btn(&app.media, {mx + mw - 140, fy, 120, 34}, "Done", false, true) && !blk {
		switch_view(app, app.settings_return_view)
	}
}
