package match
import "core:math"
import g "../geometry"
import n "../numeric"
import p "../penalty"
import r "../random"
import rec "../records"

// 006DDAB0: AI manager tactical instructions builder (cap >= 157).
// Reuses existing working_staff_score (00544410), find_role_match (006D4330),
// and player_history (007C1E30). Unported 005B2BA0 arrow updates stop explicitly.

@(private)
tactics_set_team_flag :: proc(a: []u8, tactic_at: int, mask: u32) -> bool {
	clear: u32
	switch mask {
	case 0x1, 0x2, 0x4, 0x8: clear = ~u32(0x0F)
	case 0x10, 0x20, 0x40: clear = ~u32(0x70)
	case 0x80, 0x100: clear = 0xFFFFFE7F
	case 0x200, 0x400: clear = 0xFFFFF9FF
	case 0x800, 0x1000: clear = 0xFFFFE7FF
	case 0x2000, 0x4000: clear = 0xFFFF9FFF
	case 0x8000, 0x10000, 0x20000: clear = 0xFFFC7FFF
	case: return false
	}
	put_u32(a, tactic_at+0x584, (read_u32(a, tactic_at+0x584)&clear)|mask)
	put_u32(a, tactic_at+0x187F, 0)
	return true
}

@(private)
tactics_get_slot_flags :: proc(a: []u8, tactic_at: int, slot: i8) -> (lo, hi: u32) {
	off := tactic_at+0x188B+int(slot)*8
	return read_u32(a, off), read_u32(a, off+4)
}

@(private)
tactics_set_slot_flag :: proc(a: []u8, tactic_at: int, slot: i8, lo, hi: u32) -> bool {
	if slot < 0 || slot > 10 {return false}
	off := tactic_at+0x188B+int(slot)*8
	old_lo, old_hi := read_u32(a, off), read_u32(a, off+4)
	if hi == 0 {
		clear: u32
		switch lo {
		case 0x1, 0x2, 0x4, 0x8, 0x10: clear = 0xFFFFFFE0
		case 0x20, 0x40, 0x80, 0x100: clear = 0xFFFFFE1F
		case 0x200, 0x400, 0x800, 0x1000: clear = 0xFFFFE1FF
		case 0x2000, 0x4000, 0x8000: clear = 0xFFFF1FFF
		case 0x10000, 0x20000, 0x40000000: clear = 0xBFFCFFFF
		case 0x40000, 0x80000, 0x80000000: clear = 0x7FF3FFFF
		case 0x100000, 0x200000: clear = 0xFFCFFFFF
		case 0x400000, 0x800000: clear = 0xFF3FFFFF
		case 0x1000000, 0x2000000: clear = 0xFCFFFFFF
		case 0x4000000, 0x8000000: clear = 0xF3FFFFFF
		case 0x10000000, 0x20000000: clear = 0xCFFFFFFF
		case: return false
		}
		put_u32(a, off, (old_lo&clear)|lo)
		put_u32(a, off+4, old_hi)
	} else if lo == 0 {
		clear: u32
		switch hi {
		case 0x1, 0x2: clear = 0xFFFFFFFC
		case 0x4, 0x8: clear = 0xFFFFFFF3
		case: return false
		}
		put_u32(a, off, old_lo)
		put_u32(a, off+4, (old_hi&clear)|hi)
	} else {
		return false
	}
	put_u32(a, tactic_at+0x187F, 0)
	return true
}

@(private)
tactics_set_mark :: proc(a: []u8, tactic_at: int, slot: i8, staff_id: u32, present: bool) {
	off := tactic_at+0x5BF+int(slot)*4
	put_u32(a, off, present ? staff_id : 0xFFFFFFFF)
	put_u32(a, tactic_at+0x187F, 0)
}

@(private)
tactics_set_key_player :: proc(rows: []u8, source_row: int, idx: int, staff_id: u32, present: bool) {
	if idx < 0 || idx > 1 {return}
	if present {
		put_u32(rows, source_row+0x56+idx*4, staff_id)
	} else {
		put_u32(rows, source_row+0x56+idx*4, 0xFFFFFFFF)
		if idx == 0 {
			put_u32(rows, source_row+0x56, read_u32(rows, source_row+0x5A))
			put_u32(rows, source_row+0x5A, 0xFFFFFFFF)
		}
	}
}

@(private)
tactics_scale_gk_attr :: proc(ability: i16, raw: i8, pc: n.Precision) -> (i8, bool) {
	// 0x005442F0 / 0x00543689 GK-scaled branch: (f64(ability)*0.1 + 2*raw) * 0.05 + 10 ...
	if pc != .Bits_24 && pc != .Bits_53 && pc != .Bits_64 {return 0, false}
	v := n.sb_mul(n.sb_int(i32(ability)), n.sb_f64(0x3FB999999999999A), pc)
	v = n.sb_add(v, n.sb_int(2*i32(raw)), pc)
	v = n.sb_mul(v, n.sb_f64(0x3FA999999999999A), pc)
	v = n.sb_add(v, n.sb_int(10), pc)
	sq := n.sb_mul(n.sb_mul(v, v, pc), n.sb_f64(0x3FB999999999999A), pc)
	v = n.sb_add(sq, v, pc)
	v = n.sb_mul(v, n.sb_f64(0x3FD5555555555555), pc)
	v = n.sb_add(v, n.sb_f64(0x3FE0000000000000), pc)
	if n.sb_compare(v, n.sb_int(1)) <= 0 {return 1, true}
	if n.sb_compare(v, n.sb_int(20)) >= 0 {return 20, true}
	return i8(n.sb_ftol(v)), true
}

@(private)
tactics_player_attr :: proc(staff, info: []u8, attr: int, pc: n.Precision) -> (i8, bool) {
	ability := i16(read_u16(info, 5))
	gk := info[0x0F]
	ppc := p.Precision(pc)
	switch attr {
	case 2: return i8(info[0x1C]), true
	case 7:
		if gk == 20 {return tactics_scale_gk_attr(ability, i8(info[0x43]), pc)}
		return p.working_staff_score(ability, i8(info[0x43]), ppc)
	case 8:
		if gk == 20 {return tactics_scale_gk_attr(ability, i8(info[0x23]), pc)}
		return p.working_staff_score(ability, i8(info[0x23]), ppc)
	case 9: return p.working_staff_score(ability, i8(info[0x24]), ppc)
	case 11:
		if gk == 20 {return tactics_scale_gk_attr(ability, i8(info[0x26]), pc)}
		return p.working_staff_score(ability, i8(info[0x26]), ppc)
	case 12:
		if gk == 20 {return tactics_scale_gk_attr(ability, i8(info[0x27]), pc)}
		return p.working_staff_score(ability, i8(info[0x27]), ppc)
	case 13: return i8(info[0x28]), true
	case 17: return i8(info[0x2E]), true
	case 18: return p.working_staff_score(ability, i8(info[0x31]), ppc)
	case 19:
		if gk == 20 {return tactics_scale_gk_attr(ability, i8(info[0x32]), pc)}
		return p.working_staff_score(ability, i8(info[0x32]), ppc)
	case 20:
		if gk == 20 {return tactics_scale_gk_attr(ability, i8(info[0x33]), pc)}
		return p.working_staff_score(ability, i8(info[0x33]), ppc)
	case 21: return i8(info[0x36]), true
	case 22: return p.working_staff_score(ability, i8(info[0x37]), ppc)
	case 26: return i8(info[0x3C]), true
	case 27: return i8(info[0x3D]), true
	case 28: return p.working_staff_score(ability, i8(info[0x3E]), ppc)
	case 31: return i8(info[0x44]), true
	}
	return 0, false
}

@(private)
tactics_secondary_role :: proc(a: []u8, p_at: int) -> u16 {
	// 0x00717450: secondary role from tactics+0x14E+slot*2
	slot := i8(a[p_at+0x19])
	if slot < 0 || slot > 10 {return 0}
	side := int(i8(a[p_at+0x27]))
	if side < 0 || side > 1 {return 0}
	return read_u16(a, 0x91E2+side*0x18E3+0x14E+int(slot)*2)
}

@(private)
tactics_opp_history_kind6 :: proc(a: []u8, opp_staff, opp_info: []u8, field: u8, pc: n.Precision) -> (n.Shot_Binary, bool) {
	if read_u32(a, 0xFF800) != 0x31524343 {return {}, false}
	history_count := read_i32(a, 0xFF804)
	table_count := int(read_u32(a, 0xFF810))
	if table_count < 0 || table_count > 40 {return {}, false}
	rows, ok := loop_record(a, read_u32(a, 0xFF80C), table_count*36)
	if !ok {return {}, false}
	selected := -1
	staff_id := read_u32(opp_staff, 0)
	for j in 0..<table_count {
		if read_u32(rows, j*36) == staff_id {selected = j; break}
	}
	if selected < 0 {return {}, false}
	row := rows[selected*36:][:36]
	input := rec.Player_History_Input{
		player_id = read_i32(opp_info, 0),
		player_count = history_count,
		kind = 6,
		field = field,
		fallback_bits = 0x40D00000,
		precision = pc,
	}
	if input.player_id < input.player_count && read_i32(row, 28) >= 0 {
		data, found := loop_record(a, read_u32(row, 32), 32)
		if !found {return {}, false}
		copy(input.row[:], data)
		input.row_present = true
	}
	return rec.player_history(input)
}

@(private)
tactics_div_trunc :: proc(val, denom: i32) -> i32 {
	return val / denom
}

loop_coach_build_tactics :: proc(s: ^Match_State, table: []i32, side: int, club: []u8, rows: []u8, source_row: int, manager: []u8, manager_present: bool) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	team_at := 0x9032+side*0xD0
	tactic_at := 0x91E2+side*0x18E3
	pc := s.model.precision
	other, other_ok := loop_record(a, read_u32(a, team_at+0x33), 0x82)
	if !other_ok {return {}}

	// 0x6DDAC4..0x6DDAF5: scale = (club[0x80] + other[0x80]) * (1/17000)
	club_rep := i32(i16(read_u16(club, 0x80)))
	other_rep := i32(i16(read_u16(other, 0x80)))
	scale := n.sb_mul(n.sb_add(n.sb_int(club_rep), n.sb_int(other_rep), pc), n.sb_f64(0x3F0ED6E9E06522C4), pc)

	// 0x6DDAFB..0x6DDB48: human-controlled early return check
	if a[team_at+0x19] == 0 && read_u32(club, 0xCF) != 0 {
		// If club has a human manager pointer, check if it's in human range; if so, boundary.
		// For AI teams club[0xCF] is NULL or non-human.
		if mgr_staff, ok := loop_record(a, read_u32(club, 0xCF), 0x60); ok {
			staff_limit := read_i32(a, 0xFF174)
			sid := read_i32(mgr_staff, 0)
			if sid >= staff_limit-16 && sid < staff_limit && mgr_staff[0x5F] != 0 {
				return {ok=true, boundary=0x005FD210}
			}
		}
	}

	// 0x6DDB4E..0x6DDBA8: fixture-type prelude (same as managerless path)
	set_option := a[team_at+0x19] != 0
	if !set_option {
		fixture, known := loop_record(a, read_u32(a, team_at+0x37), 0x3B)
		if !known {return {}}
		if fixture[0x3A] == 1 || fixture[0x3A] == 9 {
			first, ok := r.bounded(&s.model.random, table, 2000, pc); if !ok {return {}}
			second, good := r.bounded(&s.model.random, table, -4000, pc); if !good {return {}}
			set_option = first+second < club_rep-other_rep
		}
	}
	if set_option {
		tactics_set_team_flag(a, tactic_at, 0x20)
	}
	if !manager_present {return {ok=true}}

	// 0x6DDBB3..0x6DDBDA: scale *= (1.0 - (mgr[0x0E] - 10) * (1/30))
	mgr_0e := i32(i8(manager[0x0E]))
	factor := n.sb_sub(n.sb_int(1), n.sb_mul(n.sb_sub(n.sb_int(mgr_0e), n.sb_int(10), pc), n.sb_f64(0x3FA1111111111111), pc), pc)
	scale = n.sb_mul(factor, scale, pc)

	// 0x6DDBBB..0x6DDC02: passing style from mgr[0x13]
	mgr_13 := i8(manager[0x13])
	if mgr_13 <= 8 {tactics_set_team_flag(a, tactic_at, 0x2)}
	else if mgr_13 <= 14 {tactics_set_team_flag(a, tactic_at, 0x1)}
	else if mgr_13 <= 18 {tactics_set_team_flag(a, tactic_at, 0x4)}
	else if mgr_13 <= 20 {tactics_set_team_flag(a, tactic_at, 0x8)}

	// 0x6DDC02..0x6DDC24: tackling from mgr[0x1F]
	mgr_1f := i8(manager[0x1F])
	if mgr_1f >= 15 {tactics_set_team_flag(a, tactic_at, 0x100)}
	else if mgr_1f <= 5 {tactics_set_team_flag(a, tactic_at, 0x80)}

	// 0x6DDC24..0x6DDC70: offside trap from mgr[0x1C] and club[0x80]
	mgr_1c := i32(i8(manager[0x1C]))
	offside_thr := n.sb_sub(n.sb_f64(0x4033000000000000), n.sb_mul(n.sb_int(club_rep), n.sb_f64(0x3F33A92A30553261), pc), pc)
	if n.sb_compare(offside_thr, n.sb_int(mgr_1c)) < 0 {
		if read_u32(a, tactic_at+0x187B)&0x8 == 0 {
			tactics_set_team_flag(a, tactic_at, 0x400)
		}
	}

	// 0x6DDC70..0x6DDC9B: clear club key players (+0x56, +0x5A)
	tactics_set_key_player(rows, source_row, 0, 0, false)
	tactics_set_key_player(rows, source_row, 1, 0, false)

	// 0x6DDCA0..0x6DDD35: target_man_bonus over active center-forwards
	target_bonus := u8(0)
	team_side := int(i8(a[team_at+0x18]))
	for j in 0..<20 {
		p_at := PLAYERS+(team_side*20+j)*STRIDE
		if i8(a[p_at+0x19]) < 0 {continue}
		role := role_query(a, 0, p_at)
		if role&0x40 == 0 || role&0x200 == 0 {continue}
		info, ok := loop_record(a, read_u32(a, p_at+0x6D), 70); if !ok {return {}}
		if i8(info[0x2E]) <= 14 {continue}
		target_bonus += u8(i32(math.pow(f64(i32(i8(info[0x2E]))-14), 1.5)))
		if i8(info[0x40]) < 8 {target_bonus += u8(8 - i8(info[0x40]))}
	}

	// Coach staff record for 00543F30(coach, 11)
	coach_present := read_u32(a, team_at+0x1B) != 0
	mgr_attr11, mgr_attr11_ok := p.working_staff_score(i16(read_u16(manager, 4)), i8(manager[0x21]), p.Precision(pc))
	if !mgr_attr11_ok {return {}}
	mgr_id := read_i32(manager, 0)
	dist_tbl: [108]f32
	for dy in 0..<12 {for dx in 0..<9 {if d, dok := g.pitch_distance(i8(dx), i8(dy), 0, 0); dok {dist_tbl[dy*9+dx] = d}}}

	// 0x6DDD37..0x6DF44F: per-player tactical instructions loop
	for j in 0..<20 {
		p_at := PLAYERS+(team_side*20+j)*STRIDE
		slot := i8(a[p_at+0x19])
		if slot < 0 {continue}
		staff_tok := read_u32(a, p_at+0x69)
		info_tok := read_u32(a, p_at+0x6D)
		staff, s_ok := loop_record(a, staff_tok, 110); if !s_ok {return {}}
		info, i_ok := loop_record(a, info_tok, 70); if !i_ok {return {}}

		// 0x6DDD69..0x6DDDD4: threshold = max(0.6, (1 + ((mgr_id + info_id) % (13 - working(mgr,11)/2)) * 0.05) * scale * 1.2)
		mod_div := i32(13) - tactics_div_trunc(i32(mgr_attr11), 2)
		rem := (mgr_id + read_i32(info, 0)) % mod_div
		thr := n.sb_add(n.sb_mul(n.sb_int(rem), n.sb_f64(0x3FA999999999999A), pc), n.sb_int(1), pc)
		thr = n.sb_mul(n.sb_mul(thr, scale, pc), n.sb_f64(0x3FF3333333333333), pc)
		if n.sb_compare(thr, n.sb_f64(0x3FE3333333333333)) < 0 {
			thr = n.sb_f64(0x3FE3333333333333)
		}

		role := role_query(a, 0, p_at)
		sec_role := tactics_secondary_role(a, p_at)

		// 0x6DDDD4..0x6DE0D1: forward-arrow block (0x5B2BA0) when tactics+0x187B & 0x1C00000 == 0
		if read_u32(a, tactic_at+0x187B)&0x1C00000 == 0 {
			need_arrow := false
			if role&0x10 != 0 && role&0x200 != 0 && i32(i8(info[0x14])) > i32(i8(info[0x13]))-1 && info[0x19] == 20 {
				a7, ok := tactics_player_attr(staff, info, 7, pc); if !ok {return {}}
				if n.sb_compare(n.sb_mul(thr, n.sb_int(16), pc), n.sb_int(i32(a7))) < 0 {need_arrow = true}
			} else if role&0x10 != 0 && sec_role&0x20 == 0 && (role&0x100 != 0 || role&0x400 != 0) && i32(i8(info[0x14])) >= i32(i8(info[0x13]))-1 && info[0x19] == 20 {
				a7, ok := tactics_player_attr(staff, info, 7, pc); if !ok {return {}}
				if n.sb_compare(n.sb_mul(thr, n.sb_int(16), pc), n.sb_int(i32(a7))) < 0 {need_arrow = true}
			} else if role&0x40 != 0 && (role&0x200 != 0 || role&0x100 != 0 || role&0x400 != 0) && i32(i8(info[0x14])) >= i32(i8(info[0x15]))-1 && info[0x19] == 20 {
				a7, ok := tactics_player_attr(staff, info, 7, pc); if !ok {return {}}
				if n.sb_compare(n.sb_mul(thr, n.sb_int(17), pc), n.sb_int(i32(a7))) < 0 {need_arrow = true}
			}
			if need_arrow {return {ok=true, boundary=0x005B2BA0}}
		}

		// 0x6DE0D1..0x6DE244: free role / forward runs (0x200000 / 0x4000 / 0x100000)
		cond_f := transmute(f32)read_u32(a, p_at+0x4D)
		did_free := false
		if (role&0x02 != 0 || role&0x20 != 0 || role&0x40 != 0) && cond_f > 8250.0 && i8(info[0x3C]) > 12 {
			a7, ok := tactics_player_attr(staff, info, 7, pc); if !ok {return {}}
			if n.sb_compare(n.sb_mul(thr, n.sb_int(17), pc), n.sb_int(i32(a7))) < 0 && i8(info[0x1A]) > 15 {
				a20, ok2 := tactics_player_attr(staff, info, 20, pc); if !ok2 {return {}}
				lhs := i32(a20) + (i32(i8(manager[0x15]))-10)*3
				if n.sb_compare(n.sb_mul(thr, n.sb_int(40), pc), n.sb_int(lhs)) < 0 {
					tactics_set_slot_flag(a, tactic_at, slot, 0x200000, 0)
					if cond_f < 8500.0 || i8(info[0x3C]) < 18 || i8(info[0x44]) > 16 {
						tactics_set_slot_flag(a, tactic_at, slot, 0x4000, 0)
					}
					did_free = true
				}
			}
		}
		if !did_free {
			a20, ok1 := tactics_player_attr(staff, info, 20, pc); if !ok1 {return {}}
			a13, ok2 := tactics_player_attr(staff, info, 13, pc); if !ok2 {return {}}
			a7, ok3 := tactics_player_attr(staff, info, 7, pc); if !ok3 {return {}}
			lhs := i32(a20)+i32(a13)+i32(a7)+(i32(i8(manager[0x15]))+i32(i8(info[0x1A]))-20)*3
			if n.sb_compare(n.sb_mul(thr, n.sb_int(40), pc), n.sb_int(lhs)) > 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0x100000, 0)
			}
		}

		// 0x6DE244..0x6DE2AE: AM central passing override
		if role&0x20 != 0 && role&0x80 == 0 && role&0x800 == 0 {
			flo, _ := tactics_get_slot_flags(a, tactic_at, slot)
			if flo&1 != 0 && read_u32(a, tactic_at+0x584)&0x8 != 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 2, 0)
			} else {
				tactics_set_slot_flag(a, tactic_at, slot, 4, 0)
			}
		}

		// 0x6DE2AE..0x6DE90C: DM/MC central passing + man-marking
		if (role&0x08 != 0 || role&0x10 != 0) && role&0x80 == 0 && role&0x800 == 0 {
			a7, ok := tactics_player_attr(staff, info, 7, pc); if !ok {return {}}
			if n.sb_compare(n.sb_mul(thr, n.sb_int(16), pc), n.sb_int(i32(a7))) > 0 {
				flo, _ := tactics_get_slot_flags(a, tactic_at, slot)
				if flo&1 != 0 && read_u32(a, tactic_at+0x584)&0x8 != 0 {
					tactics_set_slot_flag(a, tactic_at, slot, 2, 0)
				} else {
					tactics_set_slot_flag(a, tactic_at, slot, 4, 0)
				}
				opp_idx, found_ok := find_role_match(a, 0, i8(a[p_at+0x27]), slot, dist_tbl[:])
				if found_ok && opp_idx != -1 {
					opp_side := slot == 0 ? 1 : 0
					opp_p := PLAYERS+(opp_side*20+int(opp_idx))*STRIDE
					opp_staff_tok := read_u32(a, opp_p+0x69)
					if opp_staff_tok != 0 {
						opp_staff, os_ok := loop_record(a, opp_staff_tok, 110); if !os_ok {return {}}
						opp_info, oi_ok := loop_record(a, read_u32(a, opp_p+0x6D), 70); if !oi_ok {return {}}
						opp_role := role_query(a, 0, opp_p)
						opp_sec := tactics_secondary_role(a, opp_p)
						opp_rep16 := i16(read_u16(opp_info, 0x0B))
						club_rep16 := i16(club_rep)
						other_rep16 := i16(other_rep)
						rep_ok := club_rep16 < other_rep16+250 || opp_rep16+250 > club_rep16
						marked := false
						// Branch 1: 0x6DE3B5..0x6DE566
						if (opp_role&0x20 != 0 || opp_sec&0x20 != 0) && (opp_role&0x200 != 0 || opp_role&0x100 != 0 || opp_role&0x400 != 0) && rep_ok {
							a28, ok1 := tactics_player_attr(staff, info, 28, pc); if !ok1 {return {}}
							a17, ok2 := tactics_player_attr(staff, info, 17, pc); if !ok2 {return {}}
							a31, ok3 := tactics_player_attr(staff, info, 31, pc); if !ok3 {return {}}
							if a28 > 12 && a17 > 10 && a31 > 10 && info[0x12] == 20 && role&0x10 != 0 && (role&0x200 != 0 || role&0x100 != 0 || role&0x400 != 0) {
								if !coach_present {return {ok=true, boundary=0x00543F30}}
								if mgr_attr11 > i8(read_i32(opp_staff, 0)%5 + 10) {
									// Check 0x5B2BA0 arrow at 0x6DE4F2..0x6DE532
									fix_rec, f_ok := loop_record(a, read_u32(a, 0x4792), 0x20); if !f_ok {return {}}
									is_home_club := read_u32(fix_rec, 0x1C) == read_u32(a, team_at+0x2F)
									need_mark_arrow := !is_home_club
									if is_home_club {
										a26, ok4 := tactics_player_attr(staff, info, 26, pc); if !ok4 {return {}}
										need_mark_arrow = a26 > 15
									}
									if need_mark_arrow {return {ok=true, boundary=0x005B2BA0}}
									tactics_set_mark(a, 0x91E2+int(i8(a[p_at+0x27]))*0x18E3, slot, read_u32(opp_staff, 0), true)
									marked = true
								}
							}
						}
						// Branch 2: 0x6DE56B..0x6DE6B5
						if !marked && role&0x08 != 0 && (role&0x200 != 0 || role&0x100 != 0 || role&0x400 != 0) &&
						   (opp_role&0x20 != 0 || opp_sec&0x20 != 0) && opp_role&0x200 != 0 && rep_ok {
							a31, ok1 := tactics_player_attr(staff, info, 31, pc); if !ok1 {return {}}
							a28, ok2 := tactics_player_attr(staff, info, 28, pc); if !ok2 {return {}}
							a19, ok3 := tactics_player_attr(staff, info, 19, pc); if !ok3 {return {}}
							a26, ok4 := tactics_player_attr(staff, info, 26, pc); if !ok4 {return {}}
							if a31 > 10 && a28 > 15 && a19 > 10 && a26 > 10 {
								if !coach_present {return {ok=true, boundary=0x00543F30}}
								if mgr_attr11 > i8(read_i32(opp_staff, 0)%5 + 7) {
									tactics_set_mark(a, 0x91E2+int(i8(a[p_at+0x27]))*0x18E3, slot, read_u32(opp_staff, 0), true)
									marked = true
								}
							}
						}
						// Branch 3: 0x6DE6BA..0x6DE907
						if !marked && (opp_role&0x10 != 0 || opp_sec&0x10 != 0) && (opp_role&0x200 != 0 || opp_role&0x100 != 0 || opp_role&0x400 != 0) && rep_ok {
							a31, ok1 := tactics_player_attr(staff, info, 31, pc); if !ok1 {return {}}
							a28, ok2 := tactics_player_attr(staff, info, 28, pc); if !ok2 {return {}}
							a19, ok3 := tactics_player_attr(staff, info, 19, pc); if !ok3 {return {}}
							a26, ok4 := tactics_player_attr(staff, info, 26, pc); if !ok4 {return {}}
							if a31 > 10 && a28 > 12 && a19 > 10 && a26 > 10 {
								if !coach_present {return {ok=true, boundary=0x00543F30}}
								if mgr_attr11 > i8(read_i32(opp_staff, 0)%5 + 8) {
									h1, h_ok1 := tactics_opp_history_kind6(a, opp_staff, opp_info, 1, pc)
									h2, h_ok2 := tactics_opp_history_kind6(a, opp_staff, opp_info, 2, pc)
									h5, h_ok5 := tactics_opp_history_kind6(a, opp_staff, opp_info, 5, pc)
									if !h_ok1 || !h_ok2 || !h_ok5 {return {ok=true, boundary=0x007C1E30}}
									rate_g, rate_a := n.Shot_Binary{}, n.Shot_Binary{}
									if n.sb_compare(h1, n.sb_int(2)) > 0 {
										rate_g, _ = n.sb_div(h2, h1, pc)
										rate_a, _ = n.sb_div(h5, h1, pc)
									}
									if n.sb_compare(rate_g, n.sb_f64(0x3FD6666666666666)) > 0 || n.sb_compare(rate_a, n.sb_f64(0x3FD999999999999A)) > 0 {
										if (opp_role&0x20 != 0 || opp_sec&0x20 != 0) && (info[0x12] == 20 || info[0x13] == 20) {
											a26b, ok5 := tactics_player_attr(staff, info, 26, pc); if !ok5 {return {}}
											if a26b > 14 {return {ok=true, boundary=0x005B2BA0}}
										}
										tactics_set_mark(a, 0x91E2+int(i8(a[p_at+0x27]))*0x18E3, slot, read_u32(opp_staff, 0), true)
									}
								}
							}
						}
					}
				}
			}
		}

		// 0x6DE90C..0x6DE986: hold up ball (0x10000000 / 0x20000000) from attr 18
		thr10 := n.sb_mul(thr, n.sb_int(10), pc)
		a18, ok18 := tactics_player_attr(staff, info, 18, pc); if !ok18 {return {}}
		if n.sb_compare(n.sb_int(i32(a18)), thr10) < 0 {
			tactics_set_slot_flag(a, tactic_at, slot, 0x10000000, 0)
		} else {
			if n.sb_compare(n.sb_mul(thr, n.sb_int(13), pc), n.sb_int(i32(a18))) < 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0x20000000, 0)
			}
		}

		// 0x6DE986..0x6DEB70: tackling / closing down for central DM/MC/AM
		if (role&0x08 != 0 || role&0x10 != 0 || role&0x20 != 0) && role&0x80 == 0 && role&0x800 == 0 {
			a2, ok2 := tactics_player_attr(staff, info, 2, pc); if !ok2 {return {}}
			m1f_div5 := tactics_div_trunc(i32(mgr_1f), 5)
			if n.sb_compare(n.sb_add(n.sb_int(m1f_div5), thr10, pc), n.sb_int(i32(a2))) > 0 {
				a31, ok31 := tactics_player_attr(staff, info, 31, pc); if !ok31 {return {}}
				thr5_plus := n.sb_add(n.sb_int(m1f_div5), n.sb_mul(thr, n.sb_int(5), pc), pc)
				if n.sb_compare(thr5_plus, n.sb_int(i32(a31))) > 0 {
					flo, _ := tactics_get_slot_flags(a, tactic_at, slot)
					if flo&0x200 != 0 && read_u32(a, tactic_at+0x584)&0x20 != 0 {
						tactics_set_slot_flag(a, tactic_at, slot, 0x400, 0)
					} else {
						tactics_set_slot_flag(a, tactic_at, slot, 0x1000, 0)
					}
					tactics_set_slot_flag(a, tactic_at, slot, 0x8000, 0)
				} else if n.sb_compare(n.sb_add(n.sb_int(m1f_div5), thr10, pc), n.sb_int(i32(a31))) > 0 {
					flo, _ := tactics_get_slot_flags(a, tactic_at, slot)
					if flo&0x200 != 0 && read_u32(a, tactic_at+0x584)&0x20 != 0 {
						tactics_set_slot_flag(a, tactic_at, slot, 0x400, 0)
					} else {
						tactics_set_slot_flag(a, tactic_at, slot, 0x1000, 0)
					}
				}
			}
		}

		// 0x6DEB70..0x6DEBB2: booked player easy tackling (0x800)
		if a[p_at+0x24] != 0 {
			a2, ok2 := tactics_player_attr(staff, info, 2, pc); if !ok2 {return {}}
			if i32(a2) > tactics_div_trunc(i32(mgr_1f), 4)+8 {
				tactics_set_slot_flag(a, tactic_at, slot, 0x800, 0)
			}
		}

		// 0x6DEBB2..0x6DED2D: forward runs (0x800000 / 0x400000)
		if role&0x08 != 0 || role&0x10 != 0 || (i8(manager[0x0E]) > 16 && role&0x40 != 0) {
			thr14 := n.sb_mul(thr, n.sb_int(14), pc)
			m0e_div4 := tactics_div_trunc(mgr_0e, 4)
			a20, ok20 := tactics_player_attr(staff, info, 20, pc); if !ok20 {return {}}
			a12, ok12 := tactics_player_attr(staff, info, 12, pc); if !ok12 {return {}}
			t_hi := n.sb_sub(thr14, n.sb_int(m0e_div4), pc)
			if n.sb_compare(t_hi, n.sb_int(i32(a20))) < 0 && n.sb_compare(t_hi, n.sb_int(i32(a12))) < 0 && cond_f > 8000.0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0x800000, 0)
			} else {
				t_lo := n.sb_sub(thr10, n.sb_int(m0e_div4), pc)
				set_400k := false
				if n.sb_compare(t_lo, n.sb_int(i32(a20))) > 0 && n.sb_compare(t_lo, n.sb_int(i32(a12))) < 0 {
					set_400k = true
				} else if cond_f < 8000.0 {
					set_400k = true
				}
				if set_400k {tactics_set_slot_flag(a, tactic_at, slot, 0x400000, 0)}
			}
		}

		// 0x6DED2D..0x6DEE7A: run with ball (0x2000000 / 0x1000000)
		a11, ok11 := tactics_player_attr(staff, info, 11, pc); if !ok11 {return {}}
		a21, ok21 := tactics_player_attr(staff, info, 21, pc); if !ok21 {return {}}
		m0e_div4 := tactics_div_trunc(mgr_0e, 4)
		check_rwb_hi := (role&0x10 != 0 || role&0x20 != 0 || role&0x40 != 0)
		if !check_rwb_hi {
			check_rwb_hi = n.sb_compare(n.sb_mul(thr, n.sb_int(16), pc), n.sb_int(i32(a11))) < 0
		}
		set_rwb := u32(0)
		if check_rwb_hi {
			if n.sb_compare(n.sb_mul(thr, n.sb_int(14), pc), n.sb_int(i32(a11))) < 0 ||
			   n.sb_compare(n.sb_sub(n.sb_mul(thr, n.sb_int(34), pc), n.sb_int(m0e_div4), pc), n.sb_int(i32(a21)+i32(a11))) < 0 {
				set_rwb = 0x2000000
			}
		}
		if set_rwb == 0 {
			if n.sb_compare(n.sb_sub(n.sb_mul(thr, n.sb_int(25), pc), n.sb_int(m0e_div4), pc), n.sb_int(i32(a21)+i32(a11))) > 0 {
				set_rwb = 0x1000000
			}
		}
		if set_rwb != 0 {tactics_set_slot_flag(a, tactic_at, slot, set_rwb, 0)}

		// 0x6DEE7A..0x6DEEEE: wide midfielder forward arrow (0x5B2BA0)
		if role&0x10 != 0 && i8(info[0x1A]) > 12 && i8(info[0x14]) >= i8(info[0x13]) {
			if role&0x80 != 0 && i8(info[0x19]) > i8(info[0x18]) {return {ok=true, boundary=0x005B2BA0}}
			if role&0x800 != 0 && i8(info[0x19]) > i8(info[0x17]) {return {ok=true, boundary=0x005B2BA0}}
		}

		// 0x6DEEEE..0x6DEF9C: long shots (0x8000000 / 0x4000000)
		a27, ok27 := tactics_player_attr(staff, info, 27, pc); if !ok27 {return {}}
		a20b, ok20b := tactics_player_attr(staff, info, 20, pc); if !ok20b {return {}}
		ls_diff := i32(a27) - i32(a21) - i32(a20b)
		if role&0x40 != 0 && role&0x80 == 0 && role&0x800 == 0 && ls_diff > 0 {
			tactics_set_slot_flag(a, tactic_at, slot, 0x8000000, 0)
		} else if ls_diff < -5 {
			tactics_set_slot_flag(a, tactic_at, slot, 0x4000000, 0)
		}

		// 0x6DEF9C..0x6DF181: cross ball (hi=4 / hi=8)
		a8, ok8 := tactics_player_attr(staff, info, 8, pc); if !ok8 {return {}}
		tb := n.sb_int(i32(i8(target_bonus)))
		if role&0x80 == 0 && role&0x800 == 0 {
			if n.sb_compare(n.sb_sub(n.sb_mul(thr, n.sb_int(16), pc), tb, pc), n.sb_int(i32(a8))) < 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 4)
			} else if n.sb_compare(n.sb_sub(thr10, tb, pc), n.sb_int(i32(a8))) > 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 8)
			}
		} else if role&0x08 != 0 || role&0x10 != 0 || role&0x20 != 0 {
			if n.sb_compare(n.sb_sub(thr10, tb, pc), n.sb_int(i32(a8))) < 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 4)
			} else if n.sb_compare(n.sb_sub(n.sb_mul(thr, n.sb_int(5), pc), tb, pc), n.sb_int(i32(a8))) > 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 8)
			}
		} else {
			if n.sb_compare(n.sb_sub(n.sb_mul(thr, n.sb_int(13), pc), tb, pc), n.sb_int(i32(a8))) < 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 4)
			} else if n.sb_compare(n.sb_sub(n.sb_mul(thr, n.sb_int(7), pc), tb, pc), n.sb_int(i32(a8))) > 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 8)
			}
		}

		// 0x6DF181..0x6DF346: try through balls (hi=1 / hi=2)
		a22, ok22 := tactics_player_attr(staff, info, 22, pc); if !ok22 {return {}}
		a7c, ok7c := tactics_player_attr(staff, info, 7, pc); if !ok7c {return {}}
		sum22_7 := i32(a22) + i32(a7c)
		switch role {
		case 0xA0, 0x110, 0x120, 0x210, 0x220, 0x410, 0x420, 0x820:
			if n.sb_compare(n.sb_mul(thr, n.sb_int(23), pc), n.sb_int(sum22_7)) < 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 1)
			}
		case 0x90, 0x108, 0x202, 0x208, 0x408, 0x810:
			if n.sb_compare(n.sb_mul(thr, n.sb_int(27), pc), n.sb_int(sum22_7)) < 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 1)
			}
		case:
			if n.sb_compare(n.sb_mul(thr, n.sb_int(31), pc), n.sb_int(sum22_7)) < 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 1)
			} else if n.sb_compare(n.sb_mul(thr, n.sb_int(20), pc), n.sb_int(sum22_7)) > 0 {
				tactics_set_slot_flag(a, tactic_at, slot, 0, 2)
			}
		}

		// 0x6DF346..0x6DF437: playmaker assignment via 00897EE0
		if (role&0x10 != 0 || role&0x08 != 0 || role&0x20 != 0) && role&0x80 == 0 && role&0x800 == 0 && sec_role&0x40 == 0 {
			a9, ok9 := tactics_player_attr(staff, info, 9, pc); if !ok9 {return {}}
			sum_pm := sum22_7 + i32(a9)
			// 0x10624DD3 >> 5 signed magic = club_rep / 500
			pm_thr := n.sb_add(n.sb_mul(thr, n.sb_int(30), pc), n.sb_int(tactics_div_trunc(club_rep, 500)), pc)
			if n.sb_compare(pm_thr, n.sb_int(sum_pm)) < 0 {
				if staff_tok == read_u32(a, team_at+0x06) || staff_tok == read_u32(a, team_at+0x0A) || staff_tok == read_u32(a, team_at+0x0E) {
					tactics_set_key_player(rows, source_row, 0, read_u32(staff, 0), true)
				}
			}
		}
	}
	return {ok=true}
}
