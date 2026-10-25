package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
PLAYER :: 0x4796

fail :: proc(what: string) {
	fmt.eprintf("selection-helpers: %s\n", what)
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

reset :: proc(match_side: u8, player_side: u8, role: u16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
	arena[PLAYER+0x27] = player_side
	arena[PLAYER+0x19] = 2
	arena[0x8EAE] = match_side
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u16_at(0x22000+4, role)
	put_u16_at(0x23000+4, role)
	put_u32_at(0xF56E, m.FIXTURE_BASE+0x20000)
	put_u32_at(0xF572, m.FIXTURE_BASE+0x21000)
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. Role 1 on side 1 returns +0x8EAD.
	reset(0, 1, 1)
	arena[0x8EAD] = 1
	v, ok := m.offside_flag(arena, 0, PLAYER)
	expect(ok && v == 1, "case1 8EAD")
	cases += 1

	// 2. Role 1 on side 0 returns +0x8EAC.
	reset(0, 0, 1)
	arena[0x8EAC] = 0
	v, ok = m.offside_flag(arena, 0, PLAYER)
	expect(ok && v == 0, "case2 8EAC")
	cases += 1

	// 3. Role 0, side 1: pointer equality against +0xF58A.
	reset(0, 1, 0)
	put_u32_at(0xF58A, m.FIXTURE_BASE+PLAYER)
	v, ok = m.offside_flag(arena, 0, PLAYER)
	expect(ok && v == 1, "case3 F58A")
	cases += 1

	// 4. Role 0, side 0: pointer inequality against +0xF586.
	reset(0, 0, 0)
	put_u32_at(0xF586, m.FIXTURE_BASE+0x5000)
	v, ok = m.offside_flag(arena, 0, PLAYER)
	expect(ok && v == 0, "case4 F586")
	cases += 1

	// 5. Role 1 with an unusual side falls through to the pointer path.
	reset(0, 2, 1)
	put_u32_at(0xF586, m.FIXTURE_BASE+PLAYER)
	v, ok = m.offside_flag(arena, 0, PLAYER)
	expect(ok && v == 1, "case5 fallback")
	cases += 1

	// 6. match side 0 / player side 0: offset 0x9F on the side-0 grid.
	reset(0, 0, 0)
	arena[0x20000+0x9F+2*0xD8] = 0x3A
	x, y, ok2 := m.tactic_cell_for_player(arena, 0, PLAYER)
	expect(ok2 && x == 10 && y == 3, "case6 0x9F")
	cases += 1

	// 7. match side 0 / player side 1: offset 0x30 on the side-1 grid.
	reset(0, 1, 0)
	arena[0x21000+0x30+2*0xD8] = 0x21
	x, y, ok2 = m.tactic_cell_for_player(arena, 0, PLAYER)
	expect(ok2 && x == 1 && y == 2, "case7 0x30")
	cases += 1

	// 8. other match side: offset 0x35 on the player-side grid.
	reset(2, 0, 0)
	arena[0x20000+0x35+2*0xD8] = 0x12
	x, y, ok2 = m.tactic_cell_for_player(arena, 0, PLAYER)
	expect(ok2 && x == 2 && y == 1, "case8 0x35")
	cases += 1

	// 9. match side 1 / player side 1: offset 0xA4 on the side-1 grid.
	reset(1, 1, 0)
	arena[0x21000+0xA4+2*0xD8] = 0x03
	x, y, ok2 = m.tactic_cell_for_player(arena, 0, PLAYER)
	expect(ok2 && x == 3 && y == 0, "case9 0xA4")
	cases += 1

	// 10. match side 1 / player side 0: offset 0x3B on the side-0 grid.
	reset(1, 0, 0)
	arena[0x20000+0x3B+2*0xD8] = 0x40
	x, y, ok2 = m.tactic_cell_for_player(arena, 0, PLAYER)
	expect(ok2 && x == 0 && y == 4, "case10 0x3B")
	cases += 1

	// 11. Missing grid pointer.
	reset(0, 0, 0)
	put_u32_at(0xF56E, 0)
	_, _, ok2 = m.tactic_cell_for_player(arena, 0, PLAYER)
	expect(!ok2, "case11 bad pointer")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
