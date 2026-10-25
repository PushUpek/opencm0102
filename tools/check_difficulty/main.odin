package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
rng_count: int
rng_values: [8]int
rng_bounds: [8]int

rng :: proc "contextless" (bound: int) -> int {
	i := rng_count
	rng_count += 1
	rng_bounds[i] = bound
	return rng_values[i]
}

fail :: proc(what: string) {
	fmt.eprintf("difficulty: %s\n", what)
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

put_i16_at :: proc(at: int, v: i16) {
	arena[at] = u8(v)
	arena[at+1] = u8(u16(v) >> 8)
}

reset :: proc(accumulator: i16, l4: i8, l3: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	for i in 0 ..< 8 {rng_values[i] = 0; rng_bounds[i] = 0}
	put_u32_at(0xF5B6, m.FIXTURE_BASE+0x6000)
	put_u32_at(0x6000, 7)
	put_u32_at(0x4792, m.FIXTURE_BASE+0x6100)
	put_u32_at(0x6100+0x14, m.FIXTURE_BASE+0x6200)
	put_i16_at(0xF5BA, accumulator)
	arena[0xF601] = u8(l4)
	arena[0xF5CB] = 0
	arena[0xF602] = u8(l3)
	arena[0xF5CC] = 0
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Global comparison blocks.
	reset(0, 0, 0)
	out := m.difficulty_level(arena, rng, false)
	expect(out.ok && !out.applied && rng_count == 0, "case1 global")
	cases += 1

	// 2. Other record value -1 blocks.
	reset(0, 0, 0)
	put_u32_at(0x6000, 0xFFFFFFFF)
	out = m.difficulty_level(arena, rng, true)
	expect(out.ok && !out.applied, "case2 other -1")
	cases += 1

	// 3. Missing scoreboard pointer blocks.
	reset(0, 0, 0)
	put_u32_at(0x4792, 0)
	out = m.difficulty_level(arena, rng, true)
	expect(out.ok && !out.applied, "case3 scoreboard")
	cases += 1

	// 4. Missing +0x14 pointer blocks.
	reset(0, 0, 0)
	put_u32_at(0x6100+0x14, 0)
	out = m.difficulty_level(arena, rng, true)
	expect(out.ok && !out.applied, "case4 +0x14")
	cases += 1

	// 5. Low level: rng(500) raises it to 4.
	reset(0, 0, 0)
	rng_values[0] = 1
	out = m.difficulty_level(arena, rng, true)
	expect(out.ok && out.applied && out.level == 4 && out.other == 7, "case5 rng 500")
	expect(rng_count == 1 && rng_bounds[0] == 500 && out.boundary == 0x0079CE10, "case5 draws")
	cases += 1

	// 6. Level 8 goes through the clamp without draws.
	reset(9000, 2, 5)
	out = m.difficulty_level(arena, rng, true)
	expect(out.ok && out.applied && out.level == 8 && rng_count == 0, "case6 clamp 8")
	cases += 1

	// 7. High level: rng(0x19) non-zero forces 8.
	reset(12000, 3, 0)
	rng_values[0] = 1
	out = m.difficulty_level(arena, rng, true)
	expect(out.ok && out.level == 8 && rng_count == 1 && rng_bounds[0] == 0x19, "case7 high")
	cases += 1

	// 8. High level: rng(0x19) zero clamps to 10.
	reset(12000, 3, 0)
	rng_values[0] = 0
	out = m.difficulty_level(arena, rng, true)
	expect(out.ok && out.level == 10, "case8 clamp 10")
	cases += 1

	// 9. Negative accumulator with rng(500) zero clamps to 1.
	reset(-5000, 0, 0)
	rng_values[0] = 0
	out = m.difficulty_level(arena, rng, true)
	expect(out.ok && out.level == 1, "case9 clamp 1")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
