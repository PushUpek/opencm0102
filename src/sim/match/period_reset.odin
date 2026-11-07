package match

// 006CE460 — period reset (1 373 B, called by 006BD930 for periods 0, 990 and 1).
//
// Ported: the class byte (+0x8ED4: 495 -> 0, 990 -> 1, otherwise 2), the three
// RNG draws that initialise +0xF628/+0xF62C/+0xF630 for params 0 and 1, the
// per-side aggregation over 20 players into the +0xF5C0/+0xF5F6 stat blocks and
// the final call to 006CE9C0 (team_stat_percentages).
//
// Player rating: rating = (i16[player+0x35] + 500) / 1000, clamped to 1..10 and
// stored at player+0x1B. The division is the original's signed truncation.
// The +0xF630 float is (rng(5) + scores) when that unsigned sum is >= 10,
// otherwise 10; the second draw is consumed only in the >= 10 branch.

PERIOD_RESET_MIN_LEN :: 0x8F80

put_f32 :: proc(b: []u8, at: int, v: f32) {
	bits := transmute(u32)v
	put_u32(b, at, bits)
}

@(private)
period_reset_stats :: proc(arena: []u8) -> bool {
	for side in 0 ..< 2 {
		stats := 0xF5C0 + side*0x36
		for i in 0 ..< 5 {arena[stats-2+i] = 0}
		for i in 0 ..< 15 {arena[stats+0x22+i] = 0}
		arena[stats+0x0B] = 0
		arena[stats+0x0C] = 0
		for index in 0 ..< LOOKUP_COUNT {
			base := player_at(u8(side), index)
			raw := i32(transmute(i16)read_u16(arena, base+0x35)) + 500
			rating := raw / 1000
			if rating > 10 {rating = 10}
			if rating < 1 {rating = 1}
			arena[base+0x1B] = u8(rating)
			arena[stats+2] += arena[base+0x0F]
			arena[stats+0] += arena[base+0x0D]
			arena[stats+1] += arena[base+0x0E]
			arena[stats-2] += arena[base+0x0A]
			arena[stats-1] += arena[base+0x0B]
			put_u16(arena, stats+0x22, read_u16(arena, stats+0x22)+u16(arena[base+0x01]))
			put_u16(arena, stats+0x24, read_u16(arena, stats+0x24)+u16(arena[base+0x02]))
			put_u16(arena, stats+0x26, read_u16(arena, stats+0x26)+u16(arena[base+0x04]))
			put_u16(arena, stats+0x28, read_u16(arena, stats+0x28)+u16(arena[base+0x05]))
			put_u16(arena, stats+0x2A, read_u16(arena, stats+0x2A)+u16(arena[base+0x07]))
			put_u16(arena, stats+0x2C, read_u16(arena, stats+0x2C)+u16(arena[base+0x08]))
			put_u16(arena, stats+0x2E, read_u16(arena, stats+0x2E)+u16(arena[base+0x09]))
			put_u16(arena, stats+0x30, read_u16(arena, stats+0x30)+u16(arena[base+0x12]))
			arena[stats+0x0B] += arena[base+0x23]
			arena[stats+0x0C] += arena[base+0x24]
		}
	}
	return true
}

period_reset :: proc(arena: []u8, param: i16, rng: proc "contextless" (int) -> int, source: ^Match_Random_Source = nil) -> bool {
	if len(arena) < PERIOD_RESET_MIN_LEN {return false}
	period := i16(read_u16(arena, 0x8ED4))
	class: u8
	if period == 495 {
		class = 0
	} else {
		class = u8((period == 990 ? 0 : 1) + 1)
	}
	if param == 0 || param == 1 {
		if rng == nil && source == nil {return false}
		first := i8(i32(u8(match_roll(rng, source, 7)))+3)
		put_f32(arena, 0xF628, f32(first))
		second := i8(i32(u8(match_roll(rng, source, 7)))+3)
		put_f32(arena, 0xF62C, f32(second))
		draw := match_roll(rng, source, 5)
		sum := u32(u8(draw))+u32(arena[0xF5BD])+u32(arena[0xF5F3])
		value: i8
		if sum < 10 {
			value = 10
		} else {
			extra := match_roll(rng, source, 5)
			total := i32(u8(extra))+i32(arena[0xF5BD])+i32(arena[0xF5F3])
			value = transmute(i8)u8(total)
		}
		put_f32(arena, 0xF630, f32(value))
		if !period_reset_stats(arena) {return false}
	} else if param == 990 {
		if !period_reset_stats(arena) {return false}
	}
	return team_stat_percentages(arena, class)
}
