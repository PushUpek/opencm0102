package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
A :: 0x4796
B :: 0x5000

fail :: proc(what: string) {
	fmt.eprintf("grid-move: %s\n", what)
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

cell :: proc(x, y: i8) -> int {
	return 0x215E+int(i32(y)+i32(x)*12)*0x5A
}

setup_player :: proc(at: int, x, y: i8, slot: i8) {
	arena[at+0x27] = 0
	arena[at+0x19] = 0
	arena[at+0x102] = u8(x)
	arena[at+0x103] = u8(y)
	arena[at+0x28] = u8(slot)
	put_u32_at(at+0x19E, m.FIXTURE_BASE)
}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	setup_player(A, 4, 5, -1)
	setup_player(B, 4, 5, -1)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. New placement.
	reset()
	r := m.grid_move(arena, A, 3, 4)
	expect(r.ok && !r.fatal, "case1 ok")
	expect(arena[A+0x28] == 0 && arena[A+0x102] == 3 && arena[A+0x103] == 4, "case1 player")
	c := cell(3, 4)
	expect(arena[c+0x58] == 1 && get_u32_at(c) == m.FIXTURE_BASE+A, "case1 cell")
	cases += 1

	// 2. Same cell is a no-op.
	reset()
	setup_player(A, 3, 4, 0)
	arena[cell(3, 4)+0x58] = 1
	put_u32_at(cell(3, 4), m.FIXTURE_BASE+A)
	r = m.grid_move(arena, A, 3, 4)
	expect(r.ok && arena[cell(3, 4)+0x58] == 1, "case2 same cell")
	cases += 1

	// 3. Move compacts the old cell and fills the new one.
	reset()
	r = m.grid_move(arena, A, 3, 4)
	expect(r.ok, "case3 first")
	r = m.grid_move(arena, A, 5, 6)
	expect(r.ok, "case3 second")
	expect(arena[cell(3, 4)+0x58] == 0, "case3 old empty")
	expect(arena[cell(5, 6)+0x58] == 1 && get_u32_at(cell(5, 6)) == m.FIXTURE_BASE+A, "case3 new")
	cases += 1

	// 4. Removing the first of two occupants moves the last pointer into slot 0.
	reset()
	r = m.grid_move(arena, A, 3, 4)
	expect(r.ok, "case4 A")
	r = m.grid_move(arena, B, 3, 4)
	expect(r.ok, "case4 B")
	expect(arena[B+0x28] == 1, "case4 B slot")
	r = m.grid_move(arena, A, 6, 6)
	expect(r.ok, "case4 move A")
	c = cell(3, 4)
	expect(arena[c+0x58] == 1, "case4 count")
	expect(get_u32_at(c) == m.FIXTURE_BASE+B && arena[B+0x28] == 0, "case4 compacted")
	cases += 1

	// 5. Carrier also updates the match ball cell.
	reset()
	put_u32_at(0xF582, m.FIXTURE_BASE+A)
	r = m.grid_move(arena, A, 2, 2)
	expect(r.ok && arena[0x8EA7] == 2 && arena[0x8EA8] == 2, "case5 carrier")
	cases += 1

	// 6. Fatal: slot >= 0 but the old cell count is zero.
	reset()
	setup_player(A, 3, 4, 0)
	r = m.grid_move(arena, A, 5, 6)
	expect(!r.ok && r.fatal, "case6 fatal")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
