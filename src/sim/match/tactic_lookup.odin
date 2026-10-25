package match

// Compose the cVar9 gate with the tactic cell nibble read. The grid, slot and
// side flags are caller inputs; 00717410 and the later nibble adjustments are
// outside this composition.

Tactic_Lookup_Input :: struct {
	match_side: i8,
	player_side: i8,
	second_present: bool,
	second_side: i8,
	state_byte: i8,
	ball_x, ball_y: i8,
	slot: i8,
	cell_x, cell_y: i8,
}

tactic_lookup :: proc(grid: []u8, input: Tactic_Lookup_Input) -> (low, high: u8, ok: bool) {
	flag := tactic_side_flag({
		match_side = input.match_side,
		player_side = input.player_side,
		second_present = input.second_present,
		second_side = input.second_side,
		state_byte = input.state_byte,
		ball_x = input.ball_x,
		ball_y = input.ball_y,
	})
	return tactic_cell(grid, input.cell_x, input.cell_y, input.slot, flag)
}
