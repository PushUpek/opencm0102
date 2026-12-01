#+build !js
package vfs

import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strings"

read_entire_file :: proc(path: string, allocator := context.allocator) -> (data: []u8, ok: bool) {
	raw, err := os.read_entire_file(path, allocator)
	if err != nil {
		return nil, false
	}
	return raw, true
}

write_entire_file :: proc(path: string, data: []u8) -> bool {
	return os.write_entire_file(path, data) == nil
}

write_entire_string :: proc(path: string, text: string) -> bool {
	return os.write_entire_file(path, transmute([]u8)text) == nil
}

exists :: proc(path: string) -> bool {
	return os.exists(path)
}

is_dir :: proc(path: string) -> bool {
	return os.is_dir(path)
}

file_size :: proc(path: string) -> (size: i64, ok: bool) {
	info, err := os.stat(path, context.temp_allocator)
	if err != nil {
		return 0, false
	}
	return info.size, true
}

make_directory_all :: proc(path: string) -> bool {
	return os.make_directory_all(path) == nil
}

remove :: proc(path: string) -> bool {
	return os.remove(path) == nil
}

list_files_with_ext :: proc(dir: string, ext: string, allocator := context.allocator) -> [dynamic]string {
	out := make([dynamic]string, 0, 16, allocator)
	pattern := ""
	if len(dir) == 0 || dir == "." {
		pattern = strings.concatenate({"*", ext}, context.temp_allocator)
	} else {
		pattern, _ = filepath.join({dir, strings.concatenate({"*", ext}, context.temp_allocator)}, context.temp_allocator)
	}
	matches, err := filepath.glob(pattern, context.temp_allocator)
	if err != nil {
		return out
	}
	slice.sort(matches)
	for m in matches {
		append(&out, strings.clone(m, allocator))
	}
	return out
}

user_config_dir :: proc(allocator := context.allocator) -> (path: string, ok: bool) {
	base, err := os.user_config_dir(allocator)
	if err != nil || len(base) == 0 {
		return "", false
	}
	return base, true
}

lookup_env :: proc(key: string, allocator := context.allocator) -> (val: string, ok: bool) {
	return os.lookup_env(key, allocator)
}

get_working_directory :: proc(allocator := context.allocator) -> (path: string, ok: bool) {
	cwd, err := os.get_working_directory(allocator)
	if err != nil || len(cwd) == 0 {
		return "", false
	}
	return cwd, true
}
