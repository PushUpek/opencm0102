package match

// Post-acceptance part of 006FA250 (after FUN_006FAD40 returns true):
// if match state is 0 and param_3 != 0, the accepted player becomes the
// second/carrier (+0xF57A), side = player+0x27, counters +0x8D46/+0x8D47
// update, and if the player's busy is 0 a rng(0x50) gate may call 007103E0.
// 007103E0 itself is not executed here.

Accept_Ball_Input :: struct {
	accepted: bool,
	match_state: i8,
	param3: i8,
	side: i8,
	second_present: bool,
	second_busy: u8,
	second_105: u8,
	second_107: u8,
	draw_50: i32,
	counter: [2]i8,
}

Accept_Ball_Result :: struct {
	assigned: bool,
	dispatch_called: bool,
	side: i8,
	counter: [2]i8,
}

accept_ball :: proc(input: Accept_Ball_Input) -> Accept_Ball_Result {
	out := Accept_Ball_Result{counter = input.counter}
	if !input.accepted || input.match_state != 0 || input.param3 == 0 {return out}
	out.assigned = true
	out.side = input.side
	if input.side == 0 || input.side == 1 {
		side := int(input.side)
		out.counter[side] += 1
		other := 1 - side
		if out.counter[other] > 0 {out.counter[other] -= 10}
	}
	if input.second_present && input.second_busy == 0 {
		product := i32(input.second_105) * i32(input.second_107)
		if input.draw_50 <= product {out.dispatch_called = true}
	}
	return out
}
