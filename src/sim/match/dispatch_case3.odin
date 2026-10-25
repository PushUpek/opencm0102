package match

import r "../random"

// Dispatcher 007109F0, state 3 (entry 00710AE5), no-choice arm.
// The choice-caller arm is an explicit Unported boundary; the no-choice arm
// consumes the state, draws rng(3), sets cell = 5-draw, lane = 0 (side 1) or
// 11 (otherwise) and status 0x34, then reaches FUN_006FA250.
// Site: 00710B38 bound 3.

Case3_Input :: struct {
	match_state: i8, // match+8EB2
	side: i8,
	choice_found: bool,
}

Case3_Result :: struct {
	entered: bool,
	state_consumed: bool,
	unported_choice: bool,
	cell, lane: i8,
	status: u16,
	draws: r.Draw_Trace,
	boundary: u32,
	ok: bool,
}

dispatch_case3 :: proc(state: ^r.State, table: []i32, precision: r.Precision, input: Case3_Input) -> Case3_Result {
	if input.match_state != 3 {return {}}
	out := Case3_Result{entered = true, state_consumed = true, boundary = 0x006fa250}
	if input.choice_found {
		out.unported_choice = true
		return out
	}
	draw, ok := r.bounded_traced(state, table, 3, precision, &out.draws, 0x710b38)
	if !ok {return out}
	out.cell = i8(5 - draw)
	out.lane = 11
	if input.side == 1 {out.lane = 0}
	out.status = 0x34
	out.ok = true
	return out
}
