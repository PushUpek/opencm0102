package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
PARAM :: 0x4796
CAND :: 0x6A6E
PLAYER :: 0x4796

fail :: proc(what: string) {
	fmt.eprintf("find-role-player: %s\n", what)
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

reset :: proc(bits: u8, gate_bit: bool, flag106: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	for side in u8(0) ..< 2 {
		for index in 0 ..< 20 {
			at := 0x4796+int(side)*0x22D8+index*0x1BE
			arena[at+0x19] = 0xFF
			arena[at+0x27] = side
			put_u32_at(at+0x19E, m.FIXTURE_BASE)
		}
	}
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
	arena[PLAYER+0x27] = 0
	arena[PLAYER+0x19] = 1
	arena[PLAYER+0x106] = u8(flag106)
	arena[0x91E2+0x5B4+1] = bits
	put_u32_at(0x91E2+0x5BF+4, 2)
	put_u32_at(CAND+0x69, m.FIXTURE_BASE+0x8000+2*0x6E)
	arena[CAND+0x19] = 0
	arena[CAND+0x27] = 1
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u32_at(0x8EC4, m.FIXTURE_BASE+0x24000)
	put_u32_at(0x8EC8, m.FIXTURE_BASE+0x25000)
	if gate_bit {arena[0xAA5D+0x18E3+3] = 0x10}
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. Bit 2 clear.
	reset(0, false, 1)
	c1, f1, o1 := m.find_role_player(arena, PARAM, m.FIXTURE_BASE+0x8000)
	expect(o1 && !f1 && c1 == 0, "case1 bit 2")
	cases += 1

	// 2. Bit 2 set, matching registry pointer, no bit 4.
	reset(4, false, 1)
	c2, f2, o2 := m.find_role_player(arena, PARAM, m.FIXTURE_BASE+0x8000)
	expect(o2 && f2 && c2 == CAND, "case2 found")
	cases += 1

	// 3. Bit 4 gate with the 0x10000000 side bit and +0x106 != 0 -> rejected.
	reset(4|0x10, true, 1)
	c3, f3, o3 := m.find_role_player(arena, PARAM, m.FIXTURE_BASE+0x8000)
	expect(o3 && !f3 && c3 == 0, "case3 gate")
	cases += 1

	// 4. Bit 4 with a clear gate and equal role words -> found.
	reset(4|0x10, false, 1)
	put_u16_at(0x23000, 0x0005)
	put_u16_at(0x25000, 0x0005)
	c4, f4, o4 := m.find_role_player(arena, PARAM, m.FIXTURE_BASE+0x8000)
	expect(o4 && f4 && c4 == CAND, "case4 equal roles")
	cases += 1

	// 5. Bit 4 with differing role words and no 0x40 -> rejected.
	reset(4|0x10, false, 1)
	put_u16_at(0x23000, 0x0005)
	put_u16_at(0x25000, 0x0007)
	c5, f5, o5 := m.find_role_player(arena, PARAM, m.FIXTURE_BASE+0x8000)
	expect(o5 && !f5 && c5 == 0, "case5 role mismatch")
	cases += 1

	// 6. Negative registry index gives target 0 and no match.
	reset(4, false, 0)
	put_u32_at(0x91E2+0x5BF+4, 0xFFFFFFFF)
	c6, f6, o6 := m.find_role_player(arena, PARAM, m.FIXTURE_BASE+0x8000)
	expect(o6 && !f6 && c6 == 0, "case6 negative index")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
