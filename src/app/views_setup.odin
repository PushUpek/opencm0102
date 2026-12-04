package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import vfs "../platform/vfs"

// First-run & Main-Menu screen for selecting and verifying the original CM 01/02 game files folder
// or importing directly from the original CM0102.iso CD image.

@(private)
ISO_Progress_State :: struct {
	app:         ^App_State,
	W, H:        f32,
	last_draw_t: f64,
}

@(private)
draw_iso_progress_cb :: proc(done, total: int, current_file: string, user_data: rawptr) {
	st := cast(^ISO_Progress_State)user_data
	if st == nil || st.app == nil {return}
	now := rl.GetTime()
	if done > 0 && done < total && (now - st.last_draw_t) < 0.04 {
		return
	}
	st.last_draw_t = now

	rl.BeginDrawing()
	rl.ClearBackground(rl.Color{8, 12, 22, 255})

	box_w := min(f32(520), st.W - 40)
	box_h: f32 = 148
	bx := (st.W - box_w) * 0.5
	by := (st.H - box_h) * 0.5
	draw_bevel_rect({bx, by, box_w, box_h}, rl.Color{14, 24, 46, 245}, rl.Color{110, 145, 200, 235}, rl.Color{6, 10, 20, 255})
	ui_text_center(&st.app.media, "Extracting Championship Manager 01/02 from ISO...", bx + box_w * 0.5, by + 18, 16, rl.Color{255, 242, 0, 255}, .Narrow_Bold, true)

	detail := len(current_file) > 0 ? fmt.tprintf("%d / %d — %s", done + 1, total, current_file) : fmt.tprintf("%d / %d — Finishing...", done, total)
	ui_text_center(&st.app.media, detail, bx + box_w * 0.5, by + 50, 13, rl.Color{205, 220, 240, 255}, .Narrow, false)

	bar_x := bx + 26
	bar_y := by + 84
	bar_w := box_w - 52
	bar_h: f32 = 16
	rl.DrawRectangle(i32(bar_x), i32(bar_y), i32(bar_w), i32(bar_h), rl.Color{18, 28, 48, 255})
	pct := total > 0 ? clamp(f32(done) / f32(total), 0, 1) : 0
	rl.DrawRectangle(i32(bar_x + 1), i32(bar_y + 1), i32((bar_w - 2) * pct), i32(bar_h - 2), rl.Color{0, 168, 240, 255})
	rl.DrawRectangleLines(i32(bar_x), i32(bar_y), i32(bar_w), i32(bar_h), rl.Color{90, 128, 190, 255})

	ui_text_center(&st.app.media, "Extracting Data/, Pictures/, Sounds/, and qstart/...", bx + box_w * 0.5, by + 114, 12, rl.Color{150, 175, 205, 255}, .Narrow, false)
	rl.EndDrawing()
}

default_iso_extract_dir :: proc(allocator := context.allocator) -> string {
	cfg_dir := app_config_dir(context.temp_allocator)
	return vfs.path_join({cfg_dir, "game_data"}, allocator)
}

import_from_iso_native :: proc(app: ^App_State, raw_iso_path: string, W, H: f32) {
	iso_path := normalize_game_root(raw_iso_path, context.temp_allocator)
	if len(iso_path) == 0 {return}
	out_dir := default_iso_extract_dir(context.temp_allocator)

	// Balance outer BeginDrawing() while drawing live extraction progress frames.
	rl.EndDrawing()
	prog := ISO_Progress_State{app = app, W = W, H = H}
	files, bytes, err_msg, ok := platform_extract_iso(iso_path, out_dir, draw_iso_progress_cb, &prog)
	rl.BeginDrawing()

	if !ok {
		delete(app.data_setup_error)
		if len(err_msg) > 0 {
			app.data_setup_error = err_msg
		} else {
			app.data_setup_error = strings.clone("Failed to extract CM 01/02 files from the selected .iso image.")
		}
		return
	}
	delete(err_msg)
	set_data_setup_path(app, out_dir)
	mb := f64(bytes) / (1024.0 * 1024.0)
	set_status(app, fmt.tprintf("Extracted %d files (%.1f MB) from ISO into %s", files, mb, out_dir))
}

set_data_setup_path :: proc(app: ^App_State, path: string) {
	n := min(len(path), len(app.data_path_buf))
	copy(app.data_path_buf[:n], path[:n])
	app.data_path_len = n
	destroy_game_files_report(&app.data_report)
	app.data_report = validate_game_root(string(app.data_path_buf[:app.data_path_len]))
	app.data_setup_scroll = 0
	delete(app.data_setup_error)
	app.data_setup_error = ""
}

open_game_data_setup :: proc(app: ^App_State, initial_path: string, first_run: bool) {
	app.data_setup_first_run = first_run
	app.data_path_typing = false
	set_data_setup_path(app, initial_path)
	switch_view(app, .Game_Data_Setup, !first_run)
}

@(private)
poll_path_text_input :: proc(app: ^App_State) -> bool {
	changed := false
	// Paste support (Cmd+V on macOS, Ctrl+V on Linux/Windows)
	mod := rl.IsKeyDown(.LEFT_SUPER) || rl.IsKeyDown(.RIGHT_SUPER) || rl.IsKeyDown(.LEFT_CONTROL) || rl.IsKeyDown(.RIGHT_CONTROL)
	if mod && rl.IsKeyPressed(.V) {
		clip_c := rl.GetClipboardText()
		if clip_c != nil {
			clip := strings.trim_space(string(clip_c))
			if len(clip) > 0 {
				// Replace whole field when pasting a path
				n := min(len(clip), len(app.data_path_buf))
				copy(app.data_path_buf[:n], clip[:n])
				app.data_path_len = n
				changed = true
			}
		}
	}
	if mod && rl.IsKeyPressed(.A) {
		// Quick clear on Cmd+A + Backspace or immediate clear if user presses Backspace next;
		// for convenience, Cmd+Backspace clears the field.
	}
	if mod && rl.IsKeyPressed(.BACKSPACE) && app.data_path_len > 0 {
		app.data_path_len = 0
		changed = true
	}

	for {
		ch := rl.GetCharPressed()
		if ch == 0 {break}
		if ch >= 32 && ch <= 126 && app.data_path_len < len(app.data_path_buf) {
			app.data_path_buf[app.data_path_len] = u8(ch)
			app.data_path_len += 1
			changed = true
		}
	}
	if (rl.IsKeyPressed(.BACKSPACE) || rl.IsKeyPressedRepeat(.BACKSPACE)) && app.data_path_len > 0 {
		app.data_path_len -= 1
		changed = true
	}
	return changed
}

draw_game_data_setup_view :: proc(app: ^App_State, W, H, sb_w: f32, banner_r: rl.Rectangle, bot_bar_y, bot_bar_h: f32) {
	th := current_theme(&app.media)
	draw_cm_background(&app.media, .Setup_Pitch, sb_w, 34)
	draw_cm_left_bar(&app.media, sb_w, H, false)

	// Simplified sidebar (works even before game assets are loaded)
	bx: f32 = 5
	bw := sb_w - 11
	_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 48}, "Version", "3.9.68", th.text_yellow)
	if !app.data_setup_first_run && app.assets_loaded {
		if draw_cm_arrow_box(&app.media, {bx, 62, bw * 0.5 - 1, 44}, false, true) && !app.confirm_quit {
			switch_view(app, .Main_Menu)
		}
		_ = draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 62, bw * 0.5 - 1, 44}, true, false)
	}
	if !IS_WASM {
		if draw_cm_sidebar_box(&app.media, {bx, 210, bw, 46}, "Exit", "Game", th.text_yellow) && !app.confirm_quit {
			if app.data_setup_first_run {
				app.should_quit = true
			} else {
				app.confirm_quit = true
			}
		}
	}

	// Handle Drag & Drop of a folder or .iso onto the window (Native desktop; Web uses HTML5 drag & drop)
	if !IS_WASM && !app.confirm_quit && rl.IsFileDropped() {
		dropped := rl.LoadDroppedFiles()
		defer rl.UnloadDroppedFiles(dropped)
		if dropped.count > 0 && dropped.paths != nil {
			first := string(dropped.paths[0])
			if len(first) > 0 {
				if platform_is_iso_path(first) {
					import_from_iso_native(app, first, W, H)
				} else {
					set_data_setup_path(app, first)
				}
			}
		}
	}

	// Top banners
	draw_cm_floating_banner(&app.media, banner_r, rl.Color{236, 0, 0, 255}, rl.WHITE, "Championship Manager 2001/02")
	sub_title := app.data_setup_first_run ? "First-Time Setup - Original Game Files" : "Original Game Files Location"
	draw_cm_sub_banner(&app.media, {banner_r.x, 78, banner_r.width, 44}, sub_title)

	x := banner_r.x
	w := banner_r.width
	y: f32 = 132

	// 1. Instruction / Requirements Card
	info_h: f32 = 104
	draw_bevel_rect({x, y, w, info_h}, rl.Color{14, 24, 46, 228}, rl.Color{110, 145, 200, 220}, rl.Color{6, 10, 20, 240})
	ui_text(&app.media, "What files are needed:", x + 14, y + 8, 15, th.text_yellow, .Narrow_Bold, true)
	ui_text(&app.media, "Select your original Championship Manager 01/02 folder (containing Data/) OR import directly from CM0102.iso.", x + 14, y + 29, 13, rl.WHITE, .Narrow, true)
	ui_text(&app.media, "Required:  Data/index.dat  and all  Data/*.dat  database tables (club.dat, staff.dat, nation.dat, etc.).", x + 14, y + 48, 13, rl.Color{185, 232, 255, 255}, .Narrow, true)
	opt_line := "Optional:  Pictures/ (backgrounds), Sounds/ (match audio), qstart/ (Quick Start), Data/*.fnt, *.pct, colour.dat."
	tip_line := "Tip: Click Browse... / Import .ISO..., paste a path (Cmd+V / Ctrl+V), or drag & drop a folder or CM0102.iso here."
	if IS_WASM {
		opt_line = "Optional:  Pictures/ (backgrounds), Sounds/ (match audio), Data/*.fnt, *.pct, colour.dat. (~75 MB cached in browser)."
		tip_line = "Tip: Click Select Folder... / Import .ISO... or drag & drop a folder or CM0102.iso onto this page (cached in IndexedDB)."
	}
	ui_text(&app.media, opt_line, x + 14, y + 66, 13, rl.Color{210, 218, 230, 255}, .Narrow, true)
	ui_text(&app.media, tip_line, x + 14, y + 84, 12, rl.Color{165, 190, 220, 255}, .Narrow, true)
	y += info_h + 10

	// 2. Path Input Bar + Browse / Verify (or Clear Cache on Web) buttons
	bar_h: f32 = 64
	draw_bevel_rect({x, y, w, bar_h}, rl.Color{18, 28, 52, 232}, rl.Color{110, 145, 200, 220}, rl.Color{6, 10, 20, 240})
	path_hdr := IS_WASM ? "Cached CM 01/02 Folder (Browser IndexedDB):" : "CM 01/02 Folder Path:"
	ui_text(&app.media, path_hdr, x + 14, y + 7, 13, th.text_yellow, .Narrow_Bold, true)

	btn_verify_w: f32 = IS_WASM ? 104 : 78
	btn_iso_w: f32 = 112
	btn_browse_w: f32 = IS_WASM ? 124 : 94
	field_r := rl.Rectangle{x + 14, y + 26, w - 28 - btn_browse_w - btn_iso_w - btn_verify_w - 21, 30}
	browse_r := rl.Rectangle{field_r.x + field_r.width + 7, y + 26, btn_browse_w, 30}
	iso_r := rl.Rectangle{browse_r.x + browse_r.width + 7, y + 26, btn_iso_w, 30}
	verify_r := rl.Rectangle{iso_r.x + iso_r.width + 7, y + 26, btn_verify_w, 30}

	mouse := rl.GetMousePosition()
	if !IS_WASM && !app.confirm_quit && rl.IsMouseButtonPressed(.LEFT) {
		app.data_path_typing = rl.CheckCollisionPointRec(mouse, field_r)
	}

	if !IS_WASM && !app.confirm_quit && app.data_path_typing {
		if poll_path_text_input(app) {
			typed := string(app.data_path_buf[:app.data_path_len])
			if !platform_is_iso_path(typed) {
				// Live re-verify on edit for folder paths
				destroy_game_files_report(&app.data_report)
				app.data_report = validate_game_root(typed)
			}
		}
		if rl.IsKeyPressed(.ENTER) {
			typed := string(app.data_path_buf[:app.data_path_len])
			app.data_path_typing = false
			if platform_is_iso_path(typed) {
				import_from_iso_native(app, typed, W, H)
			} else {
				set_data_setup_path(app, typed)
			}
		}
	}

	field_bg := app.data_path_typing ? rl.Color{24, 38, 70, 255} : rl.Color{12, 18, 34, 255}
	field_hi := app.data_path_typing ? th.text_yellow : rl.Color{90, 115, 160, 220}
	draw_bevel_rect(field_r, field_bg, field_hi, rl.Color{6, 10, 20, 255})

	path_str := string(app.data_path_buf[:app.data_path_len])
	if IS_WASM {
		if lbl := platform_get_web_folder_label(context.temp_allocator); len(lbl) > 0 && app.data_report.valid {
			path_str = fmt.tprintf("%s  (cached in IndexedDB)", lbl)
		} else if len(path_str) > 0 && !app.data_report.valid {
			path_str = ""
		}
	}
	if len(path_str) == 0 {
		placeholder := IS_WASM ? "No folder imported yet - click Select Folder... or drop folder here" : (app.data_path_typing ? "|" : "e.g. /Users/you/Games/CM0102")
		pcol := app.data_path_typing ? rl.WHITE : rl.Color{130, 145, 170, 255}
		ui_text(&app.media, placeholder, field_r.x + 8, field_r.y + 7, 14, pcol, .Narrow, false)
	} else {
		// Trim from left if text exceeds box width so the end of the path is always visible
		disp := path_str
		max_tw := field_r.width - 22
		for len(disp) > 4 && ui_measure(&app.media, disp, 14, .Narrow) > max_tw {
			disp = disp[1:]
		}
		shown := disp
		if len(disp) < len(path_str) {
			shown = fmt.tprintf("...%s", disp)
		}
		if app.data_path_typing && (int(rl.GetTime() * 2) % 2 == 0) {
			shown = fmt.tprintf("%s|", shown)
		}
		ui_text(&app.media, shown, field_r.x + 8, field_r.y + 7, 14, rl.WHITE, .Narrow, false)
	}

	browse_lbl := IS_WASM ? "Select Folder..." : "Browse..."
	if draw_cm_grey_btn(&app.media, browse_r, browse_lbl, !app.confirm_quit, 14) {
		app.data_path_typing = false
		when IS_WASM {
			platform_pick_game_folder()
		} else {
			if chosen, ok := pick_folder_native(context.temp_allocator); ok {
				set_data_setup_path(app, chosen)
			}
		}
	}
	if draw_cm_grey_btn(&app.media, iso_r, "Import .ISO...", !app.confirm_quit, 14) {
		app.data_path_typing = false
		when IS_WASM {
			platform_pick_game_iso()
		} else {
			if chosen, ok := pick_iso_native(context.temp_allocator); ok {
				import_from_iso_native(app, chosen, W, H)
			}
		}
	}
	when IS_WASM {
		if draw_cm_grey_btn(&app.media, verify_r, "Clear Cache", !app.confirm_quit && app.data_report.valid, 14) && app.data_report.valid {
			platform_clear_game_files()
		}
	} else {
		if draw_cm_grey_btn(&app.media, verify_r, "Verify", !app.confirm_quit, 14) {
			app.data_path_typing = false
			typed := string(app.data_path_buf[:app.data_path_len])
			if platform_is_iso_path(typed) {
				import_from_iso_native(app, typed, W, H)
			} else {
				set_data_setup_path(app, typed)
			}
		}
	}
	y += bar_h + 10

	// 3. Verification Report Panel
	panel_h := bot_bar_y - y - 10
	draw_bevel_rect({x, y, w, panel_h}, rl.Color{12, 20, 40, 232}, rl.Color{105, 138, 190, 220}, rl.Color{6, 10, 20, 240})

	// Summary header strip
	sum_bg := rl.Color{140, 24, 24, 235}
	sum_fg := rl.WHITE
	if app.data_report.valid {
		if len(app.data_report.missing_optional) == 0 {
			sum_bg = rl.Color{18, 112, 46, 235}
		} else {
			sum_bg = rl.Color{126, 98, 18, 235}
		}
	}
	rl.DrawRectangle(i32(x + 3), i32(y + 3), i32(w - 6), 28, sum_bg)
	sum_txt := len(app.data_setup_error) > 0 ? app.data_setup_error : app.data_report.summary
	ui_text(&app.media, sum_txt, x + 12, y + 9, 14, sum_fg, .Narrow_Bold, true)

	// Build flat list of display rows for clean scrolling
	Row_Kind :: enum { Check, Header_Req, Missing_Req, Header_Opt, Missing_Opt }
	Display_Row :: struct {
		kind:    Row_Kind,
		badge:   string,
		badge_c: rl.Color,
		text1:   string,
		text2:   string,
	}
	rows := make([dynamic]Display_Row, 0, 32, context.temp_allocator)
	for it in app.data_report.items {
		badge := "OK"
		bc := rl.Color{60, 215, 105, 255}
		switch it.status {
		case .Ok:
			badge = "OK"
			bc = rl.Color{60, 215, 105, 255}
		case .Partial:
			badge = "PARTIAL"
			bc = rl.Color{245, 198, 66, 255}
		case .Missing:
			if it.severity == .Required {
				badge = "MISSING"
				bc = rl.Color{255, 78, 78, 255}
			} else {
				badge = "OPTIONAL"
				bc = rl.Color{235, 186, 68, 255}
			}
		}
		append(&rows, Display_Row{
			kind    = .Check,
			badge   = badge,
			badge_c = bc,
			text1   = it.label,
			text2   = it.detail,
		})
	}
	if len(app.data_report.missing_required) > 0 {
		append(&rows, Display_Row{kind = .Header_Req, text1 = "Missing required files (must be present to play):"})
		for mf in app.data_report.missing_required {
			append(&rows, Display_Row{kind = .Missing_Req, text1 = mf})
		}
	}
	if len(app.data_report.missing_optional) > 0 {
		append(&rows, Display_Row{kind = .Header_Opt, text1 = "Missing optional assets (game will run with fallbacks):"})
		for mo in app.data_report.missing_optional {
			append(&rows, Display_Row{kind = .Missing_Opt, text1 = mo})
		}
	}

	// Scrollable body inside the report panel
	list_y := y + 38
	footer_h: f32 = 24
	list_h := max(f32(40), panel_h - 38 - footer_h - 4)
	row_h: f32 = 23
	visible_rows := max(1, int(list_h / row_h))
	max_scroll := max(0, len(rows) - visible_rows)

	wheel := rl.GetMouseWheelMove()
	if wheel != 0 && !app.confirm_quit {
		app.data_setup_scroll = clamp(app.data_setup_scroll - int(wheel * 2), 0, max_scroll)
	}
	app.data_setup_scroll = clamp(app.data_setup_scroll, 0, max_scroll)

	end_i := min(len(rows), app.data_setup_scroll + visible_rows)
	ry := list_y
	for ri in app.data_setup_scroll..<end_i {
		row := rows[ri]
		switch row.kind {
		case .Check:
			if (ri % 2) == 0 {
				rl.DrawRectangle(i32(x + 8), i32(ry), i32(w - 16), i32(row_h - 1), rl.Color{255, 255, 255, 10})
			}
			// Status badge pill
			rl.DrawRectangle(i32(x + 12), i32(ry + 3), 76, i32(row_h - 7), rl.Color{0, 0, 0, 130})
			ui_text_center(&app.media, row.badge, x + 50, ry + 4, 11, row.badge_c, .Narrow_Bold, false)
			ui_text(&app.media, row.text1, x + 98, ry + 4, 13, rl.WHITE, .Narrow_Bold, true)
			ui_text(&app.media, row.text2, x + 468, ry + 4, 12, rl.Color{205, 218, 236, 255}, .Narrow, false)
		case .Header_Req:
			ui_text(&app.media, row.text1, x + 14, ry + 5, 13, rl.Color{255, 105, 105, 255}, .Narrow_Bold, true)
		case .Missing_Req:
			ui_text(&app.media, fmt.tprintf("  * %s", row.text1), x + 22, ry + 4, 13, rl.Color{255, 175, 175, 255}, .Narrow, false)
		case .Header_Opt:
			ui_text(&app.media, row.text1, x + 14, ry + 5, 13, rl.Color{245, 200, 80, 255}, .Narrow_Bold, true)
		case .Missing_Opt:
			ui_text(&app.media, fmt.tprintf("  * %s", row.text1), x + 22, ry + 4, 12, rl.Color{235, 215, 150, 255}, .Narrow, false)
		}
		ry += row_h
	}

	// Config path footer
	if IS_WASM {
		ui_text(&app.media, "Storage: Browser IndexedDB (OpenCM0102_DB - stays on your device, never uploaded)", x + 12, y + panel_h - footer_h + 4, 11, rl.Color{150, 170, 200, 255}, .Narrow, false)
	} else {
		cfg_path := app_config_path(context.temp_allocator)
		ui_text(&app.media, fmt.tprintf("Config file: %s", cfg_path), x + 12, y + panel_h - footer_h + 4, 11, rl.Color{150, 170, 200, 255}, .Narrow, false)
	}
	if max_scroll > 0 {
		ui_text_right(&app.media, fmt.tprintf("Scroll %d/%d", app.data_setup_scroll + 1, max_scroll + 1), x + w - 12, y + panel_h - footer_h + 4, 11, th.text_yellow, .Narrow, false)
	}

	// 4. Bottom Action Bar
	left_enabled := !app.confirm_quit && (!IS_WASM || (!app.data_setup_first_run && app.assets_loaded))
	left_label := (app.data_setup_first_run || !app.assets_loaded) ? (IS_WASM ? "Back" : "Exit Game") : "Back"
	right_label := (app.data_setup_first_run || !app.assets_loaded) ? "Save & Continue" : "Save & Apply"
	if draw_cm_grey_btn(&app.media, {banner_r.x, bot_bar_y, banner_r.width * 0.45 - 4, bot_bar_h}, left_label, left_enabled) && left_enabled {
		if app.data_setup_first_run || !app.assets_loaded {
			app.should_quit = true
		} else {
			switch_view(app, .Main_Menu)
		}
	}
	can_save := app.data_report.valid && !app.confirm_quit
	if draw_cm_grey_btn(&app.media, {banner_r.x + banner_r.width * 0.45, bot_bar_y, banner_r.width * 0.55, bot_bar_h}, right_label, can_save) {
		chosen_root := app.data_report.normalized_root
		if load_game_assets(app, chosen_root, "") {
			_ = save_app_config(App_Config{
				game_root = chosen_root,
				ui_style  = ui_style_config_str(app.media.ui_style),
			})
			app.data_setup_first_run = false
			nav_init(&app.nav, Nav_Entry{view = .Main_Menu})
			switch_view(app, .Main_Menu, false)
			set_status(app, fmt.tprintf("OpenCM 01/02 — Game data loaded from %s", chosen_root))
		} else {
			delete(app.data_setup_error)
			app.data_setup_error = strings.clone("Failed to load CM 01/02 database from the selected folder. Check file integrity.")
		}
	}
}
