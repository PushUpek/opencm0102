package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
Q :: 0x5000
values: [4]int
bounds: [4]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	bounds[i] = bound
	return values[i]
}

fail :: proc(what: string) {
	fmt.eprintf("selection-tail: %s\n", what)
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

get_u16_at :: proc(at: int) -> u16 {
	return u16(arena[at]) | u16(arena[at+1])<<8
}

reset :: proc(role: u16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 4 {values[i] = 0; bounds[i] = 0}
	put_u32_at(P+0x19E, m.FIXTURE_BASE)
	put_u32_at(Q+0x19E, m.FIXTURE_BASE)
	arena[P+0x27] = 0
	arena[P+0x19] = 0
	arena[P+0x102] = 4
	arena[P+0x103] = 5
	arena[P+0x107] = 1
	arena[P+0x109] = 5
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u16_at(0x22000, role)
	arena[0x8EAF] = 9
	arena[0x8EB0] = 9
	arena[Q+0x103] = 9
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. Non-negative goal-side offset triggers the 0x6B step.
	reset(0)
	arena[0x8EAF] = 2
	values[0] = 5
	values[1] = 1
	out := m.selection_tail(arena, P, 7, 7, rng)
	expect(out.ok && out.state == 0x6B && out.boundary == 0x006F09F0, "case1 step")
	expect(out.x == 4 && out.y == 4 && bounds[0] == 15 && bounds[1] == 3, "case1 draws")
	cases += 1

	// 2. On target, role 1 and +0x10A -> 0x76.
	reset(1)
	arena[P+0x10A] = 1
	out = m.selection_tail(arena, P, 4, 5, rng)
	expect(out.ok && out.state == 0x76 && out.boundary == 0x006F09F0, "case2 role1")
	cases += 1

	// 3. On target, coarse relation true -> 0x76.
	reset(0)
	put_u32_at(0xF58E, m.FIXTURE_BASE+Q)
	out = m.selection_tail(arena, P, 4, 5, rng)
	expect(out.ok && out.state == 0x76, "case3 coarse true")
	cases += 1

	// 4. On target, coarse false with +0x107 -> neighbor boundary 0x6A.
	reset(0)
	arena[Q+0x103] = 1
	put_u32_at(0xF58E, m.FIXTURE_BASE+Q)
	put_u16_at(P+0x35, 10)
	out = m.selection_tail(arena, P, 4, 5, rng)
	expect(out.ok && out.state == 0x6A && out.boundary == 0x006BCE80, "case4 neighbor")
	expect(get_u16_at(P+0x35) == 17, "case4 +0x35")
	cases += 1

	// 5. Off target, draw >= +0x109 -> 0x68 with the target cell.
	reset(0)
	values[0] = 5
	out = m.selection_tail(arena, P, 7, 7, rng)
	expect(out.ok && out.state == 0x68 && out.x == 7 && out.y == 7, "case5 0x68")
	expect(bounds[0] == 10, "case5 bound")
	cases += 1

	// 6. Off target, draw < +0x109 -> neighbor 0x6A.
	reset(0)
	values[0] = 0
	out = m.selection_tail(arena, P, 7, 7, rng)
	expect(out.ok && out.state == 0x6A && out.boundary == 0x006BCE80, "case6 neighbor")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
