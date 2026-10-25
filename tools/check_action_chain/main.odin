package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
angle_table: []i16
rng_count: int
rng_values: [16]int
PLAYER :: 0x4796
match_obj_at :: proc() -> int {return 0}

rng :: proc "contextless" (bound: int) -> int {
	i := rng_count
	rng_count += 1
	return rng_values[i]
}

fail :: proc(what: string) {
	fmt.eprintf("action-chain: %s\n", what)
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

get_u32_at :: proc(at: int) -> u32 {
	return u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
}

put_u16_at :: proc(at: int, v: u16) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
}

reset :: proc(state: u8, x, y: u8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	for i in 0 ..< 16 {rng_values[i] = 0}
	for side in u8(0) ..< 2 {
		for index in 0 ..< 20 {
			at := 0x4796+int(side)*0x22D8+index*0x1BE
			arena[at+0x19] = 0xFF
			arena[at+0x27] = side
			put_u32_at(at+0x19E, m.FIXTURE_BASE)
		}
	}
	arena[0x8EB2] = state
	arena[0x8EA7] = x
	arena[0x8EA8] = y
	arena[0x8EAE] = 0
}

main :: proc() {
	arena = make([]u8, 0x28000)
	angle_table = make([]i16, 407)
	for i in 0 ..< 407 {angle_table[i] = i16(i)}
	cases := 0

	// 1. Possession -> action result (release + boundary) -> follow-up no-op.
	reset(0, 4, 5)
	arena[PLAYER+0x19] = 0
	put_u32_at(0xF582, m.FIXTURE_BASE+PLAYER)
	out, ok := m.action_result(arena, {x = 4, y = 5, spread = 0, target = 0}, angle_table, rng)
	expect(ok && out.boundary == 0x006CD490, "case1 action result")
	expect(get_u32_at(0xF582) == 0, "case1 possession released")
	follow := m.action_follow(arena, 0)
	expect(follow.ok && follow.code == 0 && follow.state == 0 && follow.side == -1, "case1 follow no-op")
	expect(arena[0x8EAE] == 0xFF, "case1 side cleared")
	cases += 1

	// 2. Ball to y = -1 -> follow-up sets state 4 / side 0 / 0x1F77.
	reset(0, 4, 0xFF)
	out, ok = m.action_result(arena, {x = 4, y = 0xFF, spread = 0, target = 0}, angle_table, rng)
	expect(ok && out.boundary == 0x006CD490 && out.y == 0xFF, "case2 action result")
	follow = m.action_follow(arena, 1)
	expect(follow.ok && follow.code == 1 && follow.state == 4 && follow.side == 0, "case2 follow state 4")
	expect(follow.commentary == 0x1F77 && follow.commentary_arg == 0, "case2 commentary")
	cases += 1

	// 3. Non-zero state: action result stops early, follow-up reports state 1.
	reset(5, 4, 5)
	_, ok = m.action_result(arena, {x = 4, y = 5, spread = 0, target = 0}, angle_table, rng)
	expect(ok, "case3 action result ok")
	follow = m.action_follow(arena, 0)
	expect(follow.ok && follow.code == 1 && follow.state == 5, "case3 state gate")
	cases += 1

	// 4. x outside -> action result forces x = 9, follow-up sets state 2.
	reset(0, 7, 5)
	rng_values[0] = 1 // rng(4) in the forced branch
	out, ok = m.action_result(arena, {x = 7, y = 5, spread = 0, target = 0}, angle_table, rng)
	expect(ok && out.x == 9 && out.boundary == 0x006CD490, "case4 forced x")
	follow = m.action_follow(arena, 0)
	expect(follow.ok && follow.code == 1 && follow.state == 2 && follow.side == 1, "case4 follow state 2")
	expect(follow.commentary == 0x1F76 && follow.commentary_arg == 1, "case4 commentary")
	cases += 1

	// 5. Secondary role word table (006C38F0).
	reset(0, 4, 5)
	put_u32_at(0x8EC4, m.FIXTURE_BASE+0x24000)
	arena[PLAYER+0x19] = 3
	put_u16_at(0x24000+6, 0xBEEF)
	value := m.role_query_secondary(arena, 0, PLAYER)
	expect(value == 0xBEEF, "case5 secondary role word")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
