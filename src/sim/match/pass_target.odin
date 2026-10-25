package match

// Pass-target gates from the prefix of 00700420.
// The RNG, distance table, 00713D90 and 00713CBE are outside this gate.
// Status codes: 0 = proceed, 1 = early status 1, 3 = status 3, 2 = rejected by
// busy/role (the original returns before any further work).

Pass_Target_Input :: struct {
	side: i8, // player+0x27
	x, y: i8, // player+0x102/+0x103
	target_y: i8, // param_2
	busy: u8, // player+0x2B
	role_ok: bool, // cm_role_query & 0xFFFF == 1
}

Pass_Target_Result :: struct {
	rejected: bool,
	status: u8,
	proceed: bool,
}

pass_target_gate :: proc(input: Pass_Target_Input) -> Pass_Target_Result {
	if input.busy > 1 || !input.role_ok {return {rejected = true}}
	if input.side == 1 && input.y < input.target_y {return {status = 1}}
	if input.side == 0 && input.target_y < input.y {return {status = 1}}
	if input.side == 1 {
		if input.x < 2 || input.x > 6 || input.y < 10 {return {status = 3}}
		if input.y > 11 {return {status = 3}}
	} else {
		if input.x < 2 || input.x > 6 || input.y < 0 || input.y > 1 {return {status = 3}}
	}
	return {proceed = true}
}
