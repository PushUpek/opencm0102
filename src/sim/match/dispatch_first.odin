package match

// Pure decision core of the first branch of 007103E0.
// The original draws rng(0x41), rng(10) and, per linked candidate,
// rng(900). The caller supplies those already-ordered draws; this function
// only decides the branch, the move calls and the 0x67 status. No movement
// helper (00714D40) is executed here.

First_Branch_Input :: struct {
	is_carrier: bool,
	role_flag: u32,
	field_4d: f32,
	draw_41, draw_10: i32,
	count: int,
	linked: [4]i32,
	views: [4]Player_View,
	draw_900: [4]i32,
	field_104, field_107: u8,
	target_x, target_y: i8,
	state: i8,
	tactical_flag: u16,
	carrier_index, second_index: i32,
}

First_Branch_Result :: struct {
	entered: bool,
	marked: bool,
	moved: [4]bool,
}

dispatch_first_branch :: proc(input: First_Branch_Input) -> First_Branch_Result {
	if input.is_carrier || (input.role_flag & 1) != 0 {return {}}
	if input.field_4d * 0.0078125 + f32(input.draw_10) > f32(input.draw_41) {return {}}
	out := First_Branch_Result{entered = true}
	count := clamp(input.count, 0, 4)
	for i in 0..<count {
		view := input.views[i]
		ctx := Candidate_Context{
			carrier_index = input.carrier_index,
			second_index = input.second_index,
			state = input.state,
			tactical_flag = input.tactical_flag,
		}
		if !candidate_eligible(ctx, input.linked[i], view, input.target_x, input.target_y) {continue}
		product := i32(input.field_104) * i32(input.field_107)
		if product <= input.draw_900[i] + 50 {
			out.moved[i] = true
		}
	}
	out.marked = true
	return out
}
