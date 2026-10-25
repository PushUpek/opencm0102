package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8

fail :: proc(what: string) {
	fmt.eprintf("team-stats: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

set_i32 :: proc(at: int, v: i32) {
	arena[at] = u8(v)
	arena[at+1] = u8(u32(v) >> 8)
	arena[at+2] = u8(u32(v) >> 16)
	arena[at+3] = u8(u32(v) >> 24)
}

get_u8 :: proc(at: int) -> u8 {return arena[at]}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. All sums zero: every pair falls back to 50/50 for indices {0, 3, 4}.
	reset()
	expect(m.team_stat_percentages(arena, 0), "case1 ok")
	for index in ([3]int{0, 3, 4}) {
		expect(get_u8(0xF5DD+index) == 50, "case1 pair1")
		expect(get_u8(0xF609+index) == 50, "case1 pair1 complement")
		expect(get_u8(0xF5D8+index) == 50, "case1 pair2")
		expect(get_u8(0xF613+index) == 50, "case1 pair3")
		expect(get_u8(0xF5CE+index) == 50, "case1 total")
		expect(get_u8(0xF604+index) == 50, "case1 total complement")
	}
	cases += 1

	// 2. Class 1 with known sums: 1/4, 1/2, 0/0 and a 2/6 total.
	reset()
	set_i32(0x8F52+4, 1)
	set_i32(0x8F16+4, 3)
	set_i32(0x8F2A+4, 1)
	set_i32(0x8F3E+4, 1)
	expect(m.team_stat_percentages(arena, 1), "case2 ok")
	expect(get_u8(0xF5DD+1) == 25, "case2 1/4")
	expect(get_u8(0xF609+1) == 75, "case2 1/4 complement")
	expect(get_u8(0xF5D8+1) == 50, "case2 1/2")
	expect(get_u8(0xF613+1) == 50, "case2 0/0")
	expect(get_u8(0xF5CE+1) == 33, "case2 total 2/6")
	expect(get_u8(0xF604+1) == 67, "case2 total complement")
	cases += 1

	// 3. Negative total falls back to 50/50.
	reset()
	set_i32(0x8F52+0, -5)
	set_i32(0x8F16+0, 2)
	expect(m.team_stat_percentages(arena, 0), "case3 ok")
	expect(get_u8(0xF5DD+0) == 50 && get_u8(0xF609+0) == 50, "case3 negative")
	cases += 1

	// 4. 1/8 truncates to 12 and complements to 88.
	reset()
	set_i32(0x8F66+12, 1)
	set_i32(0x8F02+12, 7)
	expect(m.team_stat_percentages(arena, 3), "case4 ok")
	expect(get_u8(0xF613+3) == 12, "case4 1/8")
	expect(get_u8(0xF5D3+3) == 88, "case4 complement")
	cases += 1

	// 5. Class 3 runs index 3 twice and still writes index 4.
	reset()
	set_i32(0x8F52+16, 2)
	set_i32(0x8F16+16, 2)
	expect(m.team_stat_percentages(arena, 3), "case5 ok")
	expect(get_u8(0xF5DD+4) == 50, "case5 index 4")
	cases += 1

	// 6. Class outside 0..4 is rejected before any write.
	reset()
	expect(!m.team_stat_percentages(arena, 5), "case6 reject")
	expect(get_u8(0xF5DD) == 0, "case6 no write")
	cases += 1

	// 7. Percentage above 100 cannot occur for non-negative a <= total, but the
	//    byte arithmetic must still wrap like the original char store.
	reset()
	set_i32(0x8F52+0, 3)
	set_i32(0x8F16+0, 1)
	expect(m.team_stat_percentages(arena, 0), "case7 ok")
	expect(get_u8(0xF5DD) == 75 && get_u8(0xF609) == 25, "case7 3/4")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
