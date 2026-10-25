package match

// High-level control flow of 006FA250 after the boundary call. Side effects
// (commentary queue, 006BB9A0, field writes) are represented by the enum; the
// caller performs them. This keeps the branch order testable without porting
// the 132 KB 006FAD40 itself.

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
