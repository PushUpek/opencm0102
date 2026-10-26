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
	fmt.eprintf("action-risk-player: %s\n", what)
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
	for i in 0 ..< 4 {values[i] = 0}
	put_u32_at(P+0x4D, transmute(u32)energy)
	put_u32_at(P+0x6D, m.FIXTURE_BASE+CLUB)
	arena[CLUB+0x2D] = u8(attr)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. No injury: base 4.0 and no draws.
	reset(10000.0, 10)
	risk, class, sev, ok := m.action_risk_player(arena, P, 3, {}, rng)
	expect(ok && close(risk, 4.0) && class == -1 && sev == 3 && count == 0, "case1 healthy")
	cases += 1

	// 2. Injured with the rng(0x19) doubling.
	reset(10000.0, 10)
	values[0] = 1
	risk, class, sev, ok = m.action_risk_player(arena, P, 3, {true, 2, 0}, rng)
	expect(ok && close(risk, 6.0) && class == 2 && sev == 6, "case2 injured")
	expect(count == 1, "case2 draw")
	cases += 1

	// 3. Injured without the doubling.
	reset(10000.0, 10)
	values[0] = 0
	risk, _, sev, ok = m.action_risk_player(arena, P, 3, {true, 2, 0}, rng)
	expect(ok && close(risk, 6.0) && sev == 3, "case3 keep severity")
	cases += 1

	// 4. Refresh scales by 2.5.
	reset(10000.0, 10)
	risk, _, _, ok = m.action_risk_player(arena, P, 3, {true, 2, 2}, rng)
	expect(ok && close(risk, 15.0), "case4 refresh 2")
	cases += 1

	// 5. Refresh is clamped to 3.0.
	reset(10000.0, 10)
	risk, _, _, ok = m.action_risk_player(arena, P, 3, {true, 2, 10}, rng)
	expect(ok && close(risk, 18.0), "case5 refresh clamp")
	cases += 1

	// 6. Healthy with zero energy doubles the risk.
	reset(0.0, 10)
	risk, _, _, ok = m.action_risk_player(arena, P, 3, {}, rng)
	expect(ok && close(risk, 8.0), "case6 energy scale")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
