package match

// 006F0630 — transfer possession to a player (819 B, only role_query as callee).
//
// Releases the current carrier (match+0xF582) and the previous one
// (match+0xF576), awards the previous carrier's side bonuses when the new
// carrier is on the same side (role-1 gets +0x6C, otherwise 0x60/0x96/0x78 by
// pitch cell), and points the match at the new carrier:
//   +0x4782 (shot accumulator) += 0xF0 for the previous carrier,
//   +0xF5AA/+0xF5A6, +0x8EA7/8, +0x8EAE, +0xF582, +0x8ED8 = player+0x19A,
//   +0x8EAA = 0, +0x8EAB = side and the +0x8D46 side counters with the
//   opposite-side -10 decay, player+0x29/+0x19C = 0.
// The goalkeeper cell (role 1, x 2..6, y 10..11 on side 1 / y 0..1 on side 0)
// also sets player+0x19A (0xB4 for side 1) and match+0x8EA9 = 0xFF.

set_carrier :: proc(arena: []u8, player_at: int) -> (ok: bool) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || match_at+0xF5AB > len(arena) || player_at+0x19D > len(arena) {return false}
	release := proc(arena: []u8, carrier_at: int, match_at: int) {
		carrier_match, carrier_ok := player_match_offset(arena, carrier_at)
		if !carrier_ok {return}
		put_u32(arena, carrier_match+0x4786, 0)
		arena[carrier_match+0x8EAE] = 0xFF
		put_u32(arena, carrier_match+0xF582, 0)
		arena[carrier_match+0x1A7] = 0
		put_u16(arena, carrier_at+0x29, 0)
		put_u16(arena, carrier_at+0x19C, 0)
	}
	if pointer := read_u32(arena, match_at+0xF582); pointer >= FIXTURE_BASE {
		release(arena, int(pointer-FIXTURE_BASE), match_at)
	}
	arena[match_at+0x1A4] = 0
	arena[match_at+0x1A7] = 0
	arena[match_at+0x1CD] = 0
	put_u32(arena, match_at+0x4786, 0)

	previous := -1
	if pointer := read_u32(arena, match_at+0xF576); pointer >= FIXTURE_BASE {previous = int(pointer-FIXTURE_BASE)}
	side := i8(arena[player_at+0x27])
	y := i8(arena[player_at+0x103])
	if previous >= 0 && side == i8(arena[previous+0x27]) {
		arena[previous+2] = u8(i32(i8(arena[previous+2]))+1)
		role := role_query(arena, match_at, player_at)
		bonus: i32
		if role == 1 {
			bonus = 0x6C
		} else if (side == 1 && y > 5) || (side == 0 && y < 6) {
			bonus = 0x60
		} else if (side == 1 && y < 3) || (side == 0 && y > 8) {
			bonus = 0x96
		} else {
			bonus = 0x78
		}
		condition := i32(transmute(i16)read_u16(arena, previous+0x35))
		put_u16(arena, previous+0x35, u16(condition+bonus))
		put_u32(arena, match_at+0x4782, read_u32(arena, match_at+0x4782)+0xF0)
		put_u32(arena, match_at+0xF5AA, FIXTURE_BASE+u32(player_at))
		put_u32(arena, match_at+0xF5A6, FIXTURE_BASE+u32(previous))
	}
	put_u32(arena, match_at+0xF576, 0)
	put_u32(arena, match_at+0xF57A, 0)
	put_u32(arena, match_at+0x477E, 0)

	role := role_query(arena, match_at, player_at)
	if role == 1 {
		x := i8(arena[player_at+0x102])
		keeper := false
		if side == 1 {
			keeper = (x >= 2 && x <= 6) && (y >= 10 && y <= 11)
		} else {
			keeper = (x >= 2 && x <= 6) && (y >= 0 && y <= 1)
		}
		if keeper {
			if i8(arena[match_at+int(side)+0x1A5]) == 0 {
				value: u16
				if side != 0 {value = 0xB4}
				put_u16(arena, player_at+0x19A, value)
				arena[match_at+0x8EA9] = 0xFF
			}
		}
	}
	if (side == 1 && y > 5) || (side == 0 && y < 6) {
		arena[match_at+0x8EB1] = 0
	}
	arena[match_at+int(side)+0x1A5] = 1
	arena[match_at+int(side == 0 ? 1 : 0)+0x1A5] = 0
	arena[match_at+0x8EA7] = arena[player_at+0x102]
	arena[match_at+0x8EA8] = arena[player_at+0x103]
	arena[match_at+0x8EAE] = u8(side)
	put_u32(arena, match_at+0xF582, FIXTURE_BASE+u32(player_at))
	put_u16(arena, match_at+0x8ED8, read_u16(arena, player_at+0x19A))
	arena[match_at+0x8EAA] = 0
	if i8(arena[match_at+0x8EAB]) != side {
		put_u32(arena, match_at+0x4782, 0)
	}
	arena[match_at+0x8EAB] = u8(side)
	if side != -1 {
		at := match_at+int(side)+0x8D46
		arena[at] = u8(i32(i8(arena[at]))+1)
		opposite := int(side == 0 ? 1 : 0)
		decay_at := match_at+opposite+0x8D46
		if i8(arena[decay_at]) > 0 {
			arena[decay_at] = u8(i32(i8(arena[decay_at]))-10)
		}
	}
	put_u16(arena, player_at+0x29, 0)
	put_u16(arena, player_at+0x19C, 0)
	return true
}
