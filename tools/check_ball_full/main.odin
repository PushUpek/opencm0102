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
	table := make([]i16, 407*2);defer delete(table)
	base := m.Ball_Place_Input{side = 0, old_x = 4, old_y = 5, old_angle = 0, draw_state = 0, angle_table = table}
	zero_j := m.Ball_Jitter_Input{old_x = 4, old_y = 5, param5 = 0, draws = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}, draw_count = 4}
	cases := 0
	{
		a[match_at+0xf582] = 1
		r := m.ball_full_action(a[:], player, true, zero_j, base, {})
		if !r.ok || !r.release_called || !r.release_ok || r.out.result.handled {os.exit(3)}
		if a[match_at+0xf582] != 0 {os.exit(3)}
		cases += 1
	}
	{
		a[match_at+0x8eb2] = 0;a[match_at+0x8eae] = 0
		j := m.Ball_Jitter_Input{old_x = 1, old_y = 5, param5 = 0, draw4 = 1, draws = {2, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}, draw_count = 2}
		r := m.ball_full_action(a[:], player, false, j, base, {})
		if !r.ok || r.release_called || !r.out.result.handled || a[match_at+0x8eb2] != 2 || a[match_at+0x8eae] != 1 {os.exit(3)}
		cases += 1
	}
	{
		a[match_at+0x8eb2] = 0;a[match_at+0x8eae] = 0
		li: m.Player_Loop_Input
		li.slot[0] = 0;li.draw3[0] = 0;li.draw2[0] = 1
		r := m.ball_full_action(a[:], player, false, zero_j, base, li)
		if !r.loop.moved[0] || r.loop.value[0] != 1 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
