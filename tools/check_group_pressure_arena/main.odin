package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	a: [m.ARENA_LEN]u8
	cases := 0
	{
		roles: [20]u32
		v, ok := m.group_pressure_arena(a[:], roles)
		if !ok || v != 6 {os.exit(3)}
		cases += 1
	}
	{
		a[0x6a87] = 0;a[0x6b71] = 10
		roles: [20]u32
		v, ok := m.group_pressure_arena(a[:], roles)
		if !ok || v != 10 {os.exit(3)}
		cases += 1
	}
	{
		a[0x6a87] = 0;a[0x6b71] = 10
		roles: [20]u32;roles[0] = 1
		v, ok := m.group_pressure_arena(a[:], roles)
		if !ok || v != 6 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
