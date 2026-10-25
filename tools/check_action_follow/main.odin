package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
PLAYER :: 0x4796

fail :: proc(what: string) {
	fmt.eprintf("action-follow: %s\n", what)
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

reset :: proc(state: u8, x, y: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	arena[0x8EB2] = state
	arena[0x8EA7] = u8(x)
	arena[0x8EA8] = u8(y)
	arena[0x8EAE] = 0
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Non-zero state returns 1 without touching anything.
	reset(5, 4, 5)
	r := m.action_follow(arena, 0)
	expect(r.ok && r.code == 1 && r.state == 5 && r.commentary == 0, "case1 state gate")
	cases += 1

	// 2. In-range cell: side cleared, code 0, no commentary.
	reset(0, 4, 5)
	r = m.action_follow(arena, 0)
	expect(r.ok && r.code == 0 && r.side == -1 && r.commentary == 0, "case2 inside")
	expect(arena[0x8EAE] == 0xFF, "case2 side byte")
	cases += 1

	// 3. y < 0, param 1.
	reset(0, 4, -1)
	r = m.action_follow(arena, 1)
	expect(r.ok && r.code == 1 && r.state == 4 && r.side == 0 && r.commentary == 0x1F77 && r.commentary_arg == 0, "case3 y<0 p1")
	cases += 1

	// 4. y < 0, param 0.
	reset(0, 4, -1)
	r = m.action_follow(arena, 0)
	expect(r.ok && r.code == 1 && r.state == 3 && r.side == 1 && r.commentary == 0x1F75 && r.commentary_arg == 1, "case4 y<0 p0")
	cases += 1

	// 5. y >= 12, param 1.
	reset(0, 4, 12)
	r = m.action_follow(arena, 1)
	expect(r.ok && r.code == 1 && r.state == 3 && r.side == 0 && r.commentary == 0x1F75 && r.commentary_arg == 0, "case5 y>=12 p1")
	cases += 1

	// 6. y >= 12, param 0.
	reset(0, 4, 12)
	r = m.action_follow(arena, 0)
	expect(r.ok && r.code == 1 && r.state == 4 && r.side == 1 && r.commentary == 0x1F77 && r.commentary_arg == 1, "case6 y>=12 p0")
	cases += 1

	// 7. x outside, param 0.
	reset(0, 9, 5)
	r = m.action_follow(arena, 0)
	expect(r.ok && r.code == 1 && r.state == 2 && r.side == 1 && r.commentary == 0x1F76 && r.commentary_arg == 1, "case7 x=9")
	cases += 1

	// 8. x outside, param 1.
	reset(0, -1, 5)
	r = m.action_follow(arena, 1)
	expect(r.ok && r.code == 1 && r.state == 2 && r.side == 0 && r.commentary == 0x1F76 && r.commentary_arg == 0, "case8 x=-1")
	cases += 1

	// 9. Possession release happens before the classification.
	reset(0, 4, 5)
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
	put_u32_at(0xF582, m.FIXTURE_BASE+PLAYER)
	r = m.action_follow(arena, 0)
	expect(r.ok && r.possession_released, "case9 released")
	expect(get_u32_at(0xF582) == 0, "case9 pointer cleared")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
