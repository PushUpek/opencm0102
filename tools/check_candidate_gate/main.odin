package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
PLAYER :: 0x4796

fail :: proc(what: string) {
	fmt.eprintf("candidate-gate: %s\n", what)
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
	arena[PLAYER+0x19] = 1
	arena[PLAYER+0x27] = 0
	arena[PLAYER+0x102] = 4
	arena[PLAYER+0x103] = 5
	arena[PLAYER+0x2B] = 0
	arena[PLAYER+0x108] = 1
	arena[PLAYER+0x10A] = 0
	arena[0x8EB2] = 0
	put_u32_at(PLAYER+0x19E, m.FIXTURE_BASE)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. Stands on the target cell.
	reset()
	expect(!m.candidate_gate(arena, PLAYER, 4, 5), "case1 same cell")
	cases += 1

	// 2. Busy byte 2.
	reset()
	arena[PLAYER+0x2B] = 2
	expect(!m.candidate_gate(arena, PLAYER, 3, 5), "case2 busy")
	cases += 1

	// 3. Current carrier.
	reset()
	put_u32_at(0xF582, m.FIXTURE_BASE+PLAYER)
	expect(!m.candidate_gate(arena, PLAYER, 3, 5), "case3 possession")
	put_u32_at(0xF582, 0)
	cases += 1

	// 4. Last action player.
	reset()
	put_u32_at(0xF57A, m.FIXTURE_BASE+PLAYER)
	expect(!m.candidate_gate(arena, PLAYER, 3, 5), "case4 last action")
	put_u32_at(0xF57A, 0)
	cases += 1

	// 5. Score byte zero.
	reset()
	arena[PLAYER+0x108] = 0
	expect(!m.candidate_gate(arena, PLAYER, 3, 5), "case5 zero score")
	cases += 1

	// 6. Non-zero match state.
	reset()
	arena[0x8EB2] = 4
	expect(!m.candidate_gate(arena, PLAYER, 3, 5), "case6 state")
	arena[0x8EB2] = 0
	cases += 1

	// 7. Bit 1 clear uses +0x108.
	reset()
	expect(m.candidate_gate(arena, PLAYER, 3, 5), "case7 eligible 108")
	cases += 1

	// 8. Bit 1 set uses +0x10A instead.
	reset()
	arena[PLAYER+0x108] = 0
	arena[PLAYER+0x10A] = 1
	arena[0x91E2+0x5B4+1] = 2
	expect(m.candidate_gate(arena, PLAYER, 3, 5), "case8 eligible 10a")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
