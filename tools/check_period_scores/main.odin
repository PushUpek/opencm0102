package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

put32 :: proc(a: []u8, at: int, v: u32) {for i in 0..<4 {a[at+i] = u8(v>>uint(i*8))}}

main :: proc() {
	a: [m.ARENA_LEN]u8
	meta := 0x9000
	put32(a[:], 0x4792, u32(m.FIXTURE_BASE + meta))
	a[0xf5bd] = 3;a[0xf5f3] = 1
	cases := 0
	for p in ([]i16{990, 495, 1155, 1320}) {
		if !m.copy_period_scores(a[:], p) {os.exit(3)}
		base := p == 990 ? 0x43 : p == 495 ? 0x45 : 0x47
		if a[meta+base] != 3 || a[meta+base+1] != 1 {os.exit(3)}
		cases += 1
	}
	if m.copy_period_scores(a[:], 123) {os.exit(3)}
	cases += 1
	put32(a[:], 0x4792, 0x1000)
	if m.copy_period_scores(a[:], 990) {os.exit(3)}
	cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
