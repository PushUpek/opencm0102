package match

// 006D4A20 — difficulty level from the two team-stat sums and the +0xF5BA
// accumulator (322 B). The gate needs a live +0xF5B6 record whose first int is
// not -1, a scoreboard object at +0x4792 with a +0x14 pointer, and the global
// comparison at 005C6710 to pass (injected as global_allows).
//
// The final 0079CE10(global, &value) call with value = other_first is the
// explicit boundary; the port reports the level and the argument.

DIFFICULTY_STORE :: 0x0079CE10

Difficulty_Result :: struct {
	ok: bool,
	applied: bool,
	level: i8,
	other: i32,
	boundary: u32,
}

difficulty_level :: proc(arena: []u8, rng: proc "contextless" (int) -> int, global_allows: bool) -> (out: Difficulty_Result) {
	if len(arena) < 0xF603 {return {}}
	out.ok = true
	other_pointer := read_u32(arena, 0xF5B6)
	if other_pointer < FIXTURE_BASE {return out}
	other_at := int(other_pointer-FIXTURE_BASE)
	if other_at+4 > len(arena) {return out}
	other_first := i32(read_u32(arena, other_at))
	if other_first == -1 {return out}
	score_pointer := read_u32(arena, 0x4792)
	if score_pointer < FIXTURE_BASE {return out}
	score_at := int(score_pointer-FIXTURE_BASE)
	if score_at+0x18 > len(arena) {return out}
	if read_u32(arena, score_at+0x14) < FIXTURE_BASE {return out}
	if !global_allows {return out}

	l4 := i8(u8(i32(i8(arena[0xF601]))+i32(i8(arena[0xF5CB]))))
	l3 := i8(u8(i32(i8(arena[0xF602]))+i32(i8(arena[0xF5CC]))))
	level := i8(i32(transmute(i16)read_u16(arena, 0xF5BA))/1000)

	if l4 < 3 {
		if l4 < 2 {
			if l4 == 0 {level = i8(i32(level)+1)}
		} else {
			level = i8(i32(level)-1)
		}
	} else {
		level = i8(i32(level)-2)
	}
	if l3 < 6 {
		if l3 < 3 {level = i8(i32(level)+1)}
	} else {
		level = i8(i32(level)-1)
	}

	clamp := proc(level: i8) -> i8 {
		if i32(level) < 1 {return 1}
		if i32(level) > 10 {return 10}
		return level
	}
	if i32(level) < 4 {
		if rng(500) != 0 {
			level = 4
		} else {
			level = clamp(level)
		}
	} else if i32(level) < 9 {
		level = clamp(level)
	} else if rng(0x19) == 0 {
		level = clamp(level)
	} else {
		level = 8
	}

	out.applied = true
	out.level = level
	out.other = other_first
	out.boundary = DIFFICULTY_STORE
	return out
}
