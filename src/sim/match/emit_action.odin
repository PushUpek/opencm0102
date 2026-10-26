package match

// 00716630 — composed action emission: attempt resolution, final commentary and
// the action queue entry.
//
// resolve_cell_attempt -> final_commentary(state, param) -> when 006CFC60
// succeeded, queue_action_entry with the state from the attempt and the
// 006CFC60 delta/flag (injected here).

Emit_Action :: struct {
	ok: bool,
	attempt: u8,
	commentary: u16,
	queued: bool,
	entry_index: int,
	param_after: i8,
	state: u16,
	boundary: u32,
}

emit_action :: proc(
	arena: []u8,
	match_at: int,
	actor_at: int,
	candidate_at: int,
	record_byte_1a: i8,
	param: i8,
	cfc60_ok: bool,
	cfc60_delta: i8,
	cfc60_flag: i8,
	rng: proc "contextless" (int) -> int,
) -> (out: Emit_Action) {
	resolved := resolve_cell_attempt(arena, actor_at, candidate_at, record_byte_1a, rng)
	if !resolved.ok {return {}}
	out.ok = true
	out.attempt = resolved.attempt
	if resolved.attempt == 0 {return out}
	commentary := final_commentary(arena, match_at, actor_at, candidate_at, resolved.commentary, resolved.state, param, rng)
	if !commentary.ok {return {}}
	out.commentary = commentary.code
	out.param_after = commentary.param_after
	out.state = resolved.state
	if commentary.queued && cfc60_ok {
		appended, index, entry_ok := queue_action_entry(arena, match_at, actor_at, candidate_at, i8(resolved.state), cfc60_delta, cfc60_flag)
		if !entry_ok {return {}}
		out.queued = true
		out.entry_index = index
		_ = appended
	}
	out.boundary = resolved.boundary
	return out
}
