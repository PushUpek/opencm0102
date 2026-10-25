package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	table := make([]f32, 108);defer delete(table)
	for i in 0..<len(table) {table[i] = f32(i)}
	cases := 0
	if m.path_distance(table, 0, 0, 0, 0) != 0 {os.exit(3)};cases += 1
	if m.path_distance(table, 8, 11, 0, 0) != 107 {os.exit(3)};cases += 1
	if m.path_distance(table, 9, 0, 0, 0) != 1000 {os.exit(3)};cases += 1
	if m.path_distance(table, 0, 12, 0, 0) != 1000 {os.exit(3)};cases += 1
	if m.path_distance(table, -1, -1, 0, 0) != 10 {os.exit(3)};cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
