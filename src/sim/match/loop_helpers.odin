package match

// Small callees of the 006B98C0 match loop.
//
// 00714D00: opposite-third predicate from match+0x8EA8
//           (side 1: y > 5, otherwise y < 6).
// 006BBA10: clear the commentary slot (the same nine writes as the 006BBA80
//           path).
// 006BD6B0: weighted 6x9 grid sum (signed bytes, stride 0x438), then a
//           rng(15) gate writes match+6+side = 1 when draw+30 < sum.

@(private)
player_match_offset :: proc(arena: []u8, player_at: int) -> (int, bool) {
	if player_at < 0 || player_at+0x1A2 > len(arena) {return 0, false}
	pointer := read_u32(arena, player_at+0x19E)
	if pointer < FIXTURE_BASE {return 0, false}
	at := int(pointer-FIXTURE_BASE)
	if at+0x8EA9 > len(arena) {return 0, false}
	return at, true
}

// 00714D00
player_last_third :: proc(arena: []u8, player_at: int) -> (bool, bool) {
	match_at, ok := player_match_offset(arena, player_at)
	if !ok {return false, false}
	y := i8(arena[match_at+0x8EA8])
	if i8(arena[player_at+0x27]) == 1 {return y > 5, true}
	return y < 6, true
}

// 006BBA10
clear_commentary_slot :: proc(match: []u8) {
	put_u16(match, 0x475F, 0xFFFF)
	put_u32(match, 0x4761, 0)
	put_u32(match, 0x4765, 0)
	match[0x4769] = 0
	match[0x475A] = 0
	match[0x475B] = 0xFF
	match[0x475C] = 0xFF
	match[0x475D] = 0xFF
	match[0x475E] = 0xFF
}

// 006BD6B0
grid_pressure :: proc(match: []u8, side: i8, rng: proc "contextless" (int) -> int, source: ^Match_Random_Source = nil) -> (sum: i16, flag: bool, ok: bool) {
	if side < 0 || side > 1 || len(match) < 0x4A00 {return 0, false, false}
	match[6+int(side)] = 0
	total := i32(0)
	if side == 0 {
		cursor := 0x2379
		for weight in 1 ..= 6 {
			for column in 0 ..< 9 {
				at := cursor+column*0x438
				total += i32(i8(match[at]))*i32(weight)
			}
			cursor -= 0x5A
		}
	} else {
		cursor := 0x23D2
		for weight in 1 ..= 6 {
			for column in 0 ..< 9 {
				at := cursor+column*0x438
				total += i32(i8(match[at]))*i32(weight)
			}
			cursor += 0x5A
		}
	}
	sum = i16(total)
	draw := match_roll(rng, source, 15)
	if i32(draw)+0x1E < i32(sum) {
		match[6+int(side)] = 1
		flag = true
	}
	return sum, flag, true
}
