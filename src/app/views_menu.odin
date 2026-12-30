package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import vfs "../platform/vfs"

// Shared left sidebar for setup sub-screens (Game Settings, Hall of Fame, Credits, Websites)
draw_setup_sub_sidebar :: proc(app: ^App_State, sb_w, H: f32) {
	th := current_theme(&app.media)
	draw_cm_left_bar(&app.media, sb_w, H, false)
	bx: f32 = 5
	bw := sb_w - 11
	_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
	if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true) && !app.confirm_quit {switch_view(app, .Main_Menu)}
	_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
	_ = draw_cm_sidebar_box(&app.media, {bx, 110, bw, 46}, "Add", "Manager", th.text_yellow, false, false)
	if draw_cm_sidebar_box(&app.media, {bx, 160, bw, 46}, "Restart", "Game", th.text_yellow) && !app.confirm_quit {switch_view(app, .Main_Menu)}
	if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {app.confirm_quit = true}
}

draw_main_menu_view :: proc(app: ^App_State, W, H, sb_w: f32, banner_r: rl.Rectangle, bot_bar_y, bot_bar_h: f32, do_load: bool) {
	th := current_theme(&app.media)
	_ = W
	// Authentic Boro3.RGN stadium background (exact CrossOver Main Menu 1:1!)
	draw_cm_background(&app.media, .Setup_Pitch, sb_w, 16)
	draw_cm_left_bar(&app.media, sb_w, H, false)
	draw_setup_sidebar(app, sb_w)

	modal_blocked := app.confirm_quit || app.save_dialog.mode != .None

	// Floating RED top banner "Championship Manager 2001/02"
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
	// Translucent grey sub-banner "Setup Game"
	draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 46}, "Setup Game")

	// Exact original CM 01/02 Setup Game buttons (Quick Start is desktop-only; omitted on WASM)
	gw := (banner_r.width - 28) * 0.5
	gx1 := banner_r.x + 12
	gx2 := gx1 + gw + 2
	gy: f32 = 148
	gh: f32 = 66

	new_game_w := IS_WASM ? (banner_r.width - 26) : gw
	if draw_cm_glass_btn(&app.media, {gx1, gy, new_game_w, gh}, "Start New Game") && !modal_blocked {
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
	when !IS_WASM {
		if draw_cm_glass_btn(&app.media, {gx2, gy, gw, gh}, "Quick Start Game") && !modal_blocked {
			switch_view(app, .Quick_Start)
		}
	}
	if (draw_cm_glass_btn(&app.media, {gx1, gy + gh + 2, gw, gh}, "Restore Saved Game") && !modal_blocked) || do_load {
		open_save_dialog(&app.save_dialog, .Load, app.save_path)
	}
	if draw_cm_glass_btn(&app.media, {gx2, gy + gh + 2, gw, gh}, "Delete Saved Game") && !modal_blocked {
		open_save_dialog(&app.save_dialog, .Delete, app.save_path)
	}
	if draw_cm_glass_btn(&app.media, {gx1, gy + (gh + 2)*2, gw, gh}, "Network Play") && !modal_blocked {
		set_status(app, "Network Play is single-player only in OpenCM 01/02.")
	}
	if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*2, gw, gh}, "Game Settings") && !modal_blocked {
		app.settings_return_view = .Main_Menu
		switch_view(app, .Game_Settings)
	}
	if draw_cm_glass_btn(&app.media, {gx1, gy + (gh + 2)*3, gw, gh}, "Hall Of Fame") && !modal_blocked {
		app.list_scroll = 0
		switch_view(app, .Hall_Of_Fame)
	}
	if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*3, gw, gh}, "Game Credits") && !modal_blocked {
		switch_view(app, .Credits)
	}
	if draw_cm_glass_btn(&app.media, {gx1, gy + (gh + 2)*4, gw, gh}, "Web Sites") && !modal_blocked {
		switch_view(app, .Websites)
	}
	if draw_cm_glass_btn(&app.media, {gx2, gy + (gh + 2)*4, gw, gh}, "Game Data Files") && !modal_blocked {
		open_game_data_setup(app, app.game_root, false)
	}

	// Show temporary feedback toast ONLY if user triggered an action
	st_msg := get_status(app)
	if strings.has_prefix(st_msg, "No saved") || strings.has_prefix(st_msg, "Failed") || strings.has_prefix(st_msg, "Deleted") || strings.has_prefix(st_msg, "Hall Of") || strings.has_prefix(st_msg, "OpenCM") || strings.has_prefix(st_msg, "Network") {
		rl.DrawRectangle(i32(banner_r.x), i32(bot_bar_y - 26), i32(banner_r.width), 22, rl.Color{10, 14, 22, 185})
		ui_text_center(&app.media, st_msg, banner_r.x + banner_r.width * 0.5, bot_bar_y - 22, 13, th.text_yellow, .Narrow_Bold, true)
	}

	// Authentic bottom grey beveled Back | Next bar (BOTH disabled on Setup Game, 1:1 CrossOver!)
	_ = draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back", false)
	_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)

}

draw_game_settings_view :: proc(app: ^App_State, W, H, sb_w: f32, banner_r: rl.Rectangle, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	_ = W
	draw_cm_background(&app.media, .Default2, sb_w, 55)
	draw_setup_sub_sidebar(app, sb_w, H)
	// Dimmed Setup Game chrome behind the green modal (just like original CM 01/02!)
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{168, 0, 0, 255}, rl.Color{40, 20, 20, 255}, "Championship Manager 2001/02")
	_ = draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back", false)
	_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)

	// Iconic CM 01/02 Dark-Green Pitch Modal Overlay!
	mx := banner_r.x + 54
	my: f32 = 64
	mw := banner_r.width - 108
	mh := bot_bar_y - my - 10
	rl.DrawRectangle(i32(mx), i32(my), i32(mw), i32(mh), rl.Color{0, 62, 0, 248})
	rl.DrawRectangleLinesEx({mx, my, mw, mh}, 2, rl.Color{0, 108, 0, 255})

	// Subtle horizontal pitch stripes & field lines inside modal
	pf_x := mx + 18
	pf_y := my + 124
	pf_w := mw - 36
	pf_h := mh - 186
	for si in 0..<15 {
		sy := pf_y + f32(si) * (pf_h / 15.0)
		if si % 2 == 0 {rl.DrawRectangle(i32(pf_x), i32(sy), i32(pf_w), i32(pf_h / 15.0), rl.Color{0, 74, 0, 160})}
	}
	pitch_l := rl.Color{0, 114, 0, 175}
	rl.DrawRectangleLinesEx({pf_x, pf_y, pf_w, pf_h}, 1.5, pitch_l)
	rl.DrawLine(i32(pf_x + pf_w * 0.5), i32(pf_y), i32(pf_x + pf_w * 0.5), i32(pf_y + pf_h), pitch_l)
	rl.DrawCircleLines(i32(pf_x + pf_w * 0.5), i32(pf_y + pf_h * 0.5), 62, pitch_l)
	rl.DrawRectangleLinesEx({pf_x, pf_y + pf_h * 0.25, 86, pf_h * 0.50}, 1.5, pitch_l)
	rl.DrawRectangleLinesEx({pf_x + pf_w - 86, pf_y + pf_h * 0.25, 86, pf_h * 0.50}, 1.5, pitch_l)

	// Black Title Bar with Royal Blue top/left bevel ("Game Settings")
	tb_r := rl.Rectangle{mx + 14, my + 12, mw - 28, 52}
	draw_bevel_rect(tb_r, rl.BLACK, rl.Color{0, 0, 230, 255}, rl.Color{0, 32, 0, 255})
	ui_text_center(&app.media, "Game Settings", tb_r.x + tb_r.width * 0.5, tb_r.y + 13, 24, rl.WHITE, .Bold, true)

	// Version line + grey Reset button
	ui_text(&app.media, "Version: 3.9.68 - Build: Nov 21 2002 13:10:31", mx + 24, my + 86, 13, rl.Color{198, 224, 198, 255}, .Narrow_Bold, true)
	if draw_cm_grey_btn(&app.media, {mx + mw - 178, my + 80, 162, 26}, "Reset", true, 13) && !app.confirm_quit {
		app.opt_language_idx = 0
		app.opt_currency_idx = 0
		app.opt_font_idx = 0
		app.opt_wages_idx = 0
		app.opt_fullscreen = false
		app.media.bg_override = -1
		app.media.sfx_enabled = true
		app.opt_db_size_idx = 0
		app.opt_matches_idx = 0
		app.opt_autosave_idx = 0
		app.opt_save_comp = true
		app.opt_save_safe = true
		app.opt_flash_goals = true
		app.opt_bg_matches_idx = 0
		app.opt_print_to_idx = 1
	}

	// Helper for radio-box option buttons (yellow border + yellow text when selected, bright green when unselected!)
	draw_gs_opt :: proc(m: ^Media_State, r: rl.Rectangle, lbl: string, sel: bool, blocked: bool) -> bool {
		hov := !blocked && rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
		if sel {
			rl.DrawRectangleLinesEx(r, 1.5, rl.Color{255, 242, 0, 255})
		} else if hov {
			rl.DrawRectangleLinesEx(r, 1, rl.Color{0, 210, 0, 200})
		}
		col := sel ? rl.Color{255, 242, 0, 255} : rl.Color{0, 212, 0, 255}
		ui_text_center(m, lbl, r.x + r.width * 0.5, r.y + 4, 14, col, .Narrow_Bold, true)
		return hov && rl.IsMouseButtonPressed(.LEFT)
	}
	// Helper for dark-blue left-arrow cycle box (exact Screen 2!)
	draw_gs_arrow :: proc(r: rl.Rectangle, blocked: bool) -> bool {
		hov := !blocked && rl.CheckCollisionPointRec(rl.GetMousePosition(), r)
		rl.DrawRectangleRec(r, hov ? rl.Color{0, 0, 160, 255} : rl.Color{0, 0, 96, 255})
		rl.DrawRectangleLinesEx(r, 1, rl.Color{0, 0, 230, 255})
		cx_a := r.x + r.width * 0.5
		cy_a := r.y + r.height * 0.5
		rl.DrawTriangle({cx_a + 4, cy_a - 5}, {cx_a - 4, cy_a}, {cx_a + 4, cy_a + 5}, rl.WHITE)
		return hov && rl.IsMouseButtonPressed(.LEFT)
	}

	langs := [6]string{"English", "Polish", "Spanish", "Italian", "French", "German"}
	curs  := [3]string{"£", "€", "$"}
	fonts := [2]string{"Futuristic", "Standard"}
	autos := [3]string{"Never", "Every Month", "Every Season"}

	row_h_gs := pf_h / 15.0
	lbl_x := pf_x + 12
	v1_x  := pf_x + pf_w * 0.43
	v2_x  := v1_x + 106
	v3_x  := v2_x + 106
	arr_x := pf_x + pf_w * 0.77
	opt_w: f32 = 98
	opt_h := row_h_gs - 3

	gs_labels := [15]string{
		"Language", "Currency", "Fonts", "Wages", "Screen Mode",
		"Background Changes", "Sound", "Database", "Matches Stored", "Auto Save",
		"Save Compressed", "Save Safely", "Flashing Text", "Background Matches", "Print To",
	}
	for gl, gi in gs_labels {
		ry := pf_y + f32(gi) * row_h_gs + 1
		ui_text(&app.media, gl, lbl_x, ry + 3, 17, rl.Color{216, 232, 216, 255}, .Narrow_Bold, true)
		switch gi {
		case 0: // Language
			ui_text(&app.media, langs[app.opt_language_idx % 6], v1_x + 6, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
			if draw_gs_arrow({arr_x, ry + 1, 24, opt_h}, app.confirm_quit) {app.opt_language_idx = (app.opt_language_idx + 1) % 6}
		case 1: // Currency
			ui_text(&app.media, curs[app.opt_currency_idx % 3], v1_x + 6, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
			if draw_gs_arrow({arr_x, ry + 1, 24, opt_h}, app.confirm_quit) {app.opt_currency_idx = (app.opt_currency_idx + 1) % 3}
		case 2: // Fonts
			ui_text(&app.media, fonts[app.opt_font_idx % 2], v1_x + 6, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
			if draw_gs_arrow({arr_x, ry + 1, 24, opt_h}, app.confirm_quit) {app.opt_font_idx = (app.opt_font_idx + 1) % 2}
		case 3: // Wages
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Weekly", app.opt_wages_idx == 0, app.confirm_quit) {app.opt_wages_idx = 0}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Monthly", app.opt_wages_idx == 1, app.confirm_quit) {app.opt_wages_idx = 1}
			if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "Yearly", app.opt_wages_idx == 2, app.confirm_quit) {app.opt_wages_idx = 2}
		case 4: // Screen Mode (wired to raylib ToggleFullscreen!)
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Full", app.opt_fullscreen, app.confirm_quit) {
				if !app.opt_fullscreen {app.opt_fullscreen = true; rl.ToggleFullscreen()}
			}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Windowed", !app.opt_fullscreen, app.confirm_quit) {
				if app.opt_fullscreen {app.opt_fullscreen = false; rl.ToggleFullscreen()}
			}
		case 5: // Background Changes
			bg_on := app.media.bg_override <= int(Bg_Kind.Referee)
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "On", bg_on, app.confirm_quit) {app.media.bg_override = -1}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Off", !bg_on, app.confirm_quit) {app.media.bg_override = int(Bg_Kind.Referee) + 1}
		case 6: // Sound
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "On", app.media.sfx_enabled, app.confirm_quit) {app.media.sfx_enabled = true}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Off", !app.media.sfx_enabled, app.confirm_quit) {app.media.sfx_enabled = false}
		case 7: // Database
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Normal", app.opt_db_size_idx == 0, app.confirm_quit) {app.opt_db_size_idx = 0}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Minimum", app.opt_db_size_idx == 1, app.confirm_quit) {app.opt_db_size_idx = 1}
			if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "Maximum", app.opt_db_size_idx == 2, app.confirm_quit) {app.opt_db_size_idx = 2}
		case 8: // Matches Stored
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "10000", app.opt_matches_idx == 0, app.confirm_quit) {app.opt_matches_idx = 0}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "5000", app.opt_matches_idx == 1, app.confirm_quit) {app.opt_matches_idx = 1}
			if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "20000", app.opt_matches_idx == 2, app.confirm_quit) {app.opt_matches_idx = 2}
		case 9: // Auto Save
			ui_text(&app.media, autos[app.opt_autosave_idx % 3], v1_x + 6, ry + 5, 14, th.text_yellow, .Narrow_Bold, true)
			if draw_gs_arrow({arr_x, ry + 1, 24, opt_h}, app.confirm_quit) {app.opt_autosave_idx = (app.opt_autosave_idx + 1) % 3}
		case 10: // Save Compressed
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Yes", app.opt_save_comp, app.confirm_quit) {app.opt_save_comp = true}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "No", !app.opt_save_comp, app.confirm_quit) {app.opt_save_comp = false}
		case 11: // Save Safely
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Yes", app.opt_save_safe, app.confirm_quit) {app.opt_save_safe = true}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "No", !app.opt_save_safe, app.confirm_quit) {app.opt_save_safe = false}
		case 12: // Flashing Text
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Off", !app.opt_flash_goals, app.confirm_quit) {app.opt_flash_goals = false}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "On", app.opt_flash_goals, app.confirm_quit) {app.opt_flash_goals = true}
		case 13: // Background Matches
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Normal", app.opt_bg_matches_idx == 0, app.confirm_quit) {app.opt_bg_matches_idx = 0}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "Off", app.opt_bg_matches_idx == 1, app.confirm_quit) {app.opt_bg_matches_idx = 1}
			if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "High", app.opt_bg_matches_idx == 2, app.confirm_quit) {app.opt_bg_matches_idx = 2}
		case 14: // Print To
			if draw_gs_opt(&app.media, {v1_x, ry, opt_w, opt_h}, "Printer", app.opt_print_to_idx == 0, app.confirm_quit) {app.opt_print_to_idx = 0}
			if draw_gs_opt(&app.media, {v2_x, ry, opt_w, opt_h}, "File", app.opt_print_to_idx == 1, app.confirm_quit) {app.opt_print_to_idx = 1}
			if draw_gs_opt(&app.media, {v3_x, ry, opt_w, opt_h}, "Both", app.opt_print_to_idx == 2, app.confirm_quit) {app.opt_print_to_idx = 2}
		}
	}

	// Bottom Cancel | UI Style | Ok inside the settings modal!
	mb_y := my + mh - 46
	ui_lbl := fmt.tprintf("UI: %s (U)", ui_style_name(app.media.ui_style))
	if draw_cm_grey_btn(&app.media, {mx + 14, mb_y, (mw - 36) * 0.40, 34}, "Cancel") && !app.confirm_quit {switch_view(app, app.settings_return_view)}
	if draw_cm_grey_btn(&app.media, {mx + 18 + (mw - 36) * 0.40, mb_y, (mw - 36) * 0.34, 34}, ui_lbl) && !app.confirm_quit {toggle_ui_style(app)}
	if draw_cm_grey_btn(&app.media, {mx + 22 + (mw - 36) * 0.74, mb_y, (mw - 36) * 0.26, 34}, "Ok") && !app.confirm_quit {switch_view(app, app.settings_return_view)}

}

draw_hall_of_fame_view :: proc(app: ^App_State, W, H, sb_w: f32, banner_r: rl.Rectangle, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	draw_cm_background(&app.media, .Default_Pic, sb_w, 28)
	draw_setup_sub_sidebar(app, sb_w, H)
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Hall of Fame")
	hof_views := [3]string{"January - December", "All Time", "Current Career"}
	draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 46}, hof_views[app.hof_view_idx % 3])

	tb_y: f32 = 136
	view_r := rl.Rectangle{banner_r.x + 8, tb_y, 152, 24}
	file_r := rl.Rectangle{banner_r.x + banner_r.width - 160, tb_y, 152, 24}
	if draw_cm_dropdown_btn(&app.media, view_r, "View") && !app.confirm_quit {
		open_dropdown(&app.dropdown, .Hof_View, view_r, hof_views[:])
	}
	if draw_cm_dropdown_btn(&app.media, file_r, "File") && !app.confirm_quit {
		fopts := [3]string{"Save Career Entry", "Reset Custom Entries", "Back to Menu"}
		open_dropdown(&app.dropdown, .Hof_File, file_r, fopts[:])
	}

	mw_d0 := managed_world(app)
	u_club := app.mw.managed_team >= 0 && app.mw.managed_team < len(mw_d0.teams) ? mw_d0.teams[app.mw.managed_team].name : ""
	hof_all := load_hof_entries(manager_full_name(app), u_club, app.mw.board.trophies_won)
	hof_entries := make([dynamic]Hof_Entry, 0, len(hof_all), context.temp_allocator)
	for he in hof_all {
		if app.hof_view_idx == 2 && !he.is_user {continue}
		append(&hof_entries, he)
	}

	hp_y := tb_y + 30
	hp_h := bot_bar_y - hp_y - 10
	rl.DrawRectangle(i32(banner_r.x + 8), i32(hp_y), i32(banner_r.width - 16), i32(hp_h), rl.Color{10, 14, 20, 178})
	vis_h := min(20, max(12, int((hp_h - 10) / 26)))
	draw_cm_scrollbar(&app.media, banner_r.x + banner_r.width - 30, hp_y + 2, hp_h - 4, &app.list_scroll, len(hof_entries), vis_h, app.confirm_quit)
	h_off := clamp(app.list_scroll, 0, max(0, len(hof_entries) - vis_h))
	row_step := (hp_h - 8) / f32(vis_h)
	if len(hof_entries) == 0 {
		ui_text_center(&app.media, "Win trophies in your career to enter the Current Career Hall of Fame!", banner_r.x + banner_r.width * 0.5, hp_y + hp_h * 0.45, 16, th.text_yellow, .Narrow_Bold, true)
	}
	for i in 0..<min(vis_h, len(hof_entries) - h_off) {
		he := hof_entries[h_off + i]
		ry := hp_y + 4 + f32(i) * row_step
		draw_cm_blue_badge(&app.media, {banner_r.x + 12, ry, 62, row_step - 2}, fmt_ordinal(h_off + i + 1))
		ui_text(&app.media, he.name, banner_r.x + 88, ry + 3, 15, he.is_user ? th.text_cyan : rl.WHITE, .Narrow_Bold, true)
		ui_text(&app.media, he.club, banner_r.x + banner_r.width * 0.42, ry + 3, 15, th.text_yellow, .Narrow_Bold, true)
		draw_cm_pts_badge(&app.media, {banner_r.x + banner_r.width - 118, ry, 84, row_step - 2}, fmt.tprintf("%d", he.pts))
	}

	if dd_id, dd_i := draw_active_dropdown(&app.media, &app.dropdown, W, H); dd_id != .None {
		if dd_id == .Hof_View {app.hof_view_idx = dd_i; app.list_scroll = 0}
		else if dd_id == .Hof_File {
			if dd_i == 0 && app.mw.board.trophies_won > 0 {
				line := fmt.tprintf("%s|%s|%d\n", manager_full_name(app), u_club, app.mw.board.trophies_won * 120000)
				_ = vfs.write_entire_string(hof_file_path(), line)
			} else if dd_i == 1 {
				_ = vfs.remove(hof_file_path())
			} else if dd_i == 2 {
				switch_view(app, .Main_Menu)
			}
		}
	}

	if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {switch_view(app, .Main_Menu)}
	_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)
	draw_quit_confirm_modal(app, W, H)
}

draw_credits_view :: proc(app: ^App_State, W, H, sb_w: f32, banner_r: rl.Rectangle, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	_ = W
	draw_cm_background(&app.media, .Setup_Pitch, sb_w, 34)
	draw_setup_sub_sidebar(app, sb_w, H)
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
	draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 44}, "Game Credits")
	cp_y: f32 = 136
	cp_h := bot_bar_y - cp_y - 10
	rl.DrawRectangle(i32(banner_r.x), i32(cp_y), i32(banner_r.width), i32(cp_h), rl.Color{10, 14, 22, 182})

	cred_lines := [12][2]string{
		{"Original Game",       "Championship Manager 2001/02 (v3.9.68)"},
		{"Original Creators",   "Paul Collyer & Oliver Collyer — Sports Interactive"},
		{"Publisher",           "Eidos Interactive (2001 / 2002)"},
		{"Managing Director",   "Miles Jacobson"},
		{"Lead Programming",    "Paul Collyer, Oliver Collyer, Marc Vaughan"},
		{"Database & Research", "Sports Interactive Global Research Team"},
		{"",                    ""},
		{"OpenCM 01/02 Engine", "Clean-Room Native Odin + Raylib Port"},
		{"Simulation Core",     "1:1 PRNG, Match Engine, Daily Recovery & 176 Leagues"},
		{"Original Data Layer", "Direct game/Data/*.dat, *.rgn, *.mbr & *.wav Reader"},
		{"Repository",          "github.com/PushUpek/opencm0102"},
		{"Platform",            "macOS Native (Apple Silicon / ARM64)"},
	}
	for cl, ci in cred_lines {
		ry := cp_y + 24 + f32(ci * 38)
		if len(cl[0]) == 0 {continue}
		ui_text_right(&app.media, cl[0], banner_r.x + banner_r.width * 0.42, ry, 16, th.text_yellow, .Bold, true)
		ui_text(&app.media, cl[1], banner_r.x + banner_r.width * 0.46, ry, 16, rl.WHITE, .Narrow_Bold, true)
	}

	if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {switch_view(app, .Main_Menu)}
	_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)
	draw_quit_confirm_modal(app, W, H)
}

draw_websites_view :: proc(app: ^App_State, W, H, sb_w: f32, banner_r: rl.Rectangle, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	_ = W
	draw_cm_background(&app.media, .Setup_Pitch, sb_w, 34)
	draw_setup_sub_sidebar(app, sb_w, H)
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
	draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 44}, "Web Sites (fancluburls.txt)")
	wp_y: f32 = 136
	wp_h := bot_bar_y - wp_y - 10
	rl.DrawRectangle(i32(banner_r.x), i32(wp_y), i32(banner_r.width), i32(wp_h), rl.Color{10, 14, 22, 182})

	vis_w := max(10, int((wp_h - 14) / 28))
	draw_cm_scrollbar(&app.media, banner_r.x + banner_r.width - 22, wp_y + 2, wp_h - 4, &app.list_scroll, len(app.websites), vis_w, app.confirm_quit)
	w_off := clamp(app.list_scroll, 0, max(0, len(app.websites) - vis_w))
	for i in 0..<min(vis_w, len(app.websites) - w_off) {
		ws := app.websites[w_off + i]
		ry := wp_y + 6 + f32(i * 28)
		rr := rl.Rectangle{banner_r.x + 12, ry, banner_r.width - 42, 24}
		hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		ui_text(&app.media, ws.url, rr.x + 8, ry + 4, 14, hov ? th.text_yellow : th.text_cyan, .Narrow_Bold, true)
		if len(ws.author) > 0 {
			ui_text_right(&app.media, ws.author, rr.x + rr.width - 10, ry + 4, 13, th.text_white, .Narrow_Bold, true)
		}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			rl.OpenURL(strings.clone_to_cstring(ws.url, context.temp_allocator))
		}
	}

	if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.72 - 4, bot_bar_h}, "Back") && !app.confirm_quit {switch_view(app, .Main_Menu)}
	_ = draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.72, bot_bar_y, banner_r.width * 0.28, bot_bar_h}, "Next", false)
	draw_quit_confirm_modal(app, W, H)
}
