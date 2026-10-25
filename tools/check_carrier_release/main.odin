package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

put32 :: proc(a: []u8, at: int, v: u32) {for i in 0..<4 {a[at+i] = u8(v>>uint(i*8))}}

main :: proc() {
	a: [m.ARENA_LEN]u8
	player := m.PLAYERS
	match_at := 0x9000
	put32(a[:], player+0x19e, u32(m.FIXTURE_BASE + match_at))
	a[player+0x29] = 1;a[player+0x2a] = 2
	a[player+0x19c] = 3;a[player+0x19d] = 4
	a[match_at+0x4786] = 1;a[match_at+0x8eae] = 1;a[match_at+0xf582] = 1;a[match_at+0x1a7] = 1
	cases := 0
	if !m.carrier_release(a[:], player) {os.exit(3)}
	for i in 0..<4 {if a[match_at+0x4786+i] != 0 || a[match_at+0xf582+i] != 0 {os.exit(3)}}
	if a[match_at+0x8eae] != 0xff || a[match_at+0x1a7] != 0 {os.exit(3)}
	if a[player+0x29] != 0 || a[player+0x2a] != 0 || a[player+0x19c] != 0 || a[player+0x19d] != 0 {os.exit(3)}
	cases += 1
	put32(a[:], player+0x19e, 0x1000)
	if m.carrier_release(a[:], player) {os.exit(3)}
	cases += 1
	if m.carrier_release(a[:], -1) {os.exit(3)}
	cases += 1
	put32(a[:], player+0x19e, u32(m.FIXTURE_BASE + m.ARENA_LEN - 4))
	if m.carrier_release(a[:], player) {os.exit(3)}
	cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
