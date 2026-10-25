package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P0 :: 0x4796
P1 :: 0x6A6E
OLD :: 0x5000
PREV :: 0x5200

fail :: proc(what: string) {
	fmt.eprintf("set-carrier: %s\n", what)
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

put_u16_at :: proc(at: int, v: u16) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
}

get_u16_at :: proc(at: int) -> u16 {
	return u16(arena[at]) | u16(arena[at+1])<<8
}

put_player :: proc(at: int, side: i8, x, y: i8, role: u16) {
	arena[at+0x27] = u8(side)
	arena[at+0x19] = 0
	arena[at+0x102] = u8(x)
	arena[at+0x103] = u8(y)
	put_u32_at(at+0x19E, m.FIXTURE_BASE)
	table := 0x22000+int(side)*0x1000
	put_u16_at(table, role)
}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	put_player(P0, 0, 4, 5, 0)
	put_player(P1, 1, 4, 11, 0)
	put_player(OLD, 0, 4, 5, 0)
	put_player(PREV, 0, 4, 5, 0)
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. Plain transfer: possession, ball cell, side flags and counter.
	reset()
	ok := m.set_carrier(arena, P0)
	expect(ok, "case1 ok")
	expect(get_u32_at(0xF582) == m.FIXTURE_BASE+P0, "case1 carrier")
	expect(arena[0x8EA7] == 4 && arena[0x8EA8] == 5 && arena[0x8EAE] == 0, "case1 ball")
	expect(arena[0x1A5] == 1 && arena[0x1A6] == 0, "case1 side flags")
	expect(arena[0x8EAB] == 0 && arena[0x8D46] == 1, "case1 counter")
	expect(get_u16_at(P0+0x29) == 0 && get_u16_at(P0+0x19C) == 0, "case1 player fields")
	cases += 1

	// 2. Old carrier is released.
	reset()
	put_u32_at(0xF582, m.FIXTURE_BASE+OLD)
	put_u16_at(OLD+0x29, 5)
	put_u16_at(OLD+0x19C, 6)
	ok = m.set_carrier(arena, P0)
	expect(ok && get_u32_at(0xF582) == m.FIXTURE_BASE+P0, "case2 release")
	expect(get_u16_at(OLD+0x29) == 0 && get_u16_at(OLD+0x19C) == 0, "case2 old fields")
	cases += 1

	// 3. Previous same-side carrier gets the 0x60 bonus and the 0xF0 accumulator.
	reset()
	put_u32_at(0xF576, m.FIXTURE_BASE+PREV)
	put_u16_at(PREV+0x35, 100)
	ok = m.set_carrier(arena, P0)
	expect(ok && get_u16_at(PREV+0x35) == 0x60+100, "case3 bonus")
	expect(arena[PREV+2] == 1 && get_u32_at(0x4782) == 0xF0, "case3 accumulator")
	expect(get_u32_at(0xF5AA) == m.FIXTURE_BASE+P0 && get_u32_at(0xF5A6) == m.FIXTURE_BASE+PREV, "case3 pointers")
	cases += 1

	// 4. Role-1 side-1 keeper cell sets 0x19A and +0x8EA9.
	reset()
	put_player(P1, 1, 4, 11, 1)
	ok = m.set_carrier(arena, P1)
	expect(ok, "case4 ok")
	expect(get_u16_at(P1+0x19A) == 0xB4 && arena[0x8EA9] == 0xFF, "case4 keeper")
	cases += 1

	// 5. Opposite-side decay keeps the signed byte.
	reset()
	arena[0x8D46] = 0
	arena[0x8D46+1] = 5
	ok = m.set_carrier(arena, P0)
	expect(ok && arena[0x8D46] == 1 && arena[0x8D46+1] == 0xFB, "case5 decay")
	cases += 1

	// 6. Side change resets the 0x4782 accumulator.
	reset()
	arena[0x8EAB] = 1
	put_u32_at(0x4782, 0x1234)
	ok = m.set_carrier(arena, P0)
	expect(ok && get_u32_at(0x4782) == 0 && arena[0x8EAB] == 0, "case6 reset")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
