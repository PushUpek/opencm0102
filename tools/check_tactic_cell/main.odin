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
		index := (4 + 0)*12 + 5
		if !ok || i32(low) != i32(grid[index]&0xf) || i32(high) != i32(grid[index]>>4) {os.exit(3)};cases += 1
	}
	{
		low, _, ok := m.tactic_cell(grid, -1, 12, 1, 1)
		index := (0 + (1+2)*9)*12 + 11
		if !ok || i32(low) != i32(grid[index]&0xf) {os.exit(3)};cases += 1
	}
	{
		_, _, ok := m.tactic_cell(grid[:10], 8, 11, 10, 1)
		if ok {os.exit(3)};cases += 1
	}
	{
		grid2 := make([]u8, 0x30000);defer delete(grid2)
		base := 0x1000
		slot := i8(3)
		off := base+0x188B+int(slot)*8
		grid2[off] = 0x00
		grid2[off+1] = 0x00
		grid2[off+2] = 0x02 // 0x20000
		grid2[off+3] = 0x00
		grid2[off+4] = 0x01
		grid2[off+5] = 0x00
		grid2[off+6] = 0x00
		grid2[off+7] = 0x00
		bits, ok := m.tactic_bits(grid2, base, slot)
		if !ok || bits&0x20000 == 0 || bits&0x100000000 == 0 {os.exit(3)}
		_, ok = m.tactic_bits(grid2, base, -1)
		if ok {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
