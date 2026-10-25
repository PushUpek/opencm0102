package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
last_bound: int
draw_value: int
PLAYER :: 0x4796

rng :: proc "contextless" (bound: int) -> int {
	last_bound = bound
	return draw_value
}

fail :: proc(what: string) {
	fmt.eprintf("attempt-roll: %s\n", what)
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

reset :: proc(field: f32, param2_key: i32) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	last_bound = -1
	draw_value = 0
	put_u32_at(PLAYER+0x1A2, transmute(u32)field)
	put_u32_at(PLAYER+0x1A6, u32(param2_key))
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Target 8 when param_2 matches +0x1A6; case 0 bound uses the field.
	reset(10.0, 7)
	success, ok := m.attempt_roll(arena, PLAYER, 1, 7, rng)
	expect(ok && success && last_bound == 10, "case1 target 8")
	cases += 1

	// 2. Target 1 when param_2 is zero; draw 1 fails.
	reset(10.0, 0)
	success, ok = m.attempt_roll(arena, PLAYER, 1, 0, rng)
	expect(ok && success, "case2 draw 0")
	draw_value = 1
	success, ok = m.attempt_roll(arena, PLAYER, 1, 0, rng)
	expect(ok && !success, "case2 draw 1")
	cases += 1

	// 3..6. The four division bounds for value = 100.
	reset(10.0, 0)
	_, ok = m.attempt_roll(arena, PLAYER, 2, 0, rng)
	expect(ok && last_bound == 4000, "case3 400000")
	_, ok = m.attempt_roll(arena, PLAYER, 3, 0, rng)
	expect(ok && last_bound == 20000, "case4 2000000")
	_, ok = m.attempt_roll(arena, PLAYER, 4, 0, rng)
	expect(ok && last_bound == 40000, "case5 4000000")
	_, ok = m.attempt_roll(arena, PLAYER, 5, 0, rng)
	expect(ok && last_bound == 80000, "case6 8000000")
	cases += 1

	// 7. param_1 outside 1..5 returns 0 without a draw.
	reset(10.0, 0)
	last_bound = -1
	success, ok = m.attempt_roll(arena, PLAYER, 0, 0, rng)
	expect(ok && !success && last_bound == -1, "case7 param 0")
	success, ok = m.attempt_roll(arena, PLAYER, 9, 0, rng)
	expect(ok && !success && last_bound == -1, "case7 param 9")
	cases += 1

	// 8. Zero value with a division case is rejected.
	reset(0.0, 0)
	_, ok = m.attempt_roll(arena, PLAYER, 2, 0, rng)
	expect(!ok, "case8 zero value")
	cases += 1

	// 9. Case 0 with field 2.0: value 4, bound 106.
	reset(2.0, 0)
	_, ok = m.attempt_roll(arena, PLAYER, 1, 0, rng)
	expect(ok && last_bound == 106, "case9 bound 106")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
