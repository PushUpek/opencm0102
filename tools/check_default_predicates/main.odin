package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
angle_table: []i16
distance_table: []f32

fail :: proc(what: string) {
	fmt.eprintf("default-predicates: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

reset :: proc() {
	for i in 0 ..< len(arena) {arena[i] = 0}
	arena[0x8EAF] = 8
	arena[0x8EB0] = 4
}

main :: proc() {
	arena = make([]u8, 0x10000)
	ab, ae := os.read_entire_file("tests/fixtures/choice-angle-table-v1.bin", context.allocator)
	if ae != nil || len(ab)%2 != 0 {os.exit(2)}
	angle_table = make([]i16, len(ab)/2)
	for i in 0 ..< len(angle_table) {
		angle_table[i] = transmute(i16)(u16(ab[i*2]) | u16(ab[i*2+1]) << 8)
	}
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	distance_table = make([]f32, 108)
	for i in 0 ..< 108 {
		bits := u32(db[i*4]) | u32(db[i*4+1])<<8 | u32(db[i*4+2])<<16 | u32(db[i*4+3])<<24
		distance_table[i] = transmute(f32)bits
	}
	cases := 0

	// 1. Central-lane predicate.
	expect(m.outside_center(1) == true, "case1 x=1")
	expect(m.outside_center(2) == false, "case1 x=2")
	expect(m.outside_center(6) == false, "case1 x=6")
	expect(m.outside_center(7) == true, "case1 x=7")
	expect(m.outside_center(-3) == true, "case1 x=-3")
	cases += 1

	// 2. Own-third predicate.
	expect(m.own_third(0, 9) == true, "case2 side0 y9")
	expect(m.own_third(0, 8) == false, "case2 side0 y8")
	expect(m.own_third(1, 2) == true, "case2 side1 y2")
	expect(m.own_third(1, 3) == false, "case2 side1 y3")
	expect(m.own_third(2, 9) == false, "case2 side2")
	cases += 1

	// 3. Lane delta.
	reset()
	expect(m.lane_delta(arena, 0, 0, 3) == -5, "case3 side0")
	expect(m.lane_delta(arena, 0, 1, 2) == 2, "case3 side1")
	cases += 1

	// Player fixture for the relation predicate.
	reset()
	arena[0x4796+0x27] = 0
	arena[0x4796+0x102] = 4
	arena[0x4796+0x103] = 5
	arena[0x4796+0x10C] = 0x7F
	arena[0x8ED8] = 0
	arena[0x8ED9] = 0

	// 4. Same cell returns 1.
	v, ok := m.relation_predicate(arena, 0, 0x4796, 4, 5, angle_table, distance_table)
	expect(ok && v == 1, "case4 same cell")
	cases += 1

	// 5. Very low threshold returns 0 without the distance check.
	arena[0x4796+0x10C] = 0x80
	v, ok = m.relation_predicate(arena, 0, 0x4796, 3, 5, angle_table, distance_table)
	expect(ok && v == 0, "case5 threshold")
	arena[0x4796+0x10C] = 0x7F
	cases += 1

	// 6. Within threshold, goal path >= cell distance -> 1.
	v, ok = m.relation_predicate(arena, 0, 0x4796, 3, 5, angle_table, distance_table)
	expect(ok && v == 1, "case6 path wins")
	cases += 1

	// 7. Within threshold, goal path < cell distance -> 0.
	v, ok = m.relation_predicate(arena, 0, 0x4796, 4, 0, angle_table, distance_table)
	expect(ok && v == 0, "case7 cell distance wins")
	cases += 1

	// 8. Angle-table index outside the caller table -> ok=false.
	_, ok = m.relation_predicate(arena, 0, 0x4796, 4, 6, angle_table, distance_table)
	expect(!ok, "case8 table boundary")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
