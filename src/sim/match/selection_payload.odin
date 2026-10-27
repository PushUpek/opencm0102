package match

// 00713FC0 — +0x1AA payload branch (the non-zero target record).
//
// With player[0x1AA] set and its slot not -5/-1 the state becomes 0x105 and
// the target cell is the record's +0x102/+0x103. With +0x10A zero the flow
// returns to the decision tail. Otherwise:
//   own_third(side == 0, ty) || bit4 || rng(0x15) <= f32[obj+0xAD]
//       -> 006F09F0 with the unadjusted cell
//   else ty -= 1 (side 0, ty > 0) / ty += 1 (side 1, ty < 11);
//        tx += 1 when tx < 3, tx -= 1 when tx >= 6
//       -> 006F09F0 with the adjusted cell.
// The original's -5/-1 slot path aborts the process; the port reports fatal.

Payload_Result :: struct {
	ok: bool,
	fatal: bool,
	continue_tail: bool,
	state: u16,
	boundary: u32,
	x: i8,
	y: i8,
}

PAYLOAD_ANGLE :: 0x006F09F0

selection_payload :: proc(
	arena: []u8,
	player_at: int,
	bit4: bool,
	rng: proc "contextless" (int) -> int,
	source: ^Match_Random_Source = nil,
) -> (out: Payload_Result) {
	match_at, valid := player_match(arena, player_at)
	if !valid || player_at+0x10B > len(arena) {return {}}
	out.ok = true
	object_pointer := read_u32(arena, player_at+0x1AA)
	if object_pointer < FIXTURE_BASE {return {}}
	object := int(object_pointer-FIXTURE_BASE)
	if object+0xAE > len(arena) {return {}}
	slot := i8(arena[object+0x19])
	if slot == -5 || slot == -1 {
		return {fatal = true}
	}
	out.state = 0x0105
	tx := i8(arena[object+0x102])
	ty := i8(arena[object+0x103])
	out.x = tx
	out.y = ty
	if i8(arena[player_at+0x10A]) == 0 {
		out.continue_tail = true
		return out
	}
	side := i8(arena[player_at+0x27])
	flag := i8(0)
	if side == 0 {flag = 1}
	skip := own_third(flag, ty) || bit4
	if !skip {
		draw := match_roll(rng, source, 0x15)
		weight := transmute(f32)read_u32(arena, object+0xAD)
		if f32(draw) <= weight {skip = true}
	}
	if skip {
		out.boundary = PAYLOAD_ANGLE
		return out
	}
	if side == 0 && ty > 0 {
		ty -= 1
	} else if side == 1 && ty < 11 {
		ty += 1
	}
	if tx < 3 {
		tx += 1
	} else if tx >= 6 {
		tx -= 1
	}
	out.x = tx
	out.y = ty
	out.boundary = PAYLOAD_ANGLE
	_ = match_at
	return out
}
