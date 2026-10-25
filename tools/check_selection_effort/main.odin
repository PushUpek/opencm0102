package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796

fail :: proc(what: string) {
	fmt.eprintf("selection-effort: %s\n", what)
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

put_u16_at :: proc(at: int, v: u16) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
}

reset :: proc(role: u16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(P+0x19E, m.FIXTURE_BASE)
	arena[P+0x27] = 0
	arena[P+0x19] = 0
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u16_at(0x22000, role)
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. effort 0x10 without the 0x200 bit.
	reset(0)
	e, p, o := m.selection_effort(arena, P)
	expect(o && e == 0x10 && p == 0, "case1 effort 0x10")
	cases += 1

	// 2. 0x200 alone gives 0.
	reset(0x0200)
	e, _, o = m.selection_effort(arena, P)
	expect(o && e == 0, "case2 effort 0")
	cases += 1

	// 3. 0x200|8 -> 0x12, 0x200|4 -> 0x14, 0x200|8|4 -> 0x12.
	reset(0x0208)
	e, _, o = m.selection_effort(arena, P)
	expect(o && e == 0x12, "case3 0x12")
	reset(0x0204)
	e, _, o = m.selection_effort(arena, P)
	expect(o && e == 0x14, "case4 0x14")
	reset(0x020C)
	e, _, o = m.selection_effort(arena, P)
	expect(o && e == 0x12, "case5 both")
	cases += 1

	// 4. Gate: bit 0x800000 in the tactic bits selects C7.
	reset(0)
	arena[0xAA6D+2] = 0x80
	_, p, o = m.selection_effort(arena, P)
	expect(o && p == 1, "case6 tactic bit")
	cases += 1

	// 5. Gate: 0x9766 bit 0x1000 uses match+side+6.
	reset(0)
	put_u32_at(0x9766, 0x1000)
	_, p, o = m.selection_effort(arena, P)
	expect(o && p == 0, "case7 side byte 0")
	arena[6] = 1
	_, p, o = m.selection_effort(arena, P)
	expect(o && p == 1, "case8 side byte 1")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
