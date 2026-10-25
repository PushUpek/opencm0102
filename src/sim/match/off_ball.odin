package match

import g "../geometry"

// 007103E0 — off-ball reaction / selection (1 547 B).
//
// The five early blocks are ported with the exact draw order and short-circuit
// conditions. Each block scans the candidate list at player+0x1AE (count at
// +0x101) and calls 00714D40 for every eligible candidate; that call is the
// boundary, so the port reports the first candidate and stops. Blocks 5 and 6
// end at 00713FC0 / 007109F0, also boundaries.
//
// The final while-loop continuation after 007109F0 and the hidden __ftol
// operand there are outside this port: the boundary is reported instead.

OFF_BALL_SELECTED :: 0x00714D40
OFF_BALL_POSITION :: 0x00713FC0
OFF_BALL_DISPATCH :: 0x007109F0

Off_Ball_Result :: struct {
	ok: bool,
	boundary: u32,
	candidate: int,
	state_written: bool,
}

@(private)
off_ball_candidates :: proc(arena: []u8, player_at: int, rng: proc "contextless" (int) -> int) -> (int, bool) {
	count := i8(arena[player_at+0x101])
	px := i8(arena[player_at+0x102])
	py := i8(arena[player_at+0x103])
	for index in 0 ..< int(count) {
		pointer := read_u32(arena, player_at+0x1AE+index*4)
		if pointer < FIXTURE_BASE {continue}
		candidate := int(pointer-FIXTURE_BASE)
		if !candidate_gate(arena, candidate, px, py) {continue}
		draw := rng(900)
		product := i32(i8(arena[player_at+0x107]))*i32(i8(arena[player_at+0x104]))
		if product == i32(draw+50) || product < i32(draw+50) {return candidate, true}
	}
	return -1, false
}

@(private)
off_ball_finish :: proc(arena: []u8, player_at: int, rng: proc "contextless" (int) -> int) -> (int, bool) {
	candidate, hit := off_ball_candidates(arena, player_at, rng)
	put_u16(arena, player_at+0x198, 0x0067)
	if arena[player_at+0x2B] == 0 {arena[player_at+0x2B] = 1}
	old := transmute(f32)read_u32(arena, player_at+0x4D)
	put_u32(arena, player_at+0x4D, transmute(u32)(old+f32(rng(5)+5)))
	return candidate, hit
}

off_ball :: proc(
	arena: []u8,
	player_at: int,
	distance_table: []f32,
	rng: proc "contextless" (int) -> int,
) -> (out: Off_Ball_Result) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || player_at+0x1A2 > len(arena) {return {}}
	out.candidate = -1
	carrier := -1
	if pointer := read_u32(arena, match_at+0xF582); pointer >= FIXTURE_BASE {carrier = int(pointer-FIXTURE_BASE)}
	side := i8(arena[player_at+0x27])
	px := i8(arena[player_at+0x102])
	py := i8(arena[player_at+0x103])
	role := role_query(arena, match_at, player_at)

	// Block 1: loose-ball reaction.
	if player_at != carrier && role&1 == 0 {
		weight := transmute(f32)read_u32(arena, player_at+0x4D)
		first := rng(0x41)
		second := rng(10)
		if weight*0.0078125+f32(second) <= f32(first) {
			candidate, hit := off_ball_candidates(arena, player_at, rng)
			out.candidate = candidate
			put_u16(arena, player_at+0x198, 0x0067)
			out.state_written = true
			out.ok = true
			if hit {out.boundary = OFF_BALL_SELECTED}
			return out
		}
	}

	// Block 2: side/commentary gate.
	if player_at != carrier && role&1 == 0 {
		match_side := i8(arena[match_at+0x8EAE])
		gate := false
		if i32(match_side) == i32(side == 0 ? 1 : 0) {
			gate = true
		} else if side != match_side {
			last := -1
			if pointer := read_u32(arena, match_at+0xF57A); pointer >= FIXTURE_BASE {last = int(pointer-FIXTURE_BASE)}
			if last < 0 || i8(arena[last+0x27]) != side {
				helper := g.commentary_gate_006cb960(side == 0 ? 1 : 0, i8(arena[match_at+0x8EA7]), i8(arena[match_at+0x8EA8]))
				if !helper || i8(arena[match_at+0x8EA9]) == -1 {gate = true}
			}
		}
		if gate && rng(0x14) == 0 && i8(arena[player_at+0x10D]) == 0 {
			candidate, hit := off_ball_finish(arena, player_at, rng)
			out.candidate = candidate
			out.state_written = true
			out.ok = true
			if hit {out.boundary = OFF_BALL_SELECTED}
			return out
		}
	}

	// Block 3: deep-cell reaction.
	if player_at != carrier && i8(arena[match_at+int(side)+0x1AB]) == 5 && role&1 == 0 {
		distance, distance_ok := table_distance(distance_table, px, py, 4, side == 0 ? 11 : 0)
		if distance_ok {
			first := rng(0x0C)
			if f64(distance) < f64(first) {
				second := rng(10)
				if i8(arena[player_at+0x10D]) < i8(second) {
					candidate, hit := off_ball_finish(arena, player_at, rng)
					out.candidate = candidate
					out.state_written = true
					out.ok = true
					if hit {out.boundary = OFF_BALL_SELECTED}
					return out
				}
			}
		}
	}

	// Block 4: busy player with a candidate.
	if i8(arena[player_at+0x2B]) != 0 && player_at != carrier {
		candidate, hit := off_ball_candidates(arena, player_at, rng)
		out.candidate = candidate
		put_u16(arena, player_at+0x198, 0x0067)
		out.state_written = true
		out.ok = true
		if hit {out.boundary = OFF_BALL_SELECTED}
		return out
	}

	// Block 5: direct selection.
	if player_at != carrier {
		match_side := i8(arena[match_at+0x8EAE])
		last := -1
		if pointer := read_u32(arena, match_at+0xF57A); pointer >= FIXTURE_BASE {last = int(pointer-FIXTURE_BASE)}
		direct := false
		if i32(match_side) != i32(side == 0 ? 1 : 0) {
			if side == match_side {
				direct = true
			} else if last >= 0 && i8(arena[last+0x27]) == side {
				direct = true
			} else {
				helper := g.commentary_gate_006cb960(side == 0 ? 1 : 0, i8(arena[match_at+0x8EA7]), i8(arena[match_at+0x8EA8]))
				if helper && i8(arena[match_at+0x8EA9]) != -1 {direct = true}
			}
		}
		out.ok = true
		if direct {
			out.boundary = OFF_BALL_POSITION
		} else {
			out.boundary = OFF_BALL_SELECTED
		}
		return out
	}

	// Block 6: candidate scan, then the dispatcher boundary.
	candidate, hit := off_ball_candidates(arena, player_at, rng)
	out.candidate = candidate
	out.ok = true
	if hit {
		out.boundary = OFF_BALL_SELECTED
	} else {
		out.boundary = OFF_BALL_DISPATCH
	}
	return out
}
