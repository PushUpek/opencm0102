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
	game_root: string,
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
		}
	}
	return cfg, true
}

save_app_config :: proc(cfg: App_Config) -> bool {
	dir := app_config_dir(context.temp_allocator)
	_ = vfs.make_directory_all(dir)
	path := app_config_path(context.temp_allocator)
	content := fmt.tprintf("# OpenCM0102 configuration\ngame_root=%s\n", cfg.game_root)
	ok := vfs.write_entire_string(path, content)
	if ok {
		platform_persist_config()
	}
	return ok
}
