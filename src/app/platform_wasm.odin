#+build js
package main

import "core:c"
import "core:strings"
import vfs "../platform/vfs"

IS_WASM :: true

// JS bridge functions implemented in web/bridge.js (linked via emcc --js-library)
foreign {
	js_pick_game_folder     :: proc "c" () ---
	js_pick_game_iso        :: proc "c" () ---
	js_clear_game_files     :: proc "c" () ---
	js_persist_config       :: proc "c" () ---
	js_persist_save         :: proc "c" (filename: cstring) ---
	js_delete_save          :: proc "c" (filename: cstring) ---
	js_export_save          :: proc "c" (filename: cstring) ---
	js_import_save          :: proc "c" () ---
	js_get_folder_label     :: proc "c" (dst: [^]u8, cap: c.int) -> c.int ---
}

save_dir_path :: proc() -> string {
	_ = vfs.make_directory_all("/saves")
	return "/saves"
}

resolve_save_path :: proc(name: string, allocator := context.allocator) -> string {
	_ = vfs.make_directory_all("/saves")
	if strings.has_prefix(name, "/saves/") {
		return strings.clone(name, allocator)
	}
	base := vfs.path_base(name)
	return vfs.path_join({"/saves", base}, allocator)
}

hof_file_path :: proc() -> string {
	_ = vfs.make_directory_all("/config")
	return "/config/opencm0102-hof.txt"
}

detect_local_game_dir :: proc(allocator := context.allocator) -> (path: string, found: bool) {
	if vfs.exists("/game/Data/index.dat") || vfs.exists("/game/data/index.dat") {
		return strings.clone("/game", allocator), true
	}
	return "", false
}

pick_folder_native :: proc(allocator := context.allocator) -> (path: string, ok: bool) {
	_ = allocator
	js_pick_game_folder()
	return "", false
}

pick_iso_native :: proc(allocator := context.allocator) -> (path: string, ok: bool) {
	_ = allocator
	js_pick_game_iso()
	return "", false
}

platform_is_iso_path :: proc(path: string) -> bool {
	_ = path
	return false
}

platform_extract_iso :: proc(
	iso_path, out_dir: string,
	progress_cb: proc(done, total: int, current_file: string, user_data: rawptr),
	user_data: rawptr,
	allocator := context.allocator,
) -> (files: int, bytes: u64, err_msg: string, ok: bool) {
	_ = iso_path; _ = out_dir; _ = progress_cb; _ = user_data; _ = allocator
	return 0, 0, "", false
}

platform_pick_game_folder :: proc() {
	js_pick_game_folder()
}

platform_pick_game_iso :: proc() {
	js_pick_game_iso()
}

platform_clear_game_files :: proc() {
	js_clear_game_files()
}

platform_persist_config :: proc() {
	js_persist_config()
}

platform_persist_save :: proc(path: string) {
	base := vfs.path_base(path)
	if len(base) == 0 {return}
	cname := strings.clone_to_cstring(base, context.temp_allocator)
	js_persist_save(cname)
}

platform_delete_save :: proc(path: string) {
	base := vfs.path_base(path)
	if len(base) == 0 {return}
	cname := strings.clone_to_cstring(base, context.temp_allocator)
	js_delete_save(cname)
}

platform_export_save :: proc(path: string) {
	base := vfs.path_base(path)
	if len(base) == 0 {return}
	cname := strings.clone_to_cstring(base, context.temp_allocator)
	js_export_save(cname)
}

platform_import_save :: proc() {
	js_import_save()
}

platform_get_web_folder_label :: proc(allocator := context.temp_allocator) -> string {
	buf: [256]u8
	n := int(js_get_folder_label(&buf[0], c.int(len(buf))))
	if n <= 0 {return ""}
	return strings.clone(string(buf[:n]), allocator)
}

platform_cli_args :: proc() -> (cli_data_dir, cli_exe_or_tbl, screenshot_dir: string) {
	return "", "", ""
}

platform_exit_error :: proc() {}
