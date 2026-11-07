package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
table: []f32

rng_count: int
rng_bounds: [32]int
rng_values: [32]int

rng :: proc "contextless" (bound: int) -> int {
	i := rng_count
	rng_count += 1
	if i < len(rng_bounds) {rng_bounds[i] = bound}
	return rng_values[i]
}

fail :: proc(what: string) {
	fmt.eprintf("player-lookup: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

zero :: proc(b: []u8) {
	for i in 0 ..< len(b) {b[i] = 0}
}

put_u32_at :: proc(at: int, v: u32) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
	arena[at+2] = u8(v >> 16)
	arena[at+3] = u8(v >> 24)
}

put_i16 :: proc(at: int, v: i16) {
	arena[at] = u8(v)
	arena[at+1] = u8(u16(v) >> 8)
}

get_i16 :: proc(at: int) -> i16 {
	return transmute(i16)(u16(arena[at]) | u16(arena[at+1]) << 8)
}

set_player :: proc(side: u8, index: int, x, y, value: i8, active: bool) {
	at := m.player_at(side, index)
	arena[at+0x19] = active ? 1 : 0xFF
	arena[at+0x27] = side
	arena[at+0x102] = transmute(u8)x
	arena[at+0x103] = transmute(u8)y
	arena[at+0x107] = transmute(u8)value
}

reset :: proc(boundary0, boundary1: i8) {
	zero(arena)
	arena[m.LOOKUP_BOUNDARY0] = transmute(u8)boundary0
	arena[m.LOOKUP_BOUNDARY1] = transmute(u8)boundary1
	put_i16(m.LOOKUP_ACC, 1000)
	put_u32_at(m.LOOKUP_SELF, 0x1000)
	rng_count = 0
	for i in 0 ..< 32 {rng_bounds[i] = 0; rng_values[i] = 0}
	for side in u8(0) ..< 2 {
		for index in 0 ..< m.LOOKUP_COUNT {
			set_player(side, index, 0, 0, 0, false)
		}
	}
}

run :: proc(side: u8, cell, lane: i8, exclude: u32 = 0, other_present := false, other_byte: i8 = 0) -> m.Player_Lookup_Result {
	return m.player_lookup(arena, table[:], {side = side, cell = cell, lane = lane, exclude = exclude, other_present = other_present, other_byte = other_byte}, rng)
}

main :: proc() {
	raw, err := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if err != nil || len(raw) != 108*4 {os.exit(2)}
	table = make([]f32, 108)
	for i in 0 ..< 108 {
		at := i*4
		bits := u32(raw[at]) | u32(raw[at+1])<<8 | u32(raw[at+2])<<16 | u32(raw[at+3])<<24
		table[i] = transmute(f32)bits
	}
	arena = make([]u8, 0xF600)
	cases := 0

	// 1. side 0, y == boundary: rng(3) != 0 and value < rng(0x12) -> +15.
	reset(8, 3)
	set_player(0, 2, 4, 8, 2, true)
	rng_values[0] = 1
	rng_values[1] = 50
	r := run(0, 5, 9)
	expect(r.ok && r.found, "case1 found")
	expect(r.player == u32(m.player_at(0, 2)), "case1 offset")
	expect(r.accumulator == 1015, "case1 accumulator")
	expect(rng_count == 2 && rng_bounds[0] == 3 && rng_bounds[1] == 0x12, "case1 draws")
	cases += 1

	// 2. side 0, y == boundary - 2: rng(6v+500) == 0 -> -25.
	reset(8, 3)
	set_player(0, 0, 4, 6, 2, true)
	rng_values[0] = 0
	r = run(0, 5, 9)
	expect(r.ok && r.found, "case2 found")
	expect(rng_count == 1 && rng_bounds[0] == 512, "case2 bound")
	expect(r.accumulator == 975, "case2 accumulator")
	cases += 1

	// 3. side 0, y == boundary - 1: rng(v^3+25) == 0 -> -15.
	reset(8, 3)
	set_player(0, 0, 4, 7, 3, true)
	rng_values[0] = 0
	r = run(0, 5, 9)
	expect(r.ok && r.found, "case3 found")
	expect(rng_count == 1 && rng_bounds[0] == 52, "case3 bound")
	expect(r.accumulator == 985, "case3 accumulator")
	cases += 1

	// 4. side 0, y > boundary: value < rng(100), no accumulator change.
	reset(8, 3)
	set_player(0, 1, 4, 9, 2, true)
	rng_values[0] = 3
	r = run(0, 5, 9)
	expect(r.ok && r.found, "case4 found")
	expect(rng_count == 1 && rng_bounds[0] == 100, "case4 draw")
	expect(r.accumulator == 1000, "case4 accumulator")
	cases += 1

	// 5. side 0, y == boundary, value not below the second draw: no hit.
	reset(8, 3)
	set_player(0, 0, 4, 8, 50, true)
	rng_values[0] = 1
	rng_values[1] = 10
	r = run(0, 5, 9)
	expect(r.ok && !r.found, "case5 no hit")
	expect(r.accumulator == 1000, "case5 accumulator")
	cases += 1

	// 6. Guard: lane must be greater than cell for side 0.
	reset(8, 3)
	set_player(0, 0, 4, 8, 2, true)
	r = run(0, 5, 5)
	expect(r.ok && !r.found && rng_count == 0, "case6 lane <= cell")
	cases += 1

	// 7. Guard: lane must reach the side-0 boundary.
	reset(8, 3)
	set_player(0, 0, 4, 8, 2, true)
	r = run(0, 5, 7)
	expect(r.ok && !r.found && rng_count == 0, "case7 lane < boundary")
	cases += 1

	// 8. Exclude path with no active player ahead: 006CB700 returns 0.
	reset(8, 3)
	set_player(0, 9, 4, 10, 0, false)
	r = run(0, 5, 9, u32(m.player_at(0, 9)))
	expect(r.ok && !r.found && r.ahead == 0 && rng_count == 0, "case8 zero ahead")
	cases += 1

	// 9. Outside record random failure: rng(other+0x19) == 0 -> -75.
	reset(8, 3)
	set_player(0, 0, 4, 9, 2, true)
	rng_values[0] = 0
	r = run(0, 5, 9, 0, true, 1)
	expect(r.ok && !r.found, "case9 no hit")
	expect(rng_count == 1 && rng_bounds[0] == 26, "case9 bound")
	expect(r.accumulator == 925, "case9 accumulator")
	cases += 1

	// 10. Gate: pending commentary of a side-0 player blocks the lookup.
	reset(8, 3)
	set_player(0, 0, 4, 9, 2, true)
	arena[m.LOOKUP_PENDING_FLAG] = 8
	pending := u32(m.player_at(0, 3))
	put_u32_at(m.LOOKUP_PENDING, pending)
	set_player(0, 3, 4, 5, 0, false)
	r = run(0, 5, 9)
	expect(r.ok && r.gate_blocked && !r.found && rng_count == 0, "case10 gate blocked")
	cases += 1

	// 11. Gate: pending side 1 with a side-1 possessor blocks too.
	reset(8, 3)
	set_player(0, 0, 4, 9, 2, true)
	arena[m.LOOKUP_PENDING_FLAG] = 8
	pending = u32(m.player_at(1, 0))
	put_u32_at(m.LOOKUP_PENDING, pending)
	set_player(1, 0, 4, 5, 0, false)
	poss := u32(m.FIXTURE_BASE)+u32(m.player_at(1, 1))
	put_u32_at(m.LOOKUP_POSSESSION, poss)
	set_player(1, 1, 4, 5, 0, false)
	r = run(0, 5, 9)
	expect(r.ok && r.gate_blocked && !r.found, "case11 gate possession side")
	cases += 1

	// 12. Gate mismatch clears the slot and allows the lookup.
	reset(8, 3)
	set_player(0, 0, 4, 8, 2, true)
	set_player(0, 8, 4, 10, 0, false)
	arena[m.LOOKUP_PENDING_FLAG] = 8
	pending = u32(m.player_at(1, 0))
	put_u32_at(m.LOOKUP_PENDING, pending)
	arena[m.LOOKUP_PENDING_Y] = 3
	arena[m.LOOKUP_BALL_Y] = 6
	set_player(1, 0, 4, 5, 0, false)
	poss = u32(m.FIXTURE_BASE)+u32(m.player_at(0, 8))
	put_u32_at(m.LOOKUP_POSSESSION, poss)
	rng_values[0] = 1
	rng_values[1] = 50
	r = run(0, 5, 9)
	expect(r.ok && !r.gate_blocked, "case12 gate allowed")
	expect(arena[m.LOOKUP_PENDING_FLAG] == 0, "case12 flag cleared")
	expect(arena[m.LOOKUP_PENDING] == 0, "case12 pointer cleared")
	expect(r.found, "case12 lookup runs")
	cases += 1

	// 13. 006BABBF jumps to the blocked return when possession is null.
	reset(8, 3)
	set_player(0, 0, 4, 8, 2, true)
	arena[m.LOOKUP_PENDING_FLAG] = 8
	pending = u32(m.player_at(1, 0))
	put_u32_at(m.LOOKUP_PENDING, pending)
	set_player(1, 0, 4, 5, 0, false)
	rng_values[0] = 1
	rng_values[1] = 50
	r = run(0, 5, 9)
	expect(r.ok && r.gate_blocked && !r.found && rng_count == 0, "case13 gate without possession")
	cases += 1

	// 14. side 1, y == boundary + 2: -15.
	reset(8, 3)
	set_player(1, 0, 4, 5, 2, true)
	rng_values[0] = 0
	r = run(1, 7, 2)
	expect(r.ok && r.found && rng_bounds[0] == 512, "case14 bound")
	expect(r.accumulator == 985, "case14 accumulator")
	cases += 1

	// 15. side 1, y == boundary + 1: -15.
	reset(8, 3)
	set_player(1, 0, 4, 4, 3, true)
	rng_values[0] = 0
	r = run(1, 7, 2)
	expect(r.ok && r.found && rng_bounds[0] == 52, "case15 bound")
	expect(r.accumulator == 985, "case15 accumulator")
	cases += 1

	// 16. side 1, y == boundary: +15.
	reset(8, 3)
	set_player(1, 0, 4, 3, 2, true)
	rng_values[0] = 1
	rng_values[1] = 50
	r = run(1, 7, 2)
	expect(r.ok && r.found && r.accumulator == 1015, "case16 accumulator")
	cases += 1

	// 17. side 1, y < boundary: no accumulator change.
	reset(8, 3)
	set_player(1, 0, 4, 2, 2, true)
	rng_values[0] = 3
	r = run(1, 7, 2)
	expect(r.ok && r.found && r.accumulator == 1000, "case17 accumulator")
	cases += 1

	// 18. Exclude branch passes the box predicate and the distance roll.
	reset(8, 3)
	set_player(0, 0, 4, 8, 2, true)
	set_player(0, 9, 4, 10, 0, false)
	rng_values[0] = 0
	rng_values[1] = 1
	rng_values[2] = 50
	r = run(0, 5, 9, u32(m.player_at(0, 9)))
	expect(r.ok && r.found, "case18 found")
	expect(r.ahead == 1, "case18 ahead preserved")
	expect(rng_count == 3 && rng_bounds[0] == 4, "case18 draws")
	expect(rng_bounds[1] == 3 && rng_bounds[2] == 0x12, "case18 candidate draws")
	cases += 1

	// 19. Exclude branch rejects a player outside the target box.
	reset(8, 3)
	set_player(0, 0, 4, 8, 2, true)
	set_player(0, 9, 4, 5, 0, false)
	r = run(0, 5, 9, u32(m.player_at(0, 9)))
	expect(r.ok && !r.found && rng_count == 0, "case19 predicate")
	cases += 1

	// 20. Exclude branch rejects a candidate above rng(4)+1.
	reset(8, 3)
	set_player(0, 0, 0, 8, 2, true)
	set_player(0, 9, 2, 10, 0, false)
	rng_values[0] = 0
	r = run(0, 5, 9, u32(m.player_at(0, 9)))
	expect(r.ok && !r.found && rng_count == 1, "case20 distance")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
