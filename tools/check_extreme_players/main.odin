package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8

fail :: proc(what: string) {
	fmt.eprintf("extreme-players: %s\n", what)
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

player_offset :: proc(side: u8, index: int) -> int {
	return (side == 0 ? 0x4796 : 0x6A6E)+index*0x1BE
}

set_player :: proc(side: u8, index: int, slot: i8, y: i8, role: u16) {
	at := player_offset(side, index)
	arena[at+0x19] = u8(slot)
	arena[at+0x27] = side
	arena[at+0x103] = u8(y)
	table := 0x22000+int(side)*0x1000
	if slot >= 0 && slot <= 10 {
		arena[table+int(slot)*2] = u8(role)
		arena[table+int(slot)*2+1] = u8(role >> 8)
	}
}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(0x8EBC, m.FIXTURE_BASE+0x22000)
	put_u32_at(0x8EC0, m.FIXTURE_BASE+0x23000)
	for side in u8(0) ..< 2 {
		for index in 0 ..< 20 {
			arena[player_offset(side, index)+0x19] = 0xFF
			arena[player_offset(side, index)+0x27] = side
		}
	}
}

main :: proc() {
	arena = make([]u8, 0x28000)
	cases := 0

	// 1. Side 0 minimum and maximum.
	reset()
	set_player(0, 0, 0, 5, 0)
	set_player(0, 1, 1, 9, 0)
	set_player(0, 2, 2, 2, 0)
	out := m.extreme_players(arena)
	expect(out.ok && out.min0 == player_offset(0, 2) && out.max0 == player_offset(0, 1), "case1 side0 extremes")
	expect(out.max1 == -1 && out.min1 == -1, "case1 side1 empty")
	expect(get_u32_at(0xF58E) == m.FIXTURE_BASE+u32(player_offset(0, 2)), "case1 min0 field")
	expect(get_u32_at(0xF596) == m.FIXTURE_BASE+u32(player_offset(0, 1)), "case1 max0 field")
	cases += 1

	// 2. Role word 1 excludes a player.
	reset()
	set_player(0, 0, 0, 5, 0)
	set_player(0, 1, 1, 9, 1)
	out = m.extreme_players(arena)
	expect(out.ok && out.max0 == player_offset(0, 0), "case2 role exclusion")
	cases += 1

	// 3. Inactive slot is skipped.
	reset()
	set_player(0, 0, 0, 5, 0)
	set_player(0, 2, -1, 2, 0)
	out = m.extreme_players(arena)
	expect(out.ok && out.min0 == player_offset(0, 0), "case3 inactive")
	cases += 1

	// 4. Slot 11 is eligible even with role word 1 (no role lookup).
	reset()
	set_player(0, 3, 11, 4, 0)
	out = m.extreme_players(arena)
	expect(out.ok && out.min0 == player_offset(0, 3) && out.max0 == player_offset(0, 3), "case4 slot 11")
	cases += 1

	// 5. Side 1 maximum and minimum.
	reset()
	set_player(1, 0, 0, 0, 0)
	set_player(1, 1, 1, 7, 0)
	set_player(1, 2, 2, 11, 0)
	out = m.extreme_players(arena)
	expect(out.ok && out.max1 == player_offset(1, 2) && out.min1 == player_offset(1, 0), "case5 side1 extremes")
	expect(get_u32_at(0xF592) == m.FIXTURE_BASE+u32(player_offset(1, 2)), "case5 max1 field")
	expect(get_u32_at(0xF59A) == m.FIXTURE_BASE+u32(player_offset(1, 0)), "case5 min1 field")
	cases += 1

	// 6. Invalid role table pointer.
	reset()
	set_player(0, 0, 0, 5, 0)
	put_u32_at(0x8EBC, 0)
	bad := m.extreme_players(arena)
	expect(!bad.ok, "case6 bad table")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
