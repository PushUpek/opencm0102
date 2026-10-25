package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	defer delete(db)
	table: [108]f32
	for &v, i in table {at := i*4;bits := u32(db[at])|u32(db[at+1])<<8|u32(db[at+2])<<16|u32(db[at+3])<<24;v = transmute(f32)bits}
	cases := 0
	{
		r := m.boundary_reaction(table[:], 4, 5, 0, proc "contextless" (int) -> int {return 1})
		if !r.triggered || r.state != 7 || !r.match_side || r.ball_x != 4 || r.ball_y != 5 {os.exit(3)};cases += 1
	}
	{
		r := m.boundary_reaction(table[:], 4, 5, 0, proc "contextless" (int) -> int {return 0})
		if r.triggered || r.state != 0 {os.exit(3)};cases += 1
	}
	{
		r := m.boundary_reaction(table[:], 8, 11, 1, proc "contextless" (d: int) -> int {return 2})
		if !r.triggered || r.state != 7 || r.match_side {os.exit(3)};cases += 1
	}
	{
		c := u8(2);apps := u8(5);busy := i8(3)
		m.boundary_counters(&c, &apps, &busy)
		if c != 3 || apps != 6 || busy != 2 {os.exit(3)};cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
