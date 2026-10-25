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
	input: m.Player_Loop_Input
	for k in 0..<40 {input.slot[k] = 0;if k%5 == 0 {input.flag_105[k] = 1}}
	cases := 0
	for seed in 0..<20 {
		s := r.seed_explicit(u32(seed))
		got := m.ball_player_loop_rng(&s, table[:], .Bits_24, input)
		if !got.ok {os.exit(3)}
		ref := r.seed_explicit(u32(seed))
		want_moved: [40]bool;want_value: [40]i32;draws := 0
		for i in 0..<40 {
			if input.slot[i] < 0 || input.flag_105[i] != 0 {continue}
			d3, _ := r.bounded(&ref, table[:], 3, .Bits_24);draws += 1
			if d3 != 0 {continue}
			d2, _ := r.bounded(&ref, table[:], 2, .Bits_24);draws += 1
			want_moved[i] = true;want_value[i] = d2
		}
		if s != ref || got.draws != draws {os.exit(3)}
		for i in 0..<40 {if got.moved[i] != want_moved[i] || got.value[i] != want_value[i] {os.exit(3)}}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
