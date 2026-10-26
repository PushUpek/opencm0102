package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
CLUB :: 0x5000
draws: [4]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(draws) {return draws[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("attempt34-effects: %s\n", what)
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

reset :: proc(energy: f32, attr: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 4 {draws[i] = 0}
	put_u32_at(P+0x6D, m.FIXTURE_BASE+CLUB)
	arena[CLUB+0x5D] = u8(attr)
	put_u32_at(P+0x1A2, transmute(u32)energy)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Attempt 4: codes and the energy cap.
	reset(50.0, 10)
	out := m.attempt4_effects(arena, P)
	expect(out.ok && out.commentary == 0x20E3 && out.state == 0x0031, "case1 codes")
	expect(close(out.energy, 100.0) && out.side_factor == 2.25, "case1 energy")
	cases += 1

	// 2. Attempt 3 with draw < 10.
	reset(20.0, 0)
	draws[0] = 5
	out3 := m.attempt3_effects(arena, P, 0, rng)
	expect(out3.ok && out3.commentary == 0x2108 && out3.state == 0x0061, "case2 codes")
	expect(out3.side_factor == 2.5 && close(out3.energy, 80.0), "case2 energy")
	cases += 1

	// 3. Attempt 3 second draw maps 0..3.
	reset(20.0, 0)
	draws[0] = 500
	draws[1] = 2
	out3 = m.attempt3_effects(arena, P, 8-0x77, rng) // byte+0x77 == 8 -> bound 1000
	expect(out3.ok && out3.commentary == 0x20E4 && out3.state == 0x0032, "case3 a")
	cases += 1

	// 4. Attempt 3 second draw maps 4..8.
	reset(20.0, 0)
	draws[0] = 500
	draws[1] = 6
	out3 = m.attempt3_effects(arena, P, 0, rng)
	expect(out3.ok && out3.commentary == 0x20E1 && out3.state == 0x0030, "case4 b")
	cases += 1

	// 5. Attempt 3 second draw 9.
	reset(20.0, 0)
	draws[0] = 500
	draws[1] = 9
	out3 = m.attempt3_effects(arena, P, 0, rng)
	expect(out3.ok && out3.commentary == 0x20E5 && out3.state == 0x002F, "case5 c")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
