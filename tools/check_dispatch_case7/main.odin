package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		got := m.dispatch_case7({match_state = 6})
		if got.entered {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case7({match_state = 7, choice_found = true})
		if !got.entered || !got.unported_choice || got.boundary != 0x006fa250 {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case7({match_state = 7, side = 0, lane_side0 = 5, lane_side1 = 5})
		if !got.ok || !got.state_consumed || got.cell != 4 || got.lane != 3 || got.status != 0x37 {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case7({match_state = 7, side = 1, lane_side0 = 5, lane_side1 = 5})
		if !got.ok || got.cell != 4 || got.lane != 7 || got.status != 0x37 {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case7({match_state = 7, side = 0, lane_side0 = 0, lane_side1 = 9})
		if !got.ok || got.lane != -2 {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case7({match_state = 7, side = 1, lane_side0 = 0, lane_side1 = 9})
		if !got.ok || got.lane != 11 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
