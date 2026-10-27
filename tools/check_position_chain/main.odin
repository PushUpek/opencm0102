package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
distance_table: []f32
P :: 0x4796
values: [8]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(values) {return values[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("position-chain: %s\n", what)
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

reset :: proc(match_side: i8, second: i8, ball_x, ball_y: i8, player_y: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 8 {values[i] = 0}
	for index in 0 ..< 40 {
		s := index/20
		at := 0x4796+s*0x22D8+(index%20)*0x1BE
		arena[at+0x19] = 0xFF
	}
	put_u32_at(P+0x19E, m.FIXTURE_BASE)
	arena[P+0x27] = 0
	arena[P+0x19] = 0
	arena[P+0x102] = 4
	arena[P+0x103] = u8(player_y)
	arena[P+0x107] = 1
	arena[P+0x28] = 0xFF
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u32_at(0xF56E, m.FIXTURE_BASE+0x20000)
	put_u32_at(0xF572, m.FIXTURE_BASE+0x21000)
	arena[0x8EA7] = u8(ball_x)
	arena[0x8EA8] = u8(ball_y)
	arena[0x8EAE] = u8(match_side)
	arena[0x8EA9] = u8(second)
	arena[0x8EAF] = 9
	arena[0x8EB0] = 9
	// tactic cell for ball (4,9), slot 0: (4)*12+9 = 57
	arena[0x20000+57] = 0x44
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

	// 1. Nonzero linked count and a zero draw reach the real threshold gate.
	reset(0, 0, 4, 5, 5)
	arena[P+0x101] = 1
	out := m.position_chain(arena, P, distance_table, rng)
	expect(out.ok && out.stage == 1 && out.boundary == 0x006BCE80, "case1 neighbor")
	cases += 1

	// 2. Gate closed -> full chain to the decision tail.
	reset(0, 0, 4, 9, 9)
	arena[0x8EAF] = 10
	out = m.position_chain(arena, P, distance_table, rng)
	expect(out.ok && out.stage == 5, "case2 stage5")
	expect(out.state == 0x68 && out.boundary == 0x006F09F0, "case2 tail 0x68")
	cases += 1

	// 3. Offside entry path returns at stage 1 without a boundary.
	reset(0, -1, 4, 9, 9)
	out = m.position_chain(arena, P, distance_table, rng)
	expect(out.ok && out.stage == 1 && out.offside && out.boundary == 0, "case3 offside")
	cases += 1

	// 4. Payload with +0x10A set returns its own boundary at stage 5.
	reset(0, 0, 4, 9, 9)
	arena[0x8EAF] = 10
	put_u32_at(P+0x1AA, m.FIXTURE_BASE+0x5000)
	arena[0x5000+0x19] = 0
	arena[0x5000+0x102] = 1
	arena[0x5000+0x103] = 1
	arena[P+0x10A] = 1
	out = m.position_chain(arena, P, distance_table, rng)
	expect(out.ok && out.payload && out.stage == 5 && out.boundary == 0x006F09F0, "case4 payload")
	expect(out.state == 0x105 && out.x == 1 && out.y == 1, "case4 cell")
	cases += 1

	// 5. Payload with +0x10A zero continues to the tail.
	reset(0, 0, 4, 9, 9)
	arena[0x8EAF] = 10
	put_u32_at(P+0x1AA, m.FIXTURE_BASE+0x5000)
	arena[0x5000+0x19] = 0
	arena[0x5000+0x102] = 1
	arena[0x5000+0x103] = 1
	out = m.position_chain(arena, P, distance_table, rng)
	expect(out.ok && out.payload && out.state == 0x68, "case5 payload tail")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
