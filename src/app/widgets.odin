package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import vfs "../platform/vfs"
import save "../sim/save"

// Authentic CM 01/02 UI infrastructure:
//   - Full Back/Forward navigation history stack (for <- and -> on game.mbr)
//   - Real floating beveled Dropdown menus (View ▼, Sort By ▼, Filter ▼, File ▼, Tactics ▼)
//   - Word-wrapped text renderer (for Inbox reading pane, Club Info, Match Reports)
//   - Multi-slot Save / Load / Delete file browser modal (*.cmsv)

NAV_HISTORY_CAP :: 64

Nav_Entry :: struct {
	view:              View_Mode,
	new_game_step:     int,
	view_div:          int,
	selected_div:      int,
	selected_team:     int,
	selected_player_g: int,
}

Nav_History :: struct {
	entries: [NAV_HISTORY_CAP]Nav_Entry,
	count:   int,
	cursor:  int, // points to current entry in entries[0..<count]
}

nav_init :: proc(h: ^Nav_History, e: Nav_Entry) {
	h.entries[0] = e
	h.count = 1
	h.cursor = 0
}

nav_push :: proc(h: ^Nav_History, e: Nav_Entry) {
	if h.count > 0 && h.cursor >= 0 && h.cursor < h.count {
		cur := h.entries[h.cursor]
		if cur.view == e.view && cur.new_game_step == e.new_game_step &&
		   cur.selected_team == e.selected_team && cur.selected_player_g == e.selected_player_g &&
		   cur.view_div == e.view_div {
			return
		}
	}
	// Truncate forward history
	if h.cursor + 1 < h.count {
		h.count = h.cursor + 1
	}
	if h.count >= NAV_HISTORY_CAP {
		for i in 1..<NAV_HISTORY_CAP {
			h.entries[i - 1] = h.entries[i]
		}
		h.count = NAV_HISTORY_CAP - 1
		h.cursor = h.count - 1
	}
	h.entries[h.count] = e
	h.cursor = h.count
	h.count += 1
}

nav_can_back :: proc(h: ^Nav_History) -> bool {
	return h.cursor > 0
}

nav_can_forward :: proc(h: ^Nav_History) -> bool {
	return h.cursor + 1 < h.count
}

nav_go_back :: proc(h: ^Nav_History) -> (e: Nav_Entry, ok: bool) {
	if !nav_can_back(h) {return {}, false}
	h.cursor -= 1
	return h.entries[h.cursor], true
}

nav_go_forward :: proc(h: ^Nav_History) -> (e: Nav_Entry, ok: bool) {
	if !nav_can_forward(h) {return {}, false}
	h.cursor += 1
	return h.entries[h.cursor], true
}

// =========================================================================
// Word-Wrapped Text Renderer (prevents overflow in Inbox / Info panels)
// =========================================================================

ui_text_wrapped :: proc(ms: ^Media_State, text: string, x, y, max_w, line_h, size: f32, col: rl.Color, fs: Font_Style = .Narrow, shadow := false, max_lines := 12) -> int {
	if len(text) == 0 || max_w <= 20 {return 0}
	words := strings.fields(text, context.temp_allocator)
	line_b: strings.Builder
	strings.builder_init(&line_b, context.temp_allocator)
	lines_drawn := 0
	cur_y := y

	for w in words {
		candidate := strings.builder_len(line_b) == 0 ? w : fmt.tprintf("%s %s", strings.to_string(line_b), w)
		if ui_measure(ms, candidate, size, fs) > max_w && strings.builder_len(line_b) > 0 {
			ui_text(ms, strings.to_string(line_b), x, cur_y, size, col, fs, shadow)
			lines_drawn += 1
			if lines_drawn >= max_lines {return lines_drawn}
			cur_y += line_h
			strings.builder_reset(&line_b)
			strings.write_string(&line_b, w)
		} else {
			if strings.builder_len(line_b) > 0 {strings.write_byte(&line_b, ' ')}
			strings.write_string(&line_b, w)
		}
	}
	if strings.builder_len(line_b) > 0 && lines_drawn < max_lines {
		ui_text(ms, strings.to_string(line_b), x, cur_y, size, col, fs, shadow)
		lines_drawn += 1
	}
	return lines_drawn
}

// =========================================================================
// Real Floating CM 01/02 Dropdown Menu
// =========================================================================

Dropdown_Id :: enum {
	None,
	Hof_View,
	Hof_File,
	Squad_View,
	Squad_Sort,
	Squad_Filter,
	Inbox_Filter,
	Tactics_Pct,
	Tactics_View,
	Tactics_Edit,
	Fixtures_Div,
	Fixtures_Arrange,
	Club_Transfers_View,
	Finances_Info_View,
	Training_Schedule,
	Training_View,
	Training_Filter,
	League_Team_Stats_View,
	League_Hist_View,
	Past_Meetings_View,
	Past_Meetings_Filter,
	Mgr_Stats_Nation,
	Job_Info_View,
	Transfers_View,
	History_View,
	History_Filter,
	History_Action,
	Player_Action,
	Player_Switcher,
	Player_History_View,
	Club_Quick_Action,
	Banner_Print,
	NC_Continent,
	Nation_Switcher,
	Comp_Switcher,
	Nat_Squad_View,
	Nat_Squad_Sort,
	Nat_Squad_Filter,
}

Dropdown_State :: struct {
	open_id:     Dropdown_Id,
	anchor:      rl.Rectangle,
	items:       [48]string,
	count:       int,
	scroll:      int,
	checked_idx: int,
}

open_dropdown :: proc(dd: ^Dropdown_State, id: Dropdown_Id, anchor: rl.Rectangle, items: []string, checked_idx := -1) {
	if dd.open_id == id {
		dd.open_id = .None
		return
	}
	dd.open_id = id
	dd.anchor = anchor
	dd.count = min(len(items), len(dd.items))
	dd.scroll = 0
	dd.checked_idx = checked_idx
	for i in 0..<dd.count {
		dd.items[i] = items[i]
	}
}

// Draw active dropdown on top of all UI (authentic CM 01/02 green flyout with yellow hover & checkmark)
draw_active_dropdown :: proc(ms: ^Media_State, dd: ^Dropdown_State, screen_w, screen_h: f32) -> (Dropdown_Id, int) {
	if dd.open_id == .None || dd.count <= 0 {return .None, -1}
	item_h: f32 = 20
	vis := min(dd.count, 22)
	pop_w := max(dd.anchor.width, f32(168))
	for i in 0..<dd.count {
		if dd.items[i] == "---" {continue}
		iw := ui_measure(ms, dd.items[i], 13, .Narrow_Bold) + 32
		if iw > pop_w {pop_w = min(f32(280), iw)}
	}
	pop_h := f32(vis) * item_h + 6
	pop_x := clamp(dd.anchor.x, 4, screen_w - pop_w - 4)
	pop_y := dd.anchor.y + dd.anchor.height + 1
	if pop_y + pop_h > screen_h - 8 {
		pop_y = max(4, dd.anchor.y - pop_h - 1)
	}

	pop_r := rl.Rectangle{pop_x, pop_y, pop_w, pop_h}
	modern := is_modern_ui(ms)
	hd := is_classic_hd_ui(ms)
	p := MODERN_CARBON_GOLD
	if modern {
		draw_modern_rect(pop_r, p.surface, p.border_strong, 0.08)
	} else if hd {
		draw_modern_rect(pop_r, rl.Color{16, 132, 62, 248}, rl.Color{134, 239, 172, 165}, 0.08)
	} else {
		draw_bevel_rect(pop_r, rl.Color{0, 140, 0, 252}, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})
	}

	wheel := rl.GetMouseWheelMove()
	if wheel != 0 && dd.count > vis && rl.CheckCollisionPointRec(rl.GetMousePosition(), pop_r) {
		dd.scroll = clamp(dd.scroll - int(wheel * 2), 0, dd.count - vis)
	}

	chosen_id := Dropdown_Id.None
	chosen_idx := -1
	for i in 0..<vis {
		idx := dd.scroll + i
		ir := rl.Rectangle{pop_x + 2, pop_y + 3 + f32(i) * item_h, pop_w - 4, item_h}
		if dd.items[idx] == "---" {
			sep_col := modern ? p.border : rl.Color{0, 80, 0, 255}
			rl.DrawLine(i32(ir.x + 6), i32(ir.y + item_h * 0.5), i32(ir.x + ir.width - 6), i32(ir.y + item_h * 0.5), sep_col)
			continue
		}
		hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), ir)
		if modern {
			if hov {
				rl.DrawRectangleRounded(ir, 0.25, 4, p.hover)
			} else if dd.checked_idx == idx {
				rl.DrawRectangleRounded(ir, 0.25, 4, p.accent_soft)
			}
			if dd.checked_idx == idx {
				cx := ir.x + 6
				cy := ir.y + 10
				rl.DrawLineEx({cx, cy}, {cx + 3, cy + 4}, 2.0, p.accent)
				rl.DrawLineEx({cx + 3, cy + 4}, {cx + 9, cy - 4}, 2.0, p.accent)
			}
			txt_x := dd.checked_idx >= 0 ? ir.x + 20 : ir.x + 10
			tc := (hov || dd.checked_idx == idx) ? p.accent : p.text_primary
			ui_text(ms, dd.items[idx], txt_x, ir.y + 2, 13, tc, .Narrow_Bold, false)
		} else {
			if hov {
				rl.DrawRectangleRec(ir, rl.Color{255, 255, 0, 255})
			} else if idx % 2 == 1 {
				rl.DrawRectangleRec(ir, rl.Color{0, 126, 0, 255})
			}
			if dd.checked_idx == idx {
				// Crisp CM checkmark
				cx := ir.x + 6
				cy := ir.y + 10
				rl.DrawLineEx({cx, cy}, {cx + 3, cy + 4}, 2.0, rl.BLACK)
				rl.DrawLineEx({cx + 3, cy + 4}, {cx + 9, cy - 4}, 2.0, rl.BLACK)
			}
			txt_x := dd.checked_idx >= 0 ? ir.x + 20 : ir.x + 10
			ui_text(ms, dd.items[idx], txt_x, ir.y + 2, 13, rl.BLACK, .Narrow_Bold)
		}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			chosen_id = dd.open_id
			chosen_idx = idx
			dd.open_id = .None
			return chosen_id, chosen_idx
		}
	}

	// Click outside closes dropdown
	if rl.IsMouseButtonPressed(.LEFT) &&
	   !rl.CheckCollisionPointRec(rl.GetMousePosition(), pop_r) &&
	   !rl.CheckCollisionPointRec(rl.GetMousePosition(), dd.anchor) {
		dd.open_id = .None
	}
	return .None, -1
}

// =========================================================================
// Multi-Slot Save / Load / Delete File Browser Modal (*.cmsv)
// =========================================================================

Save_Dialog_Mode :: enum {
	None,
	Load,
	Save,
	Delete,
}

Save_Dialog_State :: struct {
	mode:            Save_Dialog_Mode,
	selected_idx:    int,
	confirm_delete:  bool,
	name_buf:        [48]u8,
	name_len:        int,
}

open_save_dialog :: proc(sd: ^Save_Dialog_State, mode: Save_Dialog_Mode, default_name: string) {
	sd.mode = mode
	sd.selected_idx = 0
	sd.confirm_delete = false
	sd.name_len = 0
	if mode != .Save && len(default_name) > 0 {
		base := strings.trim_suffix(vfs.path_base(default_name), ".cmsv")
		n := min(len(base), len(sd.name_buf))
		copy(sd.name_buf[:n], base[:n])
		sd.name_len = n
	}
}

list_save_files :: proc() -> [dynamic]string {
	return vfs.list_files_with_ext(save_dir_path(), ".cmsv", context.temp_allocator)
}

draw_save_dialog_modal :: proc(app: ^App_State, W, H: f32) {
	sd := &app.save_dialog
	if sd.mode == .None {return}
	th := current_theme(&app.media)

	rl.DrawRectangle(0, 0, i32(W), i32(H), rl.Color{0, 0, 0, 175})
	mw: f32 = 560
	mh: f32 = 380
	mx := (W - mw) * 0.5
	my := (H - mh) * 0.5
	modern := is_modern_ui(&app.media)
	hd := is_classic_hd_ui(&app.media)
	p := MODERN_CARBON_GOLD
	if modern {
		draw_modern_rect({mx, my, mw, mh}, p.surface, p.border_strong, 0.06)
	} else if hd {
		draw_modern_rect({mx, my, mw, mh}, rl.Color{12, 20, 38, 252}, rl.Color{148, 178, 235, 135}, 0.06)
	} else {
		draw_bevel_rect({mx, my, mw, mh}, rl.Color{132, 132, 132, 252}, rl.Color{238, 238, 238, 255}, rl.Color{28, 28, 28, 255})
	}

	title := "Restore Saved Game"
	if sd.mode == .Save {title = "Save Game"}
	else if sd.mode == .Delete {title = "Delete Saved Game"}

	if modern {
		rl.DrawRectangle(i32(mx + 1), i32(my + 1), i32(mw - 2), 36, p.sidebar)
		rl.DrawLine(i32(mx), i32(my + 37), i32(mx + mw), i32(my + 37), p.border)
		ui_text(&app.media, title, mx + 16, my + 10, 15, p.accent, .Bold, false)
	} else if hd {
		rl.DrawRectangleGradientV(i32(mx + 2), i32(my + 2), i32(mw - 4), 34, rl.Color{24, 64, 176, 255}, rl.Color{12, 34, 102, 255})
		rl.DrawLine(i32(mx), i32(my + 36), i32(mx + mw), i32(my + 36), rl.Color{148, 178, 235, 110})
		ui_text(&app.media, title, mx + 16, my + 10, 15, rl.Color{255, 230, 0, 255}, .Bold, true)
	} else {
		rl.DrawRectangle(i32(mx + 3), i32(my + 3), i32(mw - 6), 28, rl.Color{0, 0, 144, 255})
		ui_text(&app.media, title, mx + 12, my + 8, 15, rl.WHITE, .Narrow_Bold, true)
	}

	files := list_save_files()
	list_r := rl.Rectangle{mx + 14, my + 46, mw - 28, 206}
	if modern {
		draw_modern_rect(list_r, p.canvas, p.border, 0.05)
	} else {
		rl.DrawRectangleRec(list_r, rl.Color{14, 18, 26, 235})
		rl.DrawRectangleLinesEx(list_r, 1, rl.Color{48, 56, 72, 255})
	}

	if len(files) == 0 {
		empty_msg := IS_WASM ? "No saved games in browser storage. Click Import or Save." : "No saved games found in workspace."
		ui_text_center(&app.media, empty_msg, mx + mw * 0.5, list_r.y + 92, 14, th.text_muted, .Narrow_Bold, true)
	} else {
		sd.selected_idx = clamp(sd.selected_idx, 0, len(files) - 1)
		for f, fi in files {
			if fi >= 8 {break}
			ry := list_r.y + 6 + f32(fi * 25)
			rr := rl.Rectangle{list_r.x + 4, ry, list_r.width - 8, 23}
			sel := fi == sd.selected_idx
			hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
			if sel {rl.DrawRectangleRec(rr, th.cm_crimson)}
			else if hov {rl.DrawRectangleRec(rr, th.row_hover)}
			disp_name := strings.trim_suffix(vfs.path_base(f), ".cmsv")
			if hov && rl.IsMouseButtonPressed(.LEFT) {
				sd.selected_idx = fi
				sd.confirm_delete = false
				n := min(len(disp_name), len(sd.name_buf))
				copy(sd.name_buf[:n], disp_name[:n])
				sd.name_len = n
			}
			ui_text(&app.media, disp_name, rr.x + 10, ry + 4, 14, sel ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
			if sz, ok := vfs.file_size(f); ok {
				ui_text_right(&app.media, fmt.tprintf("%d KB", sz / 1024), rr.x + rr.width - 10, ry + 4, 12, th.text_cyan, .Narrow_Bold)
			}
		}
	}

	// File name input box for Save mode
	if sd.mode == .Save {
		poll_text_input(sd.name_buf[:], &sd.name_len)
		in_y := list_r.y + list_r.height + 14
		ui_text(&app.media, "Save Name:", mx + 14, in_y + 6, 14, rl.WHITE, .Narrow_Bold, true)
		in_r := rl.Rectangle{mx + 114, in_y, mw - 128, 28}
		rl.DrawRectangleRec(in_r, rl.Color{14, 18, 26, 240})
		rl.DrawRectangleLinesEx(in_r, 1.5, th.text_yellow)
		cur_name := string(sd.name_buf[:sd.name_len])
		if len(cur_name) == 0 {
			ui_text(&app.media, "|", in_r.x + 8, in_r.y + 6, 14, th.text_yellow, .Narrow_Bold, true)
			ui_text(&app.media, "Enter save name...", in_r.x + 16, in_r.y + 6, 14, th.text_muted, .Narrow, true)
		} else {
			ui_text(&app.media, fmt.tprintf("%s|", cur_name), in_r.x + 8, in_r.y + 6, 14, th.text_yellow, .Narrow_Bold, true)
		}
	} else if sd.mode == .Delete && sd.confirm_delete && len(files) > 0 {
		del_name := strings.trim_suffix(vfs.path_base(files[sd.selected_idx]), ".cmsv")
		ui_text_center(&app.media, fmt.tprintf("Confirm delete '%s'? Click Delete again.", del_name),
			mx + mw * 0.5, list_r.y + list_r.height + 20, 14, th.text_yellow, .Narrow_Bold, true)
	} else {
		fmt_msg := IS_WASM ? "Format: CMSV v3 (stored in browser IndexedDB — export/import compatible with desktop)" : "Format: CMSV v3 (checksummed binary career save)"
		ui_text(&app.media, fmt_msg, mx + 16, list_r.y + list_r.height + 20, 12, rl.Color{232, 236, 242, 255}, .Narrow, true)
	}

	by := my + mh - 42
	if draw_cm_grey_btn(&app.media, {mx + 14, by, 104, 28}, "Cancel", true, 14) || rl.IsKeyPressed(.ESCAPE) {
		sd.mode = .None
		return
	}

	// Web-only Import / Export .cmsv buttons
	when IS_WASM {
		if sd.mode == .Load {
			if draw_cm_grey_btn(&app.media, {mx + 126, by, 122, 28}, "Import .cmsv", true, 13) {
				platform_import_save()
			}
			if draw_cm_grey_btn(&app.media, {mx + 256, by, 122, 28}, "Export .cmsv", len(files) > 0, 13) && len(files) > 0 {
				platform_export_save(files[sd.selected_idx])
				set_status(app, fmt.tprintf("Exported %s", vfs.path_base(files[sd.selected_idx])))
			}
		} else if sd.mode == .Save {
			if draw_cm_grey_btn(&app.media, {mx + 126, by, 130, 28}, "Export .cmsv", len(files) > 0, 13) && len(files) > 0 {
				platform_export_save(files[sd.selected_idx])
				set_status(app, fmt.tprintf("Exported %s", vfs.path_base(files[sd.selected_idx])))
			}
		}
	}

	switch sd.mode {
	case .Load:
		if draw_cm_grey_btn(&app.media, {mx + mw - 166, by, 152, 28}, "Load Game", len(files) > 0, 14) && len(files) > 0 {
			app.save_path = strings.clone(files[sd.selected_idx])
			_ = try_load_saved_career(app)
			sd.mode = .None
		}
	case .Save:
		raw_trimmed := strings.trim_space(string(sd.name_buf[:sd.name_len]))
		can_s := len(raw_trimmed) > 0 && !app.has_live_match
		if (draw_cm_grey_btn(&app.media, {mx + mw - 166, by, 152, 28}, "Save Game", can_s, 14) || (can_s && rl.IsKeyPressed(.ENTER))) && can_s {
			clean_name := strings.trim_suffix(raw_trimmed, ".cmsv")
			base_name := fmt.tprintf("%s.cmsv", clean_name)
			fname := resolve_save_path(base_name)
			app.save_path = fname
			err := save_career_to_slot(app, base_name)
			set_status(app, err == .None ? fmt.tprintf("Saved %s", clean_name) : fmt.tprintf("Save error: %v", err))
			sd.mode = .None
		}
	case .Delete:
		lbl := sd.confirm_delete ? "Confirm Delete" : "Delete"
		if draw_cm_grey_btn(&app.media, {mx + mw - 166, by, 152, 28}, lbl, len(files) > 0, 14) && len(files) > 0 {
			if !sd.confirm_delete {
				sd.confirm_delete = true
			} else {
				target := files[sd.selected_idx]
				_ = vfs.remove(target)
				platform_delete_save(target)
				set_status(app, fmt.tprintf("Deleted saved game: %s", strings.trim_suffix(vfs.path_base(target), ".cmsv")))
				sd.confirm_delete = false
			}
		}
	case .None:
	}
}
