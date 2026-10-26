package match

// 00716630 — composed attempt resolution for one candidate.
//
// step_attempts picks 4/3/2 (or none) and the matching branch effects produce
// the commentary code, the state byte, the scaled energy and the side factor.
// 006BB950 (side-wide adjust) stays the boundary; `side_adjust` reports that it
// still has to run.

Resolve_Attempt :: struct {
	ok: bool,
	attempt: u8,
	commentary: u16,
	state: u16,
	energy: f32,
	side_factor: f32,
	side_adjust: bool,
	boundary: u32,
}

resolve_cell_attempt :: proc(
	arena: []u8,
	actor_at: int,
	candidate_at: int,
	record_byte_1a: i8,
	rng: proc "contextless" (int) -> int,
) -> (out: Resolve_Attempt) {
	attempt, attempt_ok := step_attempts(arena, actor_at, candidate_at, rng)
	if !attempt_ok {return {}}
	out.ok = true
	out.attempt = attempt
	switch attempt {
	case 4:
		effects := attempt4_effects(arena, candidate_at)
		if !effects.ok {return {}}
		out.commentary = effects.commentary
		out.state = effects.state
		out.energy = effects.energy
		out.side_factor = effects.side_factor
	case 3:
		effects := attempt3_effects(arena, candidate_at, record_byte_1a, rng)
		if !effects.ok {return {}}
		out.commentary = effects.commentary
		out.state = effects.state
		out.energy = effects.energy
		out.side_factor = effects.side_factor
	case 2:
		match_at := 0
		if pointer := read_u32(arena, candidate_at+0x19E); pointer >= FIXTURE_BASE {
			match_at = int(pointer-FIXTURE_BASE)
		}
		effects := attempt2_effects(arena, match_at, candidate_at, rng)
		if !effects.ok {return {}}
		out.commentary = effects.commentary
		out.state = effects.state
		out.energy = effects.energy
		out.side_factor = 1.15
	case:
		return out
	}
	out.side_adjust = true
	out.boundary = ATTEMPT_SIDE_ADJUST
	return out
}
