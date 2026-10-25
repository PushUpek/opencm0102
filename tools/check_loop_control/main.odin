package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		c := m.Clock_State{unit = 0, sub = -1, sched_byte = -1}
		p := m.Period_State{period = 495, clock = 0, period_byte = 0}
		r := m.loop_control(&c, &p, 12)
		if r.stopped || r.ticks != 12 || r.units != 11 || r.period_calls != 11 {os.exit(3)}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 0, sub = -1, sched_byte = -1}
		p := m.Period_State{period = 495, clock = 0, period_byte = 0}
		r := m.loop_control(&c, &p, 55)
		if r.stopped || r.ticks != 55 || r.units != 54 {os.exit(3)}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 990, sub = 0, sched_byte = -1}
		p := m.Period_State{period = 990, clock = 990, period_byte = 0}
		r := m.loop_control(&c, &p, 55)
		if !r.stopped || r.kind != .FullTime || r.ticks != 1 || p.period != 0 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
