package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

fail :: proc(name: string, got, want: m.Period_Result) {
	fmt.eprintf("period mismatch %s got=%v want=%v\n", name, got, want)
	os.exit(3)
}

main :: proc() {
	cases := 0
	{
		r := m.period_transition(&m.Period_State{period = 495, clock = 496, state = 0, next_side = 1, side = 0})
		if r.kind != .HalfTime || r.code != 1 || r.period != 990 || r.clock != 495 || r.state != 8 || r.side != 1 {fail("half-time", r, {kind = .HalfTime, code = 1, period = 990, clock = 495, state = 8, side = 1})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 495, clock = 495, state = 0})
		if r.kind != .None || r.code != 0 {fail("half-time not yet", r, {kind = .None, code = 0})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 991, state = 0})
		if r.kind != .FullTime || r.code != 4 || r.period != 0 || r.state != 8 {fail("full-time", r, {kind = .FullTime, code = 4, period = 0, state = 8})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 990, state = 0})
		if r.kind != .None || r.code != 0 {fail("full-time not yet", r, {kind = .None, code = 0})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 0, clock = 10, state = 0})
		if r.kind != .None || r.code != 4 {fail("period 0", r, {kind = .None, code = 4})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, period_byte = 5, state = 0})
		if r.kind != .FullTime || r.code != 4 {fail("period byte", r, {kind = .FullTime, code = 4})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 1155, clock = 1155, state = 0})
		if r.kind != .None || r.code != 0 {fail("extra time not yet", r, {kind = .None, code = 0})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 1155, clock = 1156, state = 0, next_side = 1, side = 0})
		if r.kind != .ExtraTime || r.code != 3 || r.period != 1320 || r.clock != 1155 || r.state != 8 || r.side != 1 {fail("extra time end", r, {kind = .ExtraTime, code = 3, period = 1320, clock = 1155, state = 8, side = 1})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 1320, clock = 1400, state = 0})
		if r.kind != .Unported || r.address != 0x006bdfe5 {fail("penalties", r, {kind = .Unported, address = 0x006bdfe5})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 495, clock = 500, state = 5})
		if r.kind != .None || r.code != 0 {fail("state 5", r, {kind = .None, code = 0})}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
	if len(os.args) == 2 {
		report := "{\n  \"format\": \"cm-g2-period-v1\",\n  \"cases\": 10,\n  \"mismatches\": 0,\n  \"branches\": [\"state=5\", \"period 0/1\", \"495 half-time\", \"990 full-time\", \"period_byte\", \"1155 extra-time end\", \"1320 unported\"],\n  \"source\": \"006BD930\",\n  \"note\": \"Static port of normal half-time, full-time and extra-time-first-half end.  Commentary, 006CE460, score copies and player resets are explicit boundaries.\"\n}\n"
		if err := os.write_entire_file(os.args[1], report); err != nil {
			fmt.eprintf("write report: %v\n", err)
			os.exit(2)
		}
	}
}
