package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
distance_table: []f32
rng_count: int
PLAYER :: 0x4796

rng :: proc "contextless" (bound: int) -> int {
	rng_count += 1
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("default-prologue: %s\n", what)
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

player_offset :: proc(side: u8, index: int) -> int {
	return 0x4796+int(side)*0x22D8+index*0x1BE
}

set_player :: proc(side: u8, index: int, x, y: i8, slot: i8, active: bool) {
	at := player_offset(side, index)
	arena[at+0x19] = active ? u8(slot) : 0xFF
	arena[at+0x27] = side
	arena[at+0x102] = u8(x)
	arena[at+0x103] = u8(y)
}

reset :: proc(side: u8, match_side: u8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	for side in u8(0) ..< 2 {
		for index in 0 ..< 20 {arena[player_offset(side, index)+0x19] = 0xFF}
	}
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
	put_u32_at(PLAYER+0x6D, m.FIXTURE_BASE+0x3000)
	arena[PLAYER+0x27] = side
	arena[PLAYER+0x19] = 1
	arena[PLAYER+0x102] = 4
	arena[PLAYER+0x103] = 5
	arena[0x8EA7] = 4
	arena[0x8EA8] = 5
	arena[0x8EAE] = match_side
	put_u32_at(0xF56E, m.FIXTURE_BASE+0x20000)
	put_u32_at(0xF572, m.FIXTURE_BASE+0x21000)
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u16_at(0x22000+2, 1) // role word 1 for slot 1 -> early return in role_adjust
	put_u16_at(0x23000+2, 1)
}

main :: proc() {
	arena = make([]u8, 0x40000)
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	distance_table = make([]f32, 108)
	for i in 0 ..< 108 {
		bits := u32(db[i*4]) | u32(db[i*4+1])<<8 | u32(db[i*4+2])<<16 | u32(db[i*4+3])<<24
		distance_table[i] = transmute(f32)bits
	}
	cases := 0

	// 1. Mode 4, side 0: cell 4, lane 11, no tactic resolution and no RNG.
	reset(0, 1)
	set_player(0, 7, 4, 7, 0, true)
	out, ok := m.default_prologue(arena, PLAYER, 4, distance_table, rng)
	expect(ok && out.cell == 4 && out.lane == 11 && !out.has_distance, "case1 mode4 side0")
	expect(rng_count == 0 && out.count == 1 && out.boundary == 0x00711046, "case1 count/boundary")
	cases += 1

	// 2. Mode 4, side 1: lane 0, the y<lane test fails.
	reset(1, 0)
	set_player(1, 3, 4, 3, 0, true)
	out, ok = m.default_prologue(arena, PLAYER, 4, distance_table, rng)
	expect(ok && out.cell == 4 && out.lane == 0 && !out.has_distance && out.count == 1, "case2 mode4 side1")
	cases += 1

	// 3. Mode 0, side 0: grid cell 2, lane 3, role word 1 keeps the cell.
	reset(0, 1)
	arena[0x20000+269] = 0x32
	out, ok = m.default_prologue(arena, PLAYER, 0, distance_table, rng)
	expect(ok && out.cell == 2 && out.lane == 3, "case3 resolved cell/lane")
	expect(rng_count == 0, "case3 no draws")
	expect(out.has_distance, "case3 distance present")
	expect(out.distance_bits == transmute(u32)distance_table[20], "case3 distance")
	cases += 1

	// 4. Mode 0, side 0: lane not beyond y, no distance recorded.
	reset(0, 1)
	arena[0x8EA8] = 9
	arena[0x20000+((4+(0+2)*9)*12+9)] = 0x9A
	out, ok = m.default_prologue(arena, PLAYER, 0, distance_table, rng)
	expect(ok && out.cell == 10 && out.lane == 9 && !out.has_distance, "case4 no distance")
	cases += 1

	// 5. Mode 0, side 1: player y < lane records the distance.
	reset(1, 0)
	arena[0x21000+((4+(0+2)*9)*12+5)] = 0x9A
	out, ok = m.default_prologue(arena, PLAYER, 0, distance_table, rng)
	expect(ok && out.cell == 10 && out.lane == 9, "case5 side1 cell")
	expect(out.has_distance && out.distance_bits == transmute(u32)distance_table[4*9+6], "case5 distance")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
