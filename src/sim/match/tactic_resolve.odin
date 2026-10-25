package match

// 006C2BE0 — tactic cell for a player (1 016 B), with its three small helpers:
// 00717410 (role query wrapper), 00716270 and 00716310 (role/bit filters).
//
// The function clamps the ball to the pitch, derives cVar9 (1 only in the
// opponent-box zone with +0x8EA9 != -1), reads the low/high nibbles from the
// per-side tactic grid at match+0xF56E/+0xF572, then applies the side flags
// (0x1000/0x10000/0x8000) or the ball-relative 0x4000 adjustment.
//
// +0x8EB1 >= 1 selects the alternative branch: 00716310 (cVar9 == 0) or
// 00716270 (cVar9 != 0) may substitute the player's own cell; otherwise the
// same grid read is used and the result is clamped.

TACTIC_GRID0 :: 0xF56E
TACTIC_ROLE0 :: 0x8EBC
TACTIC_FLAGS_STRIDE :: 0x18E3
TACTIC_BITS_OFFSET :: 0x91E2

@(private)
player_match :: proc(arena: []u8, player_at: int) -> (match_at: int, valid: bool) {
	if player_at < 0 || player_at+0x1A2 > len(arena) {return 0, false}
	pointer := read_u32(arena, player_at+0x19E)
	if pointer < FIXTURE_BASE {return 0, false}
	match_at = int(pointer-FIXTURE_BASE)
	if match_at+0x9A00 > len(arena) {return 0, false}
	return match_at, true
}

@(private)
tactic_role_bits :: proc(arena: []u8, player_at: int) -> (u64, bool) {
	match_at, valid := player_match(arena, player_at)
	if !valid {return 0, false}
	side := int(i8(arena[player_at+0x27]))
	return tactic_bits(arena, match_at+side*TACTIC_FLAGS_STRIDE+TACTIC_BITS_OFFSET, i8(arena[player_at+0x19]))
}

// 00716270
tactic_filter_first :: proc(arena: []u8, player_at: int) -> u8 {
	bits, ok := tactic_role_bits(arena, player_at)
	if !ok {return 0}
	if bits&0x20000 != 0 {return 1}
	match_at, valid := player_match(arena, player_at)
	if valid && role_query(arena, match_at, player_at) == 1 {return 0}
	bits, _ = tactic_role_bits(arena, player_at)
	if bits&0x40000000 != 0 {return 2}
	return 0
}

// 00716310
tactic_filter_second :: proc(arena: []u8, player_at: int) -> u8 {
	match_at, valid := player_match(arena, player_at)
	role_one := valid && role_query(arena, match_at, player_at) == 1
	if !role_one {
		bits, ok := tactic_role_bits(arena, player_at)
		if ok && bits&0x80000000 != 0 {return 3}
	}
	if valid && role_query(arena, match_at, player_at) == 1 {return 0}
	bits, ok := tactic_role_bits(arena, player_at)
	if ok && bits&0x80000 != 0 {return 4}
	return 0
}

@(private)
clamp_i8 :: proc(v: i32, lo, hi: i32) -> i32 {
	if v < lo {return lo}
	if v > hi {return hi}
	return v
}

tactic_cell_resolve :: proc(arena: []u8, player_at: int) -> (x, y: u8, ok: bool) {
	match_at, valid := player_match(arena, player_at)
	if !valid || player_at+0x104 > len(arena) {return 0, 0, false}
	side_flag := i8(arena[player_at+0x27]) == 1
	side := 0
	if side_flag {side = 1}
	slot := i8(arena[player_at+0x19])

	local_x := clamp_i8(i32(i8(arena[match_at+0x8EA7])), 0, 8)
	local_y := clamp_i8(i32(i8(arena[match_at+0x8EA8])), 0, 11)

	player_side_value := i8(arena[player_at+0x27])
	match_side := i8(arena[match_at+0x8EAE])
	cvar9: u8 = 0
	if i32(match_side) == i32(player_side_value == 0 ? 1 : 0) {
		cvar9 = 0
	} else if player_side_value != match_side {
		last := read_u32(arena, match_at+0xF57A)
		last_side: i8 = 0
		last_valid := last >= FIXTURE_BASE
		if last_valid {last_side = i8(arena[int(last-FIXTURE_BASE)+0x27])}
		if !last_valid || last_side != player_side_value {
			bx := i8(arena[match_at+0x8EA7])
			by := i8(arena[match_at+0x8EA8])
			in_zone := false
			if player_side_value == 0 {
				in_zone = 1 < bx && bx < 7 && 9 < by && by < 12
			} else {
				in_zone = 1 < bx && bx < 7 && by > -1 && by < 2
			}
			if in_zone && i8(arena[match_at+0x8EA9]) != -1 {cvar9 = 1}
		}
	}

	if i8(arena[match_at+0x8EB1]) < 1 {
		grid_pointer := read_u32(arena, match_at+side*4+TACTIC_GRID0)
		if grid_pointer < FIXTURE_BASE {return 0, 0, false}
		index := int((local_x+(i32(cvar9)+i32(slot)*2)*9)*0x0C+local_y)
		if index < 0 {return 0, 0, false}
		grid_at := int(grid_pointer-FIXTURE_BASE)
		if grid_at+index >= len(arena) {return 0, 0, false}
		value := arena[grid_at+index]
		x = value&0xF
		y = value>>4
		if role_query(arena, match_at, player_at)&0xFFFF == 1 {return x, y, true}

		flags := read_u32(arena, match_at+side*TACTIC_FLAGS_STRIDE+0x9766)
		ball_y := i32(i8(arena[match_at+0x8EA8]))
		side_byte := i8(arena[match_at+side+6])
		adjusted := false
		if flags&0x1000 != 0 && side_byte == 0 {
			adjust: i32 = side_flag ? 1 : -1
			y = u8(clamp_i8(i32(y)+adjust, 0, 11))
			adjusted = true
		} else if flags&0x10000 != 0 && cvar9 != 0 {
			adjust: i32 = side_flag ? -1 : 1
			y = u8(clamp_i8(i32(y)+adjust, 0, 11))
			adjusted = true
		} else if flags&0x8000 != 0 && cvar9 == 0 {
			adjust: i32 = side_flag ? 1 : -1
			y = u8(clamp_i8(i32(y)+adjust, 0, 11))
			adjusted = true
		}
		if adjusted {
			x = u8(clamp_i8(i32(i8(x)), 0, 8))
		}

		if flags&0x4000 != 0 {
			if cvar9 == 0 || side_byte != 0 {
				if side_flag {
					v := max(i32(i8(y)), ball_y+2)
					v = max(v, 9)
					v = min(v, ball_y+4)
					y = u8(v)
					if i8(y) > 11 {y = 11}
				} else {
					v := min(i32(i8(y)), ball_y-2)
					v = min(v, 2)
					v = max(v, ball_y-4)
					y = u8(v)
					if i8(y) < 0 {y = 0}
				}
			} else if side_flag {
				y = u8(i32(y)+2)
				if i8(y) > 11 {y = 11}
			} else {
				y = u8(i32(y)-2)
				if i8(y) < 0 {y = 0}
			}
		}
		return x, y, true
	}

	// +0x8EB1 >= 1
	substituted := false
	if cvar9 == 0 {
		substituted = tactic_filter_second(arena, player_at) != 0
	} else {
		substituted = tactic_filter_first(arena, player_at) != 0
	}
	if substituted {
		x = arena[player_at+0x102]
		y = arena[player_at+0x103]
	} else {
		grid_pointer := read_u32(arena, match_at+side*4+TACTIC_GRID0)
		if grid_pointer < FIXTURE_BASE {return 0, 0, false}
		index := int((local_x+(i32(cvar9)+i32(slot)*2)*9)*0x0C+local_y)
		if index < 0 {return 0, 0, false}
		grid_at := int(grid_pointer-FIXTURE_BASE)
		if grid_at+index >= len(arena) {return 0, 0, false}
		value := arena[grid_at+index]
		x = value&0xF
		y = value>>4
	}
	if i8(y) < 0 {y = 0}
	if i8(y) > 11 {y = 11}
	if i8(x) < 0 {x = 0}
	if i8(x) > 8 {x = 8}
	return x, y, true
}
