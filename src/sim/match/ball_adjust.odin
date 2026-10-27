package match

import r "../random"

// 006BBE40 — ball position nudge (287 B).
//
// Only runs with no carrier (match+0xF582) and no last action (+0xF57A) and a
// non-zero +0x8EAA. A non-zero match state clears +0x8EAA/+0x8EA9 and returns.
// Otherwise the angle at +0x8ED8 selects a one-cell move; when the ball leaves
// the pitch the original calls 006CD490 with the +0x8EAB byte, which the port
// forwards to the already ported action_follow.

Ball_Adjust :: struct {
	ok: bool,
	boundary: u32,
	follow_called: bool,
	follow_code: u8,
	follow_state: u8,
	follow_commentary: u16,
	x: i8,
	y: i8,
}

ball_adjust :: proc(arena: []u8, rng: proc "contextless" (int) -> int, random: ^r.State = nil, table: []i32 = nil, pc: r.Precision = .Bits_24, execute_follow: bool = true) -> (out: Ball_Adjust) {
	if len(arena) < 0x8ED9 {return {}}
	out.ok = true
	if read_u32(arena, 0xF582) != 0 {return out}
	if read_u32(arena, 0xF57A) != 0 {return out}
	state_angle := i8(arena[0x8EAA])
	if state_angle == 0 {return out}
	if i8(arena[0x8EB2]) != 0 {
		arena[0x8EAA] = 0
		arena[0x8EA9] = 0
		return out
	}
	do_move := true
	if state_angle < 2 {
		if state_angle >= 1 {
			draw_a, draw_b: int
			if random != nil {
				a, valid_a := r.bounded(random, table, i32(state_angle)*i32(state_angle), pc)
				b, valid_b := r.bounded(random, table, 2, pc)
				if !valid_a || !valid_b {return {}}
				draw_a, draw_b = int(a), int(b)
			} else {if rng == nil {return {}};draw_a = rng(int(state_angle)*int(state_angle));draw_b = rng(2)}
			do_move = !(draw_a < draw_b)
		} else {
			do_move = false
		}
	}
	if do_move {
		arena[0x8EAA] = u8(i32(state_angle)-1)
		if i8(arena[0x8EA9]) != 0 {
			arena[0x8EA9] = u8(i32(i8(arena[0x8EA9]))-1)
		}
		angle := transmute(i16)read_u16(arena, 0x8ED8)
		x := i8(arena[0x8EA7])
		y := i8(arena[0x8EA8])
		if i32(angle) < 0xDD || i32(angle) > 0x13F {
			if i32(angle) < 0x29 || i32(angle) > 0x8B {
				if i32(angle) < 0x83 || i32(angle) > 0xE5 {
					if !(i32(angle) > 0x31 && i32(angle) < 0x137) {
						arena[0x8EA8] = u8(i32(y)+1)
					}
				} else {
					arena[0x8EA8] = u8(i32(y)-1)
				}
			} else {
				arena[0x8EA7] = u8(i32(x)+1)
			}
		} else {
			arena[0x8EA7] = u8(i32(x)-1)
		}
	}
	x := i8(arena[0x8EA7])
	y := i8(arena[0x8EA8])
	out.x = x
	out.y = y
	if x < 0 || y < 0 || x > 8 || y > 11 {
		if !execute_follow {out.boundary = 0x006CD490;return out}
		follow := action_follow(arena, i8(arena[0x8EAB]))
		out.follow_called = true
		out.follow_code = follow.code
		out.follow_state = follow.state
		out.follow_commentary = follow.commentary
		out.ok = follow.ok
	}
	return out
}
