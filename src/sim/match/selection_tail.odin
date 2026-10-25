package match

// 00713FC0 — decision tail (LAB_00714928, +0x1AA == 0 path).
//
// goal_side_offset (006C4130) first; a non-negative offset can trigger
// rng(offset*5) / rng(3) and the 0x6B step through 006F5B80. Otherwise, when
// the player already stands on the target cell, role 1 with +0x10A, the coarse
// relation (006CD5F0) and the neighbor path branch to states 0x76/0x6A/0x69.
// Away from the cell the bound is trunc(f32[+0xE1] + 10.0) and rng(that)
// compares with +0x109 before states 0x68/0x6A/0x69.
//
// Boundaries: 006F09F0 (direct/step call) and 006BCE80 (neighbor_choice with
// param 4, not the ported flags-0 path); the +0x35 += 7 before the neighbor
// call is applied, the call itself is not executed.

TAIL_ANGLE :: 0x006F09F0
TAIL_NEIGHBOR :: 0x006BCE80

Selection_Tail :: struct {
	ok: bool,
	state: u16,
	boundary: u32,
	x: i8,
	y: i8,
}

selection_tail :: proc(
	arena: []u8,
	player_at: int,
	target_x, target_y: i8,
	rng: proc "contextless" (int) -> int,
) -> (out: Selection_Tail) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || player_at+0x10B > len(arena) {return {}}
	out.ok = true
	role := role_query(arena, match_at, player_at)
	x := i8(arena[player_at+0x102])
	y := i8(arena[player_at+0x103])

	offset, offset_ok := goal_side_offset(arena, player_at)
	if !offset_ok {return {}}
	if i32(offset) >= 0 {
		first := rng(int(i32(offset)*5))
		second := rng(3)
		if i32(second) < i32(first)+i32(i8(arena[player_at+0x107])) {
			out.state = 0x006B
			_, step_x, step_y, step_ok := step_vertical(arena, player_at, false)
			if !step_ok {return {}}
			out.boundary = TAIL_ANGLE
			out.x = step_x
			out.y = step_y
			return out
		}
	}

	if x == target_x && y == target_y {
		if role == 1 && i8(arena[player_at+0x10A]) != 0 {
			out.state = 0x0076
			out.boundary = TAIL_ANGLE
			out.x = x
			out.y = y
			return out
		}
		coarse, coarse_ok := coarse_relation(arena, player_at)
		if !coarse_ok {return {}}
		if i8(arena[player_at+0x10A]) == 0 && !coarse {
			if i8(arena[player_at+0x107]) != 0 {
				put_u16(arena, player_at+0x35, u16(i32(transmute(i16)read_u16(arena, player_at+0x35))+7))
				out.state = 0x006A
				out.boundary = TAIL_NEIGHBOR
				return out
			}
			if i8(arena[player_at+0x101]) != 0 && role&6 == 0 && i8(arena[player_at+0x107]) != 0 {
				put_u16(arena, player_at+0x35, u16(i32(transmute(i16)read_u16(arena, player_at+0x35))+7))
				out.state = 0x0069
				out.boundary = TAIL_NEIGHBOR
				return out
			}
		}
		out.state = 0x0076
		out.boundary = TAIL_ANGLE
		out.x = x
		out.y = y
		return out
	}

	weight := transmute(f32)read_u32(arena, player_at+0xE1)
	bound := i32(f64(weight)+10.0)
	if bound < 0 {bound = 0}
	draw := rng(int(bound))
	if i32(i8(arena[player_at+0x109])) <= i32(draw) {
		out.state = 0x0068
		out.boundary = TAIL_ANGLE
		out.x = target_x
		out.y = target_y
		return out
	}
	if i8(arena[player_at+0x107]) != 0 {
		put_u16(arena, player_at+0x35, u16(i32(transmute(i16)read_u16(arena, player_at+0x35))+7))
		out.state = 0x006A
		out.boundary = TAIL_NEIGHBOR
		return out
	}
	if i8(arena[player_at+0x101]) != 0 && role&6 == 0 && i8(arena[player_at+0x107]) != 0 {
		put_u16(arena, player_at+0x35, u16(i32(transmute(i16)read_u16(arena, player_at+0x35))+7))
		out.state = 0x0069
		out.boundary = TAIL_NEIGHBOR
		return out
	}
	out.state = 0x0068
	out.boundary = TAIL_ANGLE
	out.x = target_x
	out.y = target_y
	return out
}
