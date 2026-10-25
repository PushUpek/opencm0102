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
		got := m.dispatch_case4(&s, table[:], .Bits_24, {match_state = 3})
		if got.entered {os.exit(3)}
		cases += 1
	}
	{
		s := r.seed_explicit(1)
		got := m.dispatch_case4(&s, table[:], .Bits_24, {match_state = 4, side = 0, choice_found = true})
		if !got.entered || !got.unported_choice {os.exit(3)}
		cases += 1
	}
	for seed in 0..<20 {
		s := r.seed_explicit(u32(seed))
		got := m.dispatch_case4(&s, table[:], .Bits_24, {match_state = 4, side = 0})
		if !got.ok || !got.state_consumed || got.status != 0x5a || got.cell < 0 || got.cell > 7 || got.lane < 6 || got.lane > 8 {os.exit(3)}
		ref := r.seed_explicit(u32(seed))
		a, _ := r.bounded(&ref, table[:], 7, .Bits_24)
		b, _ := r.bounded(&ref, table[:], 3, .Bits_24)
		if got.cell != i8(7-a) || got.lane != i8(b+6) || s != ref {os.exit(3)}
		cases += 1
	}
	{
		s := r.seed_explicit(0)
		got := m.dispatch_case4(&s, table[:], .Bits_24, {match_state = 4, side = 1})
		if !got.ok || got.lane < 3 || got.lane > 5 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
