package match

import r "../random"

// Dispatcher 007109F0, state 2 (entry 00710B86), no-choice arm.
// Choice arm is Unported. No-choice arm:
//   lane = ball_y + 1 (side != 1) / ball_y - 1 (side == 1), clamped 0..11
//   rng(4): cell = draw if ball_x == 0, else 8 - draw
//           (sites 00710C14 / 00710C22)
//   status 0x36, then FUN_006FA250.

Case2_Input :: struct {
	match_state: i8,
	side: i8,
	ball_x, ball_y: i8,
	choice_found: bool,
}

Case2_Result :: struct {
	entered: bool,
	state_consumed: bool,
	unported_choice: bool,
	cell, lane: i8,
	status: u16,
	draws: r.Draw_Trace,
	boundary: u32,
	ok: bool,
}

dispatch_case2 :: proc(state: ^r.State, table: []i32, precision: r.Precision, input: Case2_Input) -> Case2_Result {
	if input.match_state != 2 {return {}}
	out := Case2_Result{entered = true, state_consumed = true, boundary = 0x006fa250}
	if input.choice_found {
		out.unported_choice = true
		return out
	}
	lane := i32(input.ball_y) + 1
	if input.side == 1 {lane = i32(input.ball_y) - 1}
	if lane < 0 {lane = 0}
	if lane > 11 {lane = 11}
	out.lane = i8(lane)
	site: u32 = 0x710c22
	if input.ball_x == 0 {site = 0x710c14}
	draw, ok := r.bounded_traced(state, table, 4, precision, &out.draws, site)
	if !ok {return out}
	if input.ball_x == 0 {
		out.cell = i8(draw)
	} else {
		out.cell = i8(8 - draw)
	}
	out.status = 0x36
	out.ok = true
	return out
}
