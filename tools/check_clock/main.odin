package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

fail :: proc(name: string, got, want: m.Clock_Result) {
	fmt.eprintf("clock mismatch %s got=%v want=%v\n", name, got, want)
	os.exit(3)
}

main :: proc() {
	cases := 0
	{
		c := m.Clock_State{unit = 0, sub = -1, sched_byte = -1}
		r := m.clock_tick(&c)
		if r.kind != .None || c.sub != 0 || c.unit != 0 {fail("sub -1 -> none", r, {kind = .None})}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 0, sub = -1, sched_byte = -1}
		_ = m.clock_tick(&c)
		r := m.clock_tick(&c)
		if r.kind != .Period || r.address != 0x006bd930 || c.unit != 1 || c.sub != 0 {fail("first period", r, {kind = .Period, unit = 1})}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 0, sub = -1, sched_byte = -1}
		for _ in 0..<11 {_ = m.clock_tick(&c)}
		if c.unit != 10 {fmt.eprintf("11 ticks gave unit %d\n", c.unit); os.exit(3)}
		_ = m.clock_tick(&c)
		if c.unit != 11 {fmt.eprintf("12 ticks gave unit %d\n", c.unit); os.exit(3)}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 990, sub = 0, sched_byte = 90}
		r := m.clock_tick(&c)
		if r.kind != .Period {fail("sched at 990", r, {kind = .Period})}
		c.unit = 991
		c.sub = 0
		r = m.clock_tick(&c)
		if r.kind != .ScheduledEnd || r.code != 0x217b {fail("sched at 991", r, {kind = .ScheduledEnd, code = 0x217b})}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 5, sub = 0, sched_byte = -1, flag_8ebb = 1}
		r := m.clock_tick(&c)
		if r.kind != .Flagged || r.address != 0x006ce460 || c.unit != 5 {fail("8ebb flag", r, {kind = .Flagged, address = 0x006ce460})}
		cases += 1
	}
	{
		c := m.Clock_State{unit = 0, sub = -1, sched_byte = -1, flag_1a8 = 1}
		r := m.clock_tick(&c)
		if r.kind != .Period || c.unit != 1 {fail("1a8 forces slow branch", r, {kind = .Period, unit = 1})}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
