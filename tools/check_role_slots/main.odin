package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
answer: i8
distance_table: []f32

find :: proc "contextless" (match_at: int, side: i8, index: i8) -> i8 {
	return answer
}

fail :: proc(what: string) {
	fmt.eprintf("role-slots: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

put_u16_at :: proc(at: int, v: u16) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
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

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	for index in 0 ..< 40 {
		side := index/20
		at := 0x4796+side*0x22D8+(index%20)*0x1BE
		arena[at+0x19] = 0xFF
	}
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

	// 1. Side 0 slot 5 with bits 0x14 copies the source and clears 0x187F.
	reset()
	arena[0x47AF+2*0x1BE] = 5
	arena[0x91E2+5+0x5B4] = 0x14
	put_u32_at(0x91E2+0x187F, 0x1111)
	answer = 7
	src := (7+20)*0x1BE+0x47FF
	put_u32_at(src, m.FIXTURE_BASE+0x24000)
	put_u32_at(0x24000, 0xABCDEF01)
	out := m.refresh_role_slots(arena, 0, find)
	expect(out.ok && out.updated == 1, "case1 updated")
	expect(get_u32_at(0x91E2+5*4+0x5BF) == 0xABCDEF01, "case1 value")
	expect(get_u32_at(0x91E2+0x187F) == 0, "case1 clear")
	cases += 1

	// 2. Side 1 index 0 uses its own base and no +20 offset.
	reset()
	arena[0x47AF+20*0x1BE] = 1
	arena[0x91E2+0x18E3+1+0x5B4] = 0x14
	answer = 3
	put_u32_at(3*0x1BE+0x47FF, m.FIXTURE_BASE+0x24000)
	put_u32_at(0x24000, 0x01020304)
	out = m.refresh_role_slots(arena, 0, find)
	expect(out.ok && get_u32_at(0x91E2+0x18E3+4+0x5BF) == 0x01020304, "case2 side1")
	cases += 1

	// 3. Without bit 0x10 nothing happens.
	reset()
	arena[0x47AF] = 0
	arena[0x91E2+0x5B4] = 0x04
	answer = 1
	put_u32_at(1*0x1BE+0x47FF, 0x99999999)
	out = m.refresh_role_slots(arena, 0, find)
	expect(out.ok && out.updated == 0 && get_u32_at(0x91E2+0x5BF) == 0, "case3 no bit")
	cases += 1

	// 4. set_role_slot writes and clears.
	reset()
	put_u32_at(0x6000, 0xCAFEBABE)
	expect(m.set_role_slot(arena, 0, 0, 2, 0x6000), "case4 set")
	expect(get_u32_at(0x91E2+2*4+0x5BF) == 0xCAFEBABE, "case4 value")
	expect(m.set_role_slot(arena, 0, 0, 2, -1), "case4 clear")
	expect(get_u32_at(0x91E2+2*4+0x5BF) == 0xFFFFFFFF, "case4 cleared")
	cases += 1

	// 5. The auto resolver uses the ported 006D4330.
	reset()
	arena[0x47AF+2*0x1BE] = 5
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_u16_at(0x22000+5*2, 0xF80)
	arena[0x91E2+5+0x5B4] = 0x14
	arena[0x6A6E+0x1BE+0x19] = 1
	arena[0x6A6E+0x1BE+0x27] = 1
	put_u16_at(0x23000+2, 0xF80)
	put_u32_at((1+20)*0x1BE+0x47FF, m.FIXTURE_BASE+0x24000)
	put_u32_at(0x24000, 0x55AA55AA)
	out2 := m.refresh_role_slots_auto(arena, 0, distance_table)
	expect(out2.ok && out2.updated == 1, "case5 auto updated")
	expect(get_u32_at(0x91E2+5*4+0x5BF) == 0x55AA55AA, "case5 auto value")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
