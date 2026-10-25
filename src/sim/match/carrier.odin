package match

// Exact 006F0970: release the current carrier and clear the match side/ball.
// The player object is addressed by its arena offset; the match pointer is
// read from player+0x19E.

carrier_release :: proc(arena: []u8, player_at: int) -> bool {
	if player_at < 0 || player_at+STRIDE > ARENA_LEN {return false}
	pointer := read_u32(arena, player_at+0x19e)
	if pointer < FIXTURE_BASE {return false}
	at := int(pointer - FIXTURE_BASE)
	if at < 0 || at+0x4790 > ARENA_LEN {return false}
	for i in 0..<4 {arena[at+0x4786+i] = 0}
	arena[at+0x8eae] = 0xff
	for i in 0..<4 {arena[at+0xf582+i] = 0}
	arena[at+0x1a7] = 0
	for i in 0..<2 {arena[player_at+0x29+i] = 0}
	for i in 0..<2 {arena[player_at+0x19c+i] = 0}
	return true
}
