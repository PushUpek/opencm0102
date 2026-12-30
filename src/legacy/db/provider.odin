package legacy_db

import "core:mem"
import "core:strings"
import vfs "../../platform/vfs"
import sim_db "../../sim/db"

// CM 01/02 binary database adapter implementing the format-agnostic
// sim_db.Database_Handle / Database_VTable contract.

CM0102_Provider :: struct {
	db:   Database,
	meta: sim_db.Database_Meta,
}

@(private)
fnv1a64_update :: proc "contextless" (h: u64, data: []u8) -> u64 {
	out := h
	for b in data {
		out ~= u64(b)
		out *= 0x100000001b3
	}
	return out
}

@(private)
fnv1a64_u64 :: proc "contextless" (h: u64, v: u64) -> u64 {
	buf := [8]u8{
		u8(v), u8(v >> 8), u8(v >> 16), u8(v >> 24),
		u8(v >> 32), u8(v >> 40), u8(v >> 48), u8(v >> 56),
	}
	return fnv1a64_update(h, buf[:])
}

// Compute a fast, deterministic 64-bit fingerprint over key table sizes and
// opening bytes so save files can detect database mismatches cleanly.
compute_fingerprint :: proc(d: ^Database) -> u64 {
	h: u64 = 0xcbf29ce484222325
	h = fnv1a64_u64(h, u64(len(d.clubs_raw)))
	h = fnv1a64_u64(h, u64(len(d.club_comps_raw)))
	h = fnv1a64_u64(h, u64(len(d.nations_raw)))
	h = fnv1a64_u64(h, u64(len(d.staff_raw)))
	h = fnv1a64_u64(h, u64(len(d.players_raw)))
	sample_len :: proc(b: []u8) -> int {return min(len(b), 4096)}
	if len(d.clubs_raw) > 0      {h = fnv1a64_update(h, d.clubs_raw[:sample_len(d.clubs_raw)])}
	if len(d.club_comps_raw) > 0 {h = fnv1a64_update(h, d.club_comps_raw[:sample_len(d.club_comps_raw)])}
	if len(d.staff_raw) > 0      {h = fnv1a64_update(h, d.staff_raw[:sample_len(d.staff_raw)])}
	if len(d.players_raw) > 0    {h = fnv1a64_update(h, d.players_raw[:sample_len(d.players_raw)])}
	return h
}

// Infer start_year from young players' DOB distribution in staff.dat when
// neither opencm-db.ini nor player_setup.cfg specifies it.
detect_start_year_from_staff_dob :: proc(d: ^Database) -> (year: u16, ok: bool) {
	max_dob_year := u16(0)
	n := staff_count(d)
	for i in 0..<n {
		st, sok := staff_at(d, i)
		if !sok || st.player_data_id < 0 {continue}
		if st.dob.year >= 1960 && st.dob.year <= 2090 && st.dob.year > max_dob_year {
			max_dob_year = st.dob.year
		}
	}
	// Youngest regens/youth players in CM 01/02 are typically ~15 years old at season start.
	if max_dob_year >= 1986 {
		inferred := max_dob_year + 15
		if inferred >= 2001 && inferred <= 2100 {
			return inferred, true
		}
	}
	return sim_db.DEFAULT_START_YEAR, false
}

@(private)
cm0102_vtable := sim_db.Database_VTable{
	meta = proc(ctx: rawptr) -> sim_db.Database_Meta {
		p := cast(^CM0102_Provider)ctx
		return p.meta
	},
	destroy = proc(ctx: rawptr, allocator: mem.Allocator) {
		p := cast(^CM0102_Provider)ctx
		destroy(&p.db, allocator)
		sim_db.destroy_meta(&p.meta, allocator)
		free(p, allocator)
	},
	club_count = proc(ctx: rawptr) -> int {
		return club_count(&(cast(^CM0102_Provider)ctx).db)
	},
	club_at = proc(ctx: rawptr, idx: int) -> (sim_db.Club_Info, bool) {
		return club_at(&(cast(^CM0102_Provider)ctx).db, idx)
	},
	club_comp_count = proc(ctx: rawptr) -> int {
		return club_comp_count(&(cast(^CM0102_Provider)ctx).db)
	},
	club_comp_at = proc(ctx: rawptr, idx: int) -> (sim_db.Club_Comp_Info, bool) {
		return club_comp_at(&(cast(^CM0102_Provider)ctx).db, idx)
	},
	staff_count = proc(ctx: rawptr) -> int {
		return staff_count(&(cast(^CM0102_Provider)ctx).db)
	},
	staff_at = proc(ctx: rawptr, idx: int) -> (sim_db.Staff_Info, bool) {
		return staff_at(&(cast(^CM0102_Provider)ctx).db, idx)
	},
	player_count = proc(ctx: rawptr) -> int {
		return player_count(&(cast(^CM0102_Provider)ctx).db)
	},
	player_at = proc(ctx: rawptr, id: i32) -> (sim_db.Player_Info, bool) {
		return player_at(&(cast(^CM0102_Provider)ctx).db, id)
	},
	official_count = proc(ctx: rawptr) -> int {
		return official_count(&(cast(^CM0102_Provider)ctx).db)
	},
	official_at = proc(ctx: rawptr, idx: int) -> (sim_db.Official_Info, bool) {
		return official_at(&(cast(^CM0102_Provider)ctx).db, idx)
	},
	nation_count = proc(ctx: rawptr) -> int {
		return nation_count(&(cast(^CM0102_Provider)ctx).db)
	},
	nation_at = proc(ctx: rawptr, idx: int) -> (sim_db.Nation_Info, bool) {
		return nation_at(&(cast(^CM0102_Provider)ctx).db, idx)
	},
	first_name = proc(ctx: rawptr, id: i32) -> (string, bool) {
		return first_name(&(cast(^CM0102_Provider)ctx).db, id)
	},
	second_name = proc(ctx: rawptr, id: i32) -> (string, bool) {
		return second_name(&(cast(^CM0102_Provider)ctx).db, id)
	},
	common_name = proc(ctx: rawptr, id: i32) -> (string, bool) {
		return common_name(&(cast(^CM0102_Provider)ctx).db, id)
	},
	club_index_of = proc(ctx: rawptr, club_id: i32) -> (int, bool) {
		return club_index_of(&(cast(^CM0102_Provider)ctx).db, club_id)
	},
	nation_index_of = proc(ctx: rawptr, nation_id: i32) -> (int, bool) {
		return nation_index_of(&(cast(^CM0102_Provider)ctx).db, nation_id)
	},
	staff_index_of = proc(ctx: rawptr, staff_id: i32) -> (int, bool) {
		return staff_index_of(&(cast(^CM0102_Provider)ctx).db, staff_id)
	},
	club_manager_staff_at = proc(ctx: rawptr, club_id: i32) -> (sim_db.Staff_Info, bool) {
		return club_manager_staff_at(&(cast(^CM0102_Provider)ctx).db, club_id)
	},
	nation_name_by_id = proc(ctx: rawptr, nation_id: i32) -> (string, bool) {
		return nation_name_by_id(&(cast(^CM0102_Provider)ctx).db, nation_id)
	},
	lookup_player_full_attrs = proc(ctx: rawptr, staff_id: i32, ca: i16) -> sim_db.Player_Full_Attrs {
		return lookup_player_full_attrs(&(cast(^CM0102_Provider)ctx).db, staff_id, ca)
	},
	lookup_club_detail = proc(ctx: rawptr, club_id: i32) -> sim_db.Club_Detail_Info {
		return lookup_club_detail(&(cast(^CM0102_Provider)ctx).db, club_id)
	},
	load_all_nations = proc(ctx: rawptr, allocator: mem.Allocator) -> [dynamic]sim_db.Nation_List_Entry {
		return load_all_nations(&(cast(^CM0102_Provider)ctx).db, allocator)
	},
	player_setup_path = proc(ctx: rawptr, allocator: mem.Allocator) -> (string, bool) {
		p := cast(^CM0102_Provider)ctx
		cand := vfs.path_join({p.meta.root_path, "player_setup.cfg"}, allocator)
		if vfs.exists(cand) {return cand, true}
		cand_u := vfs.path_join({p.meta.root_path, "Player_Setup.cfg"}, allocator)
		if vfs.exists(cand_u) {return cand_u, true}
		return cand, false
	},
}

// Open a CM 01/02 binary database directory as a format-agnostic sim_db.Database_Handle.
open_cm0102_database :: proc(
	data_dir: string,
	meta_hint: sim_db.Database_Meta = {},
	allocator := context.allocator,
) -> (handle: sim_db.Database_Handle, ok: bool) {
	raw_db, loaded := load(data_dir, allocator)
	if !loaded {return {}, false}

	p, alloc_err := new(CM0102_Provider, allocator)
	if alloc_err != nil {
		destroy(&raw_db, allocator)
		return {}, false
	}
	p.db = raw_db

	// Populate metadata: manifest -> hint -> auto-detection -> defaults
	if man, has_man := sim_db.load_db_manifest(data_dir, allocator); has_man {
		p.meta = man
	}
	p.meta.root_path = strings.clone(data_dir, allocator)
	p.meta.source_kind = .CM0102_Binary
	p.meta.fingerprint = compute_fingerprint(&p.db)
	p.meta.is_default = meta_hint.is_default

	if len(p.meta.id) == 0 {
		p.meta.id = strings.clone(len(meta_hint.id) > 0 ? meta_hint.id : "default", allocator)
	}
	if len(p.meta.name) == 0 {
		p.meta.name = strings.clone(len(meta_hint.name) > 0 ? meta_hint.name : "Original CM 01/02", allocator)
	}
	if p.meta.start_year == 0 {
		if meta_hint.start_year > 0 {
			p.meta.start_year = meta_hint.start_year
		} else if sy, sy_ok := sim_db.detect_start_year_from_player_setup(data_dir); sy_ok {
			p.meta.start_year = sy
		} else if sy2, sy2_ok := detect_start_year_from_staff_dob(&p.db); sy2_ok {
			p.meta.start_year = sy2
		} else {
			p.meta.start_year = sim_db.DEFAULT_START_YEAR
		}
	}

	return sim_db.Database_Handle{data = p, vtable = &cm0102_vtable}, true
}

// Non-owning view over an existing legacy_db.Database (for tests/tools that manage
// Database lifetime directly). Calling sim_db.destroy on a borrowed handle is a no-op.
@(private)
cm0102_borrowed_vtable := sim_db.Database_VTable{
	meta = proc(ctx: rawptr) -> sim_db.Database_Meta {
		d := cast(^Database)ctx
		return sim_db.Database_Meta{
			id          = "borrowed",
			name        = "CM 01/02",
			start_year  = sim_db.DEFAULT_START_YEAR,
			source_kind = .CM0102_Binary,
			fingerprint = compute_fingerprint(d),
		}
	},
	destroy                  = nil,
	club_count               = proc(ctx: rawptr) -> int {return club_count(cast(^Database)ctx)},
	club_at                  = proc(ctx: rawptr, idx: int) -> (sim_db.Club_Info, bool) {return club_at(cast(^Database)ctx, idx)},
	club_comp_count          = proc(ctx: rawptr) -> int {return club_comp_count(cast(^Database)ctx)},
	club_comp_at             = proc(ctx: rawptr, idx: int) -> (sim_db.Club_Comp_Info, bool) {return club_comp_at(cast(^Database)ctx, idx)},
	staff_count              = proc(ctx: rawptr) -> int {return staff_count(cast(^Database)ctx)},
	staff_at                 = proc(ctx: rawptr, idx: int) -> (sim_db.Staff_Info, bool) {return staff_at(cast(^Database)ctx, idx)},
	player_count             = proc(ctx: rawptr) -> int {return player_count(cast(^Database)ctx)},
	player_at                = proc(ctx: rawptr, id: i32) -> (sim_db.Player_Info, bool) {return player_at(cast(^Database)ctx, id)},
	official_count           = proc(ctx: rawptr) -> int {return official_count(cast(^Database)ctx)},
	official_at              = proc(ctx: rawptr, idx: int) -> (sim_db.Official_Info, bool) {return official_at(cast(^Database)ctx, idx)},
	nation_count             = proc(ctx: rawptr) -> int {return nation_count(cast(^Database)ctx)},
	nation_at                = proc(ctx: rawptr, idx: int) -> (sim_db.Nation_Info, bool) {return nation_at(cast(^Database)ctx, idx)},
	first_name               = proc(ctx: rawptr, id: i32) -> (string, bool) {return first_name(cast(^Database)ctx, id)},
	second_name              = proc(ctx: rawptr, id: i32) -> (string, bool) {return second_name(cast(^Database)ctx, id)},
	common_name              = proc(ctx: rawptr, id: i32) -> (string, bool) {return common_name(cast(^Database)ctx, id)},
	club_index_of            = proc(ctx: rawptr, club_id: i32) -> (int, bool) {return club_index_of(cast(^Database)ctx, club_id)},
	nation_index_of          = proc(ctx: rawptr, nation_id: i32) -> (int, bool) {return nation_index_of(cast(^Database)ctx, nation_id)},
	staff_index_of           = proc(ctx: rawptr, staff_id: i32) -> (int, bool) {return staff_index_of(cast(^Database)ctx, staff_id)},
	club_manager_staff_at    = proc(ctx: rawptr, club_id: i32) -> (sim_db.Staff_Info, bool) {return club_manager_staff_at(cast(^Database)ctx, club_id)},
	nation_name_by_id        = proc(ctx: rawptr, nation_id: i32) -> (string, bool) {return nation_name_by_id(cast(^Database)ctx, nation_id)},
	lookup_player_full_attrs = proc(ctx: rawptr, staff_id: i32, ca: i16) -> sim_db.Player_Full_Attrs {return lookup_player_full_attrs(cast(^Database)ctx, staff_id, ca)},
	lookup_club_detail       = proc(ctx: rawptr, club_id: i32) -> sim_db.Club_Detail_Info {return lookup_club_detail(cast(^Database)ctx, club_id)},
	load_all_nations         = proc(ctx: rawptr, allocator: mem.Allocator) -> [dynamic]sim_db.Nation_List_Entry {return load_all_nations(cast(^Database)ctx, allocator)},
	player_setup_path        = nil,
}

borrow_as_handle :: proc(d: ^Database) -> sim_db.Database_Handle {
	return sim_db.Database_Handle{data = d, vtable = &cm0102_borrowed_vtable}
}

// Direct access to underlying legacy Database when needed (e.g. tools/tests).
unwrap_cm0102 :: proc(h: sim_db.Database_Handle) -> (^Database, bool) {
	if h.vtable == &cm0102_vtable && h.data != nil {
		return &(cast(^CM0102_Provider)h.data).db, true
	}
	if h.vtable == &cm0102_borrowed_vtable && h.data != nil {
		return cast(^Database)h.data, true
	}
	return nil, false
}
