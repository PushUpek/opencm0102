package main

import "core:fmt"
import "core:os"
import "core:strings"

import m "../../src/sim/match"

TARGET_SHA :: "0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86"

lit :: proc(b: ^strings.Builder, s: string) {strings.write_string(b, s)}
num :: proc(b: ^strings.Builder, v: int) {fmt.sbprintf(b, "%d", v)}
hex32 :: proc(b: ^strings.Builder, v: u32) {fmt.sbprintf(b, "%08x", v)}

rng :: proc(b: ^strings.Builder, s: ^m.Match_State) {
	lit(b, "{\"crt\":")
	num(b, int(s.model.random.crt))
	lit(b, ",\"index\":")
	num(b, s.model.random.index)
	lit(b, ",\"bias\":")
	num(b, int(s.model.random.bias))
	lit(b, "}")
}

main :: proc() {
	if len(os.args) != 5 {
		fmt.eprintln("usage: run_match_slice <fixture> <random-table> <trace.jsonl> <report.json>")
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
	lit(&sb, "{\"format\":\"cm-match-trace-v1\",\"exe_sha256\":\"")
	lit(&sb, TARGET_SHA)
	lit(&sb, "\",\"scenario_sha256\":\"")
	lit(&sb, string(state.fixture_sha256[:]))
	lit(&sb, "\",\"seed\":0,\"initial_rng\":")
	rng(&sb, state)
	lit(&sb, ",\"start_clock\":0,\"start_period\":1,\"source\":\"port\"}\n")

	lit(&sb, "{\"seq\":0,\"unit\":0,\"minute\":0,\"period\":")
	num(&sb, int(state.period))
	lit(&sb, ",\"kind\":\"init\",\"actor\":null,\"action\":null,\"event\":null,\"rng\":")
	rng(&sb, state)
	lit(&sb, ",\"delta\":{},\"unported\":null}\n")

	before_rng := state.model.random
	unit_before := state.clock
	result := m.match_step(state, table[:])
	seq := 1
	if result.advanced {
		lit(&sb, "{\"seq\":")
		num(&sb, seq)
		lit(&sb, ",\"unit\":")
		num(&sb, int(unit_before))
		lit(&sb, ",\"minute\":")
		num(&sb, int(unit_before)/11)
		lit(&sb, ",\"period\":")
		num(&sb, int(state.period))
		lit(&sb, ",\"kind\":\"decision\",\"actor\":")
		num(&sb, int(state.model.subject))
		lit(&sb, ",\"action\":{\"exit_id\":")
		num(&sb, int(result.exit_id))
		lit(&sb, ",\"winner\":")
		num(&sb, int(result.winner))
		lit(&sb, ",\"score\":")
		num(&sb, int(result.score))
		lit(&sb, "},\"event\":null,\"rng\":")
		rng(&sb, state)
		lit(&sb, ",\"delta\":{\"possession\":\"0x")
		hex32(&sb, state.possession)
		lit(&sb, "\"},\"unported\":null}\n")
		seq += 1
		lit(&sb, "{\"seq\":")
		num(&sb, seq)
		lit(&sb, ",\"unit\":")
		num(&sb, int(state.clock))
		lit(&sb, ",\"minute\":")
		num(&sb, int(state.clock)/11)
		lit(&sb, ",\"period\":")
		num(&sb, int(state.period))
		lit(&sb, ",\"kind\":\"clock\",\"actor\":null,\"action\":null,\"event\":null,\"rng\":")
		rng(&sb, state)
		lit(&sb, ",\"delta\":{\"clock\":")
		num(&sb, int(state.clock))
		lit(&sb, "},\"unported\":null}\n")
		seq += 1
	}

	lit(&sb, "{\"seq\":")
	num(&sb, seq)
	lit(&sb, ",\"unit\":")
	num(&sb, int(state.clock))
	lit(&sb, ",\"minute\":")
	num(&sb, int(state.clock)/11)
	lit(&sb, ",\"period\":")
	num(&sb, int(state.period))
	lit(&sb, ",\"kind\":\"boundary\",\"actor\":null,\"action\":null,\"event\":null,\"rng\":")
	rng(&sb, state)
	lit(&sb, ",\"delta\":{},\"unported\":{\"address\":\"")
	hex32(&sb, result.boundary)
	lit(&sb, "\",\"reason\":\"")
	lit(&sb, result.reason)
	lit(&sb, "\"}}\n")

	trace := strings.to_string(sb)
	if err := os.write_entire_file(os.args[3], trace); err != nil {
		fmt.eprintf("write trace: %v\n", err)
		os.exit(2)
	}

	rb: strings.Builder
	lit(&rb, "{\n  \"format\": \"cm-g1-slice-v1\",\n  \"fixture\": \"")
	lit(&rb, os.args[1])
	lit(&rb, "\",\n  \"fixture_sha256\": \"")
	lit(&rb, string(state.fixture_sha256[:]))
	lit(&rb, "\",\n  \"trace\": \"")
	lit(&rb, os.args[3])
	lit(&rb, "\",\n  \"rows\": ")
	num(&rb, seq+1)
	lit(&rb, ",\n  \"state\": {\"players\": ")
	num(&rb, state.init.players)
	lit(&rb, ", \"cells\": ")
	num(&rb, state.init.cells)
	lit(&rb, ", \"clubs\": ")
	num(&rb, state.init.clubs)
	lit(&rb, ", \"entries\": ")
	num(&rb, state.init.entries)
	lit(&rb, ", \"missing\": ")
	num(&rb, state.init.missing_count)
	lit(&rb, "},\n  \"slice_clock\": ")
	num(&rb, int(state.clock))
	lit(&rb, ",\n  \"captured_clock\": ")
	num(&rb, int(state.captured_clock))
	lit(&rb, ",\n  \"period\": ")
	num(&rb, int(state.period))
	lit(&rb, ",\n  \"score\": [")
	num(&rb, int(state.score_home))
	lit(&rb, ", ")
	num(&rb, int(state.score_away))
	lit(&rb, "],\n  \"possession\": \"0x")
	hex32(&rb, state.possession)
	lit(&rb, "\",\n  \"random_before\": {\"crt\": ")
	num(&rb, int(before_rng.crt))
	lit(&rb, ", \"index\": ")
	num(&rb, before_rng.index)
	lit(&rb, ", \"bias\": ")
	num(&rb, int(before_rng.bias))
	lit(&rb, "},\n  \"random_after\": {\"crt\": ")
	num(&rb, int(state.model.random.crt))
	lit(&rb, ", \"index\": ")
	num(&rb, state.model.random.index)
	lit(&rb, ", \"bias\": ")
	num(&rb, int(state.model.random.bias))
	lit(&rb, "},\n  \"decision\": {\"called\": ")
	lit(&rb, result.decision_called ? "true" : "false")
	lit(&rb, ", \"exit_id\": ")
	num(&rb, int(result.exit_id))
	lit(&rb, ", \"winner\": ")
	num(&rb, int(result.winner))
	lit(&rb, ", \"score\": ")
	num(&rb, int(result.score))
	lit(&rb, ", \"draws\": ")
	num(&rb, result.draws)
	lit(&rb, "},\n  \"boundary\": {\"address\": \"")
	hex32(&rb, result.boundary)
	lit(&rb, "\", \"reason\": \"")
	lit(&rb, result.reason)
	lit(&rb, "\"},\n  \"note\": \"One real decision/choice step from a captured decision-case snapshot. The next scheduler and action execution are explicitly unported; no trace rows follow the boundary.\"\n}\n")
	if err := os.write_entire_file(os.args[4], strings.to_string(rb)); err != nil {
		fmt.eprintf("write report: %v\n", err)
		os.exit(2)
	}

	fmt.printf("slice: decision=%v exit_id=%d winner=%d score=%d draws=%d clock=%d boundary=0x%08x rows=%d\n",
		result.decision_called, result.exit_id, result.winner, result.score, result.draws, state.clock, result.boundary, seq+1)
	fmt.printf("trace=%s report=%s\n", os.args[3], os.args[4])
}
