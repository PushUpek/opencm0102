package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	defer delete(db)
	ab, ae := os.read_entire_file("tests/fixtures/choice-angle-table-v1.bin", context.allocator)
	if ae != nil || len(ab) != 407*2 {os.exit(2)}
	defer delete(ab)
	dist: [108]f32
	for &v, i in dist {
		at := i*4
		bits := u32(db[at]) | u32(db[at+1])<<8 | u32(db[at+2])<<16 | u32(db[at+3])<<24
		v = transmute(f32)bits
	}
	angles: [407]i16
	for &v, i in angles {v = i16(u16(ab[i*2]) | u16(ab[i*2+1])<<8)}
	cases := 0
	if dist[0] != 0 {os.exit(3)};cases += 1
	if dist[1] != 1.0 {os.exit(3)};cases += 1
	if m.path_distance(dist[:], 8, 11, 0, 0) != dist[107] {os.exit(3)};cases += 1
	if v, ok := m.choice_angle(angles[:], 99, 4, 5, 4, 5); !ok || v != 99 {os.exit(3)};cases += 1
	if v, ok := m.choice_angle(angles[:], 0, 4, 5, 5, 5); !ok || v != angles[24] {os.exit(3)};cases += 1
	fmt.printf("cases=%d dist0=%.1f dist107=%.1f angle24=%d mismatches=0\n", cases, dist[0], dist[107], angles[24])
}
