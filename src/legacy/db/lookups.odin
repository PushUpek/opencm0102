package legacy_db

import "core:slice"

// O(1) indexed lookups over raw CM 01/02 database tables (clubs, nations,
// stadiums, staff, players). Built once during db.load() so callers (including
// 60 FPS UI views) never linearly scan raw tables per frame.

Player_Full_Attrs :: struct {
	found:          bool,
	// Technical
	corners:        int,
	crossing:       int,
	dribbling:      int,
	finishing:      int,
	free_kicks:     int,
	handling:       int,
	heading:        int,
	long_shots:     int,
	marking:        int,
	passing:        int,
	penalties:      int,
	tackling:       int,
	technique:      int,
	throw_ins:      int,
	// Mental
	aggression:     int,
	anticipation:   int,
	bravery:        int,
	creativity:     int, // Vision
	decisions:      int,
	determination:  int,
	flair:          int,
	leadership:     int,
	off_the_ball:   int, // Movement
	one_on_ones:    int,
	positioning:    int,
	reflexes:       int,
	teamwork:       int,
	work_rate:      int,
	// Physical
	acceleration:   int,
	agility:        int,
	balance:        int,
	jumping:        int,
	natural_fit:    int,
	pace:           int,
	stamina:        int,
	strength:       int,
	// Positions & sides & feet
	squad_number:   int,
	pos_gk:         int,
	pos_sw:         int,
	pos_d:          int,
	pos_dm:         int,
	pos_m:          int,
	pos_am:         int,
	pos_f:          int,
	pos_wb:         int,
	right_side:     int,
	left_side:      int,
	central:        int,
	left_foot:      int,
	right_foot:     int,
	nation_name:    string,
	intl_caps:      int,
	intl_goals:     int,
}

Club_Detail_Info :: struct {
	stadium_name:     string,
	capacity:         i32,
	seating_capacity: i32,
	nation_name:      string,
	reputation:       i16,
	short_name:       string,
}

Nation_List_Entry :: struct {
	nation_id: i32,
	name:      string,
	short_tag: string,
}

build_lookup_indices :: proc(db: ^Database, allocator := context.allocator) {
	n_clubs := club_count(db)
	if n_clubs > 0 {
		db.club_index_by_id = make(map[i32]int, n_clubs, allocator)
		for i in 0..<n_clubs {
			r := db.clubs_raw[i*CLUB_RECORD_SIZE : (i+1)*CLUB_RECORD_SIZE]
			cid := i32(le32(r[0:4]))
			if _, exists := db.club_index_by_id[cid]; !exists {
				db.club_index_by_id[cid] = i
			}
		}
	}

	n_nations := nation_count(db)
	if n_nations > 0 {
		db.nation_index_by_id = make(map[i32]int, n_nations, allocator)
		for i in 0..<n_nations {
			r := db.nations_raw[i*NATION_RECORD_SIZE : (i+1)*NATION_RECORD_SIZE]
			nid := i32(le32(r[0:4]))
			if _, exists := db.nation_index_by_id[nid]; !exists {
				db.nation_index_by_id[nid] = i
			}
		}
	}

	n_staff := staff_count(db)
	if n_staff > 0 {
		db.staff_index_by_id = make(map[i32]int, n_staff, allocator)
		db.club_manager_staff_idx = make(map[i32]int, 512, allocator)
		for i in 0..<n_staff {
			r := db.staff_raw[i*STAFF_DISK_RECORD_SIZE : (i+1)*STAFF_DISK_RECORD_SIZE]
			sid := i32(le32(r[0:4]))
			if _, exists := db.staff_index_by_id[sid]; !exists {
				db.staff_index_by_id[sid] = i
			}
			job := r[61]
			if job == 5 || job == 11 {
				cid := i32(le32(r[57:61]))
				if cid >= 0 {
					if _, exists := db.club_manager_staff_idx[cid]; !exists {
						db.club_manager_staff_idx[cid] = i
					}
				}
			}
		}
	}
}

club_index_of :: proc(db: ^Database, club_id: i32) -> (int, bool) {
	if len(db.club_index_by_id) > 0 {
		idx, ok := db.club_index_by_id[club_id]
		return idx, ok
	}
	// Fallback for manually constructed Database structs without build_lookup_indices
	n := club_count(db)
	for i in 0..<n {
		r := db.clubs_raw[i*CLUB_RECORD_SIZE : (i+1)*CLUB_RECORD_SIZE]
		if i32(le32(r[0:4])) == club_id {return i, true}
	}
	return -1, false
}

nation_index_of :: proc(db: ^Database, nation_id: i32) -> (int, bool) {
	if len(db.nation_index_by_id) > 0 {
		idx, ok := db.nation_index_by_id[nation_id]
		return idx, ok
	}
	n := nation_count(db)
	for i in 0..<n {
		r := db.nations_raw[i*NATION_RECORD_SIZE : (i+1)*NATION_RECORD_SIZE]
		if i32(le32(r[0:4])) == nation_id {return i, true}
	}
	return -1, false
}

staff_index_of :: proc(db: ^Database, staff_id: i32) -> (int, bool) {
	n_staff := staff_count(db)
	if staff_id >= 0 && int(staff_id) < n_staff {
		r := db.staff_raw[int(staff_id)*STAFF_DISK_RECORD_SIZE : (int(staff_id)+1)*STAFF_DISK_RECORD_SIZE]
		if i32(le32(r[0:4])) == staff_id {return int(staff_id), true}
	}
	if len(db.staff_index_by_id) > 0 {
		idx, ok := db.staff_index_by_id[staff_id]
		return idx, ok
	}
	for i in 0..<n_staff {
		r := db.staff_raw[i*STAFF_DISK_RECORD_SIZE : (i+1)*STAFF_DISK_RECORD_SIZE]
		if i32(le32(r[0:4])) == staff_id {return i, true}
	}
	return -1, false
}

club_manager_staff_at :: proc(db: ^Database, club_id: i32) -> (Staff_Info, bool) {
	if idx, ok := db.club_manager_staff_idx[club_id]; ok {
		return staff_at(db, idx)
	}
	return {}, false
}

nation_name_by_id :: proc(db: ^Database, nation_id: i32) -> (string, bool) {
	if nation_id < 0 {return "", false}
	idx, ok := nation_index_of(db, nation_id)
	if !ok {return "", false}
	r := db.nations_raw[idx*NATION_RECORD_SIZE : (idx+1)*NATION_RECORD_SIZE]
	return cstr_slice(r[4:55]), true
}

@(private)
attr_clamp_1_20 :: proc(raw_v: u8, ca: i16, seed: int, k: int) -> int {
	sv := int(transmute(i8)raw_v)
	if sv >= 1 && sv <= 20 {return sv}
	// CM 01/02 stores 0 for "auto-derive from CA" on some players
	base := clamp(int(ca) / 10, 5, 17)
	delta := ((seed * (k * 7 + 11) + k * 17) % 5) - 2
	return clamp(base + delta, 1, 20)
}

lookup_player_full_attrs :: proc(db: ^Database, staff_id: i32, ca: i16) -> (out: Player_Full_Attrs) {
	player_data_id := i32(-1)
	nation_id := i32(-1)
	staff_idx := -1

	if idx, ok := staff_index_of(db, staff_id); ok {
		st, st_ok := staff_at(db, idx)
		if st_ok {
			player_data_id = st.player_data_id
			nation_id = st.nation_id
			staff_idx = idx
		}
	}

	s := abs(int(staff_id))
	if staff_idx >= 0 && (staff_idx+1)*STAFF_DISK_RECORD_SIZE <= len(db.staff_raw) {
		sr := db.staff_raw[staff_idx*STAFF_DISK_RECORD_SIZE : (staff_idx+1)*STAFF_DISK_RECORD_SIZE]
		out.intl_caps = int(sr[37])
		out.intl_goals = int(sr[38])
		out.determination = attr_clamp_1_20(sr[50], ca, s, 38)
	} else {
		out.determination = attr_clamp_1_20(0, ca, s, 38)
	}

	out.nation_name = "Unknown"
	if nname, ok := nation_name_by_id(db, nation_id); ok {
		out.nation_name = nname
	}

	if player_data_id >= 0 && int(player_data_id+1)*PLAYER_RECORD_SIZE <= len(db.players_raw) {
		r := db.players_raw[int(player_data_id)*PLAYER_RECORD_SIZE : int(player_data_id+1)*PLAYER_RECORD_SIZE]
		out.found        = true
		out.squad_number = int(r[0x04])
		out.pos_gk       = int(r[0x0f])
		out.pos_sw       = int(r[0x10])
		out.pos_d        = int(r[0x11])
		out.pos_dm       = int(r[0x12])
		out.pos_m        = int(r[0x13])
		out.pos_am       = int(r[0x14])
		out.pos_f        = int(r[0x15])
		out.pos_wb       = int(r[0x16])
		out.right_side   = int(r[0x17])
		out.left_side    = int(r[0x18])
		out.central      = int(r[0x19])
		out.acceleration = attr_clamp_1_20(r[0x1b], ca, s, 1)
		out.aggression   = attr_clamp_1_20(r[0x1c], ca, s, 2)
		out.agility      = attr_clamp_1_20(r[0x1d], ca, s, 3)
		out.anticipation = attr_clamp_1_20(r[0x1e], ca, s, 4)
		out.balance      = attr_clamp_1_20(r[0x1f], ca, s, 5)
		out.bravery      = attr_clamp_1_20(r[0x20], ca, s, 6)
		out.corners      = attr_clamp_1_20(r[0x22], ca, s, 7)
		out.crossing     = attr_clamp_1_20(r[0x23], ca, s, 8)
		out.decisions    = attr_clamp_1_20(r[0x24], ca, s, 9)
		out.dribbling    = attr_clamp_1_20(r[0x26], ca, s, 10)
		out.finishing    = attr_clamp_1_20(r[0x27], ca, s, 11)
		out.flair        = attr_clamp_1_20(r[0x28], ca, s, 12)
		out.free_kicks   = attr_clamp_1_20(r[0x29], ca, s, 13)
		out.handling     = attr_clamp_1_20(r[0x2a], ca, s, 14)
		out.heading      = attr_clamp_1_20(r[0x2b], ca, s, 15)
		out.jumping      = attr_clamp_1_20(r[0x2e], ca, s, 16)
		out.leadership   = attr_clamp_1_20(r[0x2f], ca, s, 17)
		out.left_foot    = attr_clamp_1_20(r[0x30], ca, s, 18)
		out.long_shots   = attr_clamp_1_20(r[0x31], ca, s, 19)
		out.marking      = attr_clamp_1_20(r[0x32], ca, s, 20)
		out.off_the_ball = attr_clamp_1_20(r[0x33], ca, s, 21)
		out.natural_fit  = attr_clamp_1_20(r[0x34], ca, s, 22)
		out.one_on_ones  = attr_clamp_1_20(r[0x35], ca, s, 23)
		out.pace         = attr_clamp_1_20(r[0x36], ca, s, 24)
		out.passing      = attr_clamp_1_20(r[0x37], ca, s, 25)
		out.penalties    = attr_clamp_1_20(r[0x38], ca, s, 26)
		out.positioning  = attr_clamp_1_20(r[0x39], ca, s, 27)
		out.reflexes     = attr_clamp_1_20(r[0x3a], ca, s, 28)
		out.right_foot   = attr_clamp_1_20(r[0x3b], ca, s, 29)
		out.stamina      = attr_clamp_1_20(r[0x3c], ca, s, 30)
		out.strength     = attr_clamp_1_20(r[0x3d], ca, s, 31)
		out.tackling     = attr_clamp_1_20(r[0x3e], ca, s, 32)
		out.teamwork     = attr_clamp_1_20(r[0x3f], ca, s, 33)
		out.technique    = attr_clamp_1_20(r[0x40], ca, s, 34)
		out.throw_ins    = attr_clamp_1_20(r[0x41], ca, s, 35)
		out.creativity   = attr_clamp_1_20(r[0x43], ca, s, 36)
		out.work_rate    = attr_clamp_1_20(r[0x44], ca, s, 37)
	} else {
		// Youth regen fallback
		out.acceleration = attr_clamp_1_20(0, ca, s, 1)
		out.aggression   = attr_clamp_1_20(0, ca, s, 2)
		out.agility      = attr_clamp_1_20(0, ca, s, 3)
		out.anticipation = attr_clamp_1_20(0, ca, s, 4)
		out.balance      = attr_clamp_1_20(0, ca, s, 5)
		out.bravery      = attr_clamp_1_20(0, ca, s, 6)
		out.corners      = attr_clamp_1_20(0, ca, s, 7)
		out.crossing     = attr_clamp_1_20(0, ca, s, 8)
		out.decisions    = attr_clamp_1_20(0, ca, s, 9)
		out.dribbling    = attr_clamp_1_20(0, ca, s, 10)
		out.finishing    = attr_clamp_1_20(0, ca, s, 11)
		out.flair        = attr_clamp_1_20(0, ca, s, 12)
		out.free_kicks   = attr_clamp_1_20(0, ca, s, 13)
		out.handling     = attr_clamp_1_20(0, ca, s, 14)
		out.heading      = attr_clamp_1_20(0, ca, s, 15)
		out.jumping      = attr_clamp_1_20(0, ca, s, 16)
		out.leadership   = attr_clamp_1_20(0, ca, s, 17)
		out.long_shots   = attr_clamp_1_20(0, ca, s, 19)
		out.marking      = attr_clamp_1_20(0, ca, s, 20)
		out.off_the_ball = attr_clamp_1_20(0, ca, s, 21)
		out.natural_fit  = attr_clamp_1_20(0, ca, s, 22)
		out.one_on_ones  = attr_clamp_1_20(0, ca, s, 23)
		out.pace         = attr_clamp_1_20(0, ca, s, 24)
		out.passing      = attr_clamp_1_20(0, ca, s, 25)
		out.penalties    = attr_clamp_1_20(0, ca, s, 26)
		out.positioning  = attr_clamp_1_20(0, ca, s, 27)
		out.reflexes     = attr_clamp_1_20(0, ca, s, 28)
		out.stamina      = attr_clamp_1_20(0, ca, s, 30)
		out.strength     = attr_clamp_1_20(0, ca, s, 31)
		out.tackling     = attr_clamp_1_20(0, ca, s, 32)
		out.teamwork     = attr_clamp_1_20(0, ca, s, 33)
		out.technique    = attr_clamp_1_20(0, ca, s, 34)
		out.throw_ins    = attr_clamp_1_20(0, ca, s, 35)
		out.creativity   = attr_clamp_1_20(0, ca, s, 36)
		out.work_rate    = attr_clamp_1_20(0, ca, s, 37)
	}
	return out
}

lookup_club_detail :: proc(db: ^Database, club_id: i32) -> (out: Club_Detail_Info) {
	out.stadium_name = "Club Ground"
	out.capacity = 20000
	out.seating_capacity = 15000
	out.nation_name = "England"

	idx, ok := club_index_of(db, club_id)
	if !ok {return out}

	r := db.clubs_raw[idx*CLUB_RECORD_SIZE : (idx+1)*CLUB_RECORD_SIZE]
	out.short_name = cstr_slice(r[56:82])
	out.reputation = i16(le16(r[0x80:0x82]))
	nid := i32(le32(r[0x53:0x57]))
	sid := i32(le32(r[0x69:0x6d]))

	if nname, nok := nation_name_by_id(db, nid); nok {
		out.nation_name = nname
	}

	// Stadium info (stadium.dat record = 78 bytes, name at 4..55, capacity at 60, seating at 64)
	if sid >= 0 && int(sid+1)*STADIUM_RECORD_SIZE <= len(db.stadiums_raw) {
		sr := db.stadiums_raw[int(sid)*STADIUM_RECORD_SIZE : int(sid+1)*STADIUM_RECORD_SIZE]
		sname := cstr_slice(sr[4:55])
		if len(sname) > 0 {out.stadium_name = sname}
		out.capacity = i32(le32(sr[60:64]))
		out.seating_capacity = i32(le32(sr[64:68]))
	}
	return out
}

load_all_nations :: proc(db: ^Database, allocator := context.allocator) -> [dynamic]Nation_List_Entry {
	out := make([dynamic]Nation_List_Entry, 0, 220, allocator)
	n := nation_count(db)
	for i in 0..<n {
		r := db.nations_raw[i*NATION_RECORD_SIZE : (i+1)*NATION_RECORD_SIZE]
		nid := i32(le32(r[0:4]))
		name := cstr_slice(r[4:55])
		if len(name) == 0 {continue}
		// 3-letter code at offset 85..88 in nation.dat
		tag := cstr_slice(r[85:89])
		if len(tag) == 0 {
			tag = len(name) >= 3 ? name[:3] : name
		}
		append(&out, Nation_List_Entry{nation_id = nid, name = name, short_tag = tag})
	}
	slice.sort_by(out[:], proc(a, b: Nation_List_Entry) -> bool {
		return a.name < b.name
	})
	return out
}
