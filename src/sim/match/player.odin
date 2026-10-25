package match

// Exact 007160D0: player+0x2B += param_1 (signed byte arithmetic wraps).
player_busy_add :: proc(arena: []u8, player_at: int, value: u8) -> bool {
	if player_at < 0 || player_at+STRIDE > ARENA_LEN {return false}
	at := player_at+0x2b
	arena[at] = u8((u16(arena[at]) + u16(value)) & 0xff)
	return true
}
