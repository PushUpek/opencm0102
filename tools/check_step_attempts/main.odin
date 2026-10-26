package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
A :: 0x4796
C :: 0x5000
values: [8]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(values) {return values[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("step-attempts: %s\n", what)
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

reset :: proc(field: f32, same: bool) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 8 {values[i] = 0}
	put_u32_at(A+0x1A2, transmute(u32)field)
	arena[A+0x19] = 0
	arena[A+0x27] = 0
	arena[C+0x19] = 0
	arena[C+0x27] = 0
	if same {put_u32_at(A+0x1A6, m.FIXTURE_BASE+C)}
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Matching candidate and a zero draw win attempt 4.
	reset(10.0, true)
	values[0] = 0
	a, ok := m.step_attempts(arena, A, C, rng)
	expect(ok && a == 4, "case1 attempt 4")
	cases += 1

	// 2. A different candidate needs the second roll for attempt 3.
	reset(10.0, false)
	values[0] = 5
	values[1] = 0
	a, ok = m.step_attempts(arena, A, C, rng)
	expect(ok && a == 3, "case2 attempt 3")
	cases += 1

	// 3. Attempt 2 after two failures.
	reset(10.0, false)
	values[0] = 5
	values[1] = 5
	values[2] = 0
	a, ok = m.step_attempts(arena, A, C, rng)
	expect(ok && a == 2, "case3 attempt 2")
	cases += 1

	// 4. All three fail.
	reset(10.0, false)
	values[0] = 5
	values[1] = 5
	values[2] = 5
	a, ok = m.step_attempts(arena, A, C, rng)
	expect(ok && a == 0, "case4 none")
	cases += 1

	// 5. A zero field makes the roll invalid.
	reset(0.0, true)
	_, ok = m.step_attempts(arena, A, C, rng)
	expect(!ok, "case5 invalid")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
