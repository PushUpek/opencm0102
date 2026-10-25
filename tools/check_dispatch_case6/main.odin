package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		got := m.dispatch_case6({match_state = 5})
		if got.entered {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case6({match_state = 6, near_goal_branch = true})
		if !got.entered || !got.unported_near_goal || got.boundary != 0x713cbe {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case6({match_state = 6, choice_found = true})
		if !got.entered || !got.unported_choice {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case6({match_state = 6, side = 0, lane_side0 = 5, lane_side1 = 5})
		if !got.ok || !got.state_consumed || got.cell != 4 || got.lane != 3 || got.status != 0x37 {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case6({match_state = 6, side = 1, lane_side0 = 5, lane_side1 = 5})
		if !got.ok || got.cell != 4 || got.lane != 7 || got.status != 0x37 {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case6({match_state = 6, side = 0, lane_side0 = 0, lane_side1 = 9})
		if !got.ok || got.lane != -2 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
