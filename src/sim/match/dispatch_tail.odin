package match

// Final routing decision of 007103E0 for a player that is not the carrier.
// The original calls 00713FC0 on the "other" route and 00714D40 on the move
// route; the carrier path is left to the caller (loop + 007109F0).

Tail_Route :: enum {
	Carrier_Path,
	Other,
	Move,
}

Tail_Route_Input :: struct {
	is_carrier: bool,
	side: i8,
	match_side: i8,
	second_present: bool,
	second_side: i8,
	filter_allows: bool,
	match_state: i8,
}

tail_route :: proc(input: Tail_Route_Input) -> Tail_Route {
	if input.is_carrier {return .Carrier_Path}
	cond1 := input.match_side != (input.side == 0 ? 1 : 0)
	cond2 := input.side == input.match_side ||
		(input.second_present && input.second_side == input.side) ||
		(input.filter_allows && input.match_state != -1)
	if cond1 && cond2 {return .Other}
	return .Move
}
