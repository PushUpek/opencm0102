package match

// Helpers used by the 00713FC0 selection body.
//
// 006C4130: goal-side offset — 0 for the carrier; side 1 returns
//   i8[match+0x8EB0] - y, otherwise y - i8[match+0x8EAF].
// 006CD5F0: coarse relation against the extreme player of the own side
//   (side 1: match+0xF592 max-y, side 0: match+0xF58E min-y), with the
//   fallback -2 < y for side 1 and y < 13 for side 0.
// 006F5B80: one-cell vertical step; with param != 0 it moves into the grid at
//   (x, match+0x8EAF-1) / (x, match+0x8EB0+1), otherwise it calls 006F09F0
//   with the adjusted y, which stays the explicit boundary.

STEP_BOUNDARY :: 0x006F09F0

goal_side_offset :: proc(arena: []u8, player_at: int) -> (i8, bool) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || player_at+0x104 > len(arena) {return 0, false}
	if carrier := read_u32(arena, match_at+0xF582); carrier >= FIXTURE_BASE && int(carrier-FIXTURE_BASE) == player_at {
		return 0, true
	}
	y := i8(arena[player_at+0x103])
	if i8(arena[player_at+0x27]) == 1 {return i8(i32(i8(arena[match_at+0x8EB0]))-i32(y)), true}
	return i8(i32(y)-i32(i8(arena[match_at+0x8EAF]))), true
}

coarse_relation :: proc(arena: []u8, player_at: int) -> (bool, bool) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || player_at+0x104 > len(arena) {return false, false}
	y := i8(arena[player_at+0x103])
	if i8(arena[player_at+0x27]) != 0 {
		if pointer := read_u32(arena, match_at+0xF592); pointer >= FIXTURE_BASE {
			other := int(pointer-FIXTURE_BASE)
			if other+0x104 > len(arena) {return false, false}
			return i8(arena[other+0x103]) <= y, true
		}
		return y > -2, true
	}
	if pointer := read_u32(arena, match_at+0xF58E); pointer >= FIXTURE_BASE {
		other := int(pointer-FIXTURE_BASE)
		if other+0x104 > len(arena) {return false, false}
		return y <= i8(arena[other+0x103]), true
	}
	return y < 13, true
}

step_vertical :: proc(arena: []u8, player_at: int, use_grid: bool) -> (boundary: u32, x: i8, y: i8, ok: bool) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || player_at+0x104 > len(arena) {return 0, 0, 0, false}
	x = i8(arena[player_at+0x102])
	y = i8(arena[player_at+0x103])
	side := i8(arena[player_at+0x27])
	if side != 1 {
		if y > 0 {y -= 1}
		if use_grid {
			target := i8(i32(i8(arena[match_at+0x8EAF]))-1)
			move := grid_move(arena, player_at, x, target)
			return 0, x, target, move.ok
		}
		return STEP_BOUNDARY, x, y, true
	}
	if y < 11 {y += 1}
	if use_grid {
		target := i8(i32(i8(arena[match_at+0x8EB0]))+1)
		move := grid_move(arena, player_at, x, target)
		return 0, x, target, move.ok
	}
	return STEP_BOUNDARY, x, y, true
}
