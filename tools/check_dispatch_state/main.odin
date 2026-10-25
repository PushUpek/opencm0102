package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"
import r "../../src/sim/random"

main :: proc() {
	tb, te := os.read_entire_file("build/random-table.bin", context.allocator)
	if te != nil || len(tb) != 51000*4 {os.exit(2)}
	defer delete(tb)
	table: [51000]i32
	for &v, i in table {at := i*4;v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)}
	cases := 0
	for st in ([]i8{2, 3, 4, 5, 6, 7, 8}) {
		s := r.seed_explicit(0)
		input := m.Dispatcher_Input{match_state = st, side = 0, ball_x = 4, ball_y = 5, lane_side0 = 5, lane_side1 = 5}
		got := m.dispatch_state(&s, table[:], .Bits_24, input)
		want: m.Dispatcher_Kind = .Case2
		switch st {case 3:want=.Case3;case 4:want=.Case4;case 5:want=.Case5;case 6:want=.Case6;case 7:want=.Case7;case 8:want=.Case8}
		if got.kind != want {fmt.eprintf("state %d got %v\n", st, got.kind);os.exit(3)}
		if st != 8 && !got.ok {fmt.eprintf("state %d not ok\n", st);os.exit(3)}
		cases += 1
	}
	{
		s := r.seed_explicit(0)
		got := m.dispatch_state(&s, table[:], .Bits_24, {match_state = 0, param1 = 4, side = 0})
		if got.kind != .Default || got.boundary != 0x71101c {os.exit(3)}
		cases += 1
	}
	{
		s := r.seed_explicit(0)
		got := m.dispatch_state(&s, table[:], .Bits_24, {match_state = 1, param1 = 3})
		if got.kind != .Default || got.boundary != 0x710abd {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
