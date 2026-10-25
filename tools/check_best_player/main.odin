package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8

fail :: proc(what: string) {
	fmt.eprintf("best-player: %s\n", what)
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

put_i16_at :: proc(at: int, v: i16) {
	arena[at] = u8(v)
	arena[at+1] = u8(u16(v) >> 8)
}

get_u32_at :: proc(at: int) -> u32 {
	return u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
}

player_at :: proc(side: u8, index: int) -> int {return 0x4796+int(side)*0x22D8+index*0x1BE}

set_player :: proc(at: int, slot: i8, field20: i8, condition: i16, b6, b10, b12, b3: u8) {
	arena[at+0x19] = u8(slot)
	arena[at+0x20] = u8(field20)
	put_i16_at(at+0x35, condition)
	arena[at+6] = b6
	arena[at+0x10] = b10
	arena[at+0x0C] = b12
	arena[at+3] = b3
}

reset :: proc(nibble: u8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(0x4792, m.FIXTURE_BASE+0x6000)
	arena[0x6000+0x4D] = nibble
	for side in u8(0) ..< 2 {
		for index in 0 ..< 20 {
			arena[player_at(side, index)+0x19] = 0xFF
			arena[player_at(side, index)+0x20] = 0xFF
		}
	}
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. No candidates: nothing found and no store.
	reset(0)
	out := m.best_player_score(arena)
	expect(out.ok && !out.found && get_u32_at(0x477A) == 0, "case1 empty")
	cases += 1

	// 2. Higher score wins (135 vs 220).
	reset(0)
	set_player(player_at(0, 0), 0, -1, 100, 1, 0, 0, 0)
	set_player(player_at(0, 1), 0, -1, 100, 2, 0, 0, 1)
	out = m.best_player_score(arena)
	expect(out.ok && out.found && out.best == player_at(0, 1) && out.score == 220, "case2 higher score")
	cases += 1

	// 3. Equal scores keep the first candidate.
	reset(0)
	set_player(player_at(0, 0), 0, -1, 100, 1, 0, 0, 0)
	set_player(player_at(0, 1), 0, -1, 100, 1, 0, 0, 0)
	out = m.best_player_score(arena)
	expect(out.ok && out.best == player_at(0, 0), "case3 tie keeps first")
	cases += 1

	// 4. Higher score but a smaller float part does not replace.
	reset(0)
	set_player(player_at(0, 0), 0, -1, 5000, 1, 0, 0, 0) // score 35+5000, float 5
	set_player(player_at(0, 1), 0, -1, 100, 2, 0, 0, 1) // score 220, float 0
	out = m.best_player_score(arena)
	expect(out.ok && out.best == player_at(0, 0), "case4 float gate")
	cases += 1

	// 5. slot -1 with field20 != -1 is still a candidate.
	reset(0)
	set_player(player_at(0, 0), -1, 0, 100, 1, 0, 0, 0)
	out = m.best_player_score(arena)
	expect(out.ok && out.found && out.best == player_at(0, 0), "case5 field20")
	cases += 1

	// 6. Nibble 0 scans 11 entries: index 10 is included.
	reset(0)
	set_player(player_at(0, 10), 0, -1, 100, 1, 0, 0, 0)
	out = m.best_player_score(arena)
	expect(out.ok && out.found && out.best == player_at(0, 10), "case6 columns")
	cases += 1

	// 7. Final store from best+0x69.
	reset(0)
	p := player_at(0, 0)
	set_player(p, 0, -1, 100, 1, 0, 0, 0)
	put_u32_at(p+0x69, m.FIXTURE_BASE+0x7000)
	put_u32_at(0x7000, 0xDEADBEEF)
	out = m.best_player_score(arena)
	expect(out.ok && out.stored_ok && out.stored == 0xDEADBEEF, "case7 store")
	expect(get_u32_at(0x477A) == 0xDEADBEEF, "case7 match field")
	cases += 1

	// 8. Missing scoreboard pointer.
	reset(0)
	put_u32_at(0x4792, 0)
	bad := m.best_player_score(arena)
	expect(!bad.ok, "case8 bad pointer")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
