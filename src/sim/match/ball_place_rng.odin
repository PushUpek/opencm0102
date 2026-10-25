package match

import r "../random"

// RNG part of 006CD770 around the deterministic placement:
//   if param3==0 -> +8EAA = 0, otherwise rng(param3+1)+1;
//   then rng(4) -> +8EA9.
// Position/angle/counter stay in ball_place_deterministic.

Ball_Place_RNG_Input :: struct {
	x, y: i8,
	side: i8,
	old_x, old_y: i8,
	old_angle: i16,
	param3: i32,
	angle_table: []i16,
	counter: [2]i8,
}

Ball_Place_RNG_Result :: struct {
	place: Ball_Place_Result,
	extra_byte: u8, // +8EAA
	draws: r.Draw_Trace,
	ok: bool,
}

ball_place_rng :: proc(state: ^r.State, table: []i32, precision: r.Precision, input: Ball_Place_RNG_Input) -> Ball_Place_RNG_Result {
	out := Ball_Place_RNG_Result{}
	if input.param3 != 0 {
		value, ok := r.bounded_traced(state, table, input.param3+1, precision, &out.draws, 0x6cd7a0)
		if !ok {return out}
		out.extra_byte = u8(value+1)
	}
	state_draw, ok := r.bounded_traced(state, table, 4, precision, &out.draws, 0x6cd7c4)
	if !ok {return out}
	out.place = ball_place_deterministic({
		x = input.x, y = input.y, side = input.side,
		old_x = input.old_x, old_y = input.old_y, old_angle = input.old_angle,
		draw_state = state_draw, angle_table = input.angle_table, counter = input.counter,
	})
	out.ok = true
	return out
}
