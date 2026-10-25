package match

// Pure decision core of the third branch of 007103E0.
// The caller resolves the side-specific distance (table for side 0,
// cm_distance(player,4,0) otherwise) and supplies the ordered draws
// rng(0xC), rng(10), per-link rng(900) and rng(5).

Third_Branch_Input :: struct {
	is_carrier: bool,
	role_flag: u32,
	match_flag: u8, // *(match+0x1AB+side) == 5
	distance: f32,
	draw_c: i32,
	draw_10: i32,
	field_10d: u8,
	busy: u8,
	count: int,
	linked: [4]i32,
	views: [4]Player_View,
	draw_900: [4]i32,
	field_104, field_107: u8,
	tactical_flag: u16,
	carrier_index, second_index: i32,
	target_x, target_y: i8,
	field_4d: f32,
	draw_5: i32,
}

Third_Branch_Result :: struct {
	entered: bool,
	marked: bool,
	moved: [4]bool,
	busy_set: bool,
	new_4d: f32,
}

dispatch_third_branch :: proc(input: Third_Branch_Input) -> Third_Branch_Result {
	if input.is_carrier || (input.role_flag & 1) != 0 {return {}}
	if input.match_flag != 5 {return {}}
	if input.distance >= f32(input.draw_c) {return {}}
	if input.field_10d >= u8(input.draw_10) {return {}}

	out := Third_Branch_Result{entered = true}
	count := clamp(input.count, 0, 4)
	for i in 0..<count {
		view := input.views[i]
		ctx := Candidate_Context{
			carrier_index = input.carrier_index,
			second_index = input.second_index,
			state = 0,
			tactical_flag = input.tactical_flag,
		}
		if !candidate_eligible(ctx, input.linked[i], view, input.target_x, input.target_y) {continue}
		if i32(input.field_104) * i32(input.field_107) <= input.draw_900[i] + 50 {
			out.moved[i] = true
		}
	}
	out.marked = true
	out.busy_set = input.busy == 0
	out.new_4d = input.field_4d + f32(input.draw_5 + 5)
	return out
}
