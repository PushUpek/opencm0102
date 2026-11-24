package sim_season

import date "../../legacy/date"
import day "../day"
import r "../random"

// Interactive minute-by-minute match simulation model (headless, zero GUI deps)
// integrated with Season_World, real game/Data rosters, tactics, substitutions,
// and the official CM 01/02 PRNG (r.bounded).

Formation_Kind :: enum {
	F_442,
	F_433,
	F_352,
	F_451,
	F_532,
}

Mentality_Kind :: enum {
	Defensive,
	Normal,
	Attacking,
}

Tackling_Kind :: enum {
	Normal,
	Hard,
}

Team_Tactic :: struct {
	formation: Formation_Kind,
	mentality: Mentality_Kind,
	tackling:  Tackling_Kind,
}

Match_Phase :: enum {
	Pre_Match,
	First_Half,
	Half_Time,
	Second_Half,
	Full_Time,
}

Match_Event_Kind :: enum {
	Kick_Off,
	Goal,
	Shot_Saved,
	Shot_Wide,
	Corner,
	Foul,
	Yellow_Card,
	Injury,
	Substitution,
	Half_Time,
	Full_Time,
}

Match_Event :: struct {
	minute:          int,
	kind:            Match_Event_Kind,
	side:            int, // 0 = home, 1 = away, -1 = neutral
	player_staff_id: i32,
	other_staff_id:  i32, // e.g., subbed-off player or goalkeeper
}

Live_Squad :: struct {
	starters:   [11]int, // global indices into Season_World.players/profiles
	starter_n:  int,
	bench:      [5]int,
	bench_n:    int,
	bench_used: [5]bool,
	subs_made:  int,
	tactic:     Team_Tactic,
}

Live_Match_State :: struct {
	fixture_idx:      int,
	home_idx:         int,
	away_idx:         int,
	phase:            Match_Phase,
	minute:           int,
	squads:           [2]Live_Squad,
	goals:            [2]i16,
	shots:            [2]int,
	shots_on_target:  [2]int,
	possession_ticks: [2]int,
	corners:          [2]int,
	yellows:          [2]int,
	match_injuries:   int,
	committed:        bool,
	events:           [dynamic]Match_Event,
	full_engine:      ^Full_Engine_Session,
	pitch:            Pitch_Snapshot,
}

formation_name :: proc "contextless" (f: Formation_Kind) -> string {
	switch f {
	case .F_442: return "4-4-2"
	case .F_433: return "4-3-3"
	case .F_352: return "3-5-2"
	case .F_451: return "4-5-1"
	case .F_532: return "5-3-2"
	}
	return "4-4-2"
}

mentality_name :: proc "contextless" (m: Mentality_Kind) -> string {
	switch m {
	case .Defensive: return "Defensive"
	case .Normal:    return "Normal"
	case .Attacking: return "Attacking"
	}
	return "Normal"
}

@(private)
formation_roles :: proc "contextless" (f: Formation_Kind) -> [11]int {
	// 0=GK, 1=DEF, 2=MID, 3=FWD
	switch f {
	case .F_442: return {0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3}
	case .F_433: return {0, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3}
	case .F_352: return {0, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3}
	case .F_451: return {0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3}
	case .F_532: return {0, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3}
	}
	return {0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3}
}

select_matchday_squad :: proc(w: ^Season_World, team_idx: int, tactic: Team_Tactic) -> (sq: Live_Squad) {
	sq.tactic = tactic
	roster := make([dynamic]int, 0, 48, context.temp_allocator)
	for pr, g in w.profiles {
		if !pr.retired && pr.team_idx == team_idx {
			append(&roster, g)
		}
	}
	if len(roster) == 0 {return sq}

	used := make([]bool, len(roster), context.temp_allocator)
	pick_role :: proc(w: ^Season_World, roster: []int, used: []bool, role: int) -> int {
		best := -1
		best_score := i32(-1_000_000)
		for g, local in roster {
			if used[local] {continue}
			ps := w.players[g]
			if ps.injury_idx >= 0 {continue}
			pr := w.profiles[g]
			pos_w: i32 = 50
			switch role {
			case 0: pos_w = i32(pr.gk) * 12
			case 1: pos_w = i32(pr.defender) * 6
			case 2: pos_w = i32(pr.midfielder) * 6
			case 3: pos_w = i32(pr.attacker) * 6
			}
			eff := i32(pr.current_ability) * i32(ps.condition) / 10000
			score := pos_w + eff*3 + i32(ps.morale)*2
			if score > best_score {
				best_score = score
				best = local
			}
		}
		if best >= 0 {used[best] = true}
		return best
	}

	roles := formation_roles(tactic.formation)
	for slot in 0..<11 {
		local := pick_role(w, roster[:], used, roles[slot])
		if local < 0 {local = pick_role(w, roster[:], used, 4)}
		if local < 0 {break}
		sq.starters[sq.starter_n] = roster[local]
		sq.starter_n += 1
	}

	// Pick 5 substitutes: 1 GK + 1 DEF + 1 MID + 1 FWD + 1 best available
	bench_roles := [5]int{0, 1, 2, 3, 4}
	for slot in 0..<5 {
		local := pick_role(w, roster[:], used, bench_roles[slot])
		if local < 0 {local = pick_role(w, roster[:], used, 4)}
		if local < 0 {break}
		sq.bench[sq.bench_n] = roster[local]
		sq.bench_n += 1
	}
	return sq
}

start_live_match :: proc(
	w: ^Season_World,
	fixture_idx: int,
	home_tactic: Team_Tactic,
	away_tactic: Team_Tactic,
) -> (lm: Live_Match_State, ok: bool) {
	if fixture_idx < 0 || fixture_idx >= len(w.fixtures) {return {}, false}
	f := w.fixtures[fixture_idx]
	if f.played {return {}, false}

	lm.fixture_idx = fixture_idx
	lm.home_idx = f.home_idx
	lm.away_idx = f.away_idx
	lm.phase = .Pre_Match
	lm.squads[0] = select_matchday_squad(w, f.home_idx, home_tactic)
	lm.squads[1] = select_matchday_squad(w, f.away_idx, away_tactic)
	lm.events = make([dynamic]Match_Event, 0, 64)
	return lm, true
}

destroy_live_match :: proc(lm: ^Live_Match_State) {
	destroy_full_engine_session(lm.full_engine)
	delete(lm.events)
	lm^ = {}
}

make_substitution :: proc(w: ^Season_World, lm: ^Live_Match_State, side, starter_slot, bench_slot: int) -> bool {
	if side < 0 || side > 1 {return false}
	if lm.phase == .Full_Time {return false}
	sq := &lm.squads[side]
	if sq.subs_made >= 3 {return false}
	if starter_slot < 0 || starter_slot >= sq.starter_n {return false}
	if bench_slot < 0 || bench_slot >= sq.bench_n || sq.bench_used[bench_slot] {return false}

	out_g := sq.starters[starter_slot]
	in_g := sq.bench[bench_slot]
	if w.players[in_g].injury_idx >= 0 {return false}

	sq.starters[starter_slot] = in_g
	sq.bench_used[bench_slot] = true
	sq.subs_made += 1
	w.profiles[in_g].appearances += 1
	if lm.full_engine != nil {
		apply_sub_to_arena(lm.full_engine, side, starter_slot, w.players[in_g].condition)
	}

	append(&lm.events, Match_Event{
		minute          = lm.minute,
		kind            = .Substitution,
		side            = side,
		player_staff_id = w.profiles[in_g].staff_id,
		other_staff_id  = w.profiles[out_g].staff_id,
	})
	return true
}

@(private)
compute_side_ratings :: proc(w: ^Season_World, sq: ^Live_Squad, is_home: bool) -> (atk, mid, def, gk: i32) {
	roles := formation_roles(sq.tactic.formation)
	atk_n, mid_n, def_n: i32
	for s in 0..<sq.starter_n {
		g := sq.starters[s]
		ps := w.players[g]
		pr := w.profiles[g]
		eff := i32(pr.current_ability)*i32(ps.condition)/10000 + i32(ps.morale)
		switch roles[s] {
		case 0: gk = eff
		case 1: def += eff; def_n += 1
		case 2: mid += eff; mid_n += 1
		case 3: atk += eff; atk_n += 1
		}
	}
	if def_n > 0 {def /= def_n}
	if mid_n > 0 {mid /= mid_n}
	if atk_n > 0 {atk /= atk_n}

	// Formation & mentality modifiers
	switch sq.tactic.formation {
	case .F_442: // balanced
	case .F_433: atk += 10; mid -= 6
	case .F_352: mid += 10; def -= 8
	case .F_451: mid += 8; def += 6; atk -= 10
	case .F_532: def += 12; mid -= 8
	}
	switch sq.tactic.mentality {
	case .Defensive: def += 12; atk -= 10
	case .Normal:
	case .Attacking: atk += 12; def -= 10
	}
	if is_home {
		atk += 12
		def += 8
	}
	atk = max(i32(35), atk)
	mid = max(i32(35), mid)
	def = max(i32(35), def)
	gk  = max(i32(35), gk)
	return
}

// Advance live match by 1 minute (or start kickoff / resume second half).
step_live_match_minute :: proc(w: ^Season_World, lm: ^Live_Match_State, table: []i32) -> bool {
	if lm.full_engine != nil {
		return step_full_engine_minute(w, lm, table)
	}
	if lm.phase == .Full_Time {return true}

	if lm.phase == .Pre_Match {
		lm.phase = .First_Half
		lm.minute = 0
		for side in 0..<2 {
			for s in 0..<lm.squads[side].starter_n {
				w.profiles[lm.squads[side].starters[s]].appearances += 1
			}
		}
		append(&lm.events, Match_Event{minute = 0, kind = .Kick_Off, side = -1})
		return true
	}

	if lm.phase == .Half_Time {
		lm.phase = .Second_Half
		return true
	}

	lm.minute += 1

	// Per-minute condition drain on active 22 players
	for side in 0..<2 {
		hard_extra: i32 = lm.squads[side].tactic.tackling == .Hard ? 3 : 0
		for s in 0..<lm.squads[side].starter_n {
			p := &w.players[lm.squads[side].starters[s]]
			drain := max(i32(6), 24 - i32(p.stamina)/2 + hard_extra)
			p.condition = i16(clamp(i32(p.condition) - drain, 100, 10000))
		}
	}

	h_atk, h_mid, h_def, h_gk := compute_side_ratings(w, &lm.squads[0], true)
	a_atk, a_mid, a_def, a_gk := compute_side_ratings(w, &lm.squads[1], false)

	// Possession tick
	poss_roll, ok_p := r.bounded(&w.rng, table, h_mid + a_mid, w.precision)
	if !ok_p {return false}
	att_side := poss_roll < h_mid ? 0 : 1
	def_side := 1 - att_side
	lm.possession_ticks[att_side] += 1

	att_atk := att_side == 0 ? h_atk : a_atk
	def_def := def_side == 0 ? h_def : a_def
	def_gk  := def_side == 0 ? h_gk  : a_gk

	// Event roll for this minute (0..999)
	ev_roll, ok_e := r.bounded(&w.rng, table, 1000, w.precision)
	if !ok_e {return false}

	// ~24% chance per minute of a notable match event
	shot_thresh := clamp(145 + (att_atk - def_def)/2, 75, 220)
	if ev_roll < shot_thresh {
		// Pick shooter biased toward attackers/midfielders
		sq_att := &lm.squads[att_side]
		sq_def := &lm.squads[def_side]
		s_roll, ok_s := r.bounded(&w.rng, table, i32(max(1, sq_att.starter_n)), w.precision)
		if !ok_s {return false}
		slot := int(s_roll)
		if slot < 5 && sq_att.starter_n >= 11 {slot = 5 + (slot % 6)}
		shooter_g := sq_att.starters[slot]
		keeper_g := sq_def.starters[0]

		lm.shots[att_side] += 1
		fin_roll, ok_f := r.bounded(&w.rng, table, 1000, w.precision)
		if !ok_f {return false}

		goal_thresh := clamp(135 + (att_atk - def_gk)/2, 65, 230)
		save_thresh := goal_thresh + 260
		if fin_roll < goal_thresh {
			lm.shots_on_target[att_side] += 1
			lm.goals[att_side] += 1
			w.profiles[shooter_g].goals += 1
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Goal,
				side            = att_side,
				player_staff_id = w.profiles[shooter_g].staff_id,
				other_staff_id  = w.profiles[keeper_g].staff_id,
			})
		} else if fin_roll < save_thresh {
			lm.shots_on_target[att_side] += 1
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Shot_Saved,
				side            = att_side,
				player_staff_id = w.profiles[shooter_g].staff_id,
				other_staff_id  = w.profiles[keeper_g].staff_id,
			})
			// 35% chance save goes out for a corner
			c_roll, ok_c := r.bounded(&w.rng, table, 100, w.precision)
			if !ok_c {return false}
			if c_roll < 35 {
				lm.corners[att_side] += 1
				append(&lm.events, Match_Event{minute = lm.minute, kind = .Corner, side = att_side})
			}
		} else {
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Shot_Wide,
				side            = att_side,
				player_staff_id = w.profiles[shooter_g].staff_id,
			})
		}
	} else if ev_roll < shot_thresh + 65 {
		// Foul / possible yellow card (higher chance if defending side uses Hard tackling)
		sq_def := &lm.squads[def_side]
		d_roll, ok_d := r.bounded(&w.rng, table, i32(max(1, sq_def.starter_n)), w.precision)
		if !ok_d {return false}
		fouler_g := sq_def.starters[int(d_roll)]
		yc_roll, ok_y := r.bounded(&w.rng, table, 100, w.precision)
		if !ok_y {return false}
		yc_chance: i32 = sq_def.tactic.tackling == .Hard ? 34 : 20
		if yc_roll < yc_chance {
			lm.yellows[def_side] += 1
			w.profiles[fouler_g].yellow_cards += 1
			w.yellow_cards += 1
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Yellow_Card,
				side            = def_side,
				player_staff_id = w.profiles[fouler_g].staff_id,
			})
		} else {
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Foul,
				side            = def_side,
				player_staff_id = w.profiles[fouler_g].staff_id,
			})
		}
	} else if ev_roll == 999 {
		// Rare match injury (~0.1% per minute -> ~9% chance per match)
		sq_att := &lm.squads[att_side]
		i_roll, ok_i := r.bounded(&w.rng, table, i32(max(1, sq_att.starter_n)), w.precision)
		if !ok_i {return false}
		inj_g := sq_att.starters[int(i_roll)]
		if w.players[inj_g].injury_idx < 0 {
			dur, ok_dur := r.bounded(&w.rng, table, 24, w.precision)
			if !ok_dur {return false}
			lower := i16(4 + dur)
			upper := lower + i16(2 + dur/4)
			new_idx := i32(len(w.injuries))
			append(&w.injuries, day.Injury_Entry{
				staff_id        = w.players[inj_g].staff_id,
				started         = w.today,
				lower_days      = lower,
				upper_days      = upper,
				remaining_lower = lower,
				remaining_upper = upper,
				active          = true,
			})
			w.players[inj_g].injury_idx = new_idx
			w.players[inj_g].condition = min(w.players[inj_g].condition, i16(4800))
			lm.match_injuries += 1
			w.match_injuries += 1
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Injury,
				side            = att_side,
				player_staff_id = w.profiles[inj_g].staff_id,
			})
		}
	}

	if lm.phase == .First_Half && lm.minute == 45 {
		lm.phase = .Half_Time
		append(&lm.events, Match_Event{minute = 45, kind = .Half_Time, side = -1})
	} else if lm.phase == .Second_Half && lm.minute == 90 {
		lm.phase = .Full_Time
		append(&lm.events, Match_Event{minute = 90, kind = .Full_Time, side = -1})
	}
	return true
}

// Commit a completed Live_Match_State back into Season_World standings & morale.
commit_live_match :: proc(w: ^Season_World, lm: ^Live_Match_State) -> bool {
	if lm.committed || lm.phase != .Full_Time {return false}
	f := &w.fixtures[lm.fixture_idx]
	if !record_result(w.table[:], f, lm.goals[0], lm.goals[1]) {return false}
	lm.committed = true

	w.matches_played += 1
	w.total_goals += int(lm.goals[0]) + int(lm.goals[1])
	if lm.goals[0] > lm.goals[1] {
		w.home_wins += 1
	} else if lm.goals[1] > lm.goals[0] {
		w.away_wins += 1
	} else {
		w.draws += 1
	}

	// Morale & jadedness updates for players who finished on the pitch
	for side in 0..<2 {
		won := lm.goals[side] > lm.goals[1-side]
		lost := lm.goals[side] < lm.goals[1-side]
		for s in 0..<lm.squads[side].starter_n {
			p := &w.players[lm.squads[side].starters[s]]
			p.jadedness = min(i16(1000), p.jadedness + 35)
			if won {
				p.morale = min(i8(20), p.morale + 1)
			} else if lost {
				p.morale = max(i8(1), p.morale - 1)
			}
		}
	}
	// Commit PRNG continuity when backed by the 1:1 full match engine
	if lm.full_engine != nil && lm.full_engine.state != nil {
		w.rng = lm.full_engine.state.model.random
	}
	return verify_table_invariants(w.table[:], w.matches_played)
}

// Find today's unplayed fixture involving team_idx, if any.
find_team_fixture_today :: proc(w: ^Season_World, team_idx: int) -> (fixture_idx: int, found: bool) {
	for f, i in w.fixtures {
		if f.played {continue}
		if date.compare(f.match_date, w.today) != 0 {continue}
		if f.home_idx == team_idx || f.away_idx == team_idx {
			return i, true
		}
	}
	return -1, false
}
