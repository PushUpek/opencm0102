package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
rng_count: int
rng_value: int
last_bound: int

rng :: proc "contextless" (bound: int) -> int {
	rng_count += 1
	last_bound = bound
	return rng_value
}

fail :: proc(what: string) {
	fmt.eprintf("player-list: %s\n", what)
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

reset :: proc(value: int) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	rng_count = 0
	rng_value = value
	for side in u8(0) ..< 2 {
		for index in 0 ..< 20 {
			bas := 0x4796+int(side)*0x22D8+index*0x1BE
			arena[bas+0x19] = 0xFF
		}
	}
}

activate :: proc(side: u8, index: int) {
	bas := 0x4796+int(side)*0x22D8+index*0x1BE
	arena[bas+0x19] = 0
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. No active players: 20 draws, empty list.
	reset(0)
	out := m.build_player_list(arena, rng)
	expect(out.ok && out.count == 0 && rng_count == 20 && last_bound == 2, "case1 empty")
	expect(arena[m.PLAYER_LIST_COUNT] == 0, "case1 count byte")
	cases += 1

	// 2. Side-0 first ordering.
	reset(0)
	activate(0, 0)
	activate(0, 1)
	activate(1, 0)
	out = m.build_player_list(arena, rng)
	expect(out.ok && out.count == 3, "case2 count")
	expect(out.list[0] == 0x4796 && out.list[1] == 0x6A6E && out.list[2] == 0x4796+0x1BE, "case2 order")
	expect(get_u32_at(m.PLAYER_LIST_BASE) == m.FIXTURE_BASE+0x4796, "case2 pointer")
	expect(arena[m.PLAYER_LIST_COUNT] == 3, "case2 count byte")
	cases += 1

	// 3. Side-1 first ordering.
	reset(1)
	activate(0, 0)
	activate(0, 1)
	activate(1, 0)
	out = m.build_player_list(arena, rng)
	expect(out.ok && out.count == 3, "case3 count")
	expect(out.list[0] == 0x6A6E && out.list[1] == 0x4796 && out.list[2] == 0x4796+0x1BE, "case3 order")
	cases += 1

	// 4. Slot 3 active and slot -1 inactive are distinguished.
	reset(0)
	arena[0x4796+0x19] = 3
	out = m.build_player_list(arena, rng)
	expect(out.ok && out.count == 1 && out.list[0] == 0x4796, "case4 slot 3")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
