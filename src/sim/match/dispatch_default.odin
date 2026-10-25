package match

// Dispatcher 007109F0, default body 00710ABD — first branch only.
// Default is reached for states 0, 1, 9..255 (and by fallthrough from 8).
// The body does NOT clear match+8EB2.
//   if param_1 == 4: frame+0x74 = 4, frame+0x36 = (side==0 ? 11 : 0),
//                    jump 0071101C (skips 006C2BE0 / 00715F50)
//   else: 006C2BE0(match, this, frame+0x74, frame+0x36), then 00715F50
// Everything after that is an explicit Unported boundary.

Default_Result :: struct {
	entered: bool,
	state_cleared: bool, // always false for the default body
	skip_preparation: bool,
	lane: i8,
	boundary: u32,
}

dispatch_default :: proc(match_state: i8, param1: i8, side: i8) -> Default_Result {
	in_default := match_state == 0 || match_state == 1 || match_state >= 9
	if !in_default {return {}}
	out := Default_Result{entered = true, state_cleared = false}
	if param1 == 4 {
		out.skip_preparation = true
		out.lane = side == 0 ? 11 : 0
		out.boundary = 0x71101c
		return out
	}
	out.boundary = 0x710abd
	return out
}
