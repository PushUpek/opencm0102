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
	fmt.eprintf("ball-adjust: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

put_u16_at :: proc(at: int, v: u16) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
}

reset :: proc(x, y, state_angle, second: i8, angle: i16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	for i in 0 ..< 8 {rng_values[i] = 0; rng_bounds[i] = 0}
	arena[0x8EA7] = u8(x)
	arena[0x8EA8] = u8(y)
	arena[0x8EAA] = u8(state_angle)
	arena[0x8EA9] = u8(second)
	arena[0x8EB2] = 0
	put_u16_at(0x8ED8, transmute(u16)angle)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Possession blocks the nudge.
	reset(4, 5, 3, 0, 300)
	arena[0xF582] = 1
	out := m.ball_adjust(arena, rng)
	expect(out.ok && arena[0x8EA7] == 4 && arena[0x8EAA] == 3 && rng_count == 0, "case1 possession")
	cases += 1

	// 2. Last action blocks the nudge.
	reset(4, 5, 3, 0, 300)
	arena[0xF57A] = 1
	out = m.ball_adjust(arena, rng)
	expect(out.ok && arena[0x8EA7] == 4 && arena[0x8EAA] == 3, "case2 last action")
	cases += 1

	// 3. Zero +0x8EAA returns immediately.
	reset(4, 5, 0, 0, 300)
	out = m.ball_adjust(arena, rng)
	expect(out.ok && arena[0x8EA7] == 4 && !out.follow_called, "case3 zero angle")
	cases += 1

	// 4. Non-zero match state clears both bytes.
	reset(4, 5, 3, 2, 300)
	arena[0x8EB2] = 4
	out = m.ball_adjust(arena, rng)
	expect(out.ok && arena[0x8EAA] == 0 && arena[0x8EA9] == 0 && !out.follow_called, "case4 state gate")
	cases += 1

	// 5. angle in [221,319] moves x left.
	reset(4, 5, 3, 0, 300)
	out = m.ball_adjust(arena, rng)
	expect(out.ok && out.x == 3 && out.y == 5 && arena[0x8EAA] == 2, "case5 x-1")
	cases += 1

	// 6. angle 1 entry with draw_a < draw_b does not move.
	reset(4, 5, 1, 1, 100)
	rng_values[0] = 0
	rng_values[1] = 1
	out = m.ball_adjust(arena, rng)
	expect(out.ok && out.x == 4 && out.y == 5 && rng_count == 2, "case6 no move")
	expect(rng_bounds[0] == 1 && rng_bounds[1] == 2 && arena[0x8EAA] == 1, "case6 draws")
	cases += 1

	// 7. angle 1 entry with draw_a >= draw_b moves x right (angle 100).
	reset(4, 5, 1, 1, 100)
	rng_values[0] = 1
	rng_values[1] = 0
	out = m.ball_adjust(arena, rng)
	expect(out.ok && out.x == 5 && out.y == 5 && arena[0x8EAA] == 0 && arena[0x8EA9] == 0, "case7 x+1")
	cases += 1

	// 8. angle 200 moves y down; angle 400 moves y up; angle 60 moves x right.
	reset(4, 5, 3, 0, 200)
	out = m.ball_adjust(arena, rng)
	expect(out.ok && out.x == 4 && out.y == 4, "case8 y-1")
	reset(4, 5, 3, 0, 400)
	out = m.ball_adjust(arena, rng)
	expect(out.ok && out.y == 6, "case8 y+1")
	reset(4, 5, 3, 0, 60)
	out = m.ball_adjust(arena, rng)
	expect(out.ok && out.x == 5, "case8 x+1")
	cases += 1

	// 9. Leaving the pitch forwards to 006CD490.
	reset(0, 5, 3, 0, 300)
	out = m.ball_adjust(arena, rng)
	expect(out.ok && out.follow_called && out.follow_code == 1, "case9 follow")
	expect(out.follow_state == 2 && out.follow_commentary == 0x1F76, "case9 follow state")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
