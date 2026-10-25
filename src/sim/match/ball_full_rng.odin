package match

import r "../random"

// Full modelled 006CD770 with the real RNG:
// release -> jitter -> placement (incl. +8EAA/+8EA9) -> ball-out -> player loop.
// Position/angle/counter and busy helpers are the verified sub-ports.

Ball_Full_RNG_Result :: struct {
	release_called: bool,
	release_ok: bool,
	jitter: Ball_Jitter_RNG_Result,
	place: Ball_Place_RNG_Result,
	out: Ball_Out_Apply,
	loop: Player_Loop_RNG_Result,
	applied: int,
	ok: bool,
}

ball_full_rng :: proc(arena: []u8, player_at: int, carrier_present: bool, jitter_input: Ball_Jitter_RNG_Input, base: Ball_Place_RNG_Input, loop_input: Player_Loop_Input, state: ^r.State, table: []i32, precision: r.Precision) -> Ball_Full_RNG_Result {
	out := Ball_Full_RNG_Result{}
	if carrier_present {
		out.release_called = true
		out.release_ok = carrier_release(arena, player_at)
		if !out.release_ok {return out}
	}
	out.jitter = ball_jitter_rng(state, table, precision, jitter_input)
	if !out.jitter.ok {return out}
	place_input := base
	place_input.x = out.jitter.x
	place_input.y = out.jitter.y
	out.place = ball_place_rng(state, table, precision, place_input)
	if !out.place.ok {return out}
	if !apply_ball_place_result(arena, player_at, out.place.place, out.place.extra_byte) {return out}
	out.out = apply_ball_out(arena, player_at, Ball_Out_Input{x = out.place.place.x, y = out.place.place.y, state = i8(out.place.place.state), side = out.place.place.side, param_1 = out.place.place.side})
	out.loop = ball_player_loop_rng(state, table, precision, loop_input)
	if !out.loop.ok {return out}
	applied, ok := apply_player_loop(arena, Player_Loop_Result{moved = out.loop.moved, value = out.loop.value})
	if !ok {return out}
	out.applied = applied
	out.ok = out.out.ok
	return out
}
