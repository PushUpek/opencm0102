package match

// Dispatcher 007109F0, state 8 (entry 00710AB6). The case has one store:
// match+8EB2 = 0, then falls through into the default body at 00710ABD.
// The default body is not ported; this is an explicit fallthrough boundary.

Case8_Result :: struct {
	entered: bool,
	state_consumed: bool,
	falls_to_default: bool,
	boundary: u32,
}

dispatch_case8 :: proc(match_state: i8) -> Case8_Result {
	if match_state != 8 {return {}}
	return {entered = true, state_consumed = true, falls_to_default = true, boundary = 0x710abd}
}
