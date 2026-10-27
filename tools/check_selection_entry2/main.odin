package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
distance_table: []f32
PLAYER :: 0x4796
rng_count: int
rng_value: int

rng :: proc "contextless" (bound: int) -> int {
	rng_count += 1
	return rng_value
}

fail :: proc(what: string) {
	fmt.eprintf("selection-entry2: %s\n", what)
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

get_u16_at :: proc(at: int) -> u16 {
	return u16(arena[at]) | u16(arena[at+1])<<8
}

reset :: proc(match_side: i8, second_angle: i8, x, y: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	rng_value = 0
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
	arena[PLAYER+0x27] = 0
	arena[PLAYER+0x19] = 0
	arena[PLAYER+0x102] = u8(x)
	arena[PLAYER+0x103] = u8(y)
	arena[PLAYER+0x107] = 1
	arena[PLAYER+0x28] = 0xFF
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u32_at(0xF56E, m.FIXTURE_BASE+0x20000)
	put_u32_at(0xF572, m.FIXTURE_BASE+0x21000)
	arena[0x8EAE] = u8(match_side)
	arena[0x8EA9] = u8(second_angle)
	arena[0x8EA7] = u8(x)
	arena[0x8EA8] = u8(y)
}

main :: proc() {
	arena = make([]u8, 0x28000)
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	distance_table = make([]f32, 108)
	for i in 0 ..< 108 {
		bits := u32(db[i*4]) | u32(db[i*4+1])<<8 | u32(db[i*4+2])<<16 | u32(db[i*4+3])<<24
		distance_table[i] = transmute(f32)bits
	}
	cases := 0

	// 1. Offside path.
	reset(0, -1, 4, 5)
	arena[0x20000+0x9F] = 0x43
	out := m.selection_entry_2(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.offside && out.boundary == 0, "case1 offside")
	expect(get_u16_at(PLAYER+0x198) == 0x68 && arena[PLAYER+0x102] == 3 && arena[PLAYER+0x103] == 4, "case1 move")
	cases += 1

	// 2. -1 match side with last action equal to the player.
	reset(-1, 0, 4, 5)
	put_u32_at(0xF57A, m.FIXTURE_BASE+PLAYER)
	out = m.selection_entry_2(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x006F09F0 && rng_count == 1, "case2 angle")
	expect(get_u16_at(PLAYER+0x198) == 0xFFFF && out.direction_action == 0x100, "case2 state after call is deferred")
	cases += 1

	// 3. Gate open by side/y.
	reset(0, 0, 4, 5)
	out = m.selection_entry_2(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x007143A7 && rng_count == 1, "case3 threshold prevents neighbor")
	cases += 1

	// 4. Gate closed: side 0, y 9, central x.
	reset(0, 0, 4, 9)
	out = m.selection_entry_2(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x007143A7, "case4 continue")
	cases += 1

	// 5. Gate open through the distance branch: x 1 and the ball in the same cell.
	reset(0, 0, 1, 9)
	out = m.selection_entry_2(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x007143A7, "case5 threshold prevents neighbor")
	cases += 1

	// 6. Bit 4 is reported.
	reset(0, 0, 4, 5)
	arena[0x91E2+0x5B4] = 4
	out = m.selection_entry_2(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.bit4 && out.boundary == 0x007143A7, "case6 bit4")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
