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
	fmt.eprintf("selection-target: %s\n", what)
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

reset :: proc(side: u8, role: u16, bits34: bool) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 4 {values[i] = 0}
	put_u32_at(P+0x19E, m.FIXTURE_BASE)
	arena[P+0x27] = side
	arena[P+0x19] = 0
	arena[P+0x102] = 4
	arena[P+0x103] = 5
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u16_at(0x22000, role)
	put_u16_at(0x23000, role)
	put_u32_at(0xF56E, m.FIXTURE_BASE+0x20000)
	put_u32_at(0xF572, m.FIXTURE_BASE+0x21000)
	arena[0x8EA7] = 4
	arena[0x8EA8] = 5
	arena[0x8EAE] = 0
	arena[0x8EB1] = 0
	arena[0x20000+53] = 0x25
	if bits34 {arena[int(side)*0x18E3+0x91E2+0x188B+4] = 0x04}
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. No bit 34: the result comes from tactic_cell_resolve + role_adjust.
	reset(0, 0, false)
	x1, y1, o1 := m.selection_target_cell(arena, P, rng)
	gx, gy, okg := m.tactic_cell_resolve(arena, P)
	expect(okg, "case1 grid")
	count = 0
	adj, oka := m.role_adjust(arena, P, gx, rng)
	expect(o1 && oka && x1 == i8(adj) && y1 == i8(gy), "case1 passthrough")
	cases += 1

	// 2. Side 0, role 0x80|0x10, ball near the left touchline -> (0,11).
	reset(0, 0x0090, true)
	arena[0x8EA7] = 1
	x, y, ok := m.selection_target_cell(arena, P, rng)
	expect(ok && x == 0 && y == 11, "case2 0x80 side0")
	cases += 1

	// 3. Side 0, role 0x800|0x10 -> (8,11).
	reset(0, 0x0810, true)
	arena[0x8EA7] = 1
	x, y, ok = m.selection_target_cell(arena, P, rng)
	expect(ok && x == 8 && y == 11, "case3 0x800 side0")
	cases += 1

	// 4. Side 1, role 0x80|0x10, mx <= 1 -> (8,0).
	reset(1, 0x0090, true)
	arena[0x8EA7] = 1
	x, y, ok = m.selection_target_cell(arena, P, rng)
	expect(ok && x == 8 && y == 0, "case4 0x80 side1")
	cases += 1

	// 5. 00714639/3E: side 1, role 0x800|0x10 -> (0,0).
	reset(1, 0x0810, true)
	arena[0x8EA7] = 1
	x, y, ok = m.selection_target_cell(arena, P, rng)
	expect(ok && x == 0 && y == 0, "case5 0x800 side1")
	cases += 1

	// 6. Role 0x90 with mx 7 does not override.
	reset(0, 0x0090, true)
	arena[0x8EA7] = 7
	x, y, ok = m.selection_target_cell(arena, P, rng)
	expect(ok && !(x == 0 && y == 11), "case6 no override")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
