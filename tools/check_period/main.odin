package main

import "core:fmt"
import "core:encoding/json"
import "core:os"

import m "../../src/sim/match"

fail :: proc(name: string, got, want: m.Period_Result) {
	fmt.eprintf("period mismatch %s got=%v want=%v\n", name, got, want)
	os.exit(3)
}

check :: proc(name: string, got: m.Period_Result, want_kind: m.Period_Kind, want_code: u8, want_period, want_clock: i16, want_state: i8) {
	if got.kind != want_kind || got.code != want_code || got.period != want_period || got.clock != want_clock || got.state != want_state {
		fail(name, got, {kind = want_kind, code = want_code, period = want_period, clock = want_clock, state = want_state})
	}
}

check_half_time_live :: proc(path: string) {
	Fields :: struct {
		tick, period_end: i16,
		added, event: i8,
	}
	Call :: struct {
		entry, exit: Fields,
		result: u8,
	}
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil {os.exit(2)}
	defer delete(data)
	report: struct {boundary: i16, calls: []Call}
	if json.unmarshal(data,&report)!=nil || report.boundary!=495 || len(report.calls)==0 {os.exit(2)}
	transitions := 0
	for call in report.calls {
		input := m.Period_State{clock=call.entry.tick,period=call.entry.period_end,period_byte=call.entry.added,state=call.entry.event}
		if input.period != 495 || call.result > 1 {os.exit(2)}
		got := m.period_transition(&input)
		kind: m.Period_Kind = call.result==1 ? .HalfTime : .None
		check("live half-time",got,kind,call.result,call.exit.period_end,call.exit.tick,call.exit.event)
		if got.period_byte!=call.exit.added {fmt.eprintln("live half-time added time mismatch",got.period_byte,call.exit.added);os.exit(3)}
		transitions += int(got.kind==.HalfTime)
	}
	if transitions!=1 {os.exit(3)}
	fmt.printf("live_period_calls=%d transitions=%d mismatches=0\n",len(report.calls),transitions)
}

main :: proc() {
	if len(os.args)==3 && os.args[1]=="--half-time-live" {check_half_time_live(os.args[2]);return}
	cases := 0
	// Half-time: 495 -> 990, clock 495, side from +8EB6.
	{
		r := m.period_transition(&m.Period_State{period = 495, clock = 496, state = 0, next_side = 1, side = 0, has_possession = true})
		check("half-time", r, .HalfTime, 1, 990, 495, 8)
		if r.side != 1 || r.effects.commentary != 0x20F1 || r.effects.period_reset != 990 || !r.effects.period_reset_called || r.effects.player_resets != 40 || r.effects.reset_arg != 0 || !r.effects.possession_release || r.effects.next_side_after != 0 {fail("half-time effects", r, {})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 495, clock = 495, state = 0})
		check("half-time not yet", r, .None, 0, 495, 495, 0)
		cases += 1
	}
	// 990 without extra-time flag: full time, no marker.
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 991, state = 0})
		check("full-time", r, .FullTime, 4, 0, 991, 8)
		if r.effects.marker != 0 || r.effects.ratings_updates != 2 || r.effects.player_resets != 40 || r.effects.period_reset != 0 {fail("full-time effects", r, {})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 990, state = 0})
		check("full-time not yet", r, .None, 0, 990, 990, 0)
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 0, clock = 10, state = 0})
		check("period 0", r, .None, 4, 0, 10, 0)
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, period_byte = 5, state = 0})
		check("period byte", r, .FullTime, 4, 0, 1000, 8)
		cases += 1
	}
	// 990 draw with flags bit 2 and no handicap: extra time.
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, state = 0, next_side = 1, home = 1, away = 1, cvar1 = -1, meta_flags = 2})
		check("extra time draw", r, .ExtraTime, 2, 1155, 990, 8)
		if r.side != 1 || r.effects.commentary != 0x20F2 || r.effects.period_reset != 990 || !r.effects.period_reset_called || r.effects.next_side_after != 0 {fail("extra time effects", r, {})}
		cases += 1
	}
	// 990 win with flags bit 2: full time.
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, state = 0, home = 2, away = 1, cvar1 = -1, meta_flags = 2})
		check("extra time not needed", r, .FullTime, 4, 0, 1000, 8)
		cases += 1
	}
	// Handicap path: unequal scores end the match.
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, state = 0, home = 1, away = 0, cvar1 = 1, score_c = 0, meta_flags = 2})
		check("handicap unequal", r, .FullTime, 4, 0, 1000, 8)
		cases += 1
	}
	// Handicap path: equal scores continue when flags bit 4 is set.
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, state = 0, home = 0, away = 0, cvar1 = 1, score_c = 1, meta_flags = 2 | 4})
		check("handicap equal", r, .ExtraTime, 2, 1155, 990, 8)
		cases += 1
	}
	// Handicap path: bit 0x4000 also allows extra time.
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, state = 0, home = 0, away = 1, cvar1 = 1, score_c = 0, meta_flags = 2 | 0x4000})
		check("handicap 4000", r, .ExtraTime, 2, 1155, 990, 8)
		cases += 1
	}
	// Marker 4: flags bit 1 with equal handicap-adjusted score.
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, state = 0, home = 2, away = 1, cvar1 = -1, score_c = 0, meta_flags = 1})
		check("marker 4", r, .FullTime, 4, 0, 1000, 8)
		if r.effects.marker != 4 || r.effects.ratings_updates != 0 {fail("marker 4 effects", r, {})}
		cases += 1
	}
	// Marker 1: flags bit 0x20.
	{
		r := m.period_transition(&m.Period_State{period = 990, clock = 1000, state = 0, home = 2, away = 1, cvar1 = -1, score_c = 0, meta_flags = 0x20})
		check("marker 1", r, .FullTime, 4, 0, 1000, 8)
		if r.effects.marker != 1 || r.effects.ratings_updates != 0 {fail("marker 1 effects", r, {})}
		cases += 1
	}
	// 1155 flag +0x1A8 ends the match before the clock check.
	{
		r := m.period_transition(&m.Period_State{period = 1155, clock = 1155, state = 0, flag_1a8 = 1})
		check("extra time flag", r, .FullTime, 4, 1, 1155, 8)
		if r.effects.player_resets != 40 || r.effects.reset_arg != 1 || r.effects.period_reset != 1 || r.effects.ratings_updates != 2 {fail("extra time flag effects", r, {})}
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 1155, clock = 1155, state = 0})
		check("extra time not yet", r, .None, 0, 1155, 1155, 0)
		cases += 1
	}
	{
		r := m.period_transition(&m.Period_State{period = 1155, clock = 1156, state = 0, next_side = 1, side = 0, has_possession = true})
		check("extra time end", r, .ExtraTime, 3, 1320, 1155, 8)
		if r.side != 1 || r.effects.commentary != 0x20F3 || !r.effects.possession_release || r.effects.next_side_after != 0 {fail("extra time end effects", r, {})}
		cases += 1
	}
	// 1320 marker 4: level after extra time, no score difference.
	{
		r := m.period_transition(&m.Period_State{period = 1320, clock = 1400, state = 0, home = 1, away = 1, cvar1 = -1, meta_flags = 0x21, score_90_home = 1, score_90_away = 1})
		check("1320 marker 4", r, .FullTime, 4, 1, 1400, 8)
		if r.effects.marker != 4 || r.effects.ratings_updates != 0 || r.effects.period_reset != 1 || r.effects.player_resets != 40 {fail("1320 marker 4 effects", r, {})}
		cases += 1
	}
	// 1320 marker 1: flags bit 0x20.
	{
		r := m.period_transition(&m.Period_State{period = 1320, clock = 1400, state = 0, home = 1, away = 1, cvar1 = -1, meta_flags = 0x20, score_90_home = 1, score_90_away = 1})
		check("1320 marker 1", r, .FullTime, 4, 1, 1400, 8)
		if r.effects.marker != 1 || r.effects.ratings_updates != 0 {fail("1320 marker 1 effects", r, {})}
		cases += 1
	}
	// 1320 handicap path with bit 0x4000 cleared.
	{
		r := m.period_transition(&m.Period_State{period = 1320, clock = 1400, state = 0, home = 2, away = 1, cvar1 = 0, score_c = 1, meta_flags = 0x21, score_90_home = 2, score_90_away = 1})
		check("1320 handicap", r, .FullTime, 4, 1, 1400, 8)
		if r.effects.marker != 4 {fail("1320 handicap marker", r, {})}
		cases += 1
	}
	// 1320 handicap path with bit 0x4000 set: away must equal cvar1.
	{
		r := m.period_transition(&m.Period_State{period = 1320, clock = 1400, state = 0, home = 2, away = 0, cvar1 = 0, score_c = 2, meta_flags = 0x4001, score_90_home = 2, score_90_away = 0})
		check("1320 4000", r, .FullTime, 4, 1, 1400, 8)
		if r.effects.marker != 4 {fail("1320 4000 marker", r, {})}
		cases += 1
	}
	// 1320 score changed during extra time: ratings update, no marker.
	{
		r := m.period_transition(&m.Period_State{period = 1320, clock = 1400, state = 0, home = 1, away = 0, cvar1 = -1, meta_flags = 0x21, score_90_home = 0, score_90_away = 0})
		check("1320 diff", r, .FullTime, 4, 1, 1400, 8)
		if r.effects.marker != 0 || r.effects.ratings_updates != 2 {fail("1320 diff effects", r, {})}
		cases += 1
	}
	// 1320 flag +0x1A8 ends the match before the clock check.
	{
		r := m.period_transition(&m.Period_State{period = 1320, clock = 1320, state = 0, flag_1a8 = 1})
		check("1320 flag", r, .FullTime, 4, 1, 1320, 8)
		cases += 1
	}
	// 1320 not yet.
	{
		r := m.period_transition(&m.Period_State{period = 1320, clock = 1320, state = 0})
		check("1320 not yet", r, .None, 0, 1320, 1320, 0)
		cases += 1
	}
	// Period outside the four handled values reaches the error call.
	{
		r := m.period_transition(&m.Period_State{period = 600, clock = 900, state = 0})
		if r.kind != .Unported || r.address != 0x00944c9f {fail("outside branches", r, {kind = .Unported, address = 0x00944c9f})}
		cases += 1
	}
	// State 5 blocks every transition.
	{
		r := m.period_transition(&m.Period_State{period = 495, clock = 500, state = 5})
		check("state 5", r, .None, 0, 495, 500, 5)
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
	if len(os.args) == 2 {
		report := "{\n  \"format\": \"cm-g2-period-v1\",\n  \"cases\": 25,\n  \"mismatches\": 0,\n  \"branches\": [\"state=5\", \"period 0/1\", \"495 half-time\", \"990 full-time\", \"990 extra time (flagsbit2, handicap, 0x4000)\", \"990 markers 4/1\", \"1155 flag +0x1A8\", \"1155 extra-time end\", \"1320 marker 4/1\", \"1320 handicap 0x4000\", \"1320 score difference\", \"1320 flag +0x1A8\", \"outside branches\"],\n  \"source\": \"006BD930\",\n  \"note\": \"Full control flow of 006BD930. 006BE120, 006CE460, 40x006F5810, 006D6F70 and 006F0970 are returned as Period_Effects, not executed.\"\n}\n"
		if err := os.write_entire_file(os.args[1], report); err != nil {
			fmt.eprintf("write report: %v\n", err)
			os.exit(2)
		}
	}
}
