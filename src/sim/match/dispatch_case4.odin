package match

import r "../random"

// Dispatcher 007109F0, state 4 (entry 00710C59), no-choice arm.
// Choice arm (including the Q < 2000 condition) is an explicit Unported
// boundary. No-choice arm:
//   rng(7) -> cell = 7 - draw  (site 00710CB4)
//   rng(3) -> lane = draw + 6 (side 0) or 5 - draw (side != 0)
//            (sites 00710CCD / 00710CDD)
//   status 0x5A, then FUN_006FA250.

Case4_Input :: struct {
	match_state: i8,
	side: i8,
	choice_found: bool,
}

Case4_Result :: struct {
	entered: bool,
	state_consumed: bool,
	unported_choice: bool,
	cell, lane: i8,
	status: u16,
	draws: r.Draw_Trace,
	boundary: u32,
	ok: bool,
}

dispatch_case4 :: proc(state: ^r.State, table: []i32, precision: r.Precision, input: Case4_Input) -> Case4_Result {
	if input.match_state != 4 {return {}}
	out := Case4_Result{entered = true, state_consumed = true, boundary = 0x006fa250}
	if input.choice_found {
		out.unported_choice = true
		return out
	}
	cell_draw, ok1 := r.bounded_traced(state, table, 7, precision, &out.draws, 0x710cb4)
	lane_draw, ok2 := r.bounded_traced(state, table, 3, precision, &out.draws, 0x710ccd)
	if !ok1 || !ok2 {return out}
	out.cell = i8(7 - cell_draw)
	if input.side == 0 {
		out.lane = i8(lane_draw + 6)
	} else {
		out.lane = i8(5 - lane_draw)
	}
	out.status = 0x5a
	out.ok = true
	return out
}
