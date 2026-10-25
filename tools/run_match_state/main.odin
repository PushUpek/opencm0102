package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	if len(os.args) != 3 {
		fmt.eprintln("usage: run_match_state <fixture> <random-table>")
		os.exit(1)
	}
	tb, te := os.read_entire_file(os.args[2], context.allocator)
	if te != nil || len(tb) != 51000*4 {
		fmt.eprintln("bad random table")
		os.exit(2)
	}
	defer delete(tb)
	table: [51000]i32
	for &v, i in table {
		at := i*4
		v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)
	}
	state, ok := m.match_load(os.args[1], table[:])
	if !ok {
		if state != nil {fmt.eprintf("state error: %s\n", state.init.error)}
		os.exit(2)
	}
	defer free(state)
	state2, ok2 := m.match_load(os.args[1], table[:])
	if !ok2 {
		fmt.eprintln("second load failed")
		os.exit(2)
	}
	defer free(state2)
	d1 := m.match_digest(state)
	d2 := m.match_digest(state2)
	fmt.printf("subject=%d clock=%d captured_clock=%d period=%d captured_period=%d score=%d-%d possession=0x%08x\n",
		state.model.subject, state.clock, state.captured_clock, state.period, state.captured_period,
		state.score_home, state.score_away, state.possession)
	fmt.printf("players=%d tactics=%d cells=%d clubs=%d entries=%d random=(%d,%d,%d) precision=%d\n",
		state.init.players, state.init.tactics, state.init.cells, state.init.clubs, state.init.entries,
		state.model.random.crt, state.model.random.index, state.model.random.bias, state.model.precision)
	fmt.printf("fixture_sha256=%.64s digest=0x%016x repeat=0x%016x identical=%v missing=%d\n",
		state.fixture_sha256[:], d1, d2, d1 == d2, state.init.missing_count)
	for i in 0..<state.init.missing_count {
		fmt.printf("missing[%d]=%s\n", i, state.init.missing[i])
	}
}
