package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		i: m.Player_Loop_Input
		for k in 0..<40 {i.slot[k] = i16(k);i.draw3[k] = 1}
		r := m.ball_player_loop(i)
		for k in 0..<40 {if r.moved[k] {os.exit(3)}}
		cases += 1
	}
	{
		i: m.Player_Loop_Input
		i.slot[0] = 0;i.draw3[0] = 0;i.draw2[0] = 1
		r := m.ball_player_loop(i)
		if !r.moved[0] || r.value[0] != 1 {os.exit(3)}
		cases += 1
	}
	{
		i: m.Player_Loop_Input
		i.slot[0] = -1;i.draw3[0] = 0
		r := m.ball_player_loop(i)
		if r.moved[0] {os.exit(3)}
		cases += 1
	}
	{
		i: m.Player_Loop_Input
		i.slot[0] = 0;i.flag_105[0] = 1;i.draw3[0] = 0
		r := m.ball_player_loop(i)
		if r.moved[0] {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
