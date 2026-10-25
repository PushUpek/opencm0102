package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8

fail :: proc(what: string) {
	fmt.eprintf("arena-state: %s\n", what)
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

cell :: proc(x, y: int) -> int {return 0x215E+(y+x*12)*0x5A}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u16_at(0x22000, 0x00A5)
	put_u16_at(0x23000+2, 0x0011)
	for index in 0 ..< 40 {
		side := index/20
		at := 0x4796+side*0x22D8+(index%20)*0x1BE
		arena[at+0x19] = 0xFF
	}
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. Player and tactic mapping.
	reset()
	a := 0x4796
	arena[a+0x19] = 3
	arena[a+0x1A] = 4
	arena[a+0x20] = 0xFF
	arena[a+0x2B] = 1
	arena[a+0x102] = 2
	arena[a+0x103] = 9
	b := 0x6A6E+5*0x1BE
	arena[b+0x19] = 7
	arena[b+0x102] = 5
	arena[b+0x103] = 1
	st := m.arena_state(arena)
	expect(st.ok, "case1 ok")
	expect(st.state.players[0].side == 0 && st.state.players[0].slot == 3, "case1 side0")
	expect(st.state.players[0].alternate_slot == 4 && st.state.players[0].field_20 == -1, "case1 fields")
	expect(st.state.players[0].busy == 1 && st.state.players[0].x == 2 && st.state.players[0].y == 9, "case1 pos")
	expect(st.state.players[0].has_match == 1, "case1 has_match")
	expect(st.state.players[25].side == 1 && st.state.players[25].slot == 7, "case1 side1")
	expect(st.state.tactics[0][0] == 0x00A5 && st.state.tactics[1][1] == 0x0011, "case1 tactics")
	cases += 1

	// 2. Cells for both sides.
	reset()
	put_u32_at(cell(4, 5)+0x58, 1)
	put_u32_at(cell(4, 5), m.FIXTURE_BASE+0x4796+3*0x1BE)
	put_u32_at(cell(2, 3)+1+0x58, 1)
	put_u32_at(cell(2, 3)+0x2C, m.FIXTURE_BASE+0x6A6E+5*0x1BE)
	c := m.arena_cells(arena)
	expect(c.ok, "case2 ok")
	expect(c.cells[0][5+4*12].count == 1 && c.cells[0][5+4*12].ids[0] == 3, "case2 side0 cell")
	expect(c.cells[1][3+2*12].count == 1 && c.cells[1][3+2*12].ids[0] == 25, "case2 side1 cell")
	cases += 1

	// 3. Count above 11 is rejected.
	reset()
	arena[cell(1, 1)+0x58] = 12
	bad := m.arena_cells(arena)
	expect(!bad.ok, "case3 count")
	cases += 1

	// 4. Invalid pointer is rejected.
	reset()
	arena[cell(1, 1)+0x58] = 1
	put_u32_at(cell(1, 1), 0x1234)
	bad = m.arena_cells(arena)
	expect(!bad.ok, "case4 pointer")
	cases += 1

	// 5. Missing tactic table is rejected.
	reset()
	put_u32_at(0x8EBC, 0)
	bad_state := m.arena_state(arena)
	expect(!bad_state.ok, "case5 tactics")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
