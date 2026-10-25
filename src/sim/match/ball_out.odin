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
