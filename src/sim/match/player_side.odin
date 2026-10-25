package match

// Exact 00714D30: returns player+0x27 (side/role byte).
player_side :: proc(arena: []u8, player_at: int) -> (i8, bool) {
	if player_at < 0 || player_at+STRIDE > ARENA_LEN {return 0, false}
	return i8(arena[player_at+0x27]), true
}
