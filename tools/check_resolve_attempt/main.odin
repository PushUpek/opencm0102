package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
A :: 0x4796
C :: 0x5000
CLUB :: 0x5200
draws: [8]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(draws) {return draws[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("resolve-attempt: %s\n", what)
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

reset :: proc(same: bool) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 8 {draws[i] = 0}
	put_u32_at(A+0x1A2, transmute(u32)f32(10.0))
	arena[A+0x19] = 0
	arena[C+0x19] = 0
	put_u32_at(C+0x19E, m.FIXTURE_BASE)
	put_u32_at(C+0x6D, m.FIXTURE_BASE+CLUB)
	arena[CLUB+0x5D] = 10
	put_u32_at(C+0x1A2, transmute(u32)f32(50.0))
	if same {put_u32_at(A+0x1A6, m.FIXTURE_BASE+C)}
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Attempt 4.
	reset(true)
	draws[0] = 0
	out := m.resolve_cell_attempt(arena, A, C, 0, rng)
	expect(out.ok && out.attempt == 4 && out.commentary == 0x20E3 && out.state == 0x0031, "case1 codes")
	expect(out.side_factor == 2.25 && out.boundary == 0x006BB950, "case1 factor")
	cases += 1

	// 2. Attempt 3 with draw 5 and the 0x2108 state.
	reset(false)
	draws[0] = 5
	draws[1] = 0
	draws[2] = 5
	out = m.resolve_cell_attempt(arena, A, C, 0, rng)
	expect(out.ok && out.attempt == 3 && out.commentary == 0x2108 && out.state == 0x0061, "case2 codes")
	expect(out.side_factor == 2.5, "case2 factor")
	cases += 1

	// 3. Attempt 2 with the non-zero effect draw.
	reset(false)
	draws[0] = 5
	draws[1] = 5
	draws[2] = 0
	draws[3] = 1
	out = m.resolve_cell_attempt(arena, A, C, 0, rng)
	expect(out.ok && out.attempt == 2 && out.commentary == 0x20E2 && out.state == 0x0060, "case3 codes")
	expect(out.side_factor == 1.15, "case3 factor")
	cases += 1

	// 4. All attempts fail.
	reset(false)
	draws[0] = 5
	draws[1] = 5
	draws[2] = 5
	out = m.resolve_cell_attempt(arena, A, C, 0, rng)
	expect(out.ok && out.attempt == 0 && out.commentary == 0, "case4 none")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
