package match

// 006F09F0 — action entry. The coordinate/scan branch is already modelled by
// loop_scan_reactions (the 900 draw and the weighted product); this wrapper
// adds the prologue and marks the second branch (006F0AF7) for later wiring.
// The call sites are the dispatch continuation: 0071395C (code 0xF),
// 00713B82 (code 0x11) and 00713BB0 (code 0x12).
ACTION_ENTRY_SECOND :: 0x006F0AF7

@(private)
loop_action_entry :: proc(s: ^Match_State, table: []i32, p: int, x, y: i8, code: u16) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	a[p+0x2B] = u8(i32(i8(a[p+0x2B])) + 1)
	if i8(a[p+0x102]) == x && i8(a[p+0x103]) == y && code != 0xF && code != 0x100 {
		return loop_scan_reactions(s, table, p)
	}
	return {ok=true, boundary=ACTION_ENTRY_SECOND, subject=p}
}
