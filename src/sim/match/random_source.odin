package match

import r "../random"

// Caller-owned RNG adapter for the block ports. It retains the legacy
// callback for their isolated checks and uses the live shared state in-loop.
Match_Random_Source :: struct {state: ^r.State, table: []i32, precision: r.Precision, stop_before: u32}

match_roll :: proc(callback: proc "contextless" (int) -> int, source: ^Match_Random_Source, bound: int) -> int {
	if source == nil {assert(callback != nil);return callback(bound)}
	value, valid := r.bounded(source.state,source.table,i32(bound),source.precision)
	assert(valid)
	return int(value)
}
