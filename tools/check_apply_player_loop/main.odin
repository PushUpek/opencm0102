package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	a: [m.ARENA_LEN]u8
	cases := 0
	{
		loop: m.Player_Loop_Result
		loop.moved[0] = true;loop.value[0] = 2
		n, ok := m.apply_player_loop(a[:], loop)
		if !ok || n != 1 || a[m.PLAYERS+0x2b] != 2 {os.exit(3)}
		cases += 1
	}
	{
		loop: m.Player_Loop_Result
		loop.moved[1] = true;loop.value[1] = 1
		loop.moved[39] = true;loop.value[39] = 3
		a[m.PLAYERS+1*m.STRIDE+0x2b] = 5
		n, ok := m.apply_player_loop(a[:], loop)
		if !ok || n != 2 || a[m.PLAYERS+1*m.STRIDE+0x2b] != 6 || a[m.PLAYERS+39*m.STRIDE+0x2b] != 3 {os.exit(3)}
		cases += 1
	}
	{
		loop: m.Player_Loop_Result
		n, ok := m.apply_player_loop(a[:], loop)
		if !ok || n != 0 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
