package match

// 006BA14B..006BA34B: preparation is completed before any 007103E0 call.
// Return before the first unavailable dependency, without skipping players.
loop_prepare_links :: proc(s: ^Match_State, list: ^Player_List, table: []i32, checkpoint: u32) -> (boundary: u32, ok: bool) {
	a := s.fixture.arena[:]
	for p in list.list[:list.count] {
		bits, valid := role_bits_byte(a, 0, p);if !valid {return 0x005B57C0, false}
		if bits&1 != 0 {continue}
		if bits&4 != 0 && !s.registry_known {return 0x007160F0, true}
		identities: []Registry_Identity
		if s.registry_known {identities = s.registry_identities[:]}
		candidate, found, candidate_ok := find_role_player(a, p, 0, identities)
		if !candidate_ok {return 0x007160F0, false}
		if !found {
			role := role_query(a, 0, p)
			if role == 1 || read_u32(a, 0xF582) == FIXTURE_BASE+u32(p) {continue}
			side := int(a[p+0x27]);if side > 1 {return 0x00717410, false}
			y, x := i8(a[0x8EA8]), i8(a[0x8EA7])
			need_candidate := read_u32(a, 0x9766+side*0x18E3)&0x4000 != 0
			if !need_candidate && (a[0x8EAE] != u8(side) || (side == 0 ? y < 3 : y > 8)) {
				third, third_ok := player_last_third(a, p);if !third_ok {return 0x00714D00, false}
				need_candidate = role&6 != 0 && third
				need_candidate = need_candidate || (role&0x18 != 0 && (side == 0 ? y <= 2 : y >= 9))
				need_candidate = need_candidate || (x >= 2 && x <= 6 && (side == 0 ? y >= 0 && y < 2 : y > 9 && y < 12))
			}
			if !need_candidate {continue}
			if checkpoint == 0x006BC030 {return checkpoint,true}
			selected := link_candidate(s,table,p)
			if !selected.ok {return selected.boundary,false}
			if selected.player < 0 {continue}
			candidate = selected.player
		}
		put_u32(a, p+0x1AA, FIXTURE_BASE+u32(candidate))
		count := i8(a[candidate+0x101])
		if count < 0 {return 0x006BA220, false}
		if count < 3 {
			put_u32(a, candidate+0x1AE+int(count)*4, FIXTURE_BASE+u32(p))
			a[candidate+0x101] = u8(count+1)
		}
	}
	return 0, true
}
