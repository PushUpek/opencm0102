package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
OBJ :: 0x5000
values: [4]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(values) {return values[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("selection-payload: %s\n", what)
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

reset :: proc(x, y: i8, slot: i8, flag10a: u8, weight: f32) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 4 {values[i] = 0}
	put_u32_at(P+0x19E, m.FIXTURE_BASE)
	arena[P+0x27] = 0
	arena[P+0x10A] = flag10a
	put_u32_at(P+0x1AA, m.FIXTURE_BASE+OBJ)
	arena[OBJ+0x19] = u8(slot)
	arena[OBJ+0x102] = u8(x)
	arena[OBJ+0x103] = u8(y)
	put_u32_at(OBJ+0xAD, transmute(u32)weight)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Missing payload pointer.
	reset(1, 5, 0, 1, 0.0)
	put_u32_at(P+0x1AA, 0)
	bad1 := m.selection_payload(arena, P, false, rng)
	expect(!bad1.ok, "case1 pointer")
	cases += 1

	// 2. Fatal slot -5.
	reset(1, 5, -5, 1, 0.0)
	bad := m.selection_payload(arena, P, false, rng)
	expect(bad.fatal && !bad.ok, "case2 fatal")
	cases += 1

	// 3. +0x10A zero returns to the tail.
	reset(1, 5, 0, 0, 0.0)
	out := m.selection_payload(arena, P, false, rng)
	expect(out.ok && out.continue_tail && out.state == 0x105 && out.boundary == 0, "case3 tail")
	cases += 1

	// 4. Own third short-circuits without a draw.
	reset(1, 1, 0, 1, 0.0)
	out = m.selection_payload(arena, P, false, rng)
	expect(out.ok && !out.continue_tail && out.boundary == 0x006F09F0 && count == 0, "case4 own third")
	expect(out.x == 1 && out.y == 1, "case4 cell")
	cases += 1

	// 5. Bit 4 short-circuits.
	reset(1, 5, 0, 1, 0.0)
	out = m.selection_payload(arena, P, true, rng)
	expect(out.ok && out.boundary == 0x006F09F0 && count == 0, "case5 bit4")
	cases += 1

	// 6. The weight draw suppresses the adjustment.
	reset(1, 5, 0, 1, 10.0)
	values[0] = 5
	out = m.selection_payload(arena, P, false, rng)
	expect(out.ok && out.x == 1 && out.y == 5 && count == 1, "case6 weight")
	cases += 1

	// 7. Beyond the weight the cell steps in both axes.
	reset(1, 5, 0, 1, 0.0)
	values[0] = 5
	out = m.selection_payload(arena, P, false, rng)
	expect(out.ok && out.x == 2 && out.y == 4, "case7 adjust")
	cases += 1

	// 8. tx >= 6 steps down.
	reset(7, 5, 0, 1, 0.0)
	values[0] = 5
	out = m.selection_payload(arena, P, false, rng)
	expect(out.ok && out.x == 6 && out.y == 4, "case8 tx down")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
