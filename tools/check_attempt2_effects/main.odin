package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
CLUB :: 0x5000
draw: int

rng :: proc "contextless" (bound: int) -> int {return draw}

fail :: proc(what: string) {
	fmt.eprintf("attempt2-effects: %s\n", what)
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

reset :: proc(energy: f32, attr: i8, state: u16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(P+0x6D, m.FIXTURE_BASE+CLUB)
	arena[CLUB+0x5D] = u8(attr)
	put_u32_at(P+0x1A2, transmute(u32)energy)
	put_u16_at(0x198, state)
}

energy :: proc() -> f32 {
	bits := u32(arena[P+0x1A2]) | u32(arena[P+0x1A3])<<8 | u32(arena[P+0x1A4])<<16 | u32(arena[P+0x1A5])<<24
	return transmute(f32)bits
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Non-zero draw and the 100 cap.
	reset(50.0, 10, 0)
	draw = 1
	out := m.attempt2_effects(arena, 0, P, rng)
	expect(out.ok && out.commentary == 0x20E2 && out.state == 0x0060, "case1 state")
	expect(close(energy(), 100.0) && out.boundary == 0x006BB950, "case1 energy")
	cases += 1

	// 2. Zero draw with state 0x5F keeps 0x20E2/0x60.
	reset(10.0, 10, 0x005F)
	draw = 0
	out = m.attempt2_effects(arena, 0, P, rng)
	expect(out.ok && out.commentary == 0x20E2 && out.state == 0x0060, "case2 state")
	cases += 1

	// 3. Zero draw without 0x5F selects 0x210B/0x5F.
	reset(10.0, 10, 0)
	draw = 0
	out = m.attempt2_effects(arena, 0, P, rng)
	expect(out.ok && out.commentary == 0x210B && out.state == 0x005F, "case3 state")
	cases += 1

	// 4. Club attribute 0 scales by 3.1.
	reset(20.0, 0, 0)
	draw = 1
	out = m.attempt2_effects(arena, 0, P, rng)
	expect(out.ok && close(energy(), 62.0), "case4 energy")
	cases += 1

	// 5. Floor applies with zero energy.
	reset(0.0, 10, 0)
	draw = 1
	out = m.attempt2_effects(arena, 0, P, rng)
	expect(out.ok && close(energy(), 30.0), "case5 floor")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
