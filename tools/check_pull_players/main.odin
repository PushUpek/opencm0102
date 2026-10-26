package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
A :: 0x4796
B :: 0x4796+0x1BE
C :: 0x6A6E
draws: [4]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	if i < len(draws) {return draws[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("pull-players: %s\n", what)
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

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	count = 0
	for i in 0 ..< 4 {draws[i] = 0}
	for index in 0 ..< 40 {
		side := index/20
		at := 0x4796+side*0x22D8+(index%20)*0x1BE
		arena[at+0x19] = 0xFF
		arena[at+0x27] = u8(side)
		arena[at+0x28] = 0xFF
		put_u32_at(at+0x19E, m.FIXTURE_BASE)
	}
	arena[A+0x102] = 4
	arena[A+0x103] = 5
	arena[B+0x19] = 0
	arena[B+0x102] = 1
	arena[B+0x103] = 1
	put_u32_at(B+0x1A2, transmute(u32)f32(10.0))
	arena[C+0x19] = 0
	arena[C+0x102] = 2
	arena[C+0x103] = 2
	put_u32_at(C+0x1A2, transmute(u32)f32(10.0))
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. First candidate moves, second fails the roll.
	reset()
	draws[0] = 0
	draws[1] = 5
	moved, ok := m.pull_players_to_cell(arena, 0, A, rng)
	expect(ok && moved == 1, "case1 moved")
	expect(arena[B+0x102] == 4 && arena[B+0x103] == 5, "case1 cell B")
	expect(arena[C+0x102] == 2 && arena[C+0x103] == 2, "case1 cell C")
	cases += 1

	// 2. Busy 2 is skipped.
	reset()
	arena[B+0x2B] = 2
	draws[0] = 0
	draws[1] = 0
	moved, ok = m.pull_players_to_cell(arena, 0, A, rng)
	expect(ok && moved == 1, "case2 busy")
	expect(arena[C+0x102] == 4, "case2 C moved")
	cases += 1

	// 3. Slot 11 and negative slots are skipped.
	reset()
	arena[B+0x19] = 11
	arena[C+0x19] = 0xFF
	moved, ok = m.pull_players_to_cell(arena, 0, A, rng)
	expect(ok && moved == 0, "case3 slots")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
