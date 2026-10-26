package match

// 00716630 — the attempt ladder for one candidate in the ball cell.
//
// The original tries 007164B0(this, 4, candidate), then 3, then 2, and stops at
// the first success (the branch-specific commentary and energy effects follow
// outside this helper). `this` is the acting player; param_2 is the candidate
// pointer, compared against actor+0x1A6 inside 007164B0.

step_attempts :: proc(
	arena: []u8,
	actor_at: int,
	candidate_at: int,
	rng: proc "contextless" (int) -> int,
) -> (attempt: u8, ok: bool) {
	if actor_at < 0 || candidate_at < 0 {return 0, false}
	pointer := i32(FIXTURE_BASE+u32(candidate_at))
	for code in ([3]u8{4, 3, 2}) {
		success, roll_ok := attempt_roll(arena, actor_at, code, pointer, rng)
		if !roll_ok {return 0, false}
		if success {return code, true}
	}
	return 0, true
}
