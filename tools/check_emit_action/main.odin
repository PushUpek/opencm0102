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
	fmt.eprintf("emit-action: %s\n", what)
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

reset :: proc(same: bool, queue_depth: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 8 {draws[i] = 0}
	put_u32_at(A+0x1A2, transmute(u32)f32(10.0))
	arena[A+0x19] = 0
	arena[A+0x2E] = 7
	put_u32_at(C+0x19E, m.FIXTURE_BASE)
	put_u32_at(C+0x6D, m.FIXTURE_BASE+CLUB)
	arena[CLUB+0x5D] = 10
	put_u32_at(C+0x1A2, transmute(u32)f32(50.0))
	arena[C+0x2E] = 9
	arena[0x1A3] = u8(queue_depth)
	if same {put_u32_at(A+0x1A6, m.FIXTURE_BASE+C)}
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Attempt 2 path queues the state with the injected delta/flag.
	reset(false, 0)
	draws[0] = 5
	draws[1] = 5
	draws[2] = 0
	draws[3] = 1
	out := m.emit_action(arena, 0, A, C, 0, 1, true, 3, 0x31, rng)
	expect(out.ok && out.attempt == 2 && out.commentary == 0x20E2, "case1 attempt")
	expect(out.queued && out.entry_index == 0 && arena[0x1A3] == 1, "case1 queue")
	expect(get_u32_at(0xB1) == m.FIXTURE_BASE+A && arena[0xB9] == 3 && arena[0xBA] == 0x60, "case1 entry")
	cases += 1

	// 2. No attempt emits nothing.
	reset(false, 0)
	draws[0] = 5
	draws[1] = 5
	draws[2] = 5
	out = m.emit_action(arena, 0, A, C, 0, 1, true, 3, 0x31, rng)
	expect(out.ok && out.attempt == 0 && !out.queued && arena[0x1A3] == 0, "case2 none")
	cases += 1

	// 3. Attempt 4 with a deep queue selects 0x210C.
	reset(true, 5)
	draws[0] = 0
	draws[1] = 1
	draws[2] = 0
	out = m.emit_action(arena, 0, A, C, 0, 5, true, 4, 0x32, rng)
	expect(out.ok && out.attempt == 4 && out.commentary == 0x210C && out.param_after == -0x32, "case3 commentary")
	expect(out.queued && out.entry_index == 5 && arena[0xB9+5*0xB] == 4, "case3 queue")
	cases += 1

	// 4. A failed 006CFC60 prevents the entry.
	reset(false, 0)
	draws[0] = 5
	draws[1] = 5
	draws[2] = 0
	draws[3] = 1
	out = m.emit_action(arena, 0, A, C, 0, 1, false, 3, 0x31, rng)
	expect(out.ok && !out.queued && arena[0x1A3] == 0, "case4 no queue")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
