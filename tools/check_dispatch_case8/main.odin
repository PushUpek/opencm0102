package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		got := m.dispatch_case8(7)
		if got.entered {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case8(8)
		if !got.entered || !got.state_consumed || !got.falls_to_default || got.boundary != 0x710abd {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_case8(0)
		if got.entered {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
