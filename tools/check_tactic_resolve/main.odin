package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
PLAYER :: 0x4796

fail :: proc(what: string) {
	fmt.eprintf("tactic-resolve: %s\n", what)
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

put_f64_bits :: proc(at: int, v: u64) {
	for i in 0 ..< 8 {arena[at+i] = u8(v >> u32(i*8))}
}

reset :: proc(side: u8, slot: i8, match_side: u8, flags: u32) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
	put_u32_at(PLAYER+0x6D, m.FIXTURE_BASE+0x3000)
	arena[PLAYER+0x27] = side
	arena[PLAYER+0x19] = u8(slot)
	arena[PLAYER+0x102] = 3
	arena[PLAYER+0x103] = 7
	arena[0x8EA7] = 4
	arena[0x8EA8] = 5
	arena[0x8EAE] = match_side
	put_u32_at(0xF56E, m.FIXTURE_BASE+0x20000)
	put_u32_at(0xF572, m.FIXTURE_BASE+0x21000)
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	// role tables default 0
	put_u16_at(0x22000+int(slot)*2, 0)
	put_u16_at(0x23000+int(slot)*2, 0)
	put_u32_at(0x9766+int(side)*m.TACTIC_FLAGS_STRIDE, flags)
}

set_role :: proc(side: u8, slot: i8, role: u16) {
	base := 0x22000+int(side)*0x1000
	put_u16_at(base+int(slot)*2, role)
}

set_bits :: proc(side: u8, slot: i8, bits: u64) {
	base := 0x91E2+int(side)*m.TACTIC_FLAGS_STRIDE+0x188B
	put_f64_bits(base+int(slot)*8, bits)
}

set_grid :: proc(side: u8, index: int, value: u8) {
	base := 0x20000+int(side)*0x1000
	arena[base+index] = value
}

main :: proc() {
	arena = make([]u8, 0x40000)
	cases := 0

	// 1. cvar9 = 0, no flags: raw nibbles, x may exceed 8.
	reset(0, 2, 1, 0)
	set_grid(0, (4+(0+4)*9)*12+5, 0x3A)
	x, y, ok := m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && x == 10 && y == 3, "case1 raw nibbles")
	cases += 1

	// 2. Loose ball (match side 0xFF) in the box: cvar9 = 1 changes the index.
	reset(0, 2, 0xFF, 0)
	arena[0x8EA7] = 4
	arena[0x8EA8] = 10
	arena[0x8EA9] = 0
	set_grid(0, (4+(1+4)*9)*12+10, 0x21)
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && x == 1 && y == 2, "case2 cvar9 zone")
	cases += 1

	// 3. Role word 1 returns the grid cell without the flag pass.
	reset(0, 2, 1, 0)
	set_role(0, 2, 1)
	set_grid(0, (4+(0+4)*9)*12+5, 0xFF)
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && x == 15 && y == 15, "case3 role early return")
	cases += 1

	// 4. flags 0x1000 with match+side+6 == 0: side 0 lowers y by one and clamps x.
	reset(0, 2, 1, 0x1000)
	set_grid(0, (4+(0+4)*9)*12+5, 0x1A) // x=10, y=1
	arena[6] = 0
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && y == 0 && x == 8, "case4 0x1000")
	cases += 1

	// 5. flags 0x8000 with cvar9 == 0: side 0 lowers y by one.
	reset(0, 2, 1, 0x8000)
	set_grid(0, (4+(0+4)*9)*12+5, 0x24) // y=2
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && y == 1, "case5 0x8000")
	cases += 1

	// 6. flags 0x10000 with cvar9 != 0: side 0 raises y by one.
	reset(0, 2, 0xFF, 0x10000)
	arena[0x8EA7] = 4
	arena[0x8EA8] = 10
	arena[0x8EA9] = 0
	set_grid(0, (4+(1+4)*9)*12+10, 0x12) // y=1
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && y == 2, "case6 0x10000")
	cases += 1

	// 7. flags 0x4000 with cvar9 == 0: ball-relative clamp for side 0.
	reset(0, 2, 1, 0x4000)
	arena[0x8EA8] = 5
	set_grid(0, (4+(0+4)*9)*12+5, 0x5A) // x=10, y=5
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && y == 2, "case7 0x4000")
	cases += 1

	// 8. +0x8EB1 >= 1: filter 00716310 substitutes the player's own cell.
	reset(0, 2, 1, 0)
	arena[0x8EB1] = 1
	set_bits(0, 2, 0x80000)
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && x == 3 && y == 7, "case8 filter substitute")
	cases += 1

	// 9. +0x8EB1 >= 1 without a filter match: grid read then clamps.
	reset(0, 2, 1, 0)
	arena[0x8EB1] = 1
	set_grid(0, (4+(0+4)*9)*12+5, 0xFF)
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && x == 8 && y == 11, "case9 clamps")
	cases += 1

	// 10. +0x8EB1 >= 1 with cvar9 == 1 uses filter 00716270 (bit 0x20000).
	reset(0, 2, 0xFF, 0)
	arena[0x8EA7] = 4
	arena[0x8EA8] = 10
	arena[0x8EA9] = 0
	arena[0x8EB1] = 1
	set_bits(0, 2, 0x20000)
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && x == 3 && y == 7, "case10 filter first")
	cases += 1

	// 11. +0x8EB1 >= 1, role 1: filter 00716310 returns 0 and the grid is used.
	reset(0, 2, 1, 0)
	arena[0x8EB1] = 1
	set_role(0, 2, 1)
	set_bits(0, 2, 0x80000)
	set_grid(0, (4+(0+4)*9)*12+5, 0x21)
	x, y, ok = m.tactic_cell_resolve(arena, PLAYER)
	expect(ok && x == 1 && y == 2, "case11 role suppresses filter")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
