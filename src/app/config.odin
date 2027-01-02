package main

import "core:fmt"
import "core:strings"
import vfs "../platform/vfs"

// Persistent user configuration for OpenCM0102.
// Stored in the OS-standard application config directory (or /config/config.ini -> IndexedDB on Web):
//   macOS:   ~/Library/Application Support/OpenCM0102/config.ini
//   Linux:   ~/.config/OpenCM0102/config.ini
//   Windows: %APPDATA%\OpenCM0102\config.ini
//   Web:     /config/config.ini (persisted in IndexedDB)

App_Config :: struct {
	game_root:    string,
	ui_style:     string, // "classic" or "modern"
	active_db_id: string, // Catalog ID of selected player database (default: "default")
}

app_databases_dir :: proc(allocator := context.allocator) -> string {
	when ODIN_ARCH == .wasm32 {
		return strings.clone("/databases", allocator)
	} else {
		dir := app_config_dir(context.temp_allocator)
		return vfs.path_join({dir, "databases"}, allocator)
	}
}

app_config_dir :: proc(allocator := context.allocator) -> string {
	base, ok := vfs.user_config_dir(context.temp_allocator)
	if ok && len(base) > 0 {
		when ODIN_ARCH == .wasm32 {
			return strings.clone(base, allocator)
		} else {
			return vfs.path_join({base, "OpenCM0102"}, allocator)
		}
	}
	return strings.clone(".", allocator)
}

app_config_path :: proc(allocator := context.allocator) -> string {
	dir := app_config_dir(context.temp_allocator)
	return vfs.path_join({dir, "config.ini"}, allocator)
}

destroy_app_config :: proc(cfg: ^App_Config) {
	delete(cfg.game_root)
	delete(cfg.ui_style)
	delete(cfg.active_db_id)
	cfg^ = {}
}

load_app_config :: proc(allocator := context.allocator) -> (cfg: App_Config, exists: bool) {
	path := app_config_path(context.temp_allocator)
	raw, ok := vfs.read_entire_file(path, context.temp_allocator)
	if !ok {
		return {}, false
	}
	text := string(raw)
	for line in strings.split_lines_iterator(&text) {
		trimmed := strings.trim_space(line)
		if len(trimmed) == 0 || trimmed[0] == '#' || trimmed[0] == ';' {
			continue
		}
		eq := strings.index_byte(trimmed, '=')
		if eq <= 0 {
			continue
		}
		key := strings.trim_space(trimmed[:eq])
		val := strings.trim_space(trimmed[eq+1:])
		if key == "game_root" && len(val) > 0 {
			delete(cfg.game_root)
			cfg.game_root = strings.clone(val, allocator)
		} else if key == "ui_style" && len(val) > 0 {
			delete(cfg.ui_style)
			cfg.ui_style = strings.clone(val, allocator)
		} else if key == "active_db_id" && len(val) > 0 {
			delete(cfg.active_db_id)
			cfg.active_db_id = strings.clone(val, allocator)
		}
	}
	return cfg, true
}

save_app_config :: proc(cfg: App_Config) -> bool {
	dir := app_config_dir(context.temp_allocator)
	_ = vfs.make_directory_all(dir)
	path := app_config_path(context.temp_allocator)
	style_val := len(cfg.ui_style) > 0 ? cfg.ui_style : "modern"
	db_val := len(cfg.active_db_id) > 0 ? cfg.active_db_id : "default"
	content := fmt.tprintf("# OpenCM0102 configuration\ngame_root=%s\nui_style=%s\nactive_db_id=%s\n", cfg.game_root, style_val, db_val)
	ok := vfs.write_entire_string(path, content)
	if ok {
		platform_persist_config()
	}
	return ok
}
