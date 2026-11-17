package match

// 006BBF60 — refresh of the per-side role slots, and the 005B5910 setter.
//
// For each side (this = match + side*0x18E3 + 0x91E2) the slot bytes continue
// linearly from match+0x47AF (so side 1 starts at 0x6A87). When the 005B57C0
// byte has bits 0x10 and 0x04, 006D4330(match, side, index) returns a roster
// index; the u32 at match + (index + (side==0 ? 20 : 0))*0x1BE + 0x47FF is
// passed to005B5910, which dereferences the staff pointer and stores its ID
// into this + slot*4 + 0x5BF; this + 0x187F is cleared.
//
// 006D4330 is injected as a callback (it is a separate 1 006 B function).

Role_Slots :: struct {
	ok: bool,
	updated: int,
}

refresh_role_slots :: proc(
	arena: []u8,
	match_at: int,
	find: proc "contextless" (match_at: int, side: i8, index: i8) -> i8,
) -> (out: Role_Slots) {
	if len(arena) < 0x6A87+20*0x1BE {return {}}
	for side in 0 ..< 2 {
		this_at := match_at+side*0x18E3+0x91E2
		if this_at+0x1A00 > len(arena) {return {}}
		for index in 0 ..< 20 {
			slot_at := match_at+0x47AF+(side*20+index)*0x1BE
			if slot_at >= len(arena) {return {}}
			slot := i8(arena[slot_at])
			if slot < 0 {continue}
			bits := arena[this_at+int(slot)+0x5B4]
			if bits&0x10 == 0 || bits&0x04 == 0 {continue}
			found := find(match_at, i8(side), i8(index))
			if found < 0 {continue}
			source_at := match_at+int(i32(found)+i32(side == 0 ? 20 : 0))*0x1BE+0x47FF
			if source_at+4 > len(arena) {return {}}
			if !copy_role_slot(arena,match_at,i8(side),slot,found){return {}}
			out.updated += 1
		}
	}
	out.ok = true
	return out
}

@(private)
copy_role_slot :: proc(arena: []u8, match_at: int, side: i8, slot: i8, found: i8) -> bool {
	source_at := match_at+int(i32(found)+i32(side == 0 ? 20 : 0))*0x1BE+0x47FF
	if source_at+4 > len(arena) {return false}
	this_at := match_at+int(side)*0x18E3+0x91E2
	dest := this_at+int(slot)*4+0x5BF
	if dest+4 > len(arena) {return false}
	//006BBFE1 loads player+69;005B591A then loads [staff], not the pointer.
	pointer:=read_u32(arena,source_at)
	id:=u32(0xFFFFFFFF)
	if pointer!=0{
		if pointer<FIXTURE_BASE||u64(pointer-FIXTURE_BASE)+4>u64(len(arena)){return false}
		id=read_u32(arena,int(pointer-FIXTURE_BASE))
	}
	put_u32(arena, dest, id)
	put_u32(arena, this_at+0x187F, 0)
	return true
}

// The same refresh with the ported 006D4330 resolver instead of a callback.
refresh_role_slots_auto :: proc(arena: []u8, match_at: int, distance_table: []f32) -> (out: Role_Slots) {
	if len(arena) < 0x6A87+20*0x1BE {return {}}
	for side in 0 ..< 2 {
		this_at := match_at+side*0x18E3+0x91E2
		if this_at+0x1A00 > len(arena) {return {}}
		for index in 0 ..< 20 {
			slot_at := match_at+0x47AF+(side*20+index)*0x1BE
			if slot_at >= len(arena) {return {}}
			slot := i8(arena[slot_at])
			if slot < 0 {continue}
			bits := arena[this_at+int(slot)+0x5B4]
			if bits&0x10 == 0 || bits&0x04 == 0 {continue}
			found, found_ok := find_role_match(arena, match_at, i8(side), i8(index), distance_table)
			if !found_ok {return {}}
			if found < 0 {continue}
			if !copy_role_slot(arena, match_at, i8(side), slot, found) {return {}}
			out.updated += 1
		}
	}
	out.ok = true
	return out
}

// 005B5910 — set one role slot from a source address, or clear it.
set_role_slot :: proc(arena: []u8, match_at: int, side: i8, slot: i8, source_at: int) -> bool {
	if side < 0 || side > 1 || slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return false}
	this_at := match_at+int(side)*0x18E3+0x91E2
	dest := this_at+int(slot)*4+0x5BF
	if dest+4 > len(arena) {return false}
	if source_at < 0 || source_at+4 > len(arena) {
		put_u32(arena, dest, 0xFFFFFFFF)
	} else {
		put_u32(arena, dest, read_u32(arena, source_at))
	}
	put_u32(arena, this_at+0x187F, 0)
	return true
}
