package match

// 006CD660 — extreme players per side (267 B, no callees).
//
// For side 0 (players at 0x4796) it stores the minimum-y player at
// match+0xF58E and the maximum-y player at match+0xF596; for side 1 (0x6A6E)
// the maximum-y at +0xF592 and the minimum-y at +0xF59A. A player is eligible
// when slot >= 0 and (slot > 10 or the role word at
// match+0x8EBC/+0x8EC0[side][slot] != 1). Fields keep their previous value when
// no eligible player exists (the original only writes on a match); the result
// reports -1 and writes nothing.
//
// Stored fields are FIXTURE_BASE pointers, as in the game.

Extreme_Players :: struct {
	ok: bool,
	min0: int, // offsets, -1 = none
	max0: int,
	max1: int,
	min1: int,
}

@(private)
eligible_extreme :: proc(arena: []u8, player_at: int) -> (bool, bool) {
	if player_at+0x104 > len(arena) {return false, false}
	slot := i8(arena[player_at+0x19])
	if slot < 0 {return false, true}
	if slot > 10 {return true, true}
	side := i8(arena[player_at+0x27])
	if side < 0 || side > 1 {return false, false}
	pointer := read_u32(arena, 0x8EBC+int(side)*4)
	if pointer < FIXTURE_BASE {return false, false}
	table := int(pointer-FIXTURE_BASE)
	at := table+int(slot)*2
	if at < 0 || at+2 > len(arena) {return false, false}
	return read_u16(arena, at) != 1, true
}

extreme_players :: proc(arena: []u8) -> (out: Extreme_Players) {
	if len(arena) < 0x6A6E+20*0x1BE {return {}}
	out.min0, out.max0, out.max1, out.min1 = -1, -1, -1, -1
	min0, max0 := 12, -1
	for index in 0 ..< 20 {
		at := 0x4796+index*0x1BE
		ok, valid := eligible_extreme(arena, at)
		if !valid {return {}}
		if !ok {continue}
		y := int(i8(arena[at+0x103]))
		if y < min0 {min0 = y; out.min0 = at}
		if max0 < y {max0 = y; out.max0 = at}
	}
	max1, min1 := -1, 12
	for index in 0 ..< 20 {
		at := 0x6A6E+index*0x1BE
		ok, valid := eligible_extreme(arena, at)
		if !valid {return {}}
		if !ok {continue}
		y := int(i8(arena[at+0x103]))
		if max1 < y {max1 = y; out.max1 = at}
		if y < min1 {min1 = y; out.min1 = at}
	}
	if out.min0 >= 0 {put_u32(arena, 0xF58E, FIXTURE_BASE+u32(out.min0))}
	if out.max0 >= 0 {put_u32(arena, 0xF596, FIXTURE_BASE+u32(out.max0))}
	if out.max1 >= 0 {put_u32(arena, 0xF592, FIXTURE_BASE+u32(out.max1))}
	if out.min1 >= 0 {put_u32(arena, 0xF59A, FIXTURE_BASE+u32(out.min1))}
	out.ok = true
	return out
}
