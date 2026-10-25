package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
angle_table: []i16
rng_count: int
rng_bounds: [32]int
rng_values: [32]int
PLAYER :: 0x4796

rng :: proc "contextless" (bound: int) -> int {
	i := rng_count
	rng_count += 1
	rng_bounds[i] = bound
	return rng_values[i]
}

fail :: proc(what: string) {
	fmt.eprintf("action-result: %s\n", what)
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

get_u32_at :: proc(at: int) -> u32 {
	return u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	for i in 0 ..< 32 {rng_bounds[i] = 0; rng_values[i] = 0}
	for side in u8(0) ..< 2 {
		for index in 0 ..< 20 {
			at := 0x4796+int(side)*0x22D8+index*0x1BE
			arena[at+0x19] = 0xFF
			arena[at+0x27] = side
			put_u32_at(at+0x19E, m.FIXTURE_BASE)
		}
	}
}

main :: proc() {
	arena = make([]u8, 0x20000)
	angle_table = make([]i16, 407)
	for i in 0 ..< 407 {angle_table[i] = i16(i)}
	cases := 0

	// 1. Basic: target -1 -> draw 0, spread 0, same cell keeps the stored angle.
	reset()
	put_u16_at(0x8ED8, 0x1234)
	rng_values[0] = 0
	out, ok := m.action_result(arena, {x = 4, y = 5, spread = 0, target = -1}, angle_table, rng)
	expect(ok && out.x == 4 && out.y == 5 && out.angle_bits == 0x1234, "case1 basic")
	expect(out.state_angle == 0 && out.last_side == 0, "case1 angle/target")
	expect(arena[0x8D46] == 1 && arena[0x8D47] == 0, "case1 counter")
	expect(out.boundary == 0x006CD490 && out.loops == 0, "case1 boundary")
	expect(rng_count == 6 && rng_bounds[0] == 2 && rng_bounds[5] == 4, "case1 draws")
	cases += 1

	// 2. Spread 2 moves the cell and stores the table angle.
	reset()
	rng_values[0] = 0 // target
	rng_values[1] = 0 // x - a
	rng_values[2] = 0 // x + b
	rng_values[3] = 0 // y - c
	rng_values[4] = 1 // y + d
	rng_values[5] = 2 // state angle draw
	rng_values[6] = 0 // 0x8EA9 draw
	out, ok = m.action_result(arena, {x = 5, y = 5, spread = 2, target = -1}, angle_table, rng)
	expect(ok && out.x == 5 && out.y == 6, "case2 moved")
	expect(out.state_angle == 3 && out.angle_bits == 1, "case2 angle")
	expect(rng_count == 7 && rng_bounds[1] == 3, "case2 draws")
	cases += 1

	// 3. Possession is released before the ball writes.
	reset()
	arena[PLAYER+0x19] = 0
	arena[PLAYER+0x29] = 5
	arena[PLAYER+0x19C] = 5
	put_u32_at(0xF582, m.FIXTURE_BASE+PLAYER)
	rng_values[0] = 1
	out, ok = m.action_result(arena, {x = 4, y = 5, spread = 0, target = -1}, angle_table, rng)
	expect(ok, "case3 ok")
	expect(get_u32_at(0xF582) == 0 && arena[0x8EAE] == 0xFF, "case3 released")
	expect(arena[PLAYER+0x29] == 0 && arena[PLAYER+0x19C] == 0, "case3 player cleared")
	expect(out.last_side == 1, "case3 target draw")
	cases += 1

	// 4. x outside 2..6 with flag5 == 0: forced cell 9 and two spread draws.
	reset()
	rng_values[0] = 0 // target
	rng_values[1] = 1 // rng(4) != 0
	rng_values[2] = 0 // y - a
	rng_values[3] = 0 // y + b
	rng_values[4] = 0 // state angle
	rng_values[5] = 0 // 0x8EA9
	out, ok = m.action_result(arena, {x = 7, y = 5, spread = 0, target = -1}, angle_table, rng)
	expect(ok && out.x == 9 && out.y == 5, "case4 forced cell")
	expect(out.angle_bits == 48 && out.state_angle == 0, "case4 angle")
	cases += 1

	// 5. Negative index leaves the caller table -> ok=false.
	reset()
	rng_values[0] = 0 // target
	rng_values[1] = 2 // x - a
	rng_values[2] = 0 // x + b
	rng_values[3] = 0
	rng_values[4] = 0
	_, ok = m.action_result(arena, {x = 3, y = 5, spread = 2, target = -1}, angle_table, rng)
	expect(!ok, "case5 table boundary")
	cases += 1

	// 6. flag6 runs the two-pass player loop; one active player gains busy twice.
	reset()
	arena[PLAYER+0x19] = 0
	arena[PLAYER+0x105] = 0
	rng_values[0] = 0
	rng_values[5] = 0 // rng(4)
	rng_values[6] = 0 // pass 1 rng(3)
	rng_values[7] = 1 // pass 1 rng(2)
	rng_values[8] = 0 // pass 2 rng(3)
	rng_values[9] = 1 // pass 2 rng(2)
	out, ok = m.action_result(arena, {x = 4, y = 5, spread = 0, target = -1, flag6 = 1}, angle_table, rng)
	expect(ok && out.loops == 2, "case6 loops")
	expect(arena[PLAYER+0x2B] == 2, "case6 busy")
	cases += 1

	// 7. Keeper branch after the ball lands on y == -1 with x == 4.
	reset()
	keeper := 0x6000
	arena[keeper+0x27] = 0
	rng_values[0] = 0 // target
	rng_values[1] = 0
	rng_values[2] = 0
	rng_values[3] = 0
	rng_values[4] = 0
	rng_values[5] = 0 // 0x8EA9 draw
	rng_values[6] = 1 // rng(4) for the keeper gate
	out, ok = m.action_result(arena, {x = 4, y = 0xFF, spread = 0, target = -1, keeper = keeper}, angle_table, rng)
	expect(ok && out.y == 0xFF && out.keeper_branch == 2, "case7 keeper")
	expect(out.boundary == 0x006CD490, "case7 boundary")
	cases += 1

	// 8. Non-zero match state returns before the follow-up body.
	reset()
	arena[0x8EB2] = 5
	rng_values[0] = 0
	out, ok = m.action_result(arena, {x = 4, y = 5, spread = 0, target = -1}, angle_table, rng)
	expect(ok && out.boundary == 0, "case8 state gate")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
