package vfs

import "core:strings"

// Pure path manipulation helpers (no core:os / core:path/filepath dependency, safe on js_wasm32).

path_join :: proc(parts: []string, allocator := context.allocator) -> string {
	b: strings.Builder
	strings.builder_init(&b, allocator)
	for p in parts {
		if len(p) == 0 {continue}
		cur := strings.to_string(b)
		if len(cur) > 0 && cur[len(cur)-1] != '/' && cur[len(cur)-1] != '\\' && p[0] != '/' && p[0] != '\\' {
			strings.write_byte(&b, '/')
		}
		strings.write_string(&b, p)
	}
	return strings.to_string(b)
}

path_base :: proc(path: string) -> string {
	s := path
	for len(s) > 1 && (s[len(s)-1] == '/' || s[len(s)-1] == '\\') {
		s = s[:len(s)-1]
	}
	if len(s) == 0 {return "."}
	for i := len(s) - 1; i >= 0; i -= 1 {
		if s[i] == '/' || s[i] == '\\' {
			return s[i+1:]
		}
	}
	return s
}

path_dir :: proc(path: string) -> string {
	s := path
	for len(s) > 1 && (s[len(s)-1] == '/' || s[len(s)-1] == '\\') {
		s = s[:len(s)-1]
	}
	if len(s) == 0 {return "."}
	for i := len(s) - 1; i >= 0; i -= 1 {
		if s[i] == '/' || s[i] == '\\' {
			if i == 0 {return "/"}
			return s[:i]
		}
	}
	return "."
}
