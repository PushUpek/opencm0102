package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

put32 :: proc(a: []u8, at: int, v: u32) {for i in 0..<4 {a[at+i] = u8(v>>uint(i*8))}}

main :: proc() {
	a: [m.ARENA_LEN]u8
	player := m.PLAYERS
	match_at := 0x9000
	put32(a[:], player+0x19e, u32(m.FIXTURE_BASE + match_at))
	a[match_at+0xf582] = 1
	a[match_at+0x8eae] = 0
	cases := 0
	{
		r := m.apply_ball_out(a[:], player, {x = 4, y = 5, param_1 = 0})
		if !r.ok || r.result.handled {os.exit(3)}
		if a[match_at+0x8eae] != 0xff || a[match_at+0xf582] != 0 {os.exit(3)}
		cases += 1
	}
	{
		a[match_at+0x8eb2] = 0;a[match_at+0x8eae] = 0;a[match_at+0xf582] = 1
		r := m.apply_ball_out(a[:], player, {x = 4, y = -1, param_1 = 1})
		if !r.ok || !r.result.handled || a[match_at+0x8eb2] != 4 || a[match_at+0x8eae] != 0 {os.exit(3)}
		cases += 1
	}
	{
		a[match_at+0x8eb2] = 0;a[match_at+0x8eae] = 1;a[match_at+0xf582] = 1
		r := m.apply_ball_out(a[:], player, {x = 9, y = 5, param_1 = 1})
		if !r.ok || a[match_at+0x8eb2] != 2 || a[match_at+0x8eae] != 0 {os.exit(3)}
		cases += 1
	}
	{
		a[match_at+0x8eb2] = 3;a[match_at+0x8eae] = 1;a[match_at+0xf582] = 1
		r := m.apply_ball_out(a[:], player, {x = 4, y = -1, state = 3, side = 1, param_1 = 1})
		if !r.ok || a[match_at+0x8eb2] != 3 || a[match_at+0x8eae] != 1 || a[match_at+0xf582] != 1 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
