package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
values: [4]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(values) {return values[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("selection-y: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

put_u32_at :: proc(at: int, v: u32) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
	arena[at+2] = u8(v >> 16)
	arena[at+3] = u8(v >> 24)
}

reset :: proc(side: u8, py: i8, my: i8, flag107: u8, flag109: u8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 4 {values[i] = 0}
	for index in 0 ..< 40 {
		s := index/20
		at := 0x4796+s*0x22D8+(index%20)*0x1BE
		arena[at+0x19] = 0xFF
	}
	put_u32_at(P+0x19E, m.FIXTURE_BASE)
	arena[P+0x27] = side
	arena[P+0x103] = u8(py)
	arena[P+0x107] = flag107
	arena[P+0x109] = flag109
	arena[0x8EA8] = u8(my)
	arena[0x8EAF] = 2
	arena[0x8EB0] = 2
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. C7 with +0x107 above the draw jumps to the adjustment.
	reset(0, 5, 10, 5, 0)
	values[0] = 0
	out := m.selection_y_adjust(arena, P, 5, 5, 0x10, 1, rng)
	expect(out.ok && out.adjusted, "case1 adjusted")
	expect(out.x == 4 && out.y == 2, "case1 x/y")
	cases += 1

	// 2. E2 side 0 with count_ahead below rng(3)+1.
	reset(0, 9, 10, 1, 1)
	values[0] = 0
	out = m.selection_y_adjust(arena, P, 6, 3, 0x10, 0, rng)
	expect(out.ok && out.adjusted && out.x == 5 && out.y == 2, "case2 E2")
	cases += 1

	// 3. E2 side 0 without +0x109: no adjustment, lane step only.
	reset(0, 9, 10, 1, 0)
	out = m.selection_y_adjust(arena, P, 5, 9, 0x10, 0, rng)
	expect(out.ok && !out.adjusted && out.y == 2, "case3 no adjust")
	cases += 1

	// 4. E2 side 0 with match_y <= player_y: no adjustment.
	reset(0, 5, 3, 1, 0)
	out = m.selection_y_adjust(arena, P, 5, 5, 0x10, 0, rng)
	expect(out.ok && !out.adjusted && out.y == 2, "case4 low")
	cases += 1

	// 5. Side 1 E2 excludes the carrier ahead of the player.
	reset(1, 2, 1, 1, 1)
	carrier := P+0x22D8
	arena[carrier+0x19] = 0
	arena[carrier+0x103] = 1
	put_u32_at(0xF582, m.FIXTURE_BASE+u32(carrier))
	expect(m.count_ahead(arena, 1, 2) == 1, "case5 ordinary count includes carrier")
	values[0] = 0
	out = m.selection_y_adjust(arena, P, 5, 2, 0x10, 0, rng)
	expect(out.ok && out.adjusted && out.x == 4 && out.y == 2, "case5 side1")
	cases += 1

	// 6. +0x107 zero skips the lane step.
	reset(0, 9, 10, 0, 0)
	out = m.selection_y_adjust(arena, P, 5, 9, 0x10, 0, rng)
	expect(out.ok && !out.adjusted && out.y == 9, "case6 no lane")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
