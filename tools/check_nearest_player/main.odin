package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
table: []f32
BASE :: 0x4796

fail :: proc(what: string) {
	fmt.eprintf("nearest-player: %s\n", what)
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

set_player :: proc(index: int, x, y: i8, slot: i8, busy: i8, role: u16) {
	at := BASE+index*0x1BE
	arena[at+0x19] = u8(slot)
	arena[at+0x2B] = u8(busy)
	arena[at+0x102] = u8(x)
	arena[at+0x103] = u8(y)
	put_u16_at(0x22000+int(slot)*2, role)
}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	for index in 0 ..< 20 {
		arena[BASE+index*0x1BE+0x19] = 0xFF
	}
}

main :: proc() {
	arena = make([]u8, 0x28000)
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	table = make([]f32, 108)
	for i in 0 ..< 108 {
		bits := u32(db[i*4]) | u32(db[i*4+1])<<8 | u32(db[i*4+2])<<16 | u32(db[i*4+3])<<24
		table[i] = transmute(f32)bits
	}
	cases := 0

	// 1. Exact distance wins immediately.
	reset()
	set_player(0, 0, 0, 0, 0, 0)
	set_player(2, 3, 4, 0, 0, 0)
	p, f, o := m.nearest_side_player(arena, 0, 0, 3, 4, false, table)
	expect(o && f && p == BASE+2*0x1BE, "case1 exact")
	cases += 1

	// 2. Nearest of two candidates.
	reset()
	set_player(0, 0, 0, 0, 0, 0)
	set_player(1, 1, 1, 0, 0, 0)
	p, f, o = m.nearest_side_player(arena, 0, 0, 2, 2, false, table)
	expect(o && f && p == BASE+1*0x1BE, "case2 nearest")
	cases += 1

	// 3. Role word 1 is skipped.
	reset()
	set_player(0, 0, 0, 0, 0, 0)
	set_player(1, 1, 1, 1, 0, 1)
	p, f, o = m.nearest_side_player(arena, 0, 0, 2, 2, false, table)
	expect(o && f && p == BASE, "case3 role skip")
	cases += 1

	// 4. Busy 2 is skipped unless allow_busy.
	reset()
	set_player(0, 0, 0, 0, 0, 0)
	set_player(1, 1, 1, 0, 2, 0)
	p, f, o = m.nearest_side_player(arena, 0, 0, 2, 2, false, table)
	expect(o && f && p == BASE, "case4 busy skipped")
	p, f, o = m.nearest_side_player(arena, 0, 0, 2, 2, true, table)
	expect(o && f && p == BASE+0x1BE, "case4 busy allowed")
	cases += 1

	// 5. Inactive slots are skipped; no candidate reports not found.
	reset()
	set_player(0, 0, 0, -1, 0, 0)
	_, f, o = m.nearest_side_player(arena, 0, 0, 2, 2, false, table)
	expect(o && !f, "case5 inactive")
	cases += 1

	// 6. Side 1 uses its own base.
	reset()
	set_player(0, 0, 0, 0, 0, 0)
	arena[0x6A6E+0x19] = 0
	arena[0x6A6E+0x102] = 1
	arena[0x6A6E+0x103] = 1
	p, f, o = m.nearest_side_player(arena, 0, 1, 1, 1, false, table)
	expect(o && f && p == 0x6A6E, "case6 side1")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
