package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
distance_table: []f32
S0 :: 0x4796
S1 :: 0x6A6E

fail :: proc(what: string) {
	fmt.eprintf("find-role-match: %s\n", what)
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

reset :: proc(source_role: u16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	for index in 0 ..< 40 {
		side := index/20
		at := 0x4796+side*0x22D8+(index%20)*0x1BE
		arena[at+0x19] = 0xFF
	}
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	arena[S0+0x19] = 0
	put_u16_at(0x22000, source_role)
}

set_candidate :: proc(index: int, role: u16) {
	at := S1+index*0x1BE
	arena[at+0x19] = u8(index)
	arena[at+0x27] = 1
	put_u16_at(0x23000+index*2, role)
}

main :: proc() {
	arena = make([]u8, 0x28000)
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	distance_table = make([]f32, 108)
	for i in 0 ..< 108 {
		bits := u32(db[i*4]) | u32(db[i*4+1])<<8 | u32(db[i*4+2])<<16 | u32(db[i*4+3])<<24
		distance_table[i] = transmute(f32)bits
	}
	cases := 0

	// 1. Mirrored high bits are compatible.
	reset(0xF80)
	set_candidate(2, 0xF80)
	r, ok := m.find_role_match(arena, 0, 0, 0, distance_table)
	expect(ok && r == 2, "case1 compatible")
	cases += 1

	// 2. A missing mirrored bit is a mismatch; the next candidate wins.
	reset(0xF80)
	set_candidate(0, 0)
	set_candidate(1, 0xF80)
	r, ok = m.find_role_match(arena, 0, 0, 0, distance_table)
	expect(ok && r == 1, "case2 mirrored")
	cases += 1

	// 3. Fallback: only one active candidate survives the role scan.
	reset(0x882)
	set_candidate(5, 0x882)
	r, ok = m.find_role_match(arena, 0, 0, 0, distance_table)
	expect(ok && r == 5, "case3 fallback")
	cases += 1

	// 4. Inactive source returns -1.
	reset(0x882)
	arena[S0+0x19] = 0xFF
	r, ok = m.find_role_match(arena, 0, 0, 0, distance_table)
	expect(ok && r == -1, "case4 inactive")
	cases += 1

	// 5. Source role bit 0 returns -1.
	reset(0x883)
	r, ok = m.find_role_match(arena, 0, 0, 0, distance_table)
	expect(ok && r == -1, "case5 role bit0")
	cases += 1

	// 6. Fallback mapping failure is reported.
	reset(0x004)
	set_candidate(0, 0x004)
	_, ok = m.find_role_match(arena, 0, 0, 0, distance_table)
	expect(!ok, "case6 map failure")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
