package match

// Dispatcher 007109F0, state 7 (entry 00710D64), no-choice arm.
// The choice/Q<2000 arm is an explicit Unported boundary. No-choice arm:
//   cell = 4
//   lane = match[0x8EAF] - 2 (side 0) or match[0x8EB0] + 2 (side != 0)
//   status 0x37, then FUN_006FA250. No RNG.

Case7_Input :: struct {
	match_state: i8,
	side: i8,
	choice_found: bool,
	lane_side0: i8, // match+0x8EAF
	lane_side1: i8, // match+0x8EB0
}

Case7_Result :: struct {
	entered: bool,
	state_consumed: bool,
	unported_choice: bool,
	cell, lane: i8,
	status: u16,
	boundary: u32,
	ok: bool,
}

dispatch_case7 :: proc(input: Case7_Input) -> Case7_Result {
	if input.match_state != 7 {return {}}
	out := Case7_Result{entered = true, state_consumed = true, boundary = 0x006fa250}
	if input.choice_found {
		out.unported_choice = true
		return out
	}
	out.cell = 4
	out.lane = input.lane_side1 + 2
	if input.side == 0 {out.lane = input.lane_side0 - 2}
	out.status = 0x37
	out.ok = true
	return out
}
