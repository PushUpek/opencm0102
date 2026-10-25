package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"
import r "../../src/sim/random"

put32 :: proc(a: []u8, at: int, v: u32) {for i in 0..<4 {a[at+i] = u8(v>>uint(i*8))}}

main :: proc() {
	tb, te := os.read_entire_file("build/random-table.bin", context.allocator)
	if te != nil || len(tb) != 51000*4 {os.exit(2)}
	defer delete(tb)
	table: [51000]i32
	for &v, i in table {at := i*4;v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)}
	a: [m.ARENA_LEN]u8
	player := m.PLAYERS
	match_at := 0x9000
	put32(a[:], player+0x19e, u32(m.FIXTURE_BASE + match_at))
	angles := make([]i16, 407*2);defer delete(angles)
	for i in 0..<len(angles) {angles[i] = i16(i)}
	cases := 0
	for seed in 0..<20 {
		s := r.seed_explicit(u32(seed))
		a[match_at+0x8eb2] = 0;a[match_at+0x8eae] = 0
		j := m.Ball_Jitter_RNG_Input{old_x = 4, old_y = 5, param3 = 2, param5 = 0}
		base := m.Ball_Place_RNG_Input{side = 0, old_x = 4, old_y = 5, old_angle = 0, param3 = 2, angle_table = angles}
		loop: m.Player_Loop_Input
		loop.slot[0] = 0;loop.slot[1] = 0
		got := m.ball_full_rng(a[:], player, false, j, base, loop, &s, table[:], .Bits_24)
		if !got.ok {os.exit(3)}
		if s == r.seed_explicit(u32(seed)) {os.exit(3)}
		if a[match_at+0x8ea7] != u8(got.place.place.x) || a[match_at+0x8ea8] != u8(got.place.place.y) {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
