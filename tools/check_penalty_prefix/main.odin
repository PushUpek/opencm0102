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
	for seed in 0..<20 {
		s := r.seed_explicit(u32(seed))
		got := m.penalty_prefix(&s, table[:], .Bits_24, 3)
		if !got.ok {os.exit(3)}
		ref := r.seed_explicit(u32(seed))
		a, _ := r.bounded(&ref, table[:], 2000, .Bits_24)
		b, _ := r.bounded(&ref, table[:], 1000, .Bits_24)
		if got.draw_2000 != a || got.draw_1000 != b || got.delta != (b-a)*4 {os.exit(3)}
		if s != ref {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
