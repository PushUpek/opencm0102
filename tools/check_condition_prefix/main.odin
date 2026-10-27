package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
CLUB :: 0x5000
count: int
values: [4]int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(values) {return values[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("condition-prefix: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

close :: proc(a, b: f32) -> bool {
	d := a-b
	if d < 0 {d = -d}
	return d < 0.0001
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

get_u16_at :: proc(at: int) -> u16 {
	return u16(arena[at]) | u16(arena[at+1])<<8
}

get_f32_at :: proc(at: int) -> f32 {
	bits := u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
	return transmute(f32)bits
}

reset :: proc(energy: f32, condition: i16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 4 {values[i] = 0}
	put_u32_at(P+0x19E, m.FIXTURE_BASE)
	put_u32_at(P+0x69, m.FIXTURE_BASE+CLUB)
	put_u32_at(P+0x6D, m.FIXTURE_BASE+0x6000)
	arena[0x6000+0x5D] = 251 // distinct club: the floor must read staff+0x5D
	arena[CLUB+0x5D] = 10
	put_u32_at(P+0x1A2, transmute(u32)energy)
	put_u16_at(P+0x35, u16(condition))
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Busy decay.
	reset(50.0, 100)
	arena[P+0x2B] = 5
	ok, b := m.condition_prefix(arena, P, rng)
	expect(ok && b == 0x006F4C62 && arena[P+0x2B] == 4, "case1 busy 5")
	arena[P+0x2B] = 0xFF
	_, _ = m.condition_prefix(arena, P, rng)
	expect(arena[P+0x2B] == 0, "case1 busy -1")
	cases += 1

	// 2. Energy decay above the club floor.
	reset(50.0, 100)
	_, _ = m.condition_prefix(arena, P, rng)
	expect(close(get_f32_at(P+0x1A2), 42.5), "case2 decay")
	cases += 1

	// 3. Energy floor at 30.
	reset(10.0, 100)
	_, _ = m.condition_prefix(arena, P, rng)
	expect(close(get_f32_at(P+0x1A2), 30.0), "case3 floor")
	cases += 1

	// 4. Energy cap at 100.
	reset(200.0, 100)
	_, _ = m.condition_prefix(arena, P, rng)
	expect(close(get_f32_at(P+0x1A2), 100.0), "case4 cap")
	cases += 1

	// 5. Hidden ftol block: (10000-8250)*0.96+8250.
	reset(50.0, 10000)
	values[0] = 100
	_, _ = m.condition_prefix(arena, P, rng)
	expect(get_u16_at(P+0x35) == 9930, "case5 ftol")
	cases += 1

	// 6. Condition floors and the +5 ratio bonus.
	reset(50.0, 100)
	arena[P+1] = 60
	arena[P+3] = 1
	arena[P+2] = 1
	_, _ = m.condition_prefix(arena, P, rng)
	expect(get_u16_at(P+0x35) == 7105, "case6 floors")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
