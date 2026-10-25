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
	{
		s := r.seed_explicit(1)
		got := m.dispatch_case5(&s, table[:], .Bits_24, 4)
		if got.entered {os.exit(3)}
		cases += 1
	}
	code5 := 0
	for seed in 0..<200 {
		s := r.seed_explicit(u32(seed))
		got := m.dispatch_case5(&s, table[:], .Bits_24, 5)
		if !got.ok || !got.state_consumed || got.boundary != 0x713cbe {os.exit(3)}
		ref := r.seed_explicit(u32(seed))
		d, _ := r.bounded(&ref, table[:], 100, .Bits_24)
		if got.draw_100 != d || s != ref {os.exit(3)}
		if d == 0 {
			if got.code != 5 {os.exit(3)}
			code5 += 1
		} else if got.code != 1 {os.exit(3)}
		cases += 1
	}
	if code5 == 0 {os.exit(3)}
	fmt.printf("cases=%d code5=%d mismatches=0\n", cases, code5)
}
