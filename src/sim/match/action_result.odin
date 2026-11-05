package match

// 006CD770 — action result / ball placement (685 B, G3).
//
// Ported: carrier release, ball x/y writes, the spread draws, the random angle
// table update at match+0x8ED8, the 0x8EA9 draw, the 0x8EAB target and the
// 0x8D46 counter, the two-side player loop (007160D0 = player+0x2B += draw),
// and the keeper branch selection. Explicit boundaries:
//   * 0070A910 / 0070C040 — keeper threshold bodies (5-6 KB), reported as flags;
//   * 006CD490 — the follow-up action body (346 B), reported as the boundary.
//
// RNG is injected and must mirror 0090CFC0 (rng(0) performs no draw).

ACTION_RESULT_FOLLOW :: 0x006CD490

Action_Result_Input :: struct {
	x: u8, // param_1
	y: u8, // param_2
	spread: i8, // param_3
	target: i8, // param_4: small index/side, -1 = draw
	flag5: u8,
	flag6: u8,
	keeper: int, // param_7 as arena offset, -1 = null
}

Action_Result :: struct {
	ok: bool,
	x: u8,
	y: u8,
	angle_bits: u16,
	state_angle: u8,
	last_side: i8,
	loops: int,
	keeper_branch: u8, // 0 none, 1 = 0070A910, 2 = 0070C040
	boundary: u32,
}

@(private)
action_draw :: proc(rng: proc "contextless" (int) -> int, bound: int, source: ^Match_Random_Source = nil) -> int {
	if source != nil {return match_roll(rng,source,bound)}
	if bound == 0 {return 0}
	return rng(bound)
}

action_result :: proc(
	arena: []u8,
	input: Action_Result_Input,
	angle_table: []i16,
	rng: proc "contextless" (int) -> int,
	source: ^Match_Random_Source = nil,
	angle_bias: int = 0,
) -> (out: Action_Result, ok: bool) {
	if len(arena) < 0x8ED9 {return {}, false}
	possession := read_u32(arena, 0xF582)
	if possession != 0 {
		if possession < FIXTURE_BASE {return {}, false}
		if !carrier_release(arena, int(possession-FIXTURE_BASE)) {return {}, false}
	}
	arena[0x8EA7] = input.x
	arena[0x8EA8] = input.y
	if i8(arena[0x8EAE]) != -1 {arena[0x8EAE] = 0xFF}
	target := input.target
	if target == -1 {
		if action_draw(rng, 2, source) == 0 {target = 1} else {target = 0}
	}
	new_x := input.x
	new_y := input.y
	spread_bound := int(input.spread)+1
	if input.flag5 == 0 && (i8(arena[0x8EA7]) < 2 || i8(arena[0x8EA7]) > 6) && action_draw(rng, 4, source) != 0 {
		high: u8 = 0
		if i8(arena[0x8EA7]) > 1 {high = 1}
		new_x = u8(i32(high)-1)&0xF6+9
		first := action_draw(rng, spread_bound, source)
		y := i8(arena[0x8EA8])
		second := action_draw(rng, spread_bound, source)
		new_y = u8(i32(y)-i32(first)+i32(second))
	} else {
		for {
			n := spread_bound
			a := action_draw(rng, n, source)
			x := i8(arena[0x8EA7])
			b := action_draw(rng, n, source)
			new_x = u8(i32(x)-i32(a)+i32(b))
			c := action_draw(rng, n, source)
			y := i8(arena[0x8EA8])
			d := action_draw(rng, n, source)
			new_y = u8(i32(y)-i32(c)+i32(d))
			if input.flag5 == 0 {break}
			if !(i8(new_y) < 0 || i8(new_y) > 11) {break}
		}
	}
	state_angle: u8
	if input.spread == 0 {
		state_angle = 0
	} else {
		state_angle = u8(action_draw(rng, spread_bound, source)+1)
	}
	arena[0x8EAA] = state_angle
	dx := i32(i8(new_x))-i32(i8(arena[0x8EA7]))
	dy := i32(i8(new_y))-i32(i8(arena[0x8EA8]))
	angle_bits: u16
	if dx == 0 && dy == 0 {
		angle_bits = read_u16(arena, 0x8ED8)
	} else {
		index := dy+dx*0x18+i32(angle_bias)
		if index < 0 || index >= i32(len(angle_table)) {return {}, false}
		angle_bits = transmute(u16)angle_table[index]
	}
	put_u16(arena, 0x8ED8, angle_bits)
	arena[0x8EA9] = u8(action_draw(rng, 4, source))
	arena[0x8EA7] = new_x
	arena[0x8EA8] = new_y
	arena[0x8EAB] = u8(target)
	if target != -1 {
		write_at := 0x8D46+int(target)
		read_at := 0x8D46+int(target == 0 ? 1 : 0)
		if write_at >= len(arena) || read_at >= len(arena) {return {}, false}
		arena[write_at] += 1
		value := i8(arena[read_at])
		if value > 0 {arena[read_at] = u8(value-10)}
	}
	loops := 0
	if input.flag6 != 0 {
			for side in 0 ..< 2 {
				for index in 0 ..< LOOKUP_COUNT {
					at := player_at(u8(side), index)
					if i8(arena[at+0x19]) >= 0 && arena[at+0x105] == 0 && action_draw(rng, 3, source) == 0 {
						arena[at+0x2B] += u8(action_draw(rng, 2, source))
					}
				}
			}
		loops = 2
	}
	keeper_branch: u8 = 0
	if input.keeper >= 0 && i8(arena[0x8EA7]) == 4 && (i8(arena[0x8EA8]) == -1 || i8(arena[0x8EA8]) == 12) && action_draw(rng, 4, source) != 0 {
		if input.keeper+0x28 > len(arena) {return {}, false}
		keeper_side := i8(arena[input.keeper+0x27])
		if i8(arena[0x8EA8]) == -1 {
			if keeper_side == 0 {keeper_branch = 2} else {keeper_branch = 1}
		} else {
			if keeper_side == 0 {keeper_branch = 1} else {keeper_branch = 2}
		}
	}
	out = Action_Result{
		ok = true,
		x = arena[0x8EA7],
		y = arena[0x8EA8],
		angle_bits = angle_bits,
		state_angle = state_angle,
		last_side = i8(target),
		loops = loops,
		keeper_branch = keeper_branch,
	}
	if i8(arena[0x8EB2]) != 0 {return out, true}
	out.boundary = ACTION_RESULT_FOLLOW
	return out, true
}
