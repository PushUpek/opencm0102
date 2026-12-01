#+build js
package main

import "base:runtime"
import "core:c"
import "core:fmt"
import "core:mem"
import "core:strings"
import rl "vendor:raylib"
import vfs "../platform/vfs"

// Emscripten libc allocator bindings.
// CRITICAL: Odin's default wasm_allocator calls raw `memory.grow`, which detaches
// Emscripten's HEAPU8 ArrayBuffer and crashes Emscripten JS calls (e.g. _fd_write).
// Routing all Odin allocations through Emscripten's malloc/calloc/realloc/free keeps
// a single unified heap and ensures Emscripten updates its memory views on growth.
foreign {
	em_aligned_alloc   :: proc "c" (size, alignment: c.size_t, zero: c.int) -> rawptr ---
	em_aligned_realloc :: proc "c" (ptr: rawptr, old_size, new_size, alignment: c.size_t, zero: c.int) -> rawptr ---
	em_aligned_free    :: proc "c" (ptr: rawptr) ---
}

@(private="file")
emscripten_allocator_proc :: proc(
	allocator_data: rawptr,
	mode: mem.Allocator_Mode,
	size, alignment: int,
	old_memory: rawptr,
	old_size: int,
	location := #caller_location,
) -> ([]byte, mem.Allocator_Error) {
	_ = allocator_data
	_ = location
	align := max(alignment, align_of(rawptr))

	switch mode {
	case .Alloc:
		if size == 0 {return nil, nil}
		ptr := em_aligned_alloc(c.size_t(size), c.size_t(align), 1)
		if ptr == nil {return nil, .Out_Of_Memory}
		return ([^]byte)(ptr)[:size], nil

	case .Alloc_Non_Zeroed:
		if size == 0 {return nil, nil}
		ptr := em_aligned_alloc(c.size_t(size), c.size_t(align), 0)
		if ptr == nil {return nil, .Out_Of_Memory}
		return ([^]byte)(ptr)[:size], nil

	case .Free:
		if old_memory != nil {
			em_aligned_free(old_memory)
		}
		return nil, nil

	case .Free_All:
		return nil, .Mode_Not_Implemented

	case .Resize:
		if size == 0 {
			if old_memory != nil {em_aligned_free(old_memory)}
			return nil, nil
		}
		ptr := em_aligned_realloc(old_memory, c.size_t(old_size), c.size_t(size), c.size_t(align), 1)
		if ptr == nil {return nil, .Out_Of_Memory}
		return ([^]byte)(ptr)[:size], nil

	case .Resize_Non_Zeroed:
		if size == 0 {
			if old_memory != nil {em_aligned_free(old_memory)}
			return nil, nil
		}
		ptr := em_aligned_realloc(old_memory, c.size_t(old_size), c.size_t(size), c.size_t(align), 0)
		if ptr == nil {return nil, .Out_Of_Memory}
		return ([^]byte)(ptr)[:size], nil

	case .Query_Features:
		set := (^mem.Allocator_Mode_Set)(old_memory)
		if set != nil {
			set^ = {.Alloc, .Alloc_Non_Zeroed, .Free, .Resize, .Resize_Non_Zeroed, .Query_Features}
		}
		return nil, nil

	case .Query_Info:
		return nil, .Mode_Not_Implemented
	}

	return nil, nil
}

@(private="file")
emscripten_allocator :: proc() -> mem.Allocator {
	return mem.Allocator{
		procedure = emscripten_allocator_proc,
		data      = nil,
	}
}

@(private="file")
web_ctx: runtime.Context

@(private="file")
web_temp_alloc: runtime.Default_Temp_Allocator

@(export)
web_init :: proc "c" () {
	context = runtime.default_context()
	context.allocator = emscripten_allocator()
	runtime.default_temp_allocator_init(&web_temp_alloc, 4 * 1024 * 1024, context.allocator)
	context.temp_allocator = runtime.default_temp_allocator(&web_temp_alloc)
	web_ctx = context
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
