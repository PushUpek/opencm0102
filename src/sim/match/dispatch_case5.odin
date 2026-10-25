package match

import r "../random"

// Dispatcher 007109F0, state 5 (entry 00710D16).
// The case is short: state consumed, frame+0x37 = 0x33, 00700BD0, then
// rng(100) at 00710D38; draw 0 -> code 5, otherwise code 1, and the commit
// call 00713CBE is reached with the case's own arguments.
// 00700BD0 and the commit call are explicit boundaries.

Case5_Result :: struct {
	entered: bool,
	state_consumed: bool,
	draw_100: i32,
	code: i32,
	draws: r.Draw_Trace,
	boundary: u32,
	ok: bool,
}

dispatch_case5 :: proc(state: ^r.State, table: []i32, precision: r.Precision, match_state: i8) -> Case5_Result {
	if match_state != 5 {return {}}
	out := Case5_Result{entered = true, state_consumed = true, boundary = 0x713cbe}
	draw, ok := r.bounded_traced(state, table, 100, precision, &out.draws, 0x710d38)
	if !ok {return out}
	out.draw_100 = draw
	out.code = 1
	if draw == 0 {out.code = 5}
	out.ok = true
	return out
}
