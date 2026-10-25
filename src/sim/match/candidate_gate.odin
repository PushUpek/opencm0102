package match

// 006BCE20 — eligibility of a candidate in the 007103E0 scan (95 B).
//
// A candidate is rejected when it stands on the target cell, when its busy
// byte (+0x2B) is >= 2, when it is the current carrier (match+0xF582) or the
// last action player (match+0xF57A). Otherwise 006F4600 selects +0x108 or
// +0x10A from bit 1 of the per-side byte at
// match + side*0x18E3 + 0x91E2 + 0x5B4 + slot, and the call succeeds only when
// that byte is non-zero and match+0x8EB2 is zero.
//
// Game-written pointers are FIXTURE_BASE based; our own slots stay offsets.

@(private)
pointer_offset :: proc(pointer: u32) -> int {
	if pointer < FIXTURE_BASE {return -1}
	return int(pointer-FIXTURE_BASE)
}

// 006F4600
candidate_score_byte :: proc(arena: []u8, player_at: int) -> (u8, bool) {
	if player_at+0x10B > len(arena) {return 0, false}
	side := i8(arena[player_at+0x27])
	slot := i8(arena[player_at+0x19])
	if side < 0 || side > 1 || slot < 0 || slot >= ROLE_SLOT_LIMIT {return 0, false}
	bits := arena[int(side)*TACTIC_FLAGS_STRIDE+TACTIC_BITS_OFFSET+0x5B4+int(slot)]
	if bits&2 == 0 {return arena[player_at+0x108], true}
	return arena[player_at+0x10A], true
}

// 006BCE20
candidate_gate :: proc(arena: []u8, player_at: int, x, y: i8) -> bool {
	if player_at <= 0 || player_at+0x10B > len(arena) {return false}
	if i8(arena[player_at+0x102]) == x && i8(arena[player_at+0x103]) == y {return false}
	if i8(arena[player_at+0x2B]) >= 2 {return false}
	if pointer_offset(read_u32(arena, 0xF582)) == player_at {return false}
	if pointer_offset(read_u32(arena, 0xF57A)) == player_at {return false}
	value, ok := candidate_score_byte(arena, player_at)
	if !ok || value == 0 {return false}
	return i8(arena[0x8EB2]) == 0
}
