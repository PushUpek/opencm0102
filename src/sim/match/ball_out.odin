package match

// Pure out-of-play decision of 006CD490 (the state/carrier clearing itself is
// applied by the caller through carrier_release). Ball coordinates are the
// post-position match+8EA7/+8EA8; param_1 selects the side.

Ball_Out_Input :: struct {
	x, y: i8,
	state: i8, // match+8EB2 before the check
	side: i8,
	param_1: i8,
}

Ball_Out_Result :: struct {
	handled: bool,
	state: i8,
	side: i8,
	commentary: u16,
	clear_side: bool,
	release_carrier: bool,
}

ball_out_decision :: proc(input: Ball_Out_Input) -> Ball_Out_Result {
	if input.state != 0 {
		return {handled = true, state = input.state, side = input.side}
	}
	out := Ball_Out_Result{state = 0, side = input.side, clear_side = true, release_carrier = true}
	if input.x >= 0 && input.x < 9 {
		if input.y < 0 {
			out.handled = true
			if input.param_1 == 1 {out.state = 4;out.side = 0;out.commentary = 0x1f77} else {out.state = 3;out.side = 1;out.commentary = 0x1f75}
			return out
		}
		if input.y < 12 {return {handled = false, state = 0, side = input.side}}
		out.handled = true
		if input.param_1 == 1 {out.state = 3;out.side = 0;out.commentary = 0x1f75} else {out.state = 4;out.side = 1;out.commentary = 0x1f77}
		return out
	}
	out.handled = true
	out.state = 2
	out.side = input.param_1 == 0 ? 1 : 0
	out.commentary = 0x1f76
	return out
}

// Apply the 006CD490 ordering: clear side and release the carrier before the
// coordinate decision, then write the resulting state/side. In-play returns
// handled=false but still leaves the side cleared and the carrier released.
Ball_Out_Apply :: struct {
	result: Ball_Out_Result,
	ok: bool,
}

apply_ball_out :: proc(arena: []u8, player_at: int, input: Ball_Out_Input) -> Ball_Out_Apply {
	result := ball_out_decision(input)
	ok := true
	pointer := read_u32(arena, player_at+0x19e)
	if pointer < FIXTURE_BASE {return {result = result, ok = false}}
	at := int(pointer - FIXTURE_BASE)
	if at < 0 || at+0x8eb8 > ARENA_LEN {return {result = result, ok = false}}
	if input.state == 0 {
		arena[at+0x8eae] = 0xff
		ok = carrier_release(arena, player_at)
	}
	if result.handled {
		arena[at+0x8eb2] = u8(result.state)
		arena[at+0x8eae] = u8(result.side)
	}
	return {result = result, ok = ok}
}
