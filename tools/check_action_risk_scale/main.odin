package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
CLUB :: 0x5000

fail :: proc(what: string) {
	fmt.eprintf("action-risk-scale: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

close :: proc(a, b: f32) -> bool {
	d := f32(a-b)
	if d < 0 {d = -d}
	return d < 0.0001
}

put_u32_at :: proc(at: int, v: u32) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
	arena[at+2] = u8(v >> 16)
	arena[at+3] = u8(v >> 24)
}

reset :: proc(energy: f32, attr: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(P+0x4D, transmute(u32)energy)
	put_u32_at(P+0x6D, m.FIXTURE_BASE+CLUB)
	arena[CLUB+0x2D] = u8(attr)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Full energy, neutral attribute.
	reset(10000.0, 10)
	v, ok := m.action_risk_scale(arena, P, 4.0)
	expect(ok && close(v, 4.0), "case1 neutral")
	cases += 1

	// 2. Zero energy halves the divisor and attribute 12 scales by 1.2.
	reset(0.0, 12)
	v, ok = m.action_risk_scale(arena, P, 4.0)
	expect(ok && close(v, 9.6), "case2 attr 12")
	cases += 1

	// 3. The 1000.0 floor.
	reset(-20000.0, 10)
	v, ok = m.action_risk_scale(arena, P, 4.0)
	expect(ok && close(v, 40.0), "case3 floor")
	cases += 1

	// 4. Attribute 11 takes the multiply branch.
	reset(10000.0, 11)
	v, ok = m.action_risk_scale(arena, P, 4.0)
	expect(ok && close(v, 4.4), "case4 attr 11")
	cases += 1

	// 5. Missing club pointer.
	reset(10000.0, 10)
	put_u32_at(P+0x6D, 0)
	_, ok = m.action_risk_scale(arena, P, 4.0)
	expect(!ok, "case5 club")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
