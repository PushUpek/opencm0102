package main

import "core:fmt"
import "core:os"
import "core:strings"

import m "../../src/sim/match"

lit :: proc(b: ^strings.Builder, s: string) {strings.write_string(b, s)}
num :: proc(b: ^strings.Builder, v: int) {fmt.sbprintf(b, "%d", v)}
hex32 :: proc(b: ^strings.Builder, v: u32) {fmt.sbprintf(b, "%08x", v)}
kind_name :: proc(k: m.Clock_Kind) -> string {
	switch k {
	case .None: return "none"
	case .Period: return "period"
	case .ScheduledEnd: return "scheduled_end"
	case .Flagged: return "flagged"
	}
	return "unknown"
}

main :: proc() {
	if len(os.args) != 4 {
		fmt.eprintln("usage: run_match_clock <fixture> <random-table> <report.json>")
		os.exit(1)
	}
	tb, te := os.read_entire_file(os.args[2], context.allocator)
	if te != nil || len(tb) != 51000*4 {
		fmt.eprintln("bad random table")
		os.exit(2)
	}
	defer delete(tb)
	table: [51000]i32
	for &v, i in table {
		at := i*4
		v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)
	}
	state, ok := m.match_load(os.args[1], table[:])
	if !ok {
		if state != nil {fmt.eprintf("state error: %s\n", state.init.error)}
		os.exit(2)
	}
	defer free(state)

	clock := m.clock_from_state(state)
	fmt.printf("start unit=%d sub=%d sched=%d flag_1a8=%d flag_8ebb=%d\n",
		clock.unit, clock.sub, clock.sched_byte, clock.flag_1a8, clock.flag_8ebb)

	sb: strings.Builder
	lit(&sb, "{\n  \"format\": \"cm-g2-clock-v1\",\n  \"start\": {\"unit\": ")
	num(&sb, int(clock.unit))
	lit(&sb, ", \"sub\": ")
	num(&sb, int(clock.sub))
	lit(&sb, ", \"sched\": ")
	num(&sb, int(clock.sched_byte))
	lit(&sb, ", \"flag_1a8\": ")
	num(&sb, int(clock.flag_1a8))
	lit(&sb, ", \"flag_8ebb\": ")
	num(&sb, int(clock.flag_8ebb))
	lit(&sb, "},\n  \"ticks\": [")
	first_boundary_tick := -1
	boundary := u32(0)
	boundary_kind := "none"
	units := int(clock.unit)
	for i in 0..<12 {
		r := m.clock_tick(&clock)
		if i > 0 {lit(&sb, ",")}
		lit(&sb, "{\"tick\": ")
		num(&sb, i)
		lit(&sb, ", \"unit\": ")
		num(&sb, int(r.unit))
		lit(&sb, ", \"kind\": \"")
		lit(&sb, kind_name(r.kind))
		lit(&sb, "\", \"address\": \"")
		hex32(&sb, r.address)
		lit(&sb, "\"}")
		fmt.printf("tick %2d unit=%3d kind=%s address=0x%08x\n", i, r.unit, kind_name(r.kind), r.address)
		if (r.kind == .ScheduledEnd || r.kind == .Flagged) && first_boundary_tick < 0 {
			boundary = r.address
			boundary_kind = kind_name(r.kind)
			first_boundary_tick = i
			units = int(r.unit)
		}
	}
	lit(&sb, "],\n  \"units\": ")
	num(&sb, units)
	lit(&sb, ",\n  \"first_boundary_tick\": ")
	num(&sb, first_boundary_tick)
	lit(&sb, ",\n  \"boundary_address\": \"")
	hex32(&sb, boundary)
	lit(&sb, "\",\n  \"boundary_kind\": \"")
	lit(&sb, boundary_kind)
	lit(&sb, "\",\n  \"note\": \"Clock arithmetic only. 006BD930 and 006CE460 are explicit unported boundaries; no period transition is claimed. The captured fixture has sched=0, so it stops at the first scheduled check.\"\n}\n")
	if err := os.write_entire_file(os.args[3], strings.to_string(sb)); err != nil {
		fmt.eprintf("write report: %v\n", err)
		os.exit(2)
	}
	fmt.printf("clock: units=%d first_boundary_tick=%d boundary=0x%08x kind=%s\n", units, first_boundary_tick, boundary, boundary_kind)
}
