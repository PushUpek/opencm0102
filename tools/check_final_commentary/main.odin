package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
A :: 0x4796
C :: 0x5000
draws: [4]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(draws) {return draws[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("final-commentary: %s\n", what)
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

reset :: proc(candidate_count: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 4 {draws[i] = 0}
	arena[A+0x2E] = 7
	arena[A+0x27] = 0
	arena[C+0x2E] = 9
	arena[0x1A3] = u8(candidate_count)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Queue depth high enough selects 0x210C and -0x32.
	reset(5)
	draws[0] = 1 // rng(5)
	draws[1] = 0 // rng(3)
	out := m.final_commentary(arena, 0, A, C, 0x20E2, 0x60, 5, rng)
	expect(out.ok && out.queued && out.code == 0x210C && out.param_after == -0x32, "case1 0x210C")
	expect(out.first_2e == -1 && out.second_2e == -1 && out.boundary == 0x006D6F70, "case1 params")
	cases += 1

	// 2. Shallow queue keeps the state code.
	reset(0)
	draws[0] = 1
	draws[1] = 0
	out = m.final_commentary(arena, 0, A, C, 0x20E2, 0x60, 5, rng)
	expect(out.ok && out.queued && out.code == 0x20E2 && out.param_after == 5, "case2 state code")
	expect(out.first_2e == 7 && out.second_2e == 9 && out.side == 0, "case2 bytes")
	cases += 1

	// 3. param_1 < 2 goes straight to the queue.
	reset(5)
	out = m.final_commentary(arena, 0, A, C, 0x2108, 0x5F, 1, rng)
	expect(out.ok && out.queued && out.code == 0x2108, "case3 param 1")
	cases += 1

	// 4. param_1 -2 skips the queue.
	reset(0)
	out = m.final_commentary(arena, 0, A, C, 0x20E2, 0x60, -2, rng)
	expect(out.ok && !out.queued, "case4 no queue")
	cases += 1

	// 5. Missing candidate.
	reset(0)
	bad := m.final_commentary(arena, 0, A, 0, 0x20E2, 0x60, 1, rng)
	expect(!bad.ok, "case5 candidate")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
