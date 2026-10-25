package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
rng_count: int
rng_bounds: [16]int
rng_values: [16]int

rng :: proc "contextless" (bound: int) -> int {
	i := rng_count
	rng_count += 1
	rng_bounds[i] = bound
	return rng_values[i]
}

fail :: proc(what: string) {
	fmt.eprintf("role: %s\n", what)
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

reset :: proc(side: u8, slot: i8, role: u16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	for i in 0 ..< 16 {rng_bounds[i] = 0; rng_values[i] = 0}
	rng_count = 0
	player := 0x4796
	put_u32_at(player+0x19E, m.FIXTURE_BASE)
	put_u32_at(player+0x6D, m.FIXTURE_BASE+0x3000)
	arena[player+0x27] = side
	arena[player+0x19] = u8(slot)
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x2000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x2100)
	put_u16_at(0x2000+int(slot)*2, role)
	put_u16_at(0x2100+int(slot)*2, role)
}

run :: proc(param: u8) -> (i32, bool) {
	return m.role_adjust(arena, 0x4796, param, rng)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Role bit 0 returns the parameter without any draw.
	reset(0, 1, 1)
	v, ok := run(5)
	expect(ok && v == 5 && rng_count == 0, "case1 role bit 0")
	cases += 1

	// 2. Clarity roll wins: rng(0x15) <= clarity*2.
	reset(0, 1, 0)
	arena[0x4796+0x10A] = 1
	rng_values[0] = 2
	v, ok = run(4)
	expect(ok && v == 4 && rng_count == 1 && rng_bounds[0] == 0x15, "case2 clarity")
	cases += 1

	// 3. No boosts: combined = 2*param, no final boost, divided by three.
	reset(0, 1, 0)
	rng_values[0] = 10
	rng_values[1] = 5
	rng_values[2] = 5
	rng_values[3] = 5
	v, ok = run(3)
	expect(ok && v == 3, "case3 base division")
	expect(rng_count == 4 && rng_bounds[1] == 0x29 && rng_bounds[2] == 0x29 && rng_bounds[3] == 0x29, "case3 draws")
	cases += 1

	// 4. role bit 0x80 skips the first boost; 0x19 boost adds four.
	reset(0, 1, 0x80)
	arena[0x4796+0x10A] = 0
	arena[0x3000+0x19] = 10
	rng_values[0] = 10
	rng_values[1] = 7
	rng_values[2] = 3
	rng_values[3] = 3
	v, ok = run(2)
	// combined = 2 + 4 = 6, final = 2, total 8 -> 2
	expect(ok && v == 2 && rng_count == 4, "case4 role 0x80")
	expect(rng_bounds[1] == 10 && rng_bounds[2] == 0x29, "case4 bound")
	cases += 1

	// 5. role bit 0x100 skips the 0x19 branch; final boost replaces the parameter.
	reset(0, 1, 0x100)
	arena[0x3000+0x17] = 10
	rng_values[0] = 10
	rng_values[1] = 7
	rng_values[2] = 3
	v, ok = run(2)
	// combined = 4, final = 7, total 11 -> 3
	expect(ok && v == 3, "case5 final boost")
	cases += 1

	// 6. Side 1 uses the wrapped 0xFA + 7 byte (1).
	reset(1, 1, 0x100)
	arena[0x3000+0x17] = 10
	rng_values[0] = 10
	rng_values[1] = 7
	rng_values[2] = 3
	v, ok = run(2)
	// combined = 4, final = 1, total 5 -> 1
	expect(ok && v == 1, "case6 side 1")
	cases += 1

	// 7. Signed division after the byte sum.
	reset(0, 1, 0x80)
	arena[0x3000+0x19] = 10
	rng_values[0] = 10
	rng_values[1] = 7
	rng_values[2] = 3
	rng_values[3] = 10
	v, ok = run(96)
	// combined = 96+4 = 100, final = 96, total 196 -> i8 -60 -> -20
	expect(ok && v == -20, "case7 signed division")
	cases += 1

	// 8. Missing club pointer fails only when a boost branch needs it.
	reset(0, 1, 0)
	put_u32_at(0x4796+0x6D, 0)
	rng_values[0] = 10
	v, ok = run(2)
	expect(!ok, "case8 club required")
	cases += 1

	// 9. Role slots outside 0..10 read as zero.
	reset(0, 11, 0xFFFF)
	arena[0x4796+0x10A] = 0
	rng_values[0] = 10
	rng_values[1] = 5
	rng_values[2] = 5
	rng_values[3] = 5
	v, ok = run(3)
	expect(ok && v == 3, "case9 slot range")
	cases += 1

	// 10. role bit 0x200 skips the 0x19 branch without needing the club for it.
	reset(0, 1, 0x200)
	arena[0x3000+0x17] = 0
	rng_values[0] = 10
	rng_values[1] = 5
	rng_values[2] = 5
	v, ok = run(3)
	expect(ok && v == 3, "case10 role 0x200")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
