package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	a: [m.ARENA_LEN]u8
	p := m.PLAYERS
	cases := 0
	a[p+0x2b] = 0
	{
		got := m.cleanup_entry_busy(a[:], p)
		if !got.ok || got.busy != 1 || got.boundary != 0x6fad40 {os.exit(3)}
		cases += 1
	}
	a[p+0x2b] = 255
	{
		got := m.cleanup_entry_busy(a[:], p)
		if !got.ok || got.busy != 0 {os.exit(3)}
		cases += 1
	}
	{
		got := m.cleanup_entry_busy(a[:], -1)
		if got.ok {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
