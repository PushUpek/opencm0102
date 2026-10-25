package match

// 006CD490 — follow-up after 006CD770 (346 B).
//
// Runs only while match+0x8EB2 is zero. It clears the side byte, releases the
// carrier, then classifies the ball cell:
//   x outside 0..8      -> state 2, side = (param_1 == 0), commentary 0x1F76
//   x inside, y < 0     -> param_1 == 1: state 4 / side 0 / 0x1F77
//                          otherwise:    state 3 / side 1 / 0x1F75
//   x inside, 0 <= y < 12 -> no change, returns 0
//   x inside, y >= 12   -> param_1 == 1: state 3 / side 0 / 0x1F75
//                          otherwise:    state 4 / side 1 / 0x1F77
// The commentary queue itself (006D6F70) is a request, not executed here.

Action_Follow_Result :: struct {
	ok: bool,
	code: u8, // returned low byte: 0 or 1
	state: u8, // match+0x8EB2 after the call
	side: i8, // match+0x8EAE after the call
	commentary: u16, // 006D6F70 code, 0 when none
	commentary_arg: i8,
	possession_released: bool,
}

action_follow :: proc(arena: []u8, param_1: i8) -> Action_Follow_Result {
	if len(arena) < 0x8F7B {return {}}
	out := Action_Follow_Result{
		ok = true,
		state = arena[0x8EB2],
		side = i8(arena[0x8EAE]),
	}
	if i8(arena[0x8EB2]) != 0 {out.code = 1; return out}
	if i8(arena[0x8EAE]) != -1 {arena[0x8EAE] = 0xFF}
	possession := read_u32(arena, 0xF582)
	if possession != 0 {
		if possession < FIXTURE_BASE {return {}}
		if !carrier_release(arena, int(possession-FIXTURE_BASE)) {return {}}
		out.possession_released = true
	}
	x := i8(arena[0x8EA7])
	y := i8(arena[0x8EA8])
	if x > -1 && x < 9 {
		if y < 0 {
			if param_1 == 1 {
				arena[0x8EB2] = 4
				arena[0x8EAE] = 0
				out.commentary = 0x1F77
				out.commentary_arg = 0
			} else {
				arena[0x8EB2] = 3
				arena[0x8EAE] = 1
				out.commentary = 0x1F75
				out.commentary_arg = 1
			}
			out.code = 1
		} else if y < 12 {
			out.code = 0
		} else {
			if param_1 == 1 {
				arena[0x8EB2] = 3
				arena[0x8EAE] = 0
				out.commentary = 0x1F75
				out.commentary_arg = 0
			} else {
				arena[0x8EB2] = 4
				arena[0x8EAE] = 1
				out.commentary = 0x1F77
				out.commentary_arg = 1
			}
			out.code = 1
		}
	} else {
		arena[0x8EB2] = 2
		if param_1 == 0 {arena[0x8EAE] = 1} else {arena[0x8EAE] = 0}
		out.commentary = 0x1F76
		out.commentary_arg = param_1 == 0 ? 1 : 0
		out.code = 1
	}
	out.state = arena[0x8EB2]
	out.side = i8(arena[0x8EAE])
	return out
}
