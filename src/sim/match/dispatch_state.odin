package match

import r "../random"

// Entry router for the six ported dispatcher states. State 8/default is an
// explicit Unported boundary to 00710ABD; it is not routed to a case.

Dispatcher_Kind :: enum {
	Case2, Case3, Case4, Case5, Case6, Case7, Case8, Default, Unported,
}

Dispatcher_Input :: struct {
	match_state: i8,
	side: i8,
	ball_x, ball_y: i8,
	choice_found: bool,
	near_goal_branch: bool,
	param1: i8,
	lane_side0, lane_side1: i8,
}

Dispatcher_Result :: struct {
	kind: Dispatcher_Kind,
	case2: Case2_Result,
	case3: Case3_Result,
	case4: Case4_Result,
	case5: Case5_Result,
	case6: Case6_Result,
	case7: Case7_Result,
	case8: Case8_Result,
	default: Default_Result,
	boundary: u32,
	ok: bool,
}

dispatch_state :: proc(state: ^r.State, table: []i32, precision: r.Precision, input: Dispatcher_Input) -> Dispatcher_Result {
	switch input.match_state {
	case 2:
		out := Dispatcher_Result{kind = .Case2}
		out.case2 = dispatch_case2(state, table, precision, {match_state = 2, side = input.side, ball_x = input.ball_x, ball_y = input.ball_y, choice_found = input.choice_found})
		out.ok = out.case2.ok
		return out
	case 3:
		out := Dispatcher_Result{kind = .Case3}
		out.case3 = dispatch_case3(state, table, precision, {match_state = 3, side = input.side, choice_found = input.choice_found})
		out.ok = out.case3.ok
		return out
	case 4:
		out := Dispatcher_Result{kind = .Case4}
		out.case4 = dispatch_case4(state, table, precision, {match_state = 4, side = input.side, choice_found = input.choice_found})
		out.ok = out.case4.ok
		return out
	case 5:
		out := Dispatcher_Result{kind = .Case5}
		out.case5 = dispatch_case5(state, table, precision, 5)
		out.ok = out.case5.ok
		return out
	case 6:
		out := Dispatcher_Result{kind = .Case6}
		out.case6 = dispatch_case6({match_state = 6, side = input.side, choice_found = input.choice_found, near_goal_branch = input.near_goal_branch, lane_side0 = input.lane_side0, lane_side1 = input.lane_side1})
		out.ok = out.case6.ok
		return out
	case 7:
		out := Dispatcher_Result{kind = .Case7}
		out.case7 = dispatch_case7({match_state = 7, side = input.side, choice_found = input.choice_found, lane_side0 = input.lane_side0, lane_side1 = input.lane_side1})
		out.ok = out.case7.ok
		return out
	case 8:
		out := Dispatcher_Result{kind = .Case8}
		out.case8 = dispatch_case8(8)
		out.boundary = out.case8.boundary
		return out
	}
	if input.match_state == 0 || input.match_state == 1 || input.match_state >= 9 {
		out := Dispatcher_Result{kind = .Default}
		out.default = dispatch_default(input.match_state, input.param1, input.side)
		out.boundary = out.default.boundary
		return out
	}
	return {kind = .Unported, boundary = 0x710abd}
}
