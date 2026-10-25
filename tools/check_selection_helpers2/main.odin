package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
Q :: 0x5000

fail :: proc(what: string) {
	fmt.eprintf("selection-helpers2: %s\n", what)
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

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(P+0x19E, m.FIXTURE_BASE)
	arena[P+0x27] = 0
	arena[P+0x19] = 0
	arena[P+0x102] = 4
	arena[P+0x103] = 5
	arena[P+0x28] = 0xFF
	put_u32_at(Q+0x19E, m.FIXTURE_BASE)
	arena[Q+0x103] = 7
	arena[Q+0x27] = 1
	arena[0x8EAF] = 2
	arena[0x8EB0] = 8
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Carrier returns 0.
	reset()
	put_u32_at(0xF582, m.FIXTURE_BASE+P)
	v1, o1 := m.goal_side_offset(arena, P)
	expect(o1 && v1 == 0, "case1 carrier")
	cases += 1

	// 2. Side-1 offset uses +0x8EB0 and side-0 uses +0x8EAF.
	reset()
	arena[P+0x27] = 1
	v2, o2 := m.goal_side_offset(arena, P)
	expect(o2 && v2 == 8-5, "case2 side1")
	arena[P+0x27] = 0
	arena[P+0x103] = 7
	v2b, o2b := m.goal_side_offset(arena, P)
	expect(o2b && v2b == 7-2, "case2 side0")
	cases += 1

	// 3. Coarse relation with the max-y pointer (side 1).
	reset()
	put_u32_at(0xF592, m.FIXTURE_BASE+Q)
	arena[P+0x27] = 1
	arena[P+0x103] = 6
	r3, o3 := m.coarse_relation(arena, P)
	expect(o3 && !r3, "case3 below max")
	arena[P+0x103] = 8
	r3b, o3b := m.coarse_relation(arena, P)
	expect(o3b && r3b, "case3 at max")
	cases += 1

	// 4. Side-1 fallback -2 < y.
	reset()
	arena[P+0x27] = 1
	arena[P+0x103] = 0xFF
	r4, o4 := m.coarse_relation(arena, P)
	expect(o4 && r4, "case4 y=-1")
	arena[P+0x103] = 0xFE
	r4b, o4b := m.coarse_relation(arena, P)
	expect(o4b && !r4b, "case4 y=-2")
	cases += 1

	// 5. Coarse relation with the min-y pointer (side 0).
	reset()
	put_u32_at(0xF58E, m.FIXTURE_BASE+Q)
	arena[P+0x103] = 2
	r5, o5 := m.coarse_relation(arena, P)
	expect(o5 && r5, "case5 below min")
	arena[P+0x103] = 8
	r5b, o5b := m.coarse_relation(arena, P)
	expect(o5b && !r5b, "case5 above min")
	cases += 1

	// 6. Side-0 fallback y < 13.
	reset()
	arena[P+0x103] = 12
	r6, o6 := m.coarse_relation(arena, P)
	expect(o6 && r6, "case6 y=12")
	arena[P+0x103] = 13
	r6b, o6b := m.coarse_relation(arena, P)
	expect(o6b && !r6b, "case6 y=13")
	cases += 1

	// 7. Vertical step without the grid stops at the 006F09F0 boundary.
	reset()
	b, x, y, ok2 := m.step_vertical(arena, P, false)
	expect(ok2 && b == 0x006F09F0 && x == 4 && y == 4, "case7 side0 step")
	arena[P+0x27] = 1
	b, x, y, ok2 = m.step_vertical(arena, P, false)
	expect(ok2 && b == 0x006F09F0 && y == 6, "case7 side1 step")
	cases += 1

	// 8. Grid variant moves to match+0x8EAF/0x8EB0 +/-1.
	reset()
	_, _, y, ok2 = m.step_vertical(arena, P, true)
	expect(ok2 && y == 1 && arena[P+0x103] == 1, "case8 side0 grid")
	reset()
	arena[P+0x27] = 1
	_, _, y, ok2 = m.step_vertical(arena, P, true)
	expect(ok2 && y == 9 && arena[P+0x103] == 9, "case8 side1 grid")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
