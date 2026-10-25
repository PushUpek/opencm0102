package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	a: [m.ARENA_LEN]u8
	p := m.PLAYERS
	a[p+0x27] = 1
	if v, ok := m.player_side(a[:], p); !ok || v != 1 {os.exit(3)}
	a[p+0x27] = 0
	if v, ok := m.player_side(a[:], p); !ok || v != 0 {os.exit(3)}
	if _, ok := m.player_side(a[:], -1); ok {os.exit(3)}
	fmt.printf("cases=3 mismatches=0\n")
}
