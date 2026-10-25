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
	place := m.Ball_Place_Result{x = 3, y = 7, side = 1, state = 2, angle = 0x1234, counter = {5, 6}}
	cases := 0
	if !m.apply_ball_place_result(a[:], player, place, 9) {os.exit(3)}
	if a[match_at+0x8ea7] != 3 || a[match_at+0x8ea8] != 7 || a[match_at+0x8ea9] != 2 {os.exit(3)}
	if a[match_at+0x8eaa] != 9 || a[match_at+0x8eab] != 1 {os.exit(3)}
	if a[match_at+0x8ed8] != 0x34 || a[match_at+0x8ed9] != 0x12 {os.exit(3)}
	if a[match_at+0x8d46] != 5 || a[match_at+0x8d47] != 6 {os.exit(3)}
	cases += 1
	put32(a[:], player+0x19e, 0x1000)
	if m.apply_ball_place_result(a[:], player, place, 0) {os.exit(3)}
	cases += 1
	if m.apply_ball_place_result(a[:], -1, place, 0) {os.exit(3)}
	cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
