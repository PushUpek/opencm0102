package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"
import r "../../src/sim/random"

arena: []u8

fail :: proc(what: string) {
	fmt.eprintf("energy: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

put_u32_at :: proc(at: int, v: u32) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
	arena[at+2] = u8(v >> 16)
	arena[at+3] = u8(v >> 24)
}

put_f32_at :: proc(at: int, v: f32) {put_u32_at(at, transmute(u32)v)}

get_f32_at :: proc(at: int) -> f32 {
	bits := u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
	return transmute(f32)bits
}

prepare :: proc(energy: f32, multiplier_bits: u32, aggression: u8, threshold_100: i8, threshold_ff: i8) {
	for i in 0 ..< 0x118 {arena[i] = 0}
	for i in 0 ..< 10 {arena[0x10E+i] = 0}
	put_f32_at(0x4D, energy)
	put_u32_at(0x59, multiplier_bits)
	arena[1] = aggression
	arena[0x100] = u8(threshold_100)
	arena[0xFF] = u8(threshold_ff)
	put_u32_at(0x6D, m.FIXTURE_BASE+0x7000)
	arena[0x7000+0x25] = 3
}

run :: proc(seed: u32, table: []i32) -> (m.Energy_Result, bool) {
	state := r.seed_explicit(seed)
	return m.energy_update(arena, 0, &state, table, .Bits_24)
}

main :: proc() {
	arena = make([]u8, 0x10000)
	tb, te := os.read_entire_file("build/random-table.bin", context.allocator)
	if te != nil || len(tb) != 51000*4 {os.exit(2)}
	table: [51000]i32
	for &v, i in table {
		at := i*4
		v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)
	}
	cases := 0

	// Find one seed that draws zero and one that does not.
	zero_seed: u32
	found_zero := false
	for seed in 0 ..< 400 {
		prepare(500.0, 0x3F800000, 60, 10, 5)
		out, ok := run(u32(seed), table[:])
		if !ok {continue}
		if out.changed {zero_seed = u32(seed); found_zero = true; break}
	}
	expect(found_zero, "seed with zero draw")

	changed_seed: u32
	found_changed := false
	for seed in 0 ..< 400 {
		prepare(500.0, 0x3F800000, 60, 10, 5)
		out, ok := run(u32(seed), table[:])
		if !ok {continue}
		if !out.changed {changed_seed = u32(seed); found_changed = true; break}
	}
	expect(found_changed, "seed with non-zero draw")

	// 1. Non-zero draw preserves the energy fields after auxiliary writes.
	prepare(500.0, 0x3F800000, 60, 10, 5)
	out, ok := run(changed_seed, table[:])
	expect(ok && !out.changed, "case1 unchanged")
	expect(get_f32_at(0x4D) == 500.0 && arena[0xFF] == 5 && arena[0x59] == 0, "case1 untouched")
	cases += 1

	// 2. Zero draw applies the threshold, multiplier, aggression and reset.
	prepare(500.0, 0x3F800000, 60, 10, 5)
	out, ok = run(zero_seed, table[:])
	expect(ok && out.changed, "case2 changed")
	expect(arena[0xFF] == 4, "case2 threshold")
	expect(arena[0x59] == 0, "case2 multiplier reset")
	expect(out.energy > 496.5 && out.energy < 496.7, "case2 energy")
	cases += 1

	find_zero :: proc(energy: f32, bits: u32, aggression: u8, t100, tff: i8, table: []i32) -> (u32, bool) {
		for seed in 0 ..< 1200 {
			prepare(energy, bits, aggression, t100, tff)
			out, ok := run(u32(seed), table)
			if ok && out.changed {return u32(seed), true}
		}
		return 0, false
	}

	// 3. Non-one multiplier halves instead of resetting.
	prepare(2.0, 0x3F000000, 50, 0, 0) // 0.5f
	zero3, ok3 := find_zero(2.0, 0x3F000000, 50, 0, 0, table[:])
	expect(ok3, "case3 seed")
	prepare(2.0, 0x3F000000, 50, 0, 0)
	out, ok = run(zero3, table[:])
	expect(ok && out.changed, "case3 changed")
	expect(out.energy == 2.5, "case3 energy")
	expect(get_f32_at(0x59) == 0.25, "case3 halved")
	cases += 1

	// 4. Low clamp.
	zero4, ok4 := find_zero(0.5, 0, 50, 0, 0, table[:])
	expect(ok4, "case4 seed")
	prepare(0.5, 0, 50, 0, 0)
	out, ok = run(zero4, table[:])
	expect(ok && out.changed && out.energy == 1.0, "case4 clamp low")
	cases += 1

	// 5. High clamp.
	zero5, ok5 := find_zero(10000.5, 0, 50, 0, 0, table[:])
	expect(ok5, "case5 seed")
	prepare(10000.5, 0, 50, 0, 0)
	out, ok = run(zero5, table[:])
	expect(ok && out.changed && out.energy == 10000.0, "case5 clamp high")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
