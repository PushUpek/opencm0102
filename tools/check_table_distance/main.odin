package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	db, de := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if de != nil || len(db) != 108*4 {os.exit(2)}
	defer delete(db)
	table: [108]f32
	for &v, i in table {
		at := i*4;bits := u32(db[at]) | u32(db[at+1])<<8 | u32(db[at+2])<<16 | u32(db[at+3])<<24
		v = transmute(f32)bits
	}
	cases := 0
	{
		v, ok := m.table_distance(table[:], 0, 0, 0, 0)
		if !ok || v != 0 {os.exit(3)};cases += 1
	}
	{
		v, ok := m.table_distance(table[:], 8, 11, 0, 0)
		if !ok || v != table[107] {os.exit(3)};cases += 1
	}
	{
		_, ok := m.table_distance(table[:], 9, 0, 0, 0)
		if ok {os.exit(3)};cases += 1
	}
	{
		_, ok := m.table_distance(table[:], 0, 12, 0, 0)
		if ok {os.exit(3)};cases += 1
	}
	fmt.printf("cases=%d table107=%.2f mismatches=0\n", cases, table[107])
}
