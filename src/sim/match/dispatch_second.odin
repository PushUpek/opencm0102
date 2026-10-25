package match

// Pure decision core of the second branch of 007103E0.
// The caller supplies the already-ordered draws (rng(0x14), per-link rng(900),
// rng(5)), the 006CB960 filter result and the linked player views. Movement
// calls (00714D40) and the original role query remain outside this function.

Second_Branch_Input :: struct {
	is_carrier: bool,
	role_flag: u32,
	side: i8,
	match_side: i8,
	second_present: bool,
	second_side: i8,
	filter_allows: bool,
	match_state: i8,
	draw_14: i32,
	field_10d: u8,
	busy: u8,
	count: int,
	linked: [4]i32,
	views: [4]Player_View,
	draw_900: [4]i32,
	field_104, field_107: u8,
	target_x, target_y: i8,
	tactical_flag: u16,
	carrier_index, second_index: i32,
	field_35: i16,
	field_4d: f32,
	draw_5: i32,
}

Second_Branch_Result :: struct {
	entered: bool,
	marked: bool,
	moved: [4]bool,
	busy_set: bool,
	new_35: i16,
	new_4d: f32,
}

dispatch_second_branch :: proc(input: Second_Branch_Input) -> Second_Branch_Result {
	if input.is_carrier || (input.role_flag & 1) != 0 {return {}}
	near_own_goal := input.match_side == (input.side == 0 ? 1 : 0)
	other_side_ok := input.side != input.match_side && (!input.second_present || input.second_side != input.side) && (!input.filter_allows || input.match_state == -1)
	if !near_own_goal && !other_side_ok {return {}}
	if input.draw_14 != 0 || input.field_10d != 0 {return {}}

	out := Second_Branch_Result{entered = true}
	count := clamp(input.count, 0, 4)
	for i in 0..<count {
		view := input.views[i]
		ctx := Candidate_Context{
			carrier_index = input.carrier_index,
			second_index = input.second_index,
			state = input.match_state,
			tactical_flag = input.tactical_flag,
		}
		if !candidate_eligible(ctx, input.linked[i], view, input.target_x, input.target_y) {continue}
		if i32(input.field_104) * i32(input.field_107) <= input.draw_900[i] + 50 {
			out.moved[i] = true
		}
	}
	out.marked = true
	out.new_35 = input.field_35 - 15
	out.busy_set = input.busy == 0
	out.new_4d = input.field_4d + f32(input.draw_5 + 5)
	return out
}
