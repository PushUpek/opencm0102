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
	angles := make([]i16, 407*2);defer delete(angles)
	for i in 0..<len(angles) {angles[i] = i16(i)}
	cases := 0
	for seed in 0..<20 {
		s := r.seed_explicit(u32(seed))
		got := m.ball_place_rng(&s, table[:], .Bits_24, {x = 5, y = 5, side = 0, old_x = 4, old_y = 5, old_angle = 0, param3 = 3, angle_table = angles, counter = {1, 2}})
		if !got.ok {os.exit(3)}
		ref := r.seed_explicit(u32(seed))
		extra, _ := r.bounded(&ref, table[:], 4, .Bits_24)
		state_draw, _ := r.bounded(&ref, table[:], 4, .Bits_24)
		if got.extra_byte != u8(extra+1) || got.place.state != u8(state_draw) {os.exit(3)}
		if s != ref {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
