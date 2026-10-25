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

// Write the deterministic placement into the match arena (006CD770 effect),
// then run the 006CD490 ball-out ordering. The caller supplies the already
// drawn rng(4); jitter/player-loop are outside this subset.
Ball_After_Action :: struct {
	place: Ball_Place_Result,
	out: Ball_Out_Apply,
	ok: bool,
}

apply_ball_place_result :: proc(arena: []u8, player_at: int, r: Ball_Place_Result, extra: u8) -> bool {
	pointer := read_u32(arena, player_at+0x19e)
	if pointer < FIXTURE_BASE {return false}
	at := int(pointer - FIXTURE_BASE)
	if at < 0 || at+0x8eb8 > ARENA_LEN {return false}
	arena[at+0x8ea7] = u8(r.x)
	arena[at+0x8ea8] = u8(r.y)
	arena[at+0x8ea9] = r.state
	arena[at+0x8eaa] = extra
	arena[at+0x8eab] = u8(r.side)
	arena[at+0x8ed8] = u8(u16(r.angle))
	arena[at+0x8ed9] = u8(u16(r.angle)>>8)
	arena[at+0x8d46] = u8(r.counter[0])
	arena[at+0x8d47] = u8(r.counter[1])
	return true
}

apply_ball_place :: proc(arena: []u8, player_at: int, input: Ball_Place_Input) -> (Ball_Place_Result, bool) {
	r := ball_place_deterministic(input)
	return r, apply_ball_place_result(arena, player_at, r, 0)
}

ball_after_action :: proc(arena: []u8, player_at: int, input: Ball_Place_Input) -> Ball_After_Action {
	r, ok := apply_ball_place(arena, player_at, input)
	if !ok {return {ok = false}}
	out := apply_ball_out(arena, player_at, Ball_Out_Input{x = r.x, y = r.y, state = i8(r.state), side = r.side, param_1 = r.side})
	return {place = r, out = out, ok = out.ok}
}

// Compose the jitter prefix with the deterministic placement and ball-out.
ball_after_action_jitter :: proc(arena: []u8, player_at: int, jitter: Ball_Jitter_Input, base: Ball_Place_Input) -> Ball_After_Action {
	j := ball_jitter(jitter)
	place := base
	place.x = j.x
	place.y = j.y
	return ball_after_action(arena, player_at, place)
}

// Full modelled pipeline of 006CD770 minus the real RNG/007160D0 effects:
// optional carrier release, jitter, deterministic placement, ball-out and the
// per-player selection loop. Each sub-step is a verified port; this function
// only fixes their order.
Ball_Full_Result :: struct {
	release_called: bool,
	release_ok: bool,
	place: Ball_Place_Result,
	out: Ball_Out_Apply,
	loop: Player_Loop_Result,
	ok: bool,
}

ball_full_action :: proc(arena: []u8, player_at: int, carrier_present: bool, jitter: Ball_Jitter_Input, base: Ball_Place_Input, loop_input: Player_Loop_Input) -> Ball_Full_Result {
	out := Ball_Full_Result{}
	if carrier_present {
		out.release_called = true
		out.release_ok = carrier_release(arena, player_at)
		if !out.release_ok {return out}
	}
	j := ball_jitter(jitter)
	place_input := base
	place_input.x = j.x
	place_input.y = j.y
	placed, ok := apply_ball_place(arena, player_at, place_input)
	if !ok {return out}
	out.place = placed
	out.out = apply_ball_out(arena, player_at, Ball_Out_Input{x = placed.x, y = placed.y, state = i8(placed.state), side = placed.side, param_1 = placed.side})
	out.loop = ball_player_loop(loop_input)
	out.ok = out.out.ok
	return out
}
