package sim_db

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import vfs "../../platform/vfs"

// Database catalog, manifest (opencm-db.ini), and start_year auto-detection.
// Supports multiple installed player databases alongside a single shared set
// of original CM 01/02 UI/audio assets (Pictures/, Sounds/, *.fnt, *.mbr).

MANIFEST_FILENAME :: "opencm-db.ini"

Database_Catalog :: struct {
	entries: [dynamic]Database_Meta,
}

destroy_catalog :: proc(cat: ^Database_Catalog, allocator := context.allocator) {
	for &e in cat.entries {
		destroy_meta(&e, allocator)
	}
	delete(cat.entries)
	cat^ = {}
}

@(private)
find_file_ci :: proc(dir, name: string, allocator := context.temp_allocator) -> (string, bool) {
	p1 := vfs.path_join({dir, name}, allocator)
	if vfs.exists(p1) {return p1, true}
	p2 := vfs.path_join({dir, strings.to_lower(name, context.temp_allocator)}, allocator)
	if vfs.exists(p2) {return p2, true}
	p3 := vfs.path_join({dir, strings.to_upper(name, context.temp_allocator)}, allocator)
	if vfs.exists(p3) {return p3, true}
	return p1, false
}

// Infer opening season year from CM 01/02 player_setup.cfg LOAN lines:
//   "LOAN" "First" "Second" "" "FromClub" "ToClub" d1 m1 y1 d2 m2 y2
// Most loans end in May/June of (start_year + 1), so start_year = mode(y2) - 1.
detect_start_year_from_player_setup :: proc(data_dir: string) -> (year: u16, ok: bool) {
	cfg_path, found := find_file_ci(data_dir, "player_setup.cfg", context.temp_allocator)
	if !found {return DEFAULT_START_YEAR, false}
	raw, read_ok := vfs.read_entire_file(cfg_path, context.temp_allocator)
	if !read_ok || len(raw) == 0 {return DEFAULT_START_YEAR, false}

	year_counts := make(map[int]int, 16, context.temp_allocator)
	txt := string(raw)
	for line in strings.split_lines_iterator(&txt) {
		trimmed := strings.trim_space(line)
		if !strings.has_prefix(trimmed, "\"LOAN\"") {continue}
		// Find last quote to isolate trailing date numbers: d1 m1 y1 d2 m2 y2
		last_q := strings.last_index_byte(trimmed, '"')
		if last_q < 0 || last_q+1 >= len(trimmed) {continue}
		nums := strings.fields(trimmed[last_q+1:], context.temp_allocator)
		if len(nums) >= 6 {
			if y2, y_ok := strconv.parse_int(nums[5]); y_ok && y2 >= 1980 && y2 <= 2100 {
				sy := y2 - 1
				year_counts[sy] = year_counts[sy] + 1
			}
		}
	}

	best_y := 0
	best_cnt := 0
	for y, cnt in year_counts {
		if cnt > best_cnt {
			best_cnt = cnt
			best_y = y
		}
	}
	if best_cnt >= 2 && best_y >= 1979 && best_y <= 2099 {
		return u16(best_y), true
	}
	return DEFAULT_START_YEAR, false
}

// Load optional opencm-db.ini manifest from a database directory (or its parent).
load_db_manifest :: proc(dir: string, allocator := context.allocator) -> (m: Database_Meta, found: bool) {
	path, ok := find_file_ci(dir, MANIFEST_FILENAME, context.temp_allocator)
	if !ok {
		parent := vfs.path_dir(dir)
		if len(parent) > 0 && parent != dir {
			path, ok = find_file_ci(parent, MANIFEST_FILENAME, context.temp_allocator)
		}
	}
	if !ok {return {}, false}

	raw, read_ok := vfs.read_entire_file(path, context.temp_allocator)
	if !read_ok {return {}, false}

	txt := string(raw)
	for line in strings.split_lines_iterator(&txt) {
		trimmed := strings.trim_space(line)
		if len(trimmed) == 0 || trimmed[0] == '#' || trimmed[0] == ';' {continue}
		eq := strings.index_byte(trimmed, '=')
		if eq <= 0 {continue}
		key := strings.trim_space(trimmed[:eq])
		val := strings.trim_space(trimmed[eq+1:])
		switch key {
		case "id":          delete(m.id, allocator); m.id = strings.clone(val, allocator)
		case "name":        delete(m.name, allocator); m.name = strings.clone(val, allocator)
		case "description": delete(m.description, allocator); m.description = strings.clone(val, allocator)
		case "author":      delete(m.author, allocator); m.author = strings.clone(val, allocator)
		case "version":     delete(m.version, allocator); m.version = strings.clone(val, allocator)
		case "start_year":
			if y, yok := strconv.parse_int(val); yok && y >= 1950 && y <= 2100 {
				m.start_year = u16(y)
			}
		}
	}
	return m, true
}

save_db_manifest :: proc(dir: string, m: Database_Meta) -> bool {
	if len(dir) == 0 {return false}
	_ = vfs.make_directory_all(dir)
	path := vfs.path_join({dir, MANIFEST_FILENAME}, context.temp_allocator)
	sy := m.start_year > 0 ? m.start_year : DEFAULT_START_YEAR
	content := fmt.tprintf(
		"# OpenCM0102 Database Manifest\nid=%s\nname=%s\nstart_year=%d\nauthor=%s\nversion=%s\ndescription=%s\n",
		m.id, m.name, sy, m.author, m.version, m.description,
	)
	return vfs.write_entire_string(path, content)
}

// Resolve a candidate database folder to its actual Data/ directory containing index.dat.
resolve_cm0102_data_dir :: proc(dir: string, allocator := context.temp_allocator) -> (data_dir: string, ok: bool) {
	if len(dir) == 0 || !vfs.is_dir(dir) {return "", false}
	if _, has_idx := find_file_ci(dir, "index.dat", context.temp_allocator); has_idx {
		return strings.clone(dir, allocator), true
	}
	if sub, has_sub := find_file_ci(dir, "Data", context.temp_allocator); has_sub && vfs.is_dir(sub) {
		if _, has_idx := find_file_ci(sub, "index.dat", context.temp_allocator); has_idx {
			return strings.clone(sub, allocator), true
		}
	}
	return "", false
}

// Build a Database_Meta entry for a discovered CM 01/02 database directory.
inspect_cm0102_database_dir :: proc(
	dir: string,
	fallback_id: string,
	fallback_name: string,
	is_default: bool,
	allocator := context.allocator,
) -> (meta: Database_Meta, ok: bool) {
	data_dir, resolved := resolve_cm0102_data_dir(dir, allocator)
	if !resolved {return {}, false}

	if man, has_man := load_db_manifest(data_dir, allocator); has_man {
		meta = man
	}
	meta.root_path = data_dir
	meta.source_kind = .CM0102_Binary
	meta.is_default = is_default

	if len(meta.id) == 0 {
		meta.id = strings.clone(fallback_id, allocator)
	}
	if meta.start_year == 0 {
		if detected, dok := detect_start_year_from_player_setup(data_dir); dok {
			meta.start_year = detected
		} else {
			meta.start_year = DEFAULT_START_YEAR
		}
	}
	if len(meta.name) == 0 {
		if is_default {
			meta.name = fmt.aprintf("Original CM 01/02 (%d/%02d)", meta.start_year, (int(meta.start_year)+1)%100, allocator = allocator)
		} else {
			meta.name = strings.clone(fallback_name, allocator)
		}
	}
	return meta, true
}

// Discover the default database plus any additional installed databases in extra_roots
// (e.g., <config_dir>/databases/ on Desktop or /databases/ on Web/WASM).
discover_databases :: proc(
	default_data_dir: string,
	extra_roots: []string,
	allocator := context.allocator,
) -> (cat: Database_Catalog) {
	cat.entries = make([dynamic]Database_Meta, 0, 8, allocator)
	seen_ids := make(map[string]bool, 16, context.temp_allocator)

	if len(default_data_dir) > 0 {
		if m, ok := inspect_cm0102_database_dir(default_data_dir, "default", "Original CM 01/02", true, allocator); ok {
			append(&cat.entries, m)
			seen_ids[m.id] = true
		}
	}

	for root in extra_roots {
		if len(root) == 0 || !vfs.is_dir(root) {continue}
		// List immediate children (vfs.list_files_with_ext with "" returns all entries in dir)
		children := vfs.list_files_with_ext(root, "", context.temp_allocator)
		slice.sort(children[:])
		for child in children {
			if !vfs.is_dir(child) {continue}
			base := vfs.path_base(child)
			if len(base) == 0 || base[0] == '.' {continue}
			m, ok := inspect_cm0102_database_dir(child, base, base, false, allocator)
			if !ok {continue}
			if seen_ids[m.id] {
				destroy_meta(&m, allocator)
				continue
			}
			seen_ids[m.id] = true
			append(&cat.entries, m)
		}
	}
	return cat
}

find_catalog_entry :: proc(cat: ^Database_Catalog, db_id: string) -> (int, bool) {
	for e, i in cat.entries {
		if e.id == db_id {return i, true}
	}
	return -1, false
}
