package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	check :: proc(name: string, got_x, got_y, want_x, want_y: i8) {
		if got_x != want_x || got_y != want_y {fmt.eprintf("cell %s got=(%d,%d) want=(%d,%d)\n", name, got_x, got_y, want_x, want_y);os.exit(3)}
	}
	x, y := m.clamp_ball_cell(4, 5);check("inside", x, y, 4, 5);cases += 1
	x, y = m.clamp_ball_cell(-1, -1);check("low", x, y, 0, 0);cases += 1
	x, y = m.clamp_ball_cell(9, 12);check("high", x, y, 8, 11);cases += 1
	x, y = m.clamp_ball_cell(0, 11);check("edge", x, y, 0, 11);cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
