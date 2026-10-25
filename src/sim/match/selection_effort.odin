package match

// 00713FC0 — effort constant and the +0x9766 gate before the y-adjust block.
//
// effort (local_221):
//   role & 0x200 == 0 -> 0x10
//   role & 0x200 != 0 and role & 8 != 0 -> 0x12
//   role & 0x200 != 0 and role & 8 == 0 and role & 4 != 0 -> 0x14
//   otherwise 0
//
// gate: (u32[match + side*0x18E3 + 0x9766] & 0x1000) == 0
//   -> tactic_bits 005B5270; bit 0x800000 selects C7, otherwise E2
// else
//   i8[match + side + 6] != 0 selects C7, otherwise E2

EFFORT_PATH_E2 :: 0
EFFORT_PATH_C7 :: 1

selection_effort :: proc(arena: []u8, player_at: int) -> (effort: u8, path: u8, ok: bool) {
	match_at, valid := player_match(arena, player_at)
	if !valid || match_at+0x976C > len(arena) || player_at+0x104 > len(arena) {return 0, 0, false}
	side := i8(arena[player_at+0x27])
	slot := i8(arena[player_at+0x19])
	if side < 0 || side > 1 || slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return 0, 0, false}
	role := role_query(arena, match_at, player_at)
	if role&0x200 == 0 {
		effort = 0x10
	} else if role&8 != 0 {
		effort = 0x12
	} else if role&4 != 0 {
		effort = 0x14
	}
	flags := read_u32(arena, match_at+int(side)*0x18E3+0x9766)
	if flags&0x1000 == 0 {
		bits, bits_ok := tactic_bits(arena, match_at+int(side)*TACTIC_FLAGS_STRIDE+0x91E2, slot)
		if !bits_ok {return 0, 0, false}
		if bits&0x800000 != 0 {
			path = EFFORT_PATH_C7
		} else {
			path = EFFORT_PATH_E2
		}
	} else if i8(arena[match_at+int(side)+6]) != 0 {
		path = EFFORT_PATH_C7
	} else {
		path = EFFORT_PATH_E2
	}
	return effort, path, true
}
