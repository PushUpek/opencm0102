package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	grid := make([]u8, 4000);defer delete(grid)
	for i in 0..<len(grid) {grid[i] = u8(i)}
	cases := 0
	{
		input := m.Tactic_Lookup_Input{match_side = 0, player_side = 0, ball_x = 4, ball_y = 5, slot = 0, cell_x = 4, cell_y = 5}
		flag := m.tactic_side_flag({match_side = 0, player_side = 0, ball_x = 4, ball_y = 5})
		low, high, ok := m.tactic_lookup(grid, input)
		// Original 006C2D03..006C2D35: y is added after the stride.
		index := 53 + i32(flag)*108
		if !ok || i32(low) != i32(grid[index]&0xf) || i32(high) != i32(grid[index]>>4) {os.exit(3)};cases += 1
	}
	{
		_, _, ok := m.tactic_lookup(grid[:10], {match_side = 0, player_side = 0, ball_x = 4, ball_y = 5, slot = 0, cell_x = 8, cell_y = 11})
		if ok {os.exit(3)};cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
