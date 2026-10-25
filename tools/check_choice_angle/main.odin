package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	table := make([]i16, 407);defer delete(table)
	for i in 0..<len(table) {table[i] = i16(i)}
	cases := 0
	{
		v, ok := m.choice_angle(table, 99, 4, 5, 4, 5)
		if !ok || v != 99 {os.exit(3)}
		cases += 1
	}
	{
		v, ok := m.choice_angle(table, 0, 4, 5, 5, 5)
		if !ok || v != 24 {os.exit(3)}
		cases += 1
	}
	{
		v, ok := m.choice_angle(table, 0, 4, 5, 4, 6)
		if !ok || v != 1 {os.exit(3)}
		cases += 1
	}
	{
		_, ok := m.choice_angle(table, 0, 0, 0, 20, 0)
		if ok {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
