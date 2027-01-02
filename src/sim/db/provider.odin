package sim_db

import "core:mem"

// Format-agnostic database provider interface (idiomatic Odin data + vtable).
// Simulation packages (src/sim/season) and UI (src/app) talk to Database_Handle
// without coupling to CM 01/02 binary offsets or file layouts.

Database_VTable :: struct {
	meta:                     proc(ctx: rawptr) -> Database_Meta,
	destroy:                  proc(ctx: rawptr, allocator: mem.Allocator),
	club_count:               proc(ctx: rawptr) -> int,
	club_at:                  proc(ctx: rawptr, idx: int) -> (Club_Info, bool),
	club_comp_count:          proc(ctx: rawptr) -> int,
	club_comp_at:             proc(ctx: rawptr, idx: int) -> (Club_Comp_Info, bool),
	staff_count:              proc(ctx: rawptr) -> int,
	staff_at:                 proc(ctx: rawptr, idx: int) -> (Staff_Info, bool),
	player_count:             proc(ctx: rawptr) -> int,
	player_at:                proc(ctx: rawptr, id: i32) -> (Player_Info, bool),
	official_count:           proc(ctx: rawptr) -> int,
	official_at:              proc(ctx: rawptr, idx: int) -> (Official_Info, bool),
	nation_count:             proc(ctx: rawptr) -> int,
	nation_at:                proc(ctx: rawptr, idx: int) -> (Nation_Info, bool),
	first_name:               proc(ctx: rawptr, id: i32) -> (string, bool),
	second_name:              proc(ctx: rawptr, id: i32) -> (string, bool),
	common_name:              proc(ctx: rawptr, id: i32) -> (string, bool),
	club_index_of:            proc(ctx: rawptr, club_id: i32) -> (int, bool),
	nation_index_of:          proc(ctx: rawptr, nation_id: i32) -> (int, bool),
	staff_index_of:           proc(ctx: rawptr, staff_id: i32) -> (int, bool),
	club_manager_staff_at:    proc(ctx: rawptr, club_id: i32) -> (Staff_Info, bool),
	nation_name_by_id:        proc(ctx: rawptr, nation_id: i32) -> (string, bool),
	lookup_player_full_attrs: proc(ctx: rawptr, staff_id: i32, ca: i16) -> Player_Full_Attrs,
	lookup_club_detail:       proc(ctx: rawptr, club_id: i32) -> Club_Detail_Info,
	load_all_nations:         proc(ctx: rawptr, allocator: mem.Allocator) -> [dynamic]Nation_List_Entry,
	player_setup_path:        proc(ctx: rawptr, allocator: mem.Allocator) -> (string, bool),
}

Database_Handle :: struct {
	data:   rawptr,
	vtable: ^Database_VTable,
}

is_valid :: proc(h: Database_Handle) -> bool {
	return h.data != nil && h.vtable != nil
}

meta :: proc(h: Database_Handle) -> Database_Meta {
	if !is_valid(h) || h.vtable.meta == nil {return Database_Meta{start_year = DEFAULT_START_YEAR}}
	return h.vtable.meta(h.data)
}

destroy :: proc(h: ^Database_Handle, allocator := context.allocator) {
	if h == nil {return}
	if is_valid(h^) && h.vtable.destroy != nil {
		h.vtable.destroy(h.data, allocator)
	}
	h^ = {}
}

club_count :: proc(h: Database_Handle) -> int {
	if !is_valid(h) || h.vtable.club_count == nil {return 0}
	return h.vtable.club_count(h.data)
}

club_at :: proc(h: Database_Handle, idx: int) -> (Club_Info, bool) {
	if !is_valid(h) || h.vtable.club_at == nil {return {}, false}
	return h.vtable.club_at(h.data, idx)
}

club_comp_count :: proc(h: Database_Handle) -> int {
	if !is_valid(h) || h.vtable.club_comp_count == nil {return 0}
	return h.vtable.club_comp_count(h.data)
}

club_comp_at :: proc(h: Database_Handle, idx: int) -> (Club_Comp_Info, bool) {
	if !is_valid(h) || h.vtable.club_comp_at == nil {return {}, false}
	return h.vtable.club_comp_at(h.data, idx)
}

staff_count :: proc(h: Database_Handle) -> int {
	if !is_valid(h) || h.vtable.staff_count == nil {return 0}
	return h.vtable.staff_count(h.data)
}

staff_at :: proc(h: Database_Handle, idx: int) -> (Staff_Info, bool) {
	if !is_valid(h) || h.vtable.staff_at == nil {return {}, false}
	return h.vtable.staff_at(h.data, idx)
}

player_count :: proc(h: Database_Handle) -> int {
	if !is_valid(h) || h.vtable.player_count == nil {return 0}
	return h.vtable.player_count(h.data)
}

player_at :: proc(h: Database_Handle, id: i32) -> (Player_Info, bool) {
	if !is_valid(h) || h.vtable.player_at == nil {return {}, false}
	return h.vtable.player_at(h.data, id)
}

official_count :: proc(h: Database_Handle) -> int {
	if !is_valid(h) || h.vtable.official_count == nil {return 0}
	return h.vtable.official_count(h.data)
}

official_at :: proc(h: Database_Handle, idx: int) -> (Official_Info, bool) {
	if !is_valid(h) || h.vtable.official_at == nil {return {}, false}
	return h.vtable.official_at(h.data, idx)
}

nation_count :: proc(h: Database_Handle) -> int {
	if !is_valid(h) || h.vtable.nation_count == nil {return 0}
	return h.vtable.nation_count(h.data)
}

nation_at :: proc(h: Database_Handle, idx: int) -> (Nation_Info, bool) {
	if !is_valid(h) || h.vtable.nation_at == nil {return {}, false}
	return h.vtable.nation_at(h.data, idx)
}

first_name :: proc(h: Database_Handle, id: i32) -> (string, bool) {
	if !is_valid(h) || h.vtable.first_name == nil {return "", false}
	return h.vtable.first_name(h.data, id)
}

second_name :: proc(h: Database_Handle, id: i32) -> (string, bool) {
	if !is_valid(h) || h.vtable.second_name == nil {return "", false}
	return h.vtable.second_name(h.data, id)
}

common_name :: proc(h: Database_Handle, id: i32) -> (string, bool) {
	if !is_valid(h) || h.vtable.common_name == nil {return "", false}
	return h.vtable.common_name(h.data, id)
}

club_index_of :: proc(h: Database_Handle, club_id: i32) -> (int, bool) {
	if !is_valid(h) || h.vtable.club_index_of == nil {return -1, false}
	return h.vtable.club_index_of(h.data, club_id)
}

nation_index_of :: proc(h: Database_Handle, nation_id: i32) -> (int, bool) {
	if !is_valid(h) || h.vtable.nation_index_of == nil {return -1, false}
	return h.vtable.nation_index_of(h.data, nation_id)
}

staff_index_of :: proc(h: Database_Handle, staff_id: i32) -> (int, bool) {
	if !is_valid(h) || h.vtable.staff_index_of == nil {return -1, false}
	return h.vtable.staff_index_of(h.data, staff_id)
}

club_manager_staff_at :: proc(h: Database_Handle, club_id: i32) -> (Staff_Info, bool) {
	if !is_valid(h) || h.vtable.club_manager_staff_at == nil {return {}, false}
	return h.vtable.club_manager_staff_at(h.data, club_id)
}

nation_name_by_id :: proc(h: Database_Handle, nation_id: i32) -> (string, bool) {
	if !is_valid(h) || h.vtable.nation_name_by_id == nil {return "", false}
	return h.vtable.nation_name_by_id(h.data, nation_id)
}

lookup_player_full_attrs :: proc(h: Database_Handle, staff_id: i32, ca: i16) -> Player_Full_Attrs {
	if !is_valid(h) || h.vtable.lookup_player_full_attrs == nil {return {}}
	return h.vtable.lookup_player_full_attrs(h.data, staff_id, ca)
}

lookup_club_detail :: proc(h: Database_Handle, club_id: i32) -> Club_Detail_Info {
	if !is_valid(h) || h.vtable.lookup_club_detail == nil {return {}}
	return h.vtable.lookup_club_detail(h.data, club_id)
}

load_all_nations :: proc(h: Database_Handle, allocator := context.allocator) -> [dynamic]Nation_List_Entry {
	if !is_valid(h) || h.vtable.load_all_nations == nil {return nil}
	return h.vtable.load_all_nations(h.data, allocator)
}

player_setup_path :: proc(h: Database_Handle, allocator := context.temp_allocator) -> (string, bool) {
	if !is_valid(h) || h.vtable.player_setup_path == nil {return "", false}
	return h.vtable.player_setup_path(h.data, allocator)
}
