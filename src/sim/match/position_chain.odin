package match

// 00713FC0 — composed chain for the +0x1AA == 0 path.
//
// entry (00713FC0 prefix) -> target cell (006C2BE0 + role_adjust + role
// overrides) -> effort/gate -> y adjustments/lane step -> decision tail.
// Every unported continuation is reported as a boundary:
//   006F09F0  direction selection
//   006BCE80  cm_neighbor_choice (param 4)
//   007143A7  entry continue (this chain, not a boundary)
// The +0x1AA payload (when present) runs between the y adjustments and the
// tail; it either returns its own boundary, reports fatal, or continues to the
// tail when +0x10A is zero. The offside entry path returns with stage 1 and no
// boundary (it ends in 006F46B0 inside the ported prefix).

Position_Chain :: struct {
	ok: bool,
	stage: u8,
	boundary: u32,
	state: u16,
	direction_action: i16,
	x: i8,
	y: i8,
	offside: bool,
	payload: bool,
	fatal: bool,
}

position_chain :: proc(
	arena: []u8,
	player_at: int,
	distance_table: []f32,
	rng: proc "contextless" (int) -> int,
	source: ^Match_Random_Source = nil,
) -> (out: Position_Chain) {
	entry := selection_entry_2(arena, player_at, distance_table, rng, source)
	if !entry.ok {return {}}
	out.ok = true
	out.stage = 1
	out.x = entry.x
	out.y = entry.y
	out.offside = entry.offside
	out.direction_action = entry.direction_action
	if entry.boundary != 0 && entry.boundary != SELECTION2_CONTINUE {
		out.boundary = entry.boundary
		return out
	}
	if entry.offside {
		return out
	}

	x, y, target_ok := selection_target_cell(arena, player_at, rng, source)
	if !target_ok {return {}}
	out.stage = 2
	out.x = x
	out.y = y

	effort, path, effort_ok := selection_effort(arena, player_at)
	if !effort_ok {return {}}
	out.stage = 3

	adjusted_y := selection_y_adjust(arena, player_at, x, y, effort, path, rng, source)
	if !adjusted_y.ok {return {}}
	out.stage = 4
	out.x = adjusted_y.x
	out.y = adjusted_y.y

	if payload_pointer := read_u32(arena, player_at+0x1AA); payload_pointer != 0 {
		payload := selection_payload(arena, player_at, entry.bit4, rng, source)
		out.stage = 5
		out.payload = true
		if payload.fatal {
			out.fatal = true
			return out
		}
		if !payload.continue_tail {
			out.boundary = payload.boundary
			out.state = payload.state
			out.x = payload.x
			out.y = payload.y
			return out
		}
	}

 tail := selection_tail(arena, player_at, adjusted_y.x, adjusted_y.y, rng, source)
	if !tail.ok {return {}}
	out.stage = 5
	out.boundary = tail.boundary
	out.state = tail.state
	out.x = tail.x
	out.y = tail.y
	return out
}
