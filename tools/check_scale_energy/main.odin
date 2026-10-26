package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
P :: 0x4796
CLUB :: 0x5000

fail :: proc(what: string) {
	fmt.eprintf("scale-energy: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

close :: proc(a, b: f32) -> bool {
	d := a-b
	if d < 0 {d = -d}
	return d < 0.0001
}

put_u32_at :: proc(at: int, v: u32) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
	arena[at+2] = u8(v >> 16)
	arena[at+3] = u8(v >> 24)
}

reset :: proc(energy: f32, attr: i8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	put_u32_at(P+0x1A2, transmute(u32)energy)
	put_u32_at(P+0x6D, m.FIXTURE_BASE+CLUB)
	arena[CLUB+0x5D] = u8(attr)
}

energy :: proc() -> f32 {
	bits := u32(arena[P+0x1A2]) | u32(arena[P+0x1A3])<<8 | u32(arena[P+0x1A4])<<16 | u32(arena[P+0x1A5])<<24
	return transmute(f32)bits
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. 50*0.5 = 25 falls to the 30 floor.
	reset(50.0, 10)
	expect(m.scale_energy(arena, P, 0.5), "case1 ok")
	expect(close(energy(), 30.0), "case1 floor")
	cases += 1

	// 2. 60*2 hits the 100 cap.
	reset(60.0, 10)
	expect(m.scale_energy(arena, P, 2.0), "case2 ok")
	expect(close(energy(), 100.0), "case2 cap")
	cases += 1

	// 3. 100*0.85 keeps 85.
	reset(100.0, 10)
	expect(m.scale_energy(arena, P, 0.85), "case3 ok")
	expect(close(energy(), 85.0), "case3 scale")
	cases += 1

	// 4. A high club attribute raises the floor.
	reset(10.0, 0)
	expect(m.scale_energy(arena, P, 0.1), "case4 ok")
	expect(close(energy(), 50.0), "case4 attr floor")
	cases += 1

	// 5. Missing club pointer.
	reset(50.0, 10)
	put_u32_at(P+0x6D, 0)
	expect(!m.scale_energy(arena, P, 0.5), "case5 club")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
