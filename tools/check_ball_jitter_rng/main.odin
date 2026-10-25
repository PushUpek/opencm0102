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
	for &v, i in table {
		at := i*4
		v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)
	}
	cases := 0
	for seed in 0..<20 {
		s := r.seed_explicit(u32(seed))
		input := m.Ball_Jitter_RNG_Input{old_x = 4, old_y = 5, param3 = 3, param5 = 0}
		got := m.ball_jitter_rng(&s, table[:], .Bits_24, input)
		if !got.ok || got.loops != 1 {os.exit(3)}
		ref := r.seed_explicit(u32(seed))
		a, _ := r.bounded(&ref, table[:], 4, .Bits_24)
		b, _ := r.bounded(&ref, table[:], 4, .Bits_24)
		c, _ := r.bounded(&ref, table[:], 4, .Bits_24)
		d, _ := r.bounded(&ref, table[:], 4, .Bits_24)
		want_x := i8(4 - a + b)
		want_y := i8(5 - c + d)
		if got.x != want_x || got.y != want_y {os.exit(3)}
		if s != ref {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
