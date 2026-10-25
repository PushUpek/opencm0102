package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
PLAYER :: 0x4796
rng_value: int
rng_count: int

rng :: proc "contextless" (bound: int) -> int {
	rng_count += 1
	if bound != 0x14 {return 0}
	return rng_value
}

fail :: proc(what: string) {
	fmt.eprintf("selection-entry: %s\n", what)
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

reset :: proc(match_side: i8, second_angle: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	rng_value = 0
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
	arena[PLAYER+0x27] = 0
	arena[PLAYER+0x19] = 0
	arena[PLAYER+0x102] = 4
	arena[PLAYER+0x103] = 5
	arena[PLAYER+0x107] = 1
	arena[PLAYER+0x28] = 0xFF
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u32_at(0xF56E, m.FIXTURE_BASE+0x20000)
	put_u32_at(0xF572, m.FIXTURE_BASE+0x21000)
	arena[0x8EAE] = u8(match_side)
	arena[0x8EA9] = u8(second_angle)
	arena[0x8EA7] = 6
	arena[0x8EA8] = 7
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. Offside path: grid cell 0x43 == (3,4), grid move and state 0x68.
	reset(0, -1)
	arena[0x20000+0x9F] = 0x43
	out := m.selection_entry(arena, PLAYER, rng)
	expect(out.ok && out.offside && out.boundary == 0, "case1 offside path")
	expect(get_u16_at(PLAYER+0x198) == 0x0068, "case1 state")
	expect(arena[PLAYER+0x102] == 3 && arena[PLAYER+0x103] == 4, "case1 move")
	cases += 1

	// 2. -1 match side, last action is this player, rng+0x107 != 0.
	reset(-1, 0)
	put_u32_at(0xF57A, m.FIXTURE_BASE+PLAYER)
	rng_value = 0
	out = m.selection_entry(arena, PLAYER, rng)
	expect(out.ok && out.boundary == 0x006F09F0 && rng_count == 1, "case2 last action")
	expect(get_u16_at(PLAYER+0x198) == 0x0100 && out.x == 6 && out.y == 7, "case2 state")
	cases += 1

	// 3. -1 match side, no last action, offside flag true, +0x1C5 zero.
	reset(-1, 0)
	put_u32_at(0xF586, m.FIXTURE_BASE+PLAYER)
	out = m.selection_entry(arena, PLAYER, rng)
	expect(out.ok && out.boundary == 0x006F09F0 && get_u16_at(PLAYER+0x198) == 0x0100, "case3 offside branch")
	cases += 1

	// 4. Other match side with +0x8EA9 != -1: boundary, state 0xFFFF, no bit 4.
	reset(0, 5)
	out = m.selection_entry(arena, PLAYER, rng)
	expect(out.ok && out.boundary == 0x006F09F0 && !out.bit4, "case4 main path")
	expect(get_u16_at(PLAYER+0x198) == 0xFFFF, "case4 state")
	cases += 1

	// 5. Bit 4 of the tactic byte is reported.
	reset(0, 5)
	arena[0x91E2+0x5B4] = 4
	out = m.selection_entry(arena, PLAYER, rng)
	expect(out.ok && out.bit4 && out.boundary == 0x006F09F0, "case5 bit4")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
