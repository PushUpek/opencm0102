package main

import "core:fmt"
import "core:os"
import "core:strings"

import m "../../src/sim/match"

main :: proc() {
	if len(os.args) != 4 {
		fmt.eprintln("usage: run_units_55 <fixture> <random-table> <report.json>")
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

	sb: strings.Builder
	strings.write_string(&sb, "{\"format\":\"cm-units55-v1\",\"units\":[")
	completed := 0
	first_boundary: u32 = 0
	last_reason := ""
	start_clock := int(state.clock)
	for unit in 1 ..= 55 {
		step := m.match_step(state, table[:])
		if unit > 1 {strings.write_string(&sb, ",")}
		strings.write_string(&sb, "{\"unit\":")
		fmt.sbprintf(&sb, "%d", unit)
		strings.write_string(&sb, ",\"clock\":")
		fmt.sbprintf(&sb, "%d", int(state.clock))
		strings.write_string(&sb, ",\"period\":")
		fmt.sbprintf(&sb, "%d", int(state.period))
		strings.write_string(&sb, ",\"boundary\":")
		fmt.sbprintf(&sb, "%d", step.boundary)
		strings.write_string(&sb, ",\"advanced\":")
		strings.write_string(&sb, step.advanced ? "true" : "false")
		strings.write_string(&sb, ",\"period_kind\":")
		fmt.sbprintf(&sb, "%d", int(step.period_kind))
		strings.write_string(&sb, ",\"draws\":")
		fmt.sbprintf(&sb, "%d", step.draws)
		strings.write_string(&sb, "}")
		if first_boundary == 0 && step.boundary != 0 {first_boundary = step.boundary}
		if step.boundary != 0 {last_reason = step.reason}
		if step.advanced {completed += 1}
		if step.boundary != 0 && step.boundary != 0x006CFE10 {
			strings.write_string(&sb, "]}")
			if err := os.write_entire_file(os.args[3], sb.buf[:]); err != nil {fmt.eprintf("write: %v\n", err)}
			fmt.printf("stop at unit %d boundary %08x reason %s\n", unit, step.boundary, step.reason)
			os.exit(0)
		}
	}
	strings.write_string(&sb, "]}")
	if err := os.write_entire_file(os.args[3], sb.buf[:]); err != nil {fmt.eprintf("write: %v\n", err)}
	fmt.printf("units=55 start_clock=%d end_clock=%d completed=%d first_boundary=%08x reason=%s\n",
		start_clock, int(state.clock), completed, first_boundary, last_reason)
}
