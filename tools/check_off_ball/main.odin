package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
distance_table: []f32
rng_count: int
rng_values: [12]int
rng_bounds: [12]int
PLAYER :: 0x4796
CAND :: 0x5000

rng :: proc "contextless" (bound: int) -> int {
	i := rng_count
	rng_count += 1
	rng_bounds[i] = bound
	return rng_values[i]
}

fail :: proc(what: string) {
	fmt.eprintf("off-ball: %s\n", what)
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

put_f32_at :: proc(at: int, v: f32) {
	put_u32_at(at, transmute(u32)v)
}

reset :: proc(side: u8, match_side: u8, weight: f32, candidates: int) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	for i in 0 ..< 12 {rng_values[i] = 0; rng_bounds[i] = 0}
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
	arena[PLAYER+0x27] = side
	arena[PLAYER+0x102] = 4
	arena[PLAYER+0x103] = 5
	arena[PLAYER+0x2B] = 0
	arena[PLAYER+0x104] = 1
	arena[PLAYER+0x107] = 1
	arena[PLAYER+0x10D] = 0
	put_f32_at(PLAYER+0x4D, weight)
	arena[0x8EAE] = match_side
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x2000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x2100)
	arena[PLAYER+0x101] = u8(candidates)
	if candidates > 0 {
		put_u32_at(PLAYER+0x1AE, m.FIXTURE_BASE+CAND)
		arena[CAND+0x19] = 0
		arena[CAND+0x27] = side
		arena[CAND+0x102] = 3
		arena[CAND+0x103] = 5
		arena[CAND+0x2B] = 0
		arena[CAND+0x108] = 1
		put_u32_at(CAND+0x19E, m.FIXTURE_BASE)
	}
}

main :: proc() {
	arena = make([]u8, 0x10000)
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	distance_table = make([]f32, 108)
	for i in 0 ..< 108 {
		bits := u32(db[i*4]) | u32(db[i*4+1])<<8 | u32(db[i*4+2])<<16 | u32(db[i*4+3])<<24
		distance_table[i] = transmute(f32)bits
	}
	cases := 0

	// 1. Block 1 with a candidate.
	reset(0, 0, 0.0, 1)
	rng_values[0] = 5
	rng_values[1] = 3
	rng_values[2] = 0
	out := m.off_ball(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x00714D40 && out.candidate == CAND, "case1 block1")
	expect(out.state_written && arena[PLAYER+0x198] == 0x67 && rng_bounds[0] == 0x41, "case1 state")
	cases += 1

	// 2. Carrier: blocks 1-5 skip, no candidates -> dispatcher boundary.
	reset(0, 0, 0.0, 0)
	put_u32_at(0xF582, m.FIXTURE_BASE+PLAYER)
	out = m.off_ball(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x007109F0 && out.candidate == -1, "case2 dispatcher")
	cases += 1

	// 3. Block 5 direct path (side == match side).
	reset(1, 1, 1000.0, 0)
	rng_values[0] = 0
	rng_values[1] = 0
	out = m.off_ball(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x00713FC0, "case3 direct")
	cases += 1

	// 4. Block 5 fallback path (side 0, match side 1, gate draw non-zero).
	reset(0, 1, 1000.0, 0)
	rng_values[0] = 0
	rng_values[1] = 0
	rng_values[2] = 1
	out = m.off_ball(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x00714D40 && out.candidate == -1, "case4 fallback")
	cases += 1

	// 5. Block 2 gate opens and calls a candidate.
	reset(0, 1, 1000.0, 1)
	rng_values[0] = 0
	rng_values[1] = 0
	rng_values[2] = 0 // rng(0x14)
	rng_values[3] = 0 // rng(900)
	rng_values[4] = 0 // rng(5)
	out = m.off_ball(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x00714D40 && out.candidate == CAND, "case5 block2")
	expect(arena[PLAYER+0x198] == 0x67 && arena[PLAYER+0x2B] == 1, "case5 effects")
	expect(rng_bounds[2] == 0x14 && rng_bounds[3] == 900 && rng_bounds[4] == 5, "case5 draws")
	cases += 1

	// 6. Block 3 deep-cell path.
	reset(0, 0, 1000.0, 1)
	arena[0x1AB] = 5
	rng_values[0] = 0
	rng_values[1] = 0
	rng_values[2] = 10 // rng(0xC)
	rng_values[3] = 5 // rng(10)
	rng_values[4] = 0 // rng(900)
	rng_values[5] = 0 // rng(5)
	out = m.off_ball(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0x00714D40 && out.candidate == CAND, "case6 block3")
	expect(rng_bounds[2] == 0x0C && rng_bounds[3] == 10, "case6 draws")
	cases += 1

	// 7. Block 4 busy path with no eligible draw.
	reset(0, 0, 1000.0, 1)
	arena[PLAYER+0x2B] = 1
	arena[PLAYER+0x104] = 100
	arena[PLAYER+0x107] = 100
	rng_values[0] = 0
	rng_values[1] = 0
	rng_values[2] = 900
	out = m.off_ball(arena, PLAYER, distance_table, rng)
	expect(out.ok && out.boundary == 0 && out.candidate == -1, "case7 block4 miss")
	expect(arena[PLAYER+0x198] == 0x67, "case7 state")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
