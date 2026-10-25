package match

// Entry of 006FA250: the first effect is player+0x2B += 1, then
// FUN_006FAD40 decides whether the action is accepted. Only the increment is
// ported here; 006FAD40, commentary and the match mutations are boundaries.

Cleanup_Entry_Result :: struct {
	busy: u8,
	boundary: u32,
	ok: bool,
}

cleanup_entry_busy :: proc(arena: []u8, player_at: int) -> Cleanup_Entry_Result {
	if !player_busy_add(arena, player_at, 1) {return {boundary = 0x6fad40}}
	return {busy = arena[player_at+0x2b], boundary = 0x6fad40, ok = true}
}
