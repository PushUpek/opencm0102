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
	Easy,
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
	Red_Card,
	Free_Kick,
	Throw_In,
	Offside,
	Commentary,
}

Match_Event :: struct {
	minute:          int,
	kind:            Match_Event_Kind,
	side:            int, // 0 = home, 1 = away, -1 = neutral
	player_staff_id: i32,
	other_staff_id:  i32, // e.g., subbed-off player or goalkeeper
	detail:          string,
}

Live_Squad :: struct {
	starters:          [11]int, // global indices into Season_World.players/profiles
	starter_n:         int,
	bench:             [9]int,
	bench_n:           int,
	bench_used:        [9]bool,
	subs_made:         int,
	max_subs_named:    int, // 5 (league/cup) or 9 (friendly); 0 -> defaults to 5
	max_subs_used:     int, // 3 (league/cup) or 9 (friendly); 0 -> defaults to 3
	captain_slot:      int, // 0..10, -1 if unset
	sent_off:          [11]bool,
	sent_off_min:      [11]int,
	yellow_cards_slot: [11]int,
	tactic:            Team_Tactic,
	// Authentic CM 01/02 in-match tactics tracking (sub <min> / on <min> + original lineup order)
	orig_starters:     [11]int,
	orig_sub_off_min:  [11]int,
	orig_sub_off_rat:  [11]int,
	bench_on_min:      [9]int,
	bench_on_slot:     [9]int, // active pitch slot 0..10 occupied by bench[b], or -1
	bench_sub_off_min: [9]int,
	bench_sub_off_rat: [9]int,
}

init_live_squad_tracking :: proc(sq: ^Live_Squad) {
	sq.orig_starters = sq.starters
	sq.orig_sub_off_min = {}
	sq.orig_sub_off_rat = {}
	sq.bench_on_min = {}
	sq.bench_sub_off_min = {}
	sq.bench_sub_off_rat = {}
	sq.bench_on_slot = {-1, -1, -1, -1, -1, -1, -1, -1, -1}
	if sq.starter_n > 0 && (sq.captain_slot < 0 || sq.captain_slot >= sq.starter_n) {
		sq.captain_slot = min(5, sq.starter_n - 1)
	}
}

Live_Match_State :: struct {
	fixture_idx:        int,
	home_idx:           int,
	away_idx:           int,
	user_side:          int, // 0=home, 1=away, -1=neutral
	kind:               Match_Kind,
	ctx:                Match_Context,
	friendly_idx:       int,
	cup_tie_idx:        int,
	euro_tie_idx:       int,
	phase:              Match_Phase,
	minute:             int,
	stoppage_1st:       int,
	stoppage_2nd:       int,
	squads:             [2]Live_Squad,
	goals:              [2]i16,
	ht_goals:           [2]i16,
	shots:              [2]int,
	shots_on_target:    [2]int,
	possession_ticks:   [2]int,
	corners:            [2]int,
	free_kicks:         [2]int,
	throw_ins:          [2]int,
	fouls:              [2]int,
	offsides:           [2]int,
	yellows:            [2]int,
	reds:               [2]int,
	passes_att:         [2]int,
	passes_cmp:         [2]int,
	tackles_att:        [2]int,
	tackles_won:        [2]int,
	headers_att:        [2]int,
	headers_won:        [2]int,
	zone_ticks:         [3]int,    // 0=home def third, 1=midfield, 2=away def third
	zone_poss:          [3][2]int, // per-third possession by side
	ball_in_play_ticks: int,
	recent_poss_h:      [5]int,
	recent_poss_a:      [5]int,
	pstats:             [2][11]Player_Match_Stats,
	match_injuries:     int,
	committed:          bool,
	auto_pause_reason:  string,
	last_comm_text:     string,
	last_comm_side:     int,
	events:             [dynamic]Match_Event,
	concurrent:         [dynamic]Concurrent_Match_Live,
	full_engine:        ^Full_Engine_Session,
	pitch:              Pitch_Snapshot,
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

	// Pick up to max_subs substitutes (default 5: GK, DEF, MID, FWD, best; up to 9 for friendlies)
	max_b := sq.max_subs_named > 0 ? min(9, sq.max_subs_named) : 5
	bench_roles := [9]int{0, 1, 2, 3, 4, 1, 2, 3, 4}
	for slot in 0..<max_b {
		local := pick_role(w, roster[:], used, bench_roles[slot])
		if local < 0 {local = pick_role(w, roster[:], used, 4)}
		if local < 0 {break}
		sq.bench[sq.bench_n] = roster[local]
		sq.bench_n += 1
	}
	if sq.max_subs_named <= 0 {sq.max_subs_named = 5}
	if sq.max_subs_used <= 0 {sq.max_subs_used = 3}
	sq.captain_slot = min(5, max(0, sq.starter_n - 1))
	init_live_squad_tracking(&sq)
	return sq
}

select_matchday_squad_subs :: proc(w: ^Season_World, team_idx: int, tactic: Team_Tactic, max_subs_named, max_subs_used: int) -> (sq: Live_Squad) {
	sq.max_subs_named = clamp(max_subs_named, 1, 9)
	sq.max_subs_used  = clamp(max_subs_used, 1, 9)
	sq.tactic = tactic
	roster := make([dynamic]int, 0, 48, context.temp_allocator)
	for pr, g in w.profiles {
		if !pr.retired && pr.team_idx == team_idx {append(&roster, g)}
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
			if score > best_score {best_score = score; best = local}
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
	bench_roles := [9]int{0, 1, 2, 3, 4, 1, 2, 3, 4}
	for slot in 0..<sq.max_subs_named {
		local := pick_role(w, roster[:], used, bench_roles[slot])
		if local < 0 {local = pick_role(w, roster[:], used, 4)}
		if local < 0 {break}
		sq.bench[sq.bench_n] = roster[local]
		sq.bench_n += 1
	}
	sq.captain_slot = min(5, max(0, sq.starter_n - 1))
	init_live_squad_tracking(&sq)
	return sq
}

init_live_match_defaults :: proc(lm: ^Live_Match_State, w: ^Season_World, home_idx, away_idx: int) {
	lm.home_idx = home_idx
	lm.away_idx = away_idx
	lm.friendly_idx = -1
	lm.cup_tie_idx = -1
	lm.euro_tie_idx = -1
	lm.user_side = -1
	lm.last_comm_side = -1
	lm.phase = .Pre_Match
	// Default stoppage_1st/2nd = 0 for headless deterministic tests; interactive matches can enable stoppage time
	lm.stoppage_1st = 0
	lm.stoppage_2nd = 0
	_ = w
	for side in 0..<2 {
		for s in 0..<11 {
			lm.pstats[side][s] = Player_Match_Stats{rating = 6}
		}
	}
	lm.events = make([dynamic]Match_Event, 0, 128)
	lm.concurrent = make([dynamic]Concurrent_Match_Live, 0, 16)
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

	init_live_match_defaults(&lm, w, f.home_idx, f.away_idx)
	lm.fixture_idx = fixture_idx
	lm.kind = .League
	lm.squads[0] = select_matchday_squad(w, f.home_idx, home_tactic)
	lm.squads[1] = select_matchday_squad(w, f.away_idx, away_tactic)
	return lm, true
}

// Start a playable Friendly or Cup Live_Match_State (does not require fixture_idx in w.fixtures).
start_live_match_custom :: proc(
	w: ^Season_World,
	kind: Match_Kind,
	home_idx, away_idx: int,
	home_tactic, away_tactic: Team_Tactic,
	max_subs_named, max_subs_used: int,
) -> (lm: Live_Match_State, ok: bool) {
	if home_idx < 0 || home_idx >= len(w.teams) || away_idx < 0 || away_idx >= len(w.teams) {
		return {}, false
	}
	init_live_match_defaults(&lm, w, home_idx, away_idx)
	lm.fixture_idx = -1
	lm.kind = kind
	lm.squads[0] = select_matchday_squad_subs(w, home_idx, home_tactic, max_subs_named, max_subs_used)
	lm.squads[1] = select_matchday_squad_subs(w, away_idx, away_tactic, max_subs_named, max_subs_used)
	return lm, true
}

destroy_live_match :: proc(lm: ^Live_Match_State) {
	destroy_full_engine_session(lm.full_engine)
	delete(lm.events)
	delete(lm.concurrent)
	lm^ = {}
}

make_substitution :: proc(w: ^Season_World, lm: ^Live_Match_State, side, starter_slot, bench_slot: int) -> bool {
	if side < 0 || side > 1 {return false}
	if lm.phase == .Full_Time {return false}
	sq := &lm.squads[side]
	max_u := sq.max_subs_used > 0 ? sq.max_subs_used : 3
	if sq.subs_made >= max_u {return false}
	if starter_slot < 0 || starter_slot >= sq.starter_n {return false}
	if sq.sent_off[starter_slot] {return false}
	if bench_slot < 0 || bench_slot >= sq.bench_n || sq.bench_used[bench_slot] {return false}

	out_g := sq.starters[starter_slot]
	in_g := sq.bench[bench_slot]
	if w.players[in_g].injury_idx >= 0 {return false}

	// Record sub-off minute & final rating for outgoing player, and on-minute & active slot for incoming sub
	sub_min := max(1, lm.minute)
	out_rat := lm.pstats[side][starter_slot].rating
	if out_rat <= 0 {out_rat = 6}
	recorded_out := false
	for oi in 0..<sq.starter_n {
		if sq.orig_starters[oi] == out_g && sq.orig_sub_off_min[oi] == 0 {
			sq.orig_sub_off_min[oi] = sub_min
			sq.orig_sub_off_rat[oi] = out_rat
			recorded_out = true
			break
		}
	}
	if !recorded_out {
		for ob in 0..<sq.bench_n {
			if sq.bench[ob] == out_g && sq.bench_on_slot[ob] == starter_slot {
				sq.bench_sub_off_min[ob] = sub_min
				sq.bench_sub_off_rat[ob] = out_rat
				sq.bench_on_slot[ob] = -1
				break
			}
		}
	}

	sq.starters[starter_slot] = in_g
	sq.bench_used[bench_slot] = true
	sq.bench_on_min[bench_slot] = sub_min
	sq.bench_on_slot[bench_slot] = starter_slot
	sq.subs_made += 1

	// If the captain was subbed off, pass the armband to another on-pitch player
	if starter_slot == sq.captain_slot {
		for k in 0..<sq.starter_n {
			if k != starter_slot && !sq.sent_off[k] {
				sq.captain_slot = k
				break
			}
		}
	}

	lm.pstats[side][starter_slot] = Player_Match_Stats{rating = 6}
	if lm.kind == .League {
		w.profiles[in_g].appearances += 1
	}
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

	// Per-minute condition drain on active players (skip sent-off players)
	for side in 0..<2 {
		hard_extra: i32 = lm.squads[side].tactic.tackling == .Hard ? 3 : 0
		for s in 0..<lm.squads[side].starter_n {
			if lm.squads[side].sent_off[s] {continue}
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

	update_minute_telemetry(w, lm, att_side, table)
	step_concurrent_matches(lm)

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
		if sq_att.sent_off[slot] {slot = (slot + 1) % max(1, sq_att.starter_n)}
		shooter_g := sq_att.starters[slot]
		keeper_g := sq_def.starters[0]

		lm.shots[att_side] += 1
		lm.pstats[att_side][slot].shots += 1
		fin_roll, ok_f := r.bounded(&w.rng, table, 1000, w.precision)
		if !ok_f {return false}

		goal_thresh := clamp(135 + (att_atk - def_gk)/2, 65, 230)
		save_thresh := goal_thresh + 260
		if fin_roll < goal_thresh {
			lm.shots_on_target[att_side] += 1
			lm.pstats[att_side][slot].shots_on += 1
			lm.pstats[att_side][slot].goals += 1
			lm.pstats[att_side][slot].rating = min(10, lm.pstats[att_side][slot].rating + 2)
			lm.goals[att_side] += 1
			if lm.kind == .League {
				w.profiles[shooter_g].goals += 1
			}
			lm.last_comm_side = att_side
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Goal,
				side            = att_side,
				player_staff_id = w.profiles[shooter_g].staff_id,
				other_staff_id  = w.profiles[keeper_g].staff_id,
			})
		} else if fin_roll < save_thresh {
			lm.shots_on_target[att_side] += 1
			lm.pstats[att_side][slot].shots_on += 1
			lm.pstats[def_side][0].rating = min(10, lm.pstats[def_side][0].rating + 1)
			lm.last_comm_side = def_side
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
			lm.last_comm_side = att_side
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Shot_Wide,
				side            = att_side,
				player_staff_id = w.profiles[shooter_g].staff_id,
			})
		}
	} else if ev_roll < shot_thresh + 65 {
		// Foul / possible yellow or red card (higher chance if defending side uses Hard tackling)
		sq_def := &lm.squads[def_side]
		d_roll, ok_d := r.bounded(&w.rng, table, i32(max(1, sq_def.starter_n)), w.precision)
		if !ok_d {return false}
		d_slot := int(d_roll)
		if sq_def.sent_off[d_slot] {d_slot = (d_slot + 1) % max(1, sq_def.starter_n)}
		fouler_g := sq_def.starters[d_slot]
		lm.fouls[def_side] += 1
		lm.free_kicks[att_side] += 1
		yc_roll, ok_y := r.bounded(&w.rng, table, 100, w.precision)
		if !ok_y {return false}
		yc_chance: i32 = sq_def.tactic.tackling == .Hard ? 34 : 20
		if yc_roll < 2 && d_slot > 0 {
			// Straight red card (rare)
			sq_def.sent_off[d_slot] = true
			sq_def.sent_off_min[d_slot] = lm.minute
			lm.pstats[def_side][d_slot].sent_off = true
			lm.pstats[def_side][d_slot].sent_off_min = lm.minute
			lm.pstats[def_side][d_slot].rating = max(4, lm.pstats[def_side][d_slot].rating - 2)
			lm.reds[def_side] += 1
			lm.last_comm_side = def_side
			if def_side == lm.user_side {
				lm.auto_pause_reason = "Player sent off! Adjust your tactics."
			}
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Red_Card,
				side            = def_side,
				player_staff_id = w.profiles[fouler_g].staff_id,
			})
		} else if yc_roll < yc_chance {
			lm.yellows[def_side] += 1
			sq_def.yellow_cards_slot[d_slot] += 1
			lm.pstats[def_side][d_slot].yellow_count += 1
			lm.pstats[def_side][d_slot].rating = max(4, lm.pstats[def_side][d_slot].rating - 1)
			if lm.kind == .League {
				w.profiles[fouler_g].yellow_cards += 1
				w.yellow_cards += 1
			}
			lm.last_comm_side = def_side
			if sq_def.yellow_cards_slot[d_slot] >= 2 && d_slot > 0 {
				// Second yellow -> Red Card!
				sq_def.sent_off[d_slot] = true
				sq_def.sent_off_min[d_slot] = lm.minute
				lm.pstats[def_side][d_slot].sent_off = true
				lm.pstats[def_side][d_slot].sent_off_min = lm.minute
				lm.reds[def_side] += 1
				if def_side == lm.user_side {
					lm.auto_pause_reason = "Player sent off (second yellow)! Adjust your tactics."
				}
				append(&lm.events, Match_Event{
					minute          = lm.minute,
					kind            = .Red_Card,
					side            = def_side,
					player_staff_id = w.profiles[fouler_g].staff_id,
				})
			} else {
				append(&lm.events, Match_Event{
					minute          = lm.minute,
					kind            = .Yellow_Card,
					side            = def_side,
					player_staff_id = w.profiles[fouler_g].staff_id,
				})
			}
		} else {
			lm.last_comm_side = att_side
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Foul,
				side            = def_side,
				player_staff_id = w.profiles[fouler_g].staff_id,
			})
		}
	} else if ev_roll < shot_thresh + 95 {
		lm.throw_ins[att_side] += 1
		lm.last_comm_side = att_side
		append(&lm.events, Match_Event{minute = lm.minute, kind = .Throw_In, side = att_side})
	} else if ev_roll < shot_thresh + 115 {
		lm.offsides[att_side] += 1
		sq_att := &lm.squads[att_side]
		o_slot := min(max(0, sq_att.starter_n - 1), 9)
		lm.last_comm_side = att_side
		append(&lm.events, Match_Event{
			minute          = lm.minute,
			kind            = .Offside,
			side            = att_side,
			player_staff_id = w.profiles[sq_att.starters[o_slot]].staff_id,
		})
	} else if ev_roll == 999 {
		// Rare match injury (~0.1% per minute -> ~9% chance per match)
		sq_att := &lm.squads[att_side]
		i_roll, ok_i := r.bounded(&w.rng, table, i32(max(1, sq_att.starter_n)), w.precision)
		if !ok_i {return false}
		i_slot := int(i_roll)
		inj_g := sq_att.starters[i_slot]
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
			lm.pstats[att_side][i_slot].injured_out = true
			lm.match_injuries += 1
			w.match_injuries += 1
			lm.last_comm_side = att_side
			if att_side == lm.user_side {
				lm.auto_pause_reason = "Player injured! Make a substitution in Tactics."
			}
			append(&lm.events, Match_Event{
				minute          = lm.minute,
				kind            = .Injury,
				side            = att_side,
				player_staff_id = w.profiles[inj_g].staff_id,
			})
		}
	}

	ht_end := 45 + lm.stoppage_1st
	ft_end := 90 + lm.stoppage_2nd
	if lm.phase == .First_Half && lm.minute >= ht_end {
		lm.phase = .Half_Time
		lm.ht_goals = lm.goals
		append(&lm.events, Match_Event{minute = lm.minute, kind = .Half_Time, side = -1})
	} else if lm.phase == .Second_Half && lm.minute >= ft_end {
		lm.phase = .Full_Time
		append(&lm.events, Match_Event{minute = lm.minute, kind = .Full_Time, side = -1})
	}
	return true
}

// Update rolling Last-5-Mins possession, Action Zones, and per-player live stats each minute.
update_minute_telemetry :: proc(w: ^Season_World, lm: ^Live_Match_State, att_side: int, table: []i32) {
	slot_idx := max(0, lm.minute - 1) % 5
	lm.recent_poss_h[slot_idx] = att_side == 0 ? 1 : 0
	lm.recent_poss_a[slot_idx] = att_side == 1 ? 1 : 0

	// Action Zones (0 = home def third, 1 = midfield, 2 = away def third)
	z_roll, ok_z := r.bounded(&w.rng, table, 100, w.precision)
	if !ok_z {z_roll = 50}
	zone := 1
	if z_roll < 27 {zone = att_side == 0 ? 2 : 0}
	else if z_roll < 50 {zone = att_side == 0 ? 0 : 2}
	lm.zone_ticks[zone] += 1
	lm.zone_poss[zone][att_side] += 1
	lm.ball_in_play_ticks += 40

	// Per-player passes / tackles / headers
	for side in 0..<2 {
		sq := &lm.squads[side]
		if sq.starter_n <= 0 {continue}
		p_roll, _ := r.bounded(&w.rng, table, i32(sq.starter_n), w.precision)
		pslot := clamp(int(p_roll), 0, sq.starter_n - 1)
		if !sq.sent_off[pslot] {
			lm.passes_att[side] += 1
			lm.pstats[side][pslot].passes_att += 1
			cmp_roll, _ := r.bounded(&w.rng, table, 100, w.precision)
			if cmp_roll < 74 {
				lm.passes_cmp[side] += 1
				lm.pstats[side][pslot].passes_cmp += 1
				if cmp_roll < 10 {lm.pstats[side][pslot].passes_key += 1}
			}
		}
		if lm.minute % 3 == 0 {
			t_roll, _ := r.bounded(&w.rng, table, i32(sq.starter_n), w.precision)
			tslot := clamp(int(t_roll), 0, sq.starter_n - 1)
			if !sq.sent_off[tslot] {
				lm.tackles_att[side] += 1
				lm.pstats[side][tslot].tackles_att += 1
				w_roll, _ := r.bounded(&w.rng, table, 100, w.precision)
				if w_roll < 52 {
					lm.tackles_won[side] += 1
					lm.pstats[side][tslot].tackles_won += 1
					if w_roll < 8 {lm.pstats[side][tslot].tackles_key += 1}
				}
			}
		}
		if lm.minute % 4 == 0 {
			h_roll, _ := r.bounded(&w.rng, table, i32(sq.starter_n), w.precision)
			hslot := clamp(int(h_roll), 0, sq.starter_n - 1)
			if !sq.sent_off[hslot] {
				lm.headers_att[side] += 1
				lm.pstats[side][hslot].headers_att += 1
				hw_roll, _ := r.bounded(&w.rng, table, 100, w.precision)
				if hw_roll < 50 {
					lm.headers_won[side] += 1
					lm.pstats[side][hslot].headers_won += 1
				}
			}
		}
	}
}

step_concurrent_matches :: proc(lm: ^Live_Match_State) {
	for &cm in lm.concurrent {
		if cm.is_user {
			cm.home_goals = lm.goals[0]
			cm.away_goals = lm.goals[1]
			continue
		}
		hg: i16 = 0
		for i in 0..<cm.scorer_h_n {
			if cm.goal_mins_h[i] <= lm.minute {hg += 1}
		}
		ag: i16 = 0
		for i in 0..<cm.scorer_a_n {
			if cm.goal_mins_a[i] <= lm.minute {ag += 1}
		}
		cm.home_goals = hg
		cm.away_goals = ag
	}
}

// Commit morale/jadedness for Friendly or Cup live matches (non-league).
commit_live_match_non_league :: proc(w: ^Season_World, lm: ^Live_Match_State) -> bool {
	if lm.committed || lm.phase != .Full_Time {return false}
	lm.committed = true
	for side in 0..<2 {
		won := lm.goals[side] > lm.goals[1-side]
		lost := lm.goals[side] < lm.goals[1-side]
		for s in 0..<lm.squads[side].starter_n {
			g := lm.squads[side].starters[s]
			if g < 0 || g >= len(w.players) {continue}
			p := &w.players[g]
			p.jadedness = min(i16(1000), p.jadedness + 25)
			if won {p.morale = min(i8(20), p.morale + 1)}
			else if lost && lm.kind != .Friendly {p.morale = max(i8(1), p.morale - 1)}
		}
	}
	if lm.full_engine != nil && lm.full_engine.state != nil {
		w.rng = lm.full_engine.state.model.random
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
