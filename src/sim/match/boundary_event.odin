package match

// Earlier reduced branch summary of 006FA250. Superseded by
// boundary_effect.odin, which ports the same function completely. Known gaps
// here: the commentary-8 branch falls through to selection in the original, and
// the selection gate also requires match+0x8EB2 == 0 and a non-zero commit flag.
// Kept only for the existing branch-order check.

Boundary_Event :: enum u8 {
	None,
	State7,
	Commentary8,
	Selection,
}

Boundary_Event_Input :: struct {
	boundary_ok: bool,
	param1_is_6: bool,
	player_found: bool,
	reaction_roll: int,
	selection_product: int,
	selection_roll: int,
}

boundary_event :: proc(input: Boundary_Event_Input) -> Boundary_Event {
	if !input.boundary_ok {return .None}
	if !input.param1_is_6 && input.player_found {
		if input.reaction_roll != 0 {return .State7}
		return .Commentary8
	}
	if input.selection_product-input.selection_roll != 0 && input.selection_roll <= input.selection_product {
		return .Selection
	}
	return .None
}
