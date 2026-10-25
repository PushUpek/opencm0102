package match

// Two helpers at the entry of 00714D40.
//
// 006CFDA0: with role word low16 == 1 it returns match+0x8EAD (player side 1)
//   or +0x8EAC (side 0); otherwise it compares the player pointer with the
//   stored pointers at +0xF58A (side 1) / +0xF586 (side 0).
// 006C2A40: tactic-grid cell for a player, selected by the match side and the
//   player side; offsets 0x9F/0x30/0x35/0xA4/0x3B plus slot*0xD8 into the
//   per-side grid pointer at match+0xF56E/+0xF572. Low nibble = x, high = y.

offside_flag :: proc(arena: []u8, match_at: int, player_at: int) -> (value: u8, ok: bool) {
	if match_at < 0 || match_at+0x8EAE > len(arena) || player_at+0x28 > len(arena) {return 0, false}
	role := role_query(arena, match_at, player_at)
	side := i8(arena[player_at+0x27])
	if role == 1 {
		if side == 1 {return arena[match_at+0x8EAD], true}
		if side == 0 {return arena[match_at+0x8EAC], true}
	}
	pointer_at := match_at+0xF586
	if side == 1 {pointer_at = match_at+0xF58A}
	stored := read_u32(arena, pointer_at)
	if stored < FIXTURE_BASE {return 0, true}
	return u8(int(stored-FIXTURE_BASE) == player_at ? 1 : 0), true
}

tactic_cell_for_player :: proc(arena: []u8, match_at: int, player_at: int) -> (x, y: u8, ok: bool) {
	if match_at < 0 || match_at+0xF576 > len(arena) || player_at+0x28 > len(arena) {return 0, 0, false}
	match_side := i8(arena[match_at+0x8EAE])
	player_side := i8(arena[player_at+0x27])
	slot := i8(arena[player_at+0x19])
	if player_side < 0 || player_side > 1 {return 0, 0, false}
	pointer_at := match_at+0xF56E+int(player_side)*4
	offset: int
	switch {
	case match_side == 0 && player_side == 0:
		pointer_at = match_at+0xF56E
		offset = 0x9F
	case match_side == 0:
		offset = 0x30
	case match_side != 1:
		offset = 0x35
	case player_side == 1:
		pointer_at = match_at+0xF572
		offset = 0xA4
	case:
		offset = 0x3B
	}
	pointer := read_u32(arena, pointer_at)
	if pointer < FIXTURE_BASE {return 0, 0, false}
	base := int(pointer-FIXTURE_BASE)
	index := base+offset+int(slot)*0xD8
	if index < 0 || index >= len(arena) {return 0, 0, false}
	value := arena[index]
	return value&0xF, value>>4, true
}
