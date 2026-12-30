package legacy_db

import "core:fmt"
import "core:strings"
import vfs "../../platform/vfs"
import "../date"

// Binary database loader for CM 01/02 Data/ directory.
// Index layout verified against cm0102.exe SHA-256 0c78e7da...9bff86 (loader 0x00528540).

INDEX_ENTRY_COUNT :: 22
INDEX_HEADER_SIZE :: 8
INDEX_ENTRY_SIZE  :: 67
INDEX_TOTAL_SIZE  :: INDEX_HEADER_SIZE + INDEX_ENTRY_COUNT * INDEX_ENTRY_SIZE

CLUB_RECORD_SIZE       :: 581
CLUB_COMP_RECORD_SIZE  :: 107
NATION_RECORD_SIZE     :: 290
STADIUM_RECORD_SIZE    :: 78
OFFICIAL_RECORD_SIZE   :: 43
STAFF_DISK_RECORD_SIZE :: 157
NON_PLAYER_RECORD_SIZE :: 68
PLAYER_RECORD_SIZE     :: 70
NAME_RECORD_SIZE       :: 60

Index_Entry :: struct {
	name:         string,
	kind:         u32,
	count:        u32,
	offset:       u32,
	format:       u32,
	section_size: u64,
	record_size:  u64,
}

Database :: struct {
	entries:        [INDEX_ENTRY_COUNT]Index_Entry,
	clubs_raw:      []u8,
	nat_clubs_raw:  []u8,
	club_comps_raw: []u8,
	nations_raw:    []u8,
	stadiums_raw:   []u8,
	officials_raw:  []u8,
	staff_raw:      []u8,
	non_player_raw: []u8,
	players_raw:    []u8,
	first_names:    []u8,
	second_names:   []u8,
	common_names:   []u8,
	// O(1) lookup indices built once in load() and freed in destroy()
	club_index_by_id:       map[i32]int,
	nation_index_by_id:     map[i32]int,
	staff_index_by_id:      map[i32]int,
	club_manager_staff_idx: map[i32]int, // club_id -> first manager staff idx (job 5 or 11)
	// Backing buffers owned by Database for clean destroy()
	owned_buffers:  [dynamic][]u8,
}

Club_Info :: struct {
	id:          i32,
	name:        string,
	short_name:  string,
	nation_id:   i32,
	division_id: i32,
	reputation:  i16,
}

Club_Comp_Info :: struct {
	id:         i32,
	name:       string,
	reputation: i16,
}

Staff_Info :: struct {
	id:                 i32,
	first_name_id:      i32,
	second_name_id:     i32,
	common_name_id:     i32,
	dob:                date.Raw_Date,
	nation_id:          i32,
	club_id:            i32,
	player_data_id:     i32,
	non_player_data_id: i32,
}

Player_Info :: struct {
	id:                   i32,
	squad_number:         u8,
	current_ability:      i16,
	potential_ability:    i16,
	home_reputation:      i16,
	current_reputation:   i16,
	world_reputation:     i16,
	gk:                   u8,
	sweeper:              u8,
	defender:             u8,
	defensive_midfielder: u8,
	midfielder:           u8,
	attacking_midfielder: u8,
	attacker:             u8,
	wing_back:            u8,
	right_side:           u8,
	left_side:            u8,
	central:              u8,
}

@(private)
le16 :: proc "contextless" (b: []u8) -> u16 {
	return u16(b[0]) | u16(b[1]) << 8
}

@(private)
le32 :: proc "contextless" (b: []u8) -> u32 {
	return u32(b[0]) | u32(b[1]) << 8 | u32(b[2]) << 16 | u32(b[3]) << 24
}

@(private)
cstr_slice :: proc "contextless" (b: []u8) -> string {
	end := 0
	for end < len(b) && b[end] != 0 {
		end += 1
	}
	return string(b[:end])
}

load :: proc(data_dir: string, allocator := context.allocator) -> (db: Database, ok: bool) {
	index_path := fmt.aprintf("%s/index.dat", data_dir, allocator = context.temp_allocator)
	index_bytes, idx_ok := vfs.read_entire_file(index_path, allocator)
	if !idx_ok {return {}, false}
	append(&db.owned_buffers, index_bytes)
	if len(index_bytes) != INDEX_TOTAL_SIZE {
		destroy(&db, allocator)
		return {}, false
	}

	for &e, i in db.entries {
		r := index_bytes[INDEX_HEADER_SIZE+i*INDEX_ENTRY_SIZE : INDEX_HEADER_SIZE+(i+1)*INDEX_ENTRY_SIZE]
		name := cstr_slice(r[:51])
		if len(name) == 0 || len(name) == 51 || strings.contains_any(name, "/\\:") || name == ".." {
			destroy(&db, allocator)
			return {}, false
		}
		e.name = name
		e.kind = le32(r[51:])
		e.count = le32(r[55:])
		e.offset = le32(r[59:])
		e.format = le32(r[63:])
		if e.format != 1 && e.format != 2 {
			destroy(&db, allocator)
			return {}, false
		}
	}

	// Cache each distinct data file once (staff.dat is referenced by 4 index entries).
	file_cache := make(map[string][]u8, 22, context.temp_allocator)

	for &e in db.entries {
		buf, cached := file_cache[e.name]
		if !cached {
			p := fmt.aprintf("%s/%s", data_dir, e.name, allocator = context.temp_allocator)
			read_buf, read_ok := vfs.read_entire_file(p, allocator)
			if !read_ok {
				destroy(&db, allocator)
				return {}, false
			}
			append(&db.owned_buffers, read_buf)
			file_cache[e.name] = read_buf
			buf = read_buf
		}
		limit := u64(len(buf))
		for other in db.entries {
			if other.name == e.name && other.offset > e.offset {
				limit = min(limit, u64(other.offset))
			}
		}
		if u64(e.offset) > limit {
			destroy(&db, allocator)
			return {}, false
		}
		span := e.count == 0 ? u64(0) : (limit - u64(e.offset))
		expected_size: u64
		switch e.kind {
		case 0, 1:
			if e.format == 2 {expected_size = CLUB_RECORD_SIZE}
		case 6:
			expected_size = e.format == 1 ? STAFF_DISK_RECORD_SIZE : 110
		case 9:
			if e.format == 2 {expected_size = NON_PLAYER_RECORD_SIZE}
		case 10:
			if e.format == 2 {expected_size = PLAYER_RECORD_SIZE}
		}
		if e.count > 0 {
			if expected_size != 0 {
				if u64(e.count)*expected_size != span {
					destroy(&db, allocator)
					return {}, false
				}
				e.record_size = expected_size
			} else {
				if span%u64(e.count) != 0 {
					destroy(&db, allocator)
					return {}, false
				}
				e.record_size = span / u64(e.count)
			}
		}
		e.section_size = span

		slice := buf[e.offset : u64(e.offset)+span]
		switch e.kind {
		case 0:  db.clubs_raw = slice
		case 1:  db.nat_clubs_raw = slice
		case 4:  db.nations_raw = slice
		case 5:  db.stadiums_raw = slice
		case 6:  db.staff_raw = slice
		case 7:  db.officials_raw = slice
		case 9:  db.non_player_raw = slice
		case 10: db.players_raw = slice
		case 12: db.club_comps_raw = slice
		case 13: db.first_names = slice
		case 14: db.second_names = slice
		case 15: db.common_names = slice
		}
	}

	build_lookup_indices(&db, allocator)

	return db, true
}

destroy :: proc(db: ^Database, allocator := context.allocator) {
	delete(db.club_index_by_id)
	delete(db.nation_index_by_id)
	delete(db.staff_index_by_id)
	delete(db.club_manager_staff_idx)
	for b in db.owned_buffers {
		delete(b, allocator)
	}
	delete(db.owned_buffers)
	db^ = {}
}

club_count :: proc "contextless" (db: ^Database) -> int {
	return len(db.clubs_raw) / CLUB_RECORD_SIZE
}

club_at :: proc "contextless" (db: ^Database, idx: int) -> (info: Club_Info, ok: bool) {
	if idx < 0 || (idx+1)*CLUB_RECORD_SIZE > len(db.clubs_raw) {return {}, false}
	r := db.clubs_raw[idx*CLUB_RECORD_SIZE : (idx+1)*CLUB_RECORD_SIZE]
	info.id = i32(le32(r[0:]))
	info.name = cstr_slice(r[4:55])
	info.short_name = cstr_slice(r[56:82])
	info.nation_id = i32(le32(r[0x53:]))
	info.division_id = i32(le32(r[0x57:]))
	info.reputation = i16(le16(r[0x80:]))
	return info, true
}

club_comp_count :: proc "contextless" (db: ^Database) -> int {
	return len(db.club_comps_raw) / CLUB_COMP_RECORD_SIZE
}

club_comp_at :: proc "contextless" (db: ^Database, idx: int) -> (info: Club_Comp_Info, ok: bool) {
	if idx < 0 || (idx+1)*CLUB_COMP_RECORD_SIZE > len(db.club_comps_raw) {return {}, false}
	r := db.club_comps_raw[idx*CLUB_COMP_RECORD_SIZE : (idx+1)*CLUB_COMP_RECORD_SIZE]
	info.id = i32(le32(r[0:]))
	info.name = cstr_slice(r[4:55])
	info.reputation = i16(le16(r[0x69:]))
	return info, true
}

staff_count :: proc "contextless" (db: ^Database) -> int {
	return len(db.staff_raw) / STAFF_DISK_RECORD_SIZE
}

staff_at :: proc "contextless" (db: ^Database, idx: int) -> (info: Staff_Info, ok: bool) {
	if idx < 0 || (idx+1)*STAFF_DISK_RECORD_SIZE > len(db.staff_raw) {return {}, false}
	r := db.staff_raw[idx*STAFF_DISK_RECORD_SIZE : (idx+1)*STAFF_DISK_RECORD_SIZE]
	info.id = i32(le32(r[0:]))
	info.first_name_id = i32(le32(r[4:]))
	info.second_name_id = i32(le32(r[8:]))
	info.common_name_id = i32(le32(r[12:]))
	info.dob = date.Raw_Date{day = i16(le16(r[16:])), year = le16(r[18:])}
	info.nation_id = i32(le32(r[26:]))
	info.club_id = i32(le32(r[57:]))
	info.player_data_id = i32(le32(r[145:]))
	info.non_player_data_id = i32(le32(r[153:]))
	return info, true
}

first_name :: proc "contextless" (db: ^Database, id: i32) -> (string, bool) {
	if id < 0 || int(id+1)*NAME_RECORD_SIZE > len(db.first_names) {return "", false}
	return cstr_slice(db.first_names[int(id)*NAME_RECORD_SIZE : int(id)*NAME_RECORD_SIZE+51]), true
}

second_name :: proc "contextless" (db: ^Database, id: i32) -> (string, bool) {
	if id < 0 || int(id+1)*NAME_RECORD_SIZE > len(db.second_names) {return "", false}
	return cstr_slice(db.second_names[int(id)*NAME_RECORD_SIZE : int(id)*NAME_RECORD_SIZE+51]), true
}

player_count :: proc "contextless" (db: ^Database) -> int {
	return len(db.players_raw) / PLAYER_RECORD_SIZE
}

player_at :: proc "contextless" (db: ^Database, id: i32) -> (info: Player_Info, ok: bool) {
	if id < 0 || int(id+1)*PLAYER_RECORD_SIZE > len(db.players_raw) {return {}, false}
	r := db.players_raw[int(id)*PLAYER_RECORD_SIZE : int(id+1)*PLAYER_RECORD_SIZE]
	info.id = i32(le32(r[0:]))
	info.squad_number = r[4]
	info.current_ability = i16(le16(r[5:]))
	info.potential_ability = i16(le16(r[7:]))
	info.home_reputation = i16(le16(r[9:]))
	info.current_reputation = i16(le16(r[11:]))
	info.world_reputation = i16(le16(r[13:]))
	info.gk = r[15]
	info.sweeper = r[16]
	info.defender = r[17]
	info.defensive_midfielder = r[18]
	info.midfielder = r[19]
	info.attacking_midfielder = r[20]
	info.attacker = r[21]
	info.wing_back = r[22]
	info.right_side = r[23]
	info.left_side = r[24]
	info.central = r[25]
	return info, true
}

Official_Info :: struct {
	id:             i32,
	first_name_id:  i32,
	second_name_id: i32,
	nation_id:      i32,
}

official_count :: proc "contextless" (db: ^Database) -> int {
	return len(db.officials_raw) / OFFICIAL_RECORD_SIZE
}

official_at :: proc "contextless" (db: ^Database, idx: int) -> (info: Official_Info, ok: bool) {
	if idx < 0 || (idx+1)*OFFICIAL_RECORD_SIZE > len(db.officials_raw) {return {}, false}
	r := db.officials_raw[idx*OFFICIAL_RECORD_SIZE : (idx+1)*OFFICIAL_RECORD_SIZE]
	info.id = i32(le32(r[0:]))
	info.first_name_id = i32(le32(r[4:]))
	info.second_name_id = i32(le32(r[8:]))
	info.nation_id = i32(le32(r[16:]))
	return info, true
}

common_name :: proc "contextless" (db: ^Database, id: i32) -> (string, bool) {
	if id < 0 || int(id+1)*NAME_RECORD_SIZE > len(db.common_names) {return "", false}
	return cstr_slice(db.common_names[int(id)*NAME_RECORD_SIZE : int(id)*NAME_RECORD_SIZE+51]), true
}

Nation_Info :: struct {
	id:           i32,
	name:         string,
	continent_id: i32, // 0=Africa, 1=Asia, 2=Europe, 3=North America, 4=Oceania, 5=South America
}

nation_count :: proc "contextless" (db: ^Database) -> int {
	return len(db.nations_raw) / NATION_RECORD_SIZE
}

nation_at :: proc "contextless" (db: ^Database, idx: int) -> (info: Nation_Info, ok: bool) {
	if idx < 0 || (idx+1)*NATION_RECORD_SIZE > len(db.nations_raw) {return {}, false}
	r := db.nations_raw[idx*NATION_RECORD_SIZE : (idx+1)*NATION_RECORD_SIZE]
	info.id = i32(le32(r[0:]))
	info.name = cstr_slice(r[4:55])
	info.continent_id = i32(le32(r[0x71:]))
	return info, true
}
