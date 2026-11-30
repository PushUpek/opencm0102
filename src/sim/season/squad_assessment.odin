package sim_season

import db "../../legacy/db"

// Authentic CM 01/02 "Assessing Club Squads" (0x0083A1B0 -> 0x0083CB40 + 0x0083C090).
// Splits each club's players into First Team (in_reserves = false) and Reserves
// (in_reserves = true) using the original 4-4-2 tactical slot bitmask table:
//   - Tier 2/3 (slots 0..18): 1 GK + 18 outfielders (4 starting DEF, 4 starting MID,
//     2 starting FWD + 3 backup DEF, 4 backup MID/AM, 1 backup FWD) -> First Team
//   - Tier 4 (slots 19, 24): 2nd GK (always First Team), 3rd GK (First Team if
//     club reputation >= 6000, Reserves otherwise — per 0x0083CB40 lines 224/241/911-915)
//   - Tier 5 (youth slots 20..23) & all remaining players -> Reserves (0x004CC0F0)
//   - Loaned-out players are excluded from First Team slots (0x004CF6D0).
// Purely deterministic; does not consume simulation RNG.

@(private="file")
ASSESS_442_SLOTS :: [21]u16{
	0x001, //  0: GK1
	0x804, //  1: DR
	0x084, //  2: DL
	0x404, //  3: DC1
	0x104, //  4: DC2
	0x810, //  5: MR
	0x090, //  6: ML
	0x410, //  7: MC1
	0x110, //  8: MC2
	0x440, //  9: SC1
	0x140, // 10: SC2
	0x004, // 11: D backup 1
	0x004, // 12: D backup 2
	0x010, // 13: M backup 1
	0x010, // 14: M backup 2
	0x220, // 15: AMC backup
	0x240, // 16: SC backup
	0x204, // 17: DC backup 3
	0x210, // 18: MC backup 3
	0x001, // 19: GK2 (Tier 4)
	0x001, // 20: GK3 (Tier 4 — First Team only when club reputation >= 6000)
}

@(private="file")
lookup_db_player_info :: proc(database: ^db.Database, staff_id: i32) -> (pl: db.Player_Info, ok: bool) {
	if database == nil {return {}, false}
	n := db.staff_count(database)
	if int(staff_id) >= 0 && int(staff_id) < n {
		if st, s_ok := db.staff_at(database, int(staff_id)); s_ok && st.id == staff_id {
			if st.player_data_id >= 0 {
				return db.player_at(database, st.player_data_id)
			}
			return {}, false
		}
	}
	return {}, false
}

@(private="file")
score_player_for_slot :: proc(pr: Player_Profile, pl: db.Player_Info, has_pl: bool, mask: u16) -> i32 {
	gk := has_pl ? i32(pl.gk) : i32(pr.gk)
	if mask == 0x001 {
		if gk < 15 {return -1_000_000}
		crep := has_pl ? i32(pl.current_reputation) : i32(pr.current_ability)
		return i32(pr.current_ability)*10 + crep*2 + gk*50
	}
	if gk >= 15 {return -1_000_000}

	d  := has_pl ? i32(pl.defender) : i32(pr.defender)
	sw := has_pl ? i32(pl.sweeper) : i32(0)
	wb := has_pl ? i32(pl.wing_back) : i32(0)
	dm := has_pl ? i32(pl.defensive_midfielder) : i32(0)
	m  := has_pl ? i32(pl.midfielder) : i32(pr.midfielder)
	am := has_pl ? i32(pl.attacking_midfielder) : i32(0)
	s  := has_pl ? i32(pl.attacker) : i32(pr.attacker)

	role: i32 = 0
	if (mask & 0x004) != 0 {
		role = max(d, max(sw - 3, wb - 3))
	} else if (mask & 0x008) != 0 {
		role = max(dm, max(m - 3, d - 5))
	} else if (mask & 0x010) != 0 {
		role = max(m, max(dm - 2, am - 2))
	} else if (mask & 0x020) != 0 {
		role = max(am, max(m - 4, s - 6))
	} else if (mask & 0x040) != 0 {
		role = max(s, am - 4)
	}
	if role < 10 {
		return -500_000 + role*100 + i32(pr.current_ability)
	}

	side: i32 = 20
	if has_pl {
		if (mask & 0x800) != 0 {
			side = i32(pl.right_side)
		} else if (mask & 0x080) != 0 {
			side = i32(pl.left_side)
		} else if (mask & 0x700) != 0 {
			side = i32(pl.central)
		}
	}

	crep := has_pl ? i32(pl.current_reputation) : i32(pr.current_ability)
	return i32(pr.current_ability)*10 + crep*2 + role*40 + side*20
}

// Run authentic CM 01/02 squad assessment for a single club in a Season_World.
assess_club_squad :: proc(w: ^Season_World, team_idx: int, database: ^db.Database = nil, setup: ^Player_Setup_State = nil) {
	if team_idx < 0 || team_idx >= len(w.teams) {return}
	club_rep := w.teams[team_idx].reputation

	// Collect all active (non-retired) players for this club and default them to Reserves.
	roster := make([dynamic]int, 0, 56, context.temp_allocator)
	pl_infos := make([dynamic]db.Player_Info, 0, 56, context.temp_allocator)
	pl_valid := make([dynamic]bool, 0, 56, context.temp_allocator)
	loaned := make([dynamic]bool, 0, 56, context.temp_allocator)

	for &pr, g in w.profiles {
		if pr.team_idx != team_idx {continue}
		pr.in_reserves = true
		if pr.retired {continue}
		append(&roster, g)
		pi, pi_ok := lookup_db_player_info(database, pr.staff_id)
		append(&pl_infos, pi)
		append(&pl_valid, pi_ok)
		on_loan := false
		if setup != nil {
			_, on_loan = is_player_on_loan_out(setup, pr.staff_id)
		}
		append(&loaned, on_loan)
	}
	if len(roster) == 0 {return}

	picked := make([]bool, len(roster), context.temp_allocator)
	// Per FUN_0083CB40 lines 224/241/911-915: clubs with rep >= 6000 keep 3rd GK in First Team (21 slots),
	// smaller clubs demote 3rd GK to Reserves (20 slots).
	slot_count := club_rep >= 6000 ? 21 : 20
	slots := ASSESS_442_SLOTS

	for si in 0..<slot_count {
		mask := slots[si]
		best_local := -1
		best_score := i32(-2_000_000)
		for g, li in roster {
			if picked[li] || loaned[li] {continue}
			sc := score_player_for_slot(w.profiles[g], pl_infos[li], pl_valid[li], mask)
			if sc > best_score {
				best_score = sc
				best_local = li
			}
		}
		if best_local >= 0 && best_score > -900_000 {
			picked[best_local] = true
			w.profiles[roster[best_local]].in_reserves = false
		}
	}
}

// Run authentic CM 01/02 "Assessing Club Squads" (0x0083A1B0) across all divisions.
assess_all_club_squads :: proc(mw: ^Multi_League_World, database: ^db.Database = nil, setup: ^Player_Setup_State = nil) {
	for &div in mw.divisions {
		for t_idx in 0..<len(div.teams) {
			assess_club_squad(&div, t_idx, database, setup)
		}
	}
}

// Move a player between First Team and Reserves (authentic CM 01/02 player action).
set_player_reserves :: proc(w: ^Season_World, player_g: int, to_reserves: bool) -> bool {
	if player_g < 0 || player_g >= len(w.profiles) {return false}
	if w.profiles[player_g].retired {return false}
	w.profiles[player_g].in_reserves = to_reserves
	return true
}
