package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	a: [m.ARENA_LEN]u8
	p := m.PLAYERS
	cases := 0
	a[p+0x2b] = 3
	if !m.player_busy_add(a[:], p, 2) || a[p+0x2b] != 5 {os.exit(3)}
	cases += 1
	a[p+0x2b] = 255
	if !m.player_busy_add(a[:], p, 1) || a[p+0x2b] != 0 {os.exit(3)}
	cases += 1
	a[p+0x2b] = 7
	if !m.player_busy_add(a[:], p, 0) || a[p+0x2b] != 7 {os.exit(3)}
	cases += 1
	if m.player_busy_add(a[:], -1, 1) {os.exit(3)}
	cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
