package match

// 00713FC0 — y adjustments (LAB_007146e2 / LAB_00714743) and the lane step.
//
// C7: a rng(effort) draw above +0x107 jumps to the adjustment block.
// E2: side 0 requires match_y > player_y && player_y >= 8; side 1 requires
//     match_y < player_y && player_y < 4; with +0x109 set, count_ahead is
//     compared with rng(3)+1 and a smaller count jumps to the adjustment.
// Adjustment: y = (side != 0 ? 0 : 0x0B); x = (x+4)/2 (signed truncation).
// Then, with +0x107 set, lane_delta (006C4180) is added to y and negated for
// side 0 when non-negative.

Selection_Y :: struct {
	ok: bool,
	x: i8,
	y: i8,
	adjusted: bool,
}

selection_y_adjust :: proc(
	arena: []u8,
	player_at: int,
	x, y: i8,
	effort: u8,
	path: u8,
	rng: proc "contextless" (int) -> int,
	source: ^Match_Random_Source = nil,
) -> (out: Selection_Y) {
	match_at, valid := player_match(arena, player_at)
	if !valid || player_at+0x10A > len(arena) {return {}}
	out.ok = true
	out.x = x
	out.y = y
	side := i8(arena[player_at+0x27])
	if side < 0 || side > 1 {return {}}

	adjusted := false
	do_check := true
	if path == EFFORT_PATH_C7 {
		draw := match_roll(rng, source, int(effort))
		if i32(i8(arena[player_at+0x107])) <= i32(draw) {do_check = true} else {adjusted = true}
	}
	if do_check && !adjusted {
		py := i8(arena[player_at+0x103])
		my := i8(arena[match_at+0x8EA8])
		qualifies := false
		if side == 0 {
			qualifies = my > py && py >= 8
		} else {
			qualifies = my < py && py < 4
		}
		if qualifies && i8(arena[player_at+0x109]) != 0 {
			ahead := i8(count_ahead(arena, u8(side), py, exclude_carrier=true))
			draw := match_roll(rng, source, 3)
			if i32(ahead) < i32(draw)+1 {adjusted = true}
		}
	}
	if adjusted {
		out.y = 0
		if side == 0 {out.y = 0x0B}
		out.x = i8((i32(x)+4)/2)
		out.adjusted = true
	}

	if i8(arena[player_at+0x107]) != 0 {
		delta := lane_delta(arena, match_at, side, out.y)
		if delta >= 0 {
			if side == 0 {delta = -delta}
			out.y = i8(i32(out.y)+delta)
		}
	}
	return out
}
