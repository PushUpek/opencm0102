#+build js
package vfs

import "core:c"
import "core:slice"
import "core:strings"

// Emscripten MEMFS C shims implemented in web/vfs_web.c
foreign {
	vfs_web_exists    :: proc "c" (path: cstring) -> c.int ---
	vfs_web_is_dir    :: proc "c" (path: cstring) -> c.int ---
	vfs_web_file_size :: proc "c" (path: cstring) -> c.int64_t ---
	vfs_web_read_file :: proc "c" (path: cstring, dst: rawptr, max_len: c.int64_t) -> c.int64_t ---
	vfs_web_write_file :: proc "c" (path: cstring, src: rawptr, length: c.int64_t) -> c.int ---
	vfs_web_mkdir_all :: proc "c" (path: cstring) -> c.int ---
	vfs_web_remove    :: proc "c" (path: cstring) -> c.int ---
	vfs_web_list_ext  :: proc "c" (dir: cstring, ext: cstring, buf: [^]u8, buf_cap: c.int) -> c.int ---
}

read_entire_file :: proc(path: string, allocator := context.allocator) -> (data: []u8, ok: bool) {
	if len(path) == 0 {return nil, false}
	cpath := strings.clone_to_cstring(path, context.temp_allocator)
	sz := vfs_web_file_size(cpath)
	if sz < 0 {return nil, false}
	if sz == 0 {
		return make([]u8, 0, allocator), true
	}
	buf := make([]u8, int(sz), allocator)
	n := vfs_web_read_file(cpath, raw_data(buf), sz)
	if n != sz {
		delete(buf, allocator)
		return nil, false
	}
	return buf, true
}

write_entire_file :: proc(path: string, data: []u8) -> bool {
	if len(path) == 0 {return false}
	cpath := strings.clone_to_cstring(path, context.temp_allocator)
	ptr: rawptr = nil
	if len(data) > 0 {ptr = raw_data(data)}
	return vfs_web_write_file(cpath, ptr, c.int64_t(len(data))) != 0
}

write_entire_string :: proc(path: string, text: string) -> bool {
	return write_entire_file(path, transmute([]u8)text)
}

exists :: proc(path: string) -> bool {
	if len(path) == 0 {return false}
	cpath := strings.clone_to_cstring(path, context.temp_allocator)
	return vfs_web_exists(cpath) != 0
}

is_dir :: proc(path: string) -> bool {
	if len(path) == 0 {return false}
	cpath := strings.clone_to_cstring(path, context.temp_allocator)
	return vfs_web_is_dir(cpath) != 0
}

file_size :: proc(path: string) -> (size: i64, ok: bool) {
	if len(path) == 0 {return 0, false}
	cpath := strings.clone_to_cstring(path, context.temp_allocator)
	sz := vfs_web_file_size(cpath)
	if sz < 0 {return 0, false}
	return i64(sz), true
}

make_directory_all :: proc(path: string) -> bool {
	if len(path) == 0 {return false}
	cpath := strings.clone_to_cstring(path, context.temp_allocator)
	return vfs_web_mkdir_all(cpath) != 0
}

remove :: proc(path: string) -> bool {
	if len(path) == 0 {return false}
	cpath := strings.clone_to_cstring(path, context.temp_allocator)
	return vfs_web_remove(cpath) != 0
}

list_files_with_ext :: proc(dir: string, ext: string, allocator := context.allocator) -> [dynamic]string {
	out := make([dynamic]string, 0, 16, allocator)
	d := len(dir) == 0 ? "." : dir
	cdir := strings.clone_to_cstring(d, context.temp_allocator)
	cext := strings.clone_to_cstring(ext, context.temp_allocator)
	buf := make([]u8, 65536, context.temp_allocator)
	total_bytes := int(vfs_web_list_ext(cdir, cext, raw_data(buf), c.int(len(buf))))
	if total_bytes <= 0 {return out}
	i := 0
	for i < total_bytes {
		start := i
		for i < total_bytes && buf[i] != 0 {i += 1}
		if i > start {
			name := string(buf[start:i])
			if d == "." {
				append(&out, strings.clone(name, allocator))
			} else if strings.has_suffix(d, "/") {
				append(&out, strings.concatenate({d, name}, allocator))
			} else {
				append(&out, strings.concatenate({d, "/", name}, allocator))
			}
		}
		i += 1
	}
	slice.sort(out[:])
	return out
}

user_config_dir :: proc(allocator := context.allocator) -> (path: string, ok: bool) {
	return strings.clone("/config", allocator), true
}

lookup_env :: proc(key: string, allocator := context.allocator) -> (val: string, ok: bool) {
	_ = key
	_ = allocator
	return "", false
}

get_working_directory :: proc(allocator := context.allocator) -> (path: string, ok: bool) {
	return strings.clone("/", allocator), true
}
