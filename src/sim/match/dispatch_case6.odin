package match

// Dispatcher 007109F0, state 6 (entry 00710E14), fallback arm.
// The near-goal arm (1 < x < 7 and D < 3.1) consumes rng(trunc(P+0xA1+20)),
// 00700BD0 and rng(100), then jumps to 00713CBE; it is an explicit Unported
// boundary. The fallback arm behaves like state 7:
//   choice caller '7'; if none/Q<2000: cell=4,
//   lane = 0x8EAF-2 (side 0) or 0x8EB0+2, status 0x37, FUN_006FA250.

Case6_Input :: struct {
	match_state: i8,
	side: i8,
	choice_found: bool,
	near_goal_branch: bool,
	lane_side0: i8,
	lane_side1: i8,
}

Case6_Result :: struct {
	entered: bool,
	state_consumed: bool,
	unported_near_goal: bool,
	unported_choice: bool,
	cell, lane: i8,
	status: u16,
	boundary: u32,
	ok: bool,
}

dispatch_case6 :: proc(input: Case6_Input) -> Case6_Result {
	if input.match_state != 6 {return {}}
	out := Case6_Result{entered = true, state_consumed = true, boundary = 0x006fa250}
	if input.near_goal_branch {
		out.unported_near_goal = true
		out.boundary = 0x713cbe
		return out
	}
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
