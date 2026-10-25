package match

// Random position/jitter prefix of 006CD770. All bounded draws are supplied
// in order; the function does not touch the RNG itself. The forced out-of-play
// branch (param5==0, x outside 2..6, draw4!=0) is preserved, as is the
// repeat-until-y-in-range loop when param5!=0.

Ball_Jitter_Input :: struct {
	old_x, old_y: i8,
	param5: i8, // 0: break after one jitter; otherwise repeat until y in 0..11
	draw4: i32,
	draws: [16]i32,
	draw_count: int,
}

Ball_Jitter_Result :: struct {
	x, y: i8,
	forced: bool,
	loops: int,
}

ball_jitter :: proc(input: Ball_Jitter_Input) -> Ball_Jitter_Result {
	if input.param5 == 0 && (input.old_x < 2 || input.old_x > 6) && input.draw4 != 0 {
		x := i8(9)
		if input.old_x < 2 {x = -1}
		y := i8(i32(input.old_y) - input.draws[0] + input.draws[1])
		return {x = x, y = y, forced = true, loops = 0}
	}
	x := input.old_x
	y := input.old_y
	k := 0
	loops := 0
	for {
		if k+3 >= input.draw_count {break}
		x = i8(i32(input.old_x) - input.draws[k] + input.draws[k+1])
		k += 2
		y = i8(i32(input.old_y) - input.draws[k] + input.draws[k+1])
		k += 2
		loops += 1
		if input.param5 == 0 {break}
		if y >= 0 && y <= 11 {break}
		if loops >= 4 {break}
	}
	return {x = x, y = y, forced = false, loops = loops}
}
