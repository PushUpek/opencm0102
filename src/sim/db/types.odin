package sim_db

import date "../../legacy/date"

// Format-agnostic domain types for OpenCM0102 player/club/world databases.
// Both legacy CM 01/02 binary databases (src/legacy/db) and any future custom
// database providers (e.g. JSON/SQLite community databases) implement this model.

DEFAULT_START_YEAR :: u16(2001)

Database_Source_Kind :: enum {
	CM0102_Binary,
	Custom_JSON,
	Custom_Other,
}

Database_Meta :: struct {
	id:          string, // Stable slug, e.g. "default", "update-2025-26", "retro-97-98"
	name:        string, // Human-readable title shown in UI
	description: string,
	author:      string,
	version:     string,
	start_year:  u16,    // Opening season year (e.g. 2001 for 2001/02, 2025 for 2025/26)
	source_kind: Database_Source_Kind,
	fingerprint: u64,    // 64-bit FNV-1a fingerprint for save-game compatibility checks
	root_path:   string, // VFS path to this database's data directory
	is_default:  bool,   // True for the base game's Data/ folder
}

Club_Info :: struct {
	id:           i32,
	name:         string,
	short_name:   string,
	nation_id:    i32,
	division_id:  i32,
	reputation:   i16,
	fg_colour_id: i32,
	bg_colour_id: i32,
}

Club_Comp_Info :: struct {
	id:         i32,
	name:       string,
	nation_id:  i32,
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
	job_for_club:       u8,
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

Official_Info :: struct {
	id:             i32,
	first_name_id:  i32,
	second_name_id: i32,
	nation_id:      i32,
}

Nation_Info :: struct {
	id:           i32,
	name:         string,
	continent_id: i32, // 0=Africa, 1=Asia, 2=Europe, 3=North America, 4=Oceania, 5=South America
}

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

destroy_meta :: proc(m: ^Database_Meta, allocator := context.allocator) {
	delete(m.id, allocator)
	delete(m.name, allocator)
	delete(m.description, allocator)
	delete(m.author, allocator)
	delete(m.version, allocator)
	delete(m.root_path, allocator)
	m^ = {}
}
