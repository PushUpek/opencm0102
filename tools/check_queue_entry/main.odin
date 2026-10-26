package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
A :: 0x4796
B :: 0x5000
C :: 0x5200

fail :: proc(what: string) {
	fmt.eprintf("queue-entry: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

get_u32_at :: proc(at: int) -> u32 {
	return u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Empty list appends the first entry.
	for i in 0 ..< len(arena) {arena[i] = 0}
	appended, index, ok := m.queue_action_entry(arena, 0, A, C, 0x60, 3, 0x31)
	expect(ok && appended && index == 0, "case1 append")
	expect(get_u32_at(0xB1) == m.FIXTURE_BASE+A && get_u32_at(0xB5) == m.FIXTURE_BASE+C, "case1 pointers")
	expect(arena[0xB9] == 3 && arena[0xBA] == 0x60 && arena[0xBB] == 0x31, "case1 bytes")
	expect(arena[0x1A3] == 1, "case1 count")
	cases += 1

	// 2. An existing actor only gets its delta incremented.
	appended, index, ok = m.queue_action_entry(arena, 0, A, C, 0x5F, 2, 0x30)
	expect(ok && !appended && index == 0, "case2 update")
	expect(arena[0xB9] == 5 && arena[0x1A3] == 1, "case2 delta")
	cases += 1

	// 3. A different actor appends at index 1.
	appended, index, ok = m.queue_action_entry(arena, 0, B, C, 0x61, 1, 0x32)
	expect(ok && appended && index == 1, "case3 second")
	expect(get_u32_at(0xB1+0xB) == m.FIXTURE_BASE+B && arena[0x1A3] == 2, "case3 entry")
	cases += 1

	// 4. An invalid count is rejected.
	arena[0x1A3] = 0xFF
	_, _, ok = m.queue_action_entry(arena, 0, A, C, 0, 0, 0)
	expect(!ok, "case4 count")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
