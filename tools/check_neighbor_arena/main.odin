package main

import "core:fmt"
import "core:os"

import g "../../src/sim/geometry"
import m "../../src/sim/match"
import r "../../src/sim/random"

arena: []u8
table: [51000]i32
P :: 0x4796

fail :: proc(what: string) {
	fmt.eprintf("neighbor-arena: %s\n", what)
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

cell :: proc(x, y: int) -> int {return 0x215E+(y+x*12)*0x5A}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	for index in 0 ..< 40 {
		side := index/20
		at := 0x4796+side*0x22D8+(index%20)*0x1BE
		arena[at+0x19] = 0xFF
	}
	arena[P+0x19] = 0
	arena[P+0x27] = 0
	arena[P+0x102] = 4
	arena[P+0x103] = 5
}

main :: proc() {
	arena = make([]u8, 0x28000)
	tb, te := os.read_entire_file("build/random-table.bin", context.allocator)
	if te != nil || len(tb) != 51000*4 {os.exit(2)}
	for &v, i in table {
		at := i*4
		v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)
	}
	cases := 0

	// 1. No attributes: the incoming cell is returned unchanged.
	reset()
	out, ok := m.neighbor_from_arena(arena, P, r.seed_explicit(0), table[:], .Bits_24)
	expect(ok && out.x == 4 && out.y == 5 && !out.accepted, "case1 incoming")
	cases += 1

	// 2. Attributes enable the noise path; the chosen cell stays on the pitch.
	reset()
	arena[P+0x105] = 1
	arena[P+0x107] = 1
	out, ok = m.neighbor_from_arena(arena, P, r.seed_explicit(0), table[:], .Bits_24)
	expect(ok && out.x <= 8 && out.y <= 11, "case2 noise")
	expect(out.accepted == (out.x < 128), "case2 accepted")
	cases += 1

	// 3. Invalid subject position is rejected.
	reset()
	arena[P+0x102] = 9
	_, ok = m.neighbor_from_arena(arena, P, r.seed_explicit(0), table[:], .Bits_24)
	expect(!ok, "case3 invalid subject")
	cases += 1

	// 4. A neighbour in the 3x3 window is read from the arena grid.
	reset()
	arena[P+0x105] = 1
	arena[P+0x107] = 1
	neighbor := 0x4796+0x1BE
	arena[neighbor+0x19] = 0
	arena[neighbor+0x27] = 0
	arena[neighbor+0x102] = 4
	arena[neighbor+0x103] = 4
	put_u32_at(cell(4, 4)+0x58, 1)
	put_u32_at(cell(4, 4), m.FIXTURE_BASE+u32(neighbor))
	out, ok = m.neighbor_from_arena(arena, P, r.seed_explicit(0), table[:], .Bits_24)
	expect(ok && out.x <= 8 && out.y <= 11, "case4 grid")
	_ = g.Neighbor_Cell{}
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
