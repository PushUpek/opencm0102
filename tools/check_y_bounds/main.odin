package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8

fail :: proc(what: string) {
	fmt.eprintf("y-bounds: %s\n", what)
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

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	for index in 0 ..< 40 {
		side := index/20
		at := 0x4796+side*0x22D8+(index%20)*0x1BE
		arena[at+0x19] = 0xFF
	}
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
}

set :: proc(side: u8, index: int, y: i8, role: u16) {
	at := 0x4796+int(side)*0x22D8+index*0x1BE
	arena[at+0x19] = u8(index)
	arena[at+0x27] = side
	put_u32_at(at+0x19E, m.FIXTURE_BASE)
	arena[at+0x103] = u8(y)
	put_u16_at((0x22000+int(side)*0x1000)+index*2, role)
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. Single player at y 9.
	reset()
	set(0, 0, 9, 0)
	expect(m.update_y_max(arena, 0), "case1 ok")
	expect(arena[0x8EB0] == 4, "case1 min baseline")
	cases += 1

	// 2. Role 1 is ignored.
	reset()
	set(0, 0, 9, 1)
	set(0, 1, 8, 0)
	expect(m.update_y_max(arena, 0), "case2 ok")
	expect(arena[0x8EB0] == 4, "case2 min baseline")
	cases += 1

	// 3. Empty sides retain their independent initial bounds.
	reset()
	expect(m.update_y_max(arena, 0), "case3 ok")
	expect(arena[0x8EB0] == 4 && arena[0x8EAF] == 7, "case3 empty")
	cases += 1

	// 4. y equal to the initial minimum keeps it.
	reset()
	set(0, 0, 5, 0)
	expect(m.update_y_max(arena, 0), "case4 ok")
	expect(arena[0x8EB0] == 4, "case4 low")
	cases += 1

	// 5. Both sides are scanned.
	reset()
	set(0, 0, 4, 0)
	set(1, 7, 10, 0)
	expect(m.update_y_max(arena, 0), "case5 ok")
	expect(arena[0x8EB0] == 3 && arena[0x8EAF] == 11, "case5 both bounds")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
