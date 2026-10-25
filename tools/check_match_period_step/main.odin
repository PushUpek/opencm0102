package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	if len(os.args) != 3 {
		fmt.eprintln("usage: check_match_period_step <fixture> <random-table>")
		os.exit(1)
	}
	tb, te := os.read_entire_file(os.args[2], context.allocator)
	if te != nil || len(tb) != 51000*4 {os.exit(2)}
	defer delete(tb)
	table: [51000]i32
	for &v, i in table {
		at := i*4
		v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)
	}
	cases := 0
	{
		s, ok := m.match_load(os.args[1], table[:]);if !ok {os.exit(2)}
		s.clock = 496
		s.fixture.arena[0x8ed4] = 0xef
		s.fixture.arena[0x8ed5] = 0x01
		s.fixture.arena[0x8eb7] = 0
		s.fixture.arena[0x8eb2] = 0
		r := m.match_step(s, table[:])
		if !r.period_called || r.period_kind != .HalfTime || r.period_code != 1 || s.period != 990 || s.clock != 495 {
			fmt.eprintf("half-time step got %v period=%d clock=%d\n", r, s.period, s.clock);os.exit(3)
		}
		meta := int(m.read_u32(s.fixture.arena[:], 0x4792) - m.FIXTURE_BASE)
		if s.fixture.arena[meta+0x45] != s.fixture.arena[0xf5bd] || s.fixture.arena[meta+0x46] != s.fixture.arena[0xf5f3] {
			fmt.eprintf("half-time score copy missing\n");os.exit(3)
		}
		free(s);cases += 1
	}
	{
		s, ok := m.match_load(os.args[1], table[:]);if !ok {os.exit(2)}
		s.clock = 991
		s.fixture.arena[0x8ed4] = 0xde
		s.fixture.arena[0x8ed5] = 0x03
		s.fixture.arena[0x8eb7] = 0
		s.fixture.arena[0x8eb2] = 0
		r := m.match_step(s, table[:])
		if !r.period_called || r.period_kind != .FullTime || r.period_code != 4 || s.period != 0 {
			fmt.eprintf("full-time step got %v period=%d\n", r, s.period);os.exit(3)
		}
		meta := int(m.read_u32(s.fixture.arena[:], 0x4792) - m.FIXTURE_BASE)
		if s.fixture.arena[meta+0x43] != s.fixture.arena[0xf5bd] || s.fixture.arena[meta+0x44] != s.fixture.arena[0xf5f3] {
			fmt.eprintf("full-time score copy missing\n");os.exit(3)
		}
		free(s);cases += 1
	}
	{
		s, ok := m.match_load(os.args[1], table[:]);if !ok {os.exit(2)}
		s.clock = 1156
		s.fixture.arena[0x8ed4] = 0x83
		s.fixture.arena[0x8ed5] = 0x04
		s.fixture.arena[0x8eb7] = 0
		s.fixture.arena[0x8eb2] = 0
		r := m.match_step(s, table[:])
		if !r.period_called || r.period_kind != .ExtraTime || r.period_code != 3 || s.period != 1320 || s.clock != 1155 {
			fmt.eprintf("extra-time step got %v period=%d clock=%d\n", r, s.period, s.clock);os.exit(3)
		}
		meta := int(m.read_u32(s.fixture.arena[:], 0x4792) - m.FIXTURE_BASE)
		if s.fixture.arena[meta+0x47] != s.fixture.arena[0xf5bd] || s.fixture.arena[meta+0x48] != s.fixture.arena[0xf5f3] {
			fmt.eprintf("extra-time score copy missing\n");os.exit(3)
		}
		free(s);cases += 1
	}
	{
		s, ok := m.match_load(os.args[1], table[:]);if !ok {os.exit(2)}
		s.clock = 1400
		s.fixture.arena[0x8ed4] = 0x28
		s.fixture.arena[0x8ed5] = 0x05
		s.fixture.arena[0x8eb7] = 0
		s.fixture.arena[0x8eb2] = 0
		r := m.match_step(s, table[:])
		if !r.period_called || r.period_kind != .FullTime || r.period_code != 4 || s.period != 1 {
			fmt.eprintf("extra-time end step got %v period=%d\n", r, s.period);os.exit(3)
		}
		meta := int(m.read_u32(s.fixture.arena[:], 0x4792) - m.FIXTURE_BASE)
		if s.fixture.arena[meta+0x47] != s.fixture.arena[0xf5bd] || s.fixture.arena[meta+0x48] != s.fixture.arena[0xf5f3] {
			fmt.eprintf("extra-time end score copy missing\n");os.exit(3)
		}
		free(s);cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
