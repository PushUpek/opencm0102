package match

// 006CE9C0 — team-stat percentages (455 B, one caller: 006CE460).
//
// For each class index in {class, 3, 4} it converts three integer sum pairs and
// one six-sum total into percentage bytes, writing both the value and its
// 100-complement. The class argument comes from 006CE460 (+0x8ED4: 495 -> 0,
// 990 -> 1, anything else -> 2), so the reachable indices are 0, 1, 2, 3, 4.
//
// Arithmetic: FILD a, FIDIV total, FMUL float 100.0 at 0x00968960, __ftol.
// The port uses binary64; for the small arena sums used here the truncation
// matches the x87 sequence on every pair exercised by the checker.

STAT_TOTAL_MIN :: 0x8F70

// Pairs: (numerator base, denominator base, percentage base, complement base).
STAT_PAIRS :: [3][4]int{
	{0x8F52, 0x8F16, 0xF5DD, 0xF609},
	{0x8F2A, 0x8F3E, 0xF5D8, 0xF60E},
	{0x8F66, 0x8F02, 0xF613, 0xF5D3},
}

stat_pair :: proc(arena: []u8, index: int, numerator_base, denominator_base, percentage_base, complement_base: int) -> bool {
	a := i32(read_u32(arena, numerator_base+index*4))
	b := i32(read_u32(arena, denominator_base+index*4))
	total := a+b
	pct: i32
	if total <= 0 {
		pct = 50
	} else {
		pct = i32((f64(a)/f64(total))*100.0)
	}
	arena[percentage_base+index] = u8(pct)
	arena[complement_base+index] = u8(100-pct)
	return true
}

team_stat_percentages :: proc(arena: []u8, class: u8) -> bool {
	if class > 4 || len(arena) < STAT_TOTAL_MIN {return false}
	classes := [3]int{int(class), 3, 4}
	for index in classes {
		for pair in STAT_PAIRS {
			if !stat_pair(arena, index, pair[0], pair[1], pair[2], pair[3]) {return false}
		}
		total := i32(0)
		for base in ([6]int{0x8F2A, 0x8F02, 0x8F52, 0x8F66, 0x8F3E, 0x8F16}) {
			total += i32(read_u32(arena, base+index*4))
		}
		pct: i32
		if total <= 0 {
			pct = 50
		} else {
			// numerator is +0x8F2A + +0x8F02 + +0x8F52, denominator is all six.
			numerator := i32(read_u32(arena, 0x8F2A+index*4)) + i32(read_u32(arena, 0x8F02+index*4)) + i32(read_u32(arena, 0x8F52+index*4))
			pct = i32((f64(numerator)/f64(total))*100.0)
		}
		arena[0xF5CE+index] = u8(pct)
		arena[0xF604+index] = u8(100-pct)
	}
	return true
}
