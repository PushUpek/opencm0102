package match
import "core:fmt"

import r "../random"

// Caller-owned RNG adapter for the block ports. It retains the legacy
// callback for their isolated checks and uses the live shared state in-loop.
Match_Random_Source :: struct {state: ^r.State, table: []i32, precision: r.Precision, stop_before: u32}

match_roll :: proc(callback: proc "contextless" (int) -> int, source: ^Match_Random_Source, bound: int, loc := #caller_location) -> int {
	if source == nil {assert(callback != nil);return callback(bound)}
	debug:=r.Debug_Draws;r.Debug_Draws=false
	value, valid := r.bounded(source.state,source.table,i32(bound),source.precision)
	r.Debug_Draws=debug
	if debug {fmt.eprintln("ROLL",bound,loc.line,loc.file_path)}
	assert(valid)
	return int(value)
}
