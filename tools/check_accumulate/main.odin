package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8

fail :: proc(what: string) {
	fmt.eprintf("accumulate: %s\n", what)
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

get_u16_at :: proc(at: int) -> u16 {
	return u16(arena[at]) | u16(arena[at+1])<<8
}

get_u32_at :: proc(at: int) -> u32 {
	return u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Half-time timer (495) selects index 0 and bumps the global counters.
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u16_at(0x8ED4, 495)
	arena[0x8EA8] = 1
	ok := m.accumulate(arena, 0, 0)
	expect(ok && get_u16_at(0x214) == 1 && get_u16_at(0x21A) == 1, "case1 index 0")
	expect(get_u32_at(0x8F52) == 1 && get_u32_at(0x8F5E) == 1, "case1 counters")
	expect(get_u16_at(0x1F6) == 1 && get_u16_at(0x1FC) == 1, "case1 totals")
	cases += 1

	// 2. Unknown timer selects index 2.
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u16_at(0x8ED4, 100)
	arena[0x8EA8] = 1
	ok = m.accumulate(arena, 1, 0)
	expect(ok && get_u16_at(0x214) == 0 && get_u16_at(0x218) == 1, "case2 index 2")
	expect(get_u32_at(0x8F16+8) == 1 && get_u32_at(0x8F22) == 1, "case2 counters")
	cases += 1

	// 3. Full-time timer 990 selects index 1; param 2 adds only the totals.
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u16_at(0x8ED4, 990)
	arena[0x8EA8] = 2
	ok = m.accumulate(arena, 2, 0)
	expect(ok && get_u16_at(0x216) == 1, "case3 index 1")
	expect(get_u32_at(0x8F52) == 0 && get_u16_at(0x1F6+2) == 1 && get_u16_at(0x1F6) == 0, "case3 param 2")
	cases += 1

	// 4. param_1 == -1 only bumps the global counters.
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u16_at(0x8ED4, 495)
	arena[0x8EA8] = 1
	ok = m.accumulate(arena, -1, 0)
	expect(ok && get_u16_at(0x214) == 1 && get_u16_at(0x1F6) == 0, "case4 -1")
	cases += 1

	// 5. Zone 5 uses the middle counters.
	for i in 0 ..< len(arena) {arena[i] = 0}
	arena[0x8EA8] = 5
	ok = m.accumulate(arena, 0, 0)
	expect(ok && get_u32_at(0x8F2A+8) == 1 && get_u32_at(0x8F36) == 1, "case5 middle")
	expect(get_u16_at(0x200+4) == 1 && get_u16_at(0x206) == 1 && get_u16_at(0x1F6) == 0, "case5 totals")
	cases += 1

	// 6. Zone 9 with param 1 uses the last counters.
	for i in 0 ..< len(arena) {arena[i] = 0}
	arena[0x8EA8] = 9
	ok = m.accumulate(arena, 1, 0)
	expect(ok && get_u32_at(0x8F66+8) == 1 && get_u32_at(0x8F72) == 1, "case6 last")
	expect(get_u16_at(0x20A+4) == 1 && get_u16_at(0x210) == 1, "case6 totals")
	cases += 1

	// 7. param_2 != 0 settles the previous accumulation.
	for i in 0 ..< len(arena) {arena[i] = 0}
	arena[0x8EA8] = 1
	arena[0x8E9B] = 2
	arena[0x0A+2] = 3
	arena[0x41+2] = 4
	arena[0x78+2] = 5
	arena[0x8D51+2] = 6
	arena[0x8D88+2] = 7
	arena[0x8DBF+2] = 8
	arena[0x8DF6+2] = 9
	arena[0x8E2D+2] = 10
	arena[0x8E64+2] = 11
	for off in ([3]int{0x1FE, 0x208, 0x212}) {put_u16_at(off, 100)}
	for off in ([6]int{0x8F12, 0x8F26, 0x8F3A, 0x8F4E, 0x8F62, 0x8F76}) {put_u32_at(off, 100)}
	ok = m.accumulate(arena, 0, 1)
	expect(ok, "case7 ok")
	expect(get_u16_at(0x1FE) == 98 && get_u16_at(0x208) == 96 && get_u16_at(0x212) == 95, "case7 settle 16")
	expect(get_u32_at(0x8F12) == 94 && get_u32_at(0x8F62) == 91 && get_u32_at(0x8F76) == 89, "case7 settle 32")
	expect(arena[0x8E2D+2] == 1 && arena[0x8D51+2] == 0 && arena[0x8E64+2] == 0, "case7 markers")
	expect(arena[0x0A+2] == 1 && arena[0x41+2] == 0 && arena[0x78+2] == 0, "case7 zone bytes")
	expect(arena[0x8E9B] == 3, "case7 cycle")
	cases += 1

	// 8. The cycle wraps from 54 to 0.
	for i in 0 ..< len(arena) {arena[i] = 0}
	arena[0x8EA8] = 1
	arena[0x8E9B] = 54
	ok = m.accumulate(arena, 0, 1)
	expect(ok && arena[0x8E9B] == 0, "case8 wrap")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
