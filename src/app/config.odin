package main

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"

// Persistent user configuration for OpenCM0102.
// Stored in the OS-standard application config directory:
//   macOS:   ~/Library/Application Support/OpenCM0102/config.ini
//   Linux:   ~/.config/OpenCM0102/config.ini
//   Windows: %APPDATA%\OpenCM0102\config.ini

App_Config :: struct {
	game_root: string,
}

app_config_dir :: proc(allocator := context.allocator) -> string {
	base, err := os.user_config_dir(context.temp_allocator)
	if err == nil && len(base) > 0 {
		p, _ := filepath.join({base, "OpenCM0102"}, allocator)
		return p
	}
	return strings.clone(".", allocator)
}

app_config_path :: proc(allocator := context.allocator) -> string {
	dir := app_config_dir(context.temp_allocator)
	p, _ := filepath.join({dir, "config.ini"}, allocator)
	return p
}

destroy_app_config :: proc(cfg: ^App_Config) {
	delete(cfg.game_root)
	cfg^ = {}
}

load_app_config :: proc(allocator := context.allocator) -> (cfg: App_Config, exists: bool) {
	path := app_config_path(context.temp_allocator)
	raw, err := os.read_entire_file(path, context.temp_allocator)
	if err != nil {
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
	_ = os.make_directory_all(dir)
	path := app_config_path(context.temp_allocator)
	content := fmt.tprintf("# OpenCM0102 configuration\ngame_root=%s\n", cfg.game_root)
	err := os.write_entire_file(path, content)
	return err == nil
}
