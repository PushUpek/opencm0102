package match

// 00710ABD..00711046 — ported prologue of the dispatcher default branch.
//
// Mode 4 skips the tactic resolution: cell = 4, lane = side==0 ? 11 : 0.
// Otherwise 006C2BE0 produces (cell, lane), 00715F50 adjusts the cell (with its
// own RNG), and when the lane is beyond the player's y the table distance
// between the player and (cell, lane) is recorded.
// The prologue ends with the 006CB700 count (players beyond the player's y);
// the next original instruction is cm_goal_predicate at 00711046, so that call
// is the explicit boundary.
//
// The arena model keeps the match object at offset 0 (as the other ports do).

Default_Prologue :: struct {
	cell: u8,
	lane: i8,
	has_distance: bool,
	distance_bits: u32,
	count: i8,
	boundary: u32,
}

default_prologue :: proc(
	arena: []u8,
	player_at: int,
	mode: u8,
	distance_table: []f32,
	rng: proc "contextless" (int) -> int,
 source: ^Match_Random_Source = nil,
) -> (out: Default_Prologue, ok: bool) {
	if player_at+0x107 > len(arena) || len(arena) < 0x8EB2 {return {}, false}
	side := i8(arena[player_at+0x27])
	if mode == 4 {
		out.cell = 4
		out.lane = side == 0 ? 11 : 0
	} else {
		cell, lane, resolved := tactic_cell_resolve(arena, player_at)
		if !resolved {return {}, false}
		adjusted, adjusted_ok := role_adjust(arena, player_at, cell, rng, source)
		if !adjusted_ok {return {}, false}
		out.cell = u8(adjusted)
		out.lane = i8(lane)
	}
	x := i8(arena[player_at+0x102])
	y := i8(arena[player_at+0x103])
	if (side == 0 && out.lane < y) || (side == 1 && y < out.lane) {
		value, distance_ok := table_distance(distance_table, x, y, i8(out.cell), out.lane)
		if !distance_ok {return {}, false}
		out.has_distance = true
		out.distance_bits = transmute(u32)value
	}
	out.count = i8(count_ahead(arena, u8(side), y))
	out.boundary = 0x00711046
	return out, true
}
