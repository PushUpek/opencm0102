package match

// Deterministic subset of 006CD770: param_3 == 0, param_5 == 1 (no jitter
// loop), param_6 == 0 (no per-player loop). The caller supplies the already
// drawn rng(4) for match+8EA9 and the angle table at 0x00B67C30.
// The jitter loop, 007160D0 and 006CD490 are explicit boundaries.

Ball_Place_Input :: struct {
	x, y: i8,
	side: i8, // resolved param_4; -1 means no counter update
	old_x, old_y: i8,
	old_angle: i16,
	draw_state: i32,
	angle_table: []i16,
	counter: [2]i8,
}

Ball_Place_Result :: struct {
	x, y: i8,
	side: i8,
	state: u8,
	angle: i16,
	counter: [2]i8,
	angle_from_table: bool,
}

ball_place_deterministic :: proc(input: Ball_Place_Input) -> Ball_Place_Result {
	out := Ball_Place_Result{x = input.x, y = input.y, side = input.side, state = u8(input.draw_state), angle = input.old_angle, counter = input.counter}
	dx := i32(input.x) - i32(input.old_x)
	dy := i32(input.y) - i32(input.old_y)
	if dx != 0 || dy != 0 {
		index := dy + dx*0x18
		if index >= 0 && index*2+1 < i32(len(input.angle_table)) {
			out.angle = input.angle_table[index*2]
			out.angle_from_table = true
		}
	}
	if input.side == 0 || input.side == 1 {
		side := int(input.side)
		out.counter[side] += 1
		other := 1 - side
		if out.counter[other] > 0 {out.counter[other] -= 10}
	}
	return out
}
