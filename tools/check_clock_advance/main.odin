package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		c := m.Clock_State{unit = 0, sub = -1, sched_byte = -1}
		p := m.Period_State{period = 495, clock = 0, period_byte = 0}
		a := m.advance_clock(&c, &p, 12)
		if a.ticks != 12 || a.units != 11 || a.period_calls != 11 || a.kind != .None {
			fmt.eprintf("12 ticks got %v c=%v\n", a, c);os.exit(3)
		}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 495, sub = 0, sched_byte = -1}
		p := m.Period_State{period = 495, clock = 495, period_byte = 0, next_side = 1}
		a := m.advance_clock(&c, &p, 1)
		if a.kind != .HalfTime || c.unit != 496 || p.period != 990 || p.clock != 495 || p.state != 8 {
			fmt.eprintf("half-time got %v c=%v p=%v\n", a, c, p);os.exit(3)
		}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 990, sub = 0, sched_byte = -1}
		p := m.Period_State{period = 990, clock = 990, period_byte = 0}
		a := m.advance_clock(&c, &p, 1)
		if a.kind != .FullTime || c.unit != 991 || p.period != 0 || p.state != 8 {
			fmt.eprintf("full-time got %v c=%v p=%v\n", a, c, p);os.exit(3)
		}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
