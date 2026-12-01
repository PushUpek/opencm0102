#+build js
package main

import "base:runtime"
import "core:c"
import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import vfs "../platform/vfs"

@(private="file")
web_ctx: runtime.Context

@(export)
web_init :: proc "c" () {
	web_ctx = runtime.default_context()
	context = web_ctx
	app_init()
}

@(export)
web_frame :: proc "c" () {
	context = web_ctx
	_ = app_update_and_draw()
}

@(export)
web_shutdown :: proc "c" () {
	context = web_ctx
	app_shutdown()
}

@(export)
web_on_resize :: proc "c" (w, h: c.int) {
	context = web_ctx
	if w > 0 && h > 0 {
		rl.SetWindowSize(i32(w), i32(h))
	}
}

// Called by JS (web/storage.js) after game files have been imported/cleared in IndexedDB + MEMFS /game.
@(export)
web_on_game_files_ready :: proc "c" (cleared: c.int) {
	context = web_ctx
	if cleared != 0 {
		if app.assets_loaded {
			unload_game_assets(&app)
		}
		open_game_data_setup(&app, "", true)
		app.view = .Game_Data_Setup
		set_status(&app, "Cleared cached game files from browser storage.")
		return
	}
	set_data_setup_path(&app, "/game")
	if app.data_report.valid {
		set_status(&app, "CM 01/02 files cached in browser IndexedDB — click Confirm & Play!")
	}
}

// Called by JS (web/storage.js) after a .cmsv save file was imported via file picker or drag & drop.
@(export)
web_on_save_imported :: proc "c" (filename: cstring) {
	context = web_ctx
	name := string(filename)
	if len(name) == 0 {return}
	base := vfs.path_base(name)
	set_status(&app, fmt.tprintf("Imported save: %s", base))
	// Pre-select the newly imported save in the Save/Load dialog if open
	if app.save_dialog.mode != .None {
		files := list_save_files()
		for f, fi in files {
			if strings.equal_fold(vfs.path_base(f), base) {
				app.save_dialog.selected_idx = fi
				trimmed := strings.trim_suffix(base, ".cmsv")
				n := min(len(trimmed), len(app.save_dialog.name_buf))
				copy(app.save_dialog.name_buf[:n], trimmed[:n])
				app.save_dialog.name_len = n
				break
			}
		}
	}
}
