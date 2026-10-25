package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	if len(os.args) != 3 {os.exit(1)}
	tb, te := os.read_entire_file(os.args[2], context.allocator)
	if te != nil || len(tb) != 51000*4 {os.exit(2)}
	defer delete(tb)
	table: [51000]i32
	for &v, i in table {at := i*4;v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)}
	s, ok := m.match_load(os.args[1], table[:])
	if !ok {os.exit(2)}
	defer free(s)
	state := s.init.random
	extra := i8(s.fixture.arena[0x8eaa])
	got := m.penalty_prefix(&state, table[:], s.init.precision, extra)
	fmt.printf("extra=%d draw2000=%d draw1000=%d delta=%d draws=%d ok=%v\n", extra, got.draw_2000, got.draw_1000, got.delta, got.draws.count, got.ok)
	fmt.printf("state_after index=%d bias=%d\n", state.index, state.bias)
	fmt.printf("boundary=0x00700420 keeper_lookup_and_thresholds_not_ported\n")
}
