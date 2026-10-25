package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
PLAYER :: 0x4796
rng_count: int
rng_bound: int
rng_value: int

rng :: proc "contextless" (bound: int) -> int {
	rng_count += 1
	rng_bound = bound
	return rng_value
}

fail :: proc(what: string) {
	fmt.eprintf("loop-helpers: %s\n", what)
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

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	rng_bound = 0
	rng_value = 0
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. 00714D00 side 1: y > 5.
	reset()
	arena[PLAYER+0x27] = 1
	arena[0x8EA8] = 6
	v, ok := m.player_last_third(arena, PLAYER)
	expect(ok && v, "case1 side1 y6")
	arena[0x8EA8] = 5
	v, ok = m.player_last_third(arena, PLAYER)
	expect(ok && !v, "case1 side1 y5")
	cases += 1

	// 2. 00714D00 side 0: y < 6.
	reset()
	arena[PLAYER+0x27] = 0
	arena[0x8EA8] = 5
	v, ok = m.player_last_third(arena, PLAYER)
	expect(ok && v, "case2 side0 y5")
	arena[0x8EA8] = 6
	v, ok = m.player_last_third(arena, PLAYER)
	expect(ok && !v, "case2 side0 y6")
	cases += 1

	// 3. Invalid match pointer.
	reset()
	put_u32_at(PLAYER+0x19E, 0x10)
	_, ok = m.player_last_third(arena, PLAYER)
	expect(!ok, "case3 bad pointer")
	cases += 1

	// 4. 006BBA10 clears the slot.
	reset()
	arena[0x475A] = 9
	put_u32_at(0x4761, 0x1234)
	arena[0x475C] = 3
	m.clear_commentary_slot(arena)
	expect(arena[0x475A] == 0 && arena[0x475C] == 0xFF && arena[0x4761] == 0 && arena[0x475E] == 0xFF, "case4 clear slot")
	cases += 1

	// 5. Grid pressure side 0, weight 6 cell.
	reset()
	arena[0x21B7] = 10
	v2, flag, grid_ok := m.grid_pressure(arena, 0, rng)
	expect(grid_ok && v2 == 60 && flag, "case5 grid 60")
	expect(arena[6] == 1 && rng_bound == 15, "case5 flag/draw")
	cases += 1

	// 6. Grid pressure side 0, weight 1 cell: 30 < 1 is false.
	reset()
	arena[0x2379] = 1
	v2, flag, grid_ok = m.grid_pressure(arena, 0, rng)
	expect(grid_ok && v2 == 1 && !flag, "case6 grid 1")
	expect(arena[6] == 0, "case6 flag stays 0")
	cases += 1

	// 7. Grid pressure side 1, weight 6 cell.
	reset()
	arena[0x2594] = 10
	v2, flag, grid_ok = m.grid_pressure(arena, 1, rng)
	expect(grid_ok && v2 == 60 && flag, "case7 side1 grid")
	expect(arena[7] == 1, "case7 flag byte")
	cases += 1

	// 8. Negative signed byte.
	reset()
	arena[0x2379] = 0xFF
	v2, flag, grid_ok = m.grid_pressure(arena, 0, rng)
	expect(grid_ok && v2 == -1 && !flag, "case8 negative")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
