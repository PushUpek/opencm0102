package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		got := m.dispatch_default(2, 4, 0)
		if got.entered {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_default(0, 4, 0)
		if !got.entered || got.state_cleared || !got.skip_preparation || got.lane != 11 || got.boundary != 0x71101c {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_default(9, 4, 1)
		if !got.entered || !got.skip_preparation || got.lane != 0 || got.boundary != 0x71101c {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_default(1, 3, 0)
		if !got.entered || got.skip_preparation || got.boundary != 0x710abd {os.exit(3)}
		cases += 1
	}
	{
		got := m.dispatch_default(8, 4, 0)
		if got.entered {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
