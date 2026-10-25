package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	grid := make([]u8, 4000);defer delete(grid)
	for i in 0..<len(grid) {grid[i] = u8(i)}
	cases := 0
	{
		low, high, ok := m.tactic_cell(grid, 4, 5, 0, 0)
		index := (4 + 0 + 5)*12
		if !ok || i32(low) != i32(grid[index]&0xf) || i32(high) != i32(grid[index]>>4) {os.exit(3)};cases += 1
	}
	{
		low, _, ok := m.tactic_cell(grid, -1, 12, 1, 1)
		index := (0 + (1+2)*9 + 11)*12
		if !ok || i32(low) != i32(grid[index]&0xf) {os.exit(3)};cases += 1
	}
	{
		_, _, ok := m.tactic_cell(grid[:10], 8, 11, 10, 1)
		if ok {os.exit(3)};cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
