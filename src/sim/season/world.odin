package sim_season

import "core:slice"
import date "../../legacy/date"
import db "../../legacy/db"
import day "../day"
import n "../numeric"
import r "../random"

// Stage 6 headless league & daily simulation world (zero GUI/raylib dependencies).
// Executes the mapped 0x005CCCD0 phase order:
//   1. Day's scheduled fixtures (AI XI selection + PRNG match resolution)
//   2. Post-match table, condition, morale, card & injury updates
//   3. Daily recovery & weekday training injuries (0062B7B0 -> recovery_active_partition)
//   4. Calendar date advance (0054C5B0 add_days)

Team_Info :: struct {
	team_idx:         int,
	club_id:          i32,
	name:             string,
	reputation:       i16,
	player_start:     int, // initial slice start in world.players
	player_count:     int, // active player count
	balance:          i64,
	transfer_budget:  i64,
	weekly_wage_bill: i64,
}

Player_Profile :: struct {
	staff_id:        i32,
	team_idx:        int,
	dob:             date.Raw_Date,
	current_ability: i16,
	potential:       i16,
	gk:              u8,
	defender:        u8,
	midfielder:      u8,
	attacker:        u8,
	appearances:     i16,
	goals:           i16,
	yellow_cards:        i16,
	weekly_wage:         i64,
	contract_years_left: i8,
	retired:             bool,
	is_regen:            bool,
	in_reserves:         bool,
}

Season_World :: struct {
	competition_id:     i32,
	competition_name:   string,
	season_start:       date.CM_Date,
	today:              date.CM_Date,
	rng:                r.State,
	precision:          n.Precision,
	teams:              [dynamic]Team_Info,
	table:              [dynamic]Table_Row,
	fixtures:           []Fixture,
	players:            [dynamic]day.Player_Daily_State,
	profiles:           [dynamic]Player_Profile,
	injuries:           [dynamic]day.Injury_Entry,
	days_simulated:     int,
	matches_played:     int,
	total_goals:        int,
	home_wins:          int,
	draws:              int,
	away_wins:          int,
	match_injuries:     int,
	training_injuries:  int,
	yellow_cards:       int,
	// Career systems (enabled via enable_career_systems)
	career_enabled:     bool,
	protected_team_idx: int,
	next_regen_staff_id: i32,
	transfers:          [dynamic]Transfer_Record,
	cup:                Cup_State,
	cup_winners:        [dynamic]int,
	owned_save_strings: [dynamic]string, // populated only by CMSV loader for safe zero-leak free
}

Day_Summary :: struct {
	day_date:          date.CM_Date,
	matches_played:    int,
	goals_scored:      int,
	match_injuries:    int,
	training_injuries: int,
	injuries_expired:  int,
}

init_league_world :: proc(
	database: ^db.Database,
	comp_id: i32,
	season_start: date.CM_Date,
	seed: u32,
) -> (w: Season_World, ok: bool) {
	comp, comp_ok := db.club_comp_at(database, int(comp_id))
	if !comp_ok || comp.id != comp_id {return {}, false}

	w.competition_id = comp.id
	w.competition_name = comp.name
	w.season_start = season_start
	w.today = season_start
	w.rng = r.State{crt = seed, index = 0, bias = 0}
	w.precision = .Bits_53

	// 1. Collect all clubs belonging to this division
	club_to_team := make(map[i32]int, 32, context.temp_allocator)
	for i in 0..<db.club_count(database) {
		c, c_ok := db.club_at(database, i)
		if !c_ok {continue}
		if c.division_id != comp_id {continue}
		idx := len(w.teams)
		club_to_team[c.id] = idx
		append(&w.teams, Team_Info{
			team_idx   = idx,
			club_id    = c.id,
			name       = c.name,
			reputation = c.reputation,
		})
		append(&w.table, Table_Row{
			team_idx = idx,
			club_id  = c.id,
			name     = c.name,
			position = i16(idx + 1),
		})
	}
	if len(w.teams) < 2 || len(w.teams)%2 != 0 {
		destroy_world(&w)
		return {}, false
	}

	// 2. Collect real player rosters from staff.dat + 70-byte player records
	per_team_staff := make([][dynamic]int, len(w.teams), context.temp_allocator)
	for t in 0..<len(w.teams) {
		per_team_staff[t] = make([dynamic]int, 0, 32, context.temp_allocator)
	}
	for i in 0..<db.staff_count(database) {
		st, st_ok := db.staff_at(database, i)
		if !st_ok || st.player_data_id < 0 {continue}
		t_idx, found := club_to_team[st.club_id]
		if !found {continue}
		append(&per_team_staff[t_idx], i)
	}

	for t_idx in 0..<len(w.teams) {
		w.teams[t_idx].player_start = len(w.players)
		for staff_idx in per_team_staff[t_idx] {
			st, _ := db.staff_at(database, staff_idx)
			pl, pl_ok := db.player_at(database, st.player_data_id)
			if !pl_ok {continue}
			ca := pl.current_ability
			if ca <= 0 {ca = 80}
			append(&w.players, day.Player_Daily_State{
				staff_id         = st.id,
				club_id          = st.club_id,
				condition        = 9600,
				jadedness        = 0,
				morale           = 14,
				natural_fitness  = i8(clamp(int(ca)/10, 8, 19)),
				stamina          = i8(clamp(int(ca)/10, 8, 19)),
				injury_proneness = 8,
				injury_idx       = -1,
				last_update      = season_start,
			})
			pr := Player_Profile{
				staff_id        = st.id,
				team_idx        = t_idx,
				dob             = st.dob,
				current_ability = ca,
				potential       = pl.potential_ability,
				gk              = pl.gk,
				defender        = pl.defender,
				midfielder          = pl.midfielder,
				attacker            = pl.attacker,
				contract_years_left = i8(1 + (abs(st.id) % 4)),
			}
			pr.weekly_wage = estimate_player_wage(pr)
			append(&w.profiles, pr)
		}
		w.teams[t_idx].player_count = len(w.players) - w.teams[t_idx].player_start
		assess_club_squad(&w, t_idx, database)
	}

	w.protected_team_idx = -1
	w.next_regen_staff_id = 900_000

	// 3. Generate full double round-robin schedule
	fixtures, gen_ok := generate_double_round_robin(len(w.teams), season_start)
	if !gen_ok {
		destroy_world(&w)
		return {}, false
	}
	w.fixtures = fixtures

	return w, true
}

// Opt-in activation of Stage 7+ career systems (finances, transfers, development/regens, FA Cup).
enable_career_systems :: proc(w: ^Season_World, protected_team_idx: int = -1) -> bool {
	w.career_enabled = true
	w.protected_team_idx = protected_team_idx
	init_club_finances(w)
	return init_fa_cup(w, w.season_start)
}

destroy_world :: proc(w: ^Season_World) {
	delete(w.teams)
	delete(w.table)
	delete(w.fixtures)
	delete(w.players)
	delete(w.profiles)
	delete(w.injuries)
	delete(w.transfers)
	destroy_cup(&w.cup)
	delete(w.cup_winners)
	w^ = {}
}

Team_Lineup :: struct {
	indices:  [11]int,
	count:    int,
	attack:   i32,
	midfield: i32,
	defense:  i32,
	keeper:   i32,
}

// AI Starting XI selector: picks best available (healthy + high condition + position fit) 1 GK + 4 DEF + 4 MID + 2 FWD.
select_starting_xi :: proc(w: ^Season_World, team_idx: int) -> (xi: Team_Lineup) {
	roster := make([dynamic]int, 0, 48, context.temp_allocator)
	for pr, g in w.profiles {
		if !pr.retired && pr.team_idx == team_idx {
			append(&roster, g)
		}
	}
	if len(roster) == 0 {return xi}

	used := make([]bool, len(roster), context.temp_allocator)

	pick_best :: proc(
		w: ^Season_World,
		roster: []int,
		used: []bool,
		role: int, // 0=GK, 1=DEF, 2=MID, 3=FWD, 4=ANY
	) -> int {
		best_local := -1
		best_score := i32(-1_000_000)
		for g_idx, local in roster {
			if used[local] {continue}
			ps := w.players[g_idx]
			if ps.injury_idx >= 0 {continue}
			pr := w.profiles[g_idx]
			pos_w: i32 = 10
			switch role {
			case 0: pos_w = i32(pr.gk) * 12
			case 1: pos_w = i32(pr.defender) * 6
			case 2: pos_w = i32(pr.midfielder) * 6
			case 3: pos_w = i32(pr.attacker) * 6
			case 4: pos_w = 60
			}
			eff_ca := i32(pr.current_ability) * i32(ps.condition) / 10000
			score := pos_w + eff_ca*3 + i32(ps.morale)*2
			if score > best_score {
				best_score = score
				best_local = local
			}
		}
		if best_local >= 0 {used[best_local] = true}
		return best_local
	}

	roles := [11]int{0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3}
	for slot in 0..<11 {
		local := pick_best(w, roster[:], used, roles[slot])
		if local < 0 {
			local = pick_best(w, roster[:], used, 4)
		}
		if local < 0 {break}
		g_idx := roster[local]
		xi.indices[xi.count] = g_idx
		xi.count += 1

		ps := w.players[g_idx]
		pr := w.profiles[g_idx]
		eff := i32(pr.current_ability) * i32(ps.condition) / 10000 + i32(ps.morale)
		switch roles[slot] {
		case 0: xi.keeper += eff
		case 1: xi.defense += eff
		case 2: xi.midfield += eff
		case 3: xi.attack += eff
		}
	}
	if xi.count > 0 {
		xi.defense /= 4
		xi.midfield /= 4
		xi.attack /= 2
	}
	return xi
}

// Resolve a single league match using the official CM 01/02 PRNG (r.bounded) and team strengths.
@(private)
simulate_fixture :: proc(w: ^Season_World, f: ^Fixture, table: []i32) -> (hg, ag: i16, ok: bool) {
	home_xi := select_starting_xi(w, f.home_idx)
	away_xi := select_starting_xi(w, f.away_idx)

	// Home advantage (+14 effective rating points, reflecting English Premier Division ~46% home win rate)
	home_atk := max(i32(40), (home_xi.attack*2 + home_xi.midfield)/3 + 14)
	home_def := max(i32(40), (home_xi.defense*2 + home_xi.keeper)/3 + 10)
	away_atk := max(i32(40), (away_xi.attack*2 + away_xi.midfield)/3)
	away_def := max(i32(40), (away_xi.defense*2 + away_xi.keeper)/3)

	// 18 attacking phases (9 per side across 90 minutes)
	for _ in 0..<9 {
		// Home chance
		roll_h, ok1 := r.bounded(&w.rng, table, 1000, w.precision)
		if !ok1 {return 0, 0, false}
		prob_h := clamp(145 + (home_atk - away_def), 45, 290)
		if roll_h < prob_h {
			hg += 1
			if home_xi.count > 0 {
				s_idx, ok_s := r.bounded(&w.rng, table, i32(home_xi.count), w.precision)
				if !ok_s {return 0, 0, false}
				// Bias goalscorer toward forwards/midfielders (slots 5..10)
				slot := int(s_idx)
				if slot < 5 && home_xi.count >= 11 {
					slot = 5 + (slot % 6)
				}
				w.profiles[home_xi.indices[slot]].goals += 1
			}
		}

		// Away chance
		roll_a, ok2 := r.bounded(&w.rng, table, 1000, w.precision)
		if !ok2 {return 0, 0, false}
		prob_a := clamp(118 + (away_atk - home_def), 35, 250)
		if roll_a < prob_a {
			ag += 1
			if away_xi.count > 0 {
				s_idx, ok_s := r.bounded(&w.rng, table, i32(away_xi.count), w.precision)
				if !ok_s {return 0, 0, false}
				slot := int(s_idx)
				if slot < 5 && away_xi.count >= 11 {
					slot = 5 + (slot % 6)
				}
				w.profiles[away_xi.indices[slot]].goals += 1
			}
		}
	}

	// Post-match condition drain, appearances, yellow cards, morale & match injuries
	apply_post_match :: proc(
		w: ^Season_World,
		xi: Team_Lineup,
		won, lost: bool,
		table: []i32,
	) -> bool {
		for s in 0..<xi.count {
			g_idx := xi.indices[s]
			p := &w.players[g_idx]
			pr := &w.profiles[g_idx]
			pr.appearances += 1

			drain_roll, ok1 := r.bounded(&w.rng, table, 800, w.precision)
			if !ok1 {return false}
			drain := i32(1400) + drain_roll - i32(p.stamina)*25
			p.condition = i16(clamp(i32(p.condition) - max(i32(700), drain), 100, 10000))
			p.jadedness = min(i16(1000), p.jadedness + 35)
			if won {
				p.morale = min(i8(20), p.morale + 1)
			} else if lost {
				p.morale = max(i8(1), p.morale - 1)
			}

			// Yellow card (~12% per player per match -> ~2.6 yellows/match)
			yc_roll, ok2 := r.bounded(&w.rng, table, 1000, w.precision)
			if !ok2 {return false}
			if yc_roll < 120 {
				pr.yellow_cards += 1
				w.yellow_cards += 1
			}

			// Match injury (~0.7% per player per match)
			inj_roll, ok3 := r.bounded(&w.rng, table, 10000, w.precision)
			if !ok3 {return false}
			if p.injury_idx < 0 && inj_roll < 70 {
				dur, ok4 := r.bounded(&w.rng, table, 28, w.precision)
				if !ok4 {return false}
				lower := i16(4 + dur)
				upper := lower + i16(2 + dur/4)
				new_idx := i32(len(w.injuries))
				append(&w.injuries, day.Injury_Entry{
					staff_id        = p.staff_id,
					started         = w.today,
					lower_days      = lower,
					upper_days      = upper,
					remaining_lower = lower,
					remaining_upper = upper,
					active          = true,
				})
				p.injury_idx = new_idx
				p.condition = min(p.condition, i16(5000))
				w.match_injuries += 1
			}
		}
		return true
	}

	if !apply_post_match(w, home_xi, hg > ag, hg < ag, table) {return 0, 0, false}
	if !apply_post_match(w, away_xi, ag > hg, ag < hg, table) {return 0, 0, false}
	return hg, ag, true
}

// Execute one complete day in 0x005CCCD0 phase order.
step_day :: proc(w: ^Season_World, table: []i32) -> (sum: Day_Summary, ok: bool) {
	sum.day_date = w.today
	before_match_inj := w.match_injuries

	// Phase 1-2: Run all scheduled matches for w.today
	for &f in w.fixtures {
		if f.played || date.compare(f.match_date, w.today) != 0 {continue}
		hg, ag, m_ok := simulate_fixture(w, &f, table)
		if !m_ok {return sum, false}
		if !record_result(w.table[:], &f, hg, ag) {return sum, false}
		if w.career_enabled {credit_home_gate_receipts(w, f.home_idx)}
		sum.matches_played += 1
		sum.goals_scored += int(hg) + int(ag)
		w.matches_played += 1
		w.total_goals += int(hg) + int(ag)
		if hg > ag {
			w.home_wins += 1
		} else if ag > hg {
			w.away_wins += 1
		} else {
			w.draws += 1
		}
	}
	sum.match_injuries = w.match_injuries - before_match_inj

	// Phase 2b: Domestic FA Cup rounds (when career systems enabled)
	if w.career_enabled {
		if _, cup_ok := step_fa_cup_day(w, table); !cup_ok {return sum, false}
	}

	// Phase 3: Verify league table invariants
	if !verify_table_invariants(w.table[:], w.matches_played) {return sum, false}

	// Phase 4: Daily injury countdown, condition recovery & weekday training injuries (0062B7B0)
	rec_sum, rec_ok := day.step_daily_recovery(w.today, w.players[:], &w.injuries, &w.rng, table, w.precision)
	if !rec_ok {return sum, false}
	sum.training_injuries = rec_sum.training_injuries
	sum.injuries_expired = rec_sum.injuries_expired
	w.training_injuries += rec_sum.training_injuries

	// Phase 4b: Weekly club finances & AI transfers (when career systems enabled)
	if w.career_enabled {
		step_weekly_finances(w)
		if !step_ai_transfers(w, table, w.protected_team_idx) {return sum, false}
	}

	// Phase 5: Advance calendar date by 1 day (0054C5B0)
	w.today = date.add_days(w.today, 1)
	w.days_simulated += 1
	return sum, true
}

// Return a freshly sorted copy of the current league standings.
standings :: proc(w: ^Season_World, allocator := context.allocator) -> []Table_Row {
	out := make([]Table_Row, len(w.table), allocator)
	copy(out, w.table[:])
	sort_table(out)
	return out
}

// Helper to sort top scorers (goals DESC, appearances ASC, staff_id ASC).
top_scorers :: proc(w: ^Season_World, limit: int, allocator := context.allocator) -> []Player_Profile {
	all := make([]Player_Profile, len(w.profiles), context.temp_allocator)
	copy(all, w.profiles[:])
	slice.sort_by(all, proc(a, b: Player_Profile) -> bool {
		if a.goals != b.goals {return a.goals > b.goals}
		if a.appearances != b.appearances {return a.appearances < b.appearances}
		return a.staff_id < b.staff_id
	})
	n := min(limit, len(all))
	out := make([]Player_Profile, n, allocator)
	copy(out, all[:n])
	return out
}

// Transition cleanly to the next league season while preserving RNG continuity,
// rosters, and clean memory ownership.
start_next_season :: proc(w: ^Season_World, next_start: date.CM_Date, table: []i32 = nil) -> bool {
	if w.career_enabled && len(table) > 0 {
		if _, dev_ok := apply_offseason_development(w, next_start, table); !dev_ok {return false}
	}

	next_fixtures, ok := generate_double_round_robin(len(w.teams), next_start)
	if !ok {return false}
	delete(w.fixtures)
	w.fixtures = next_fixtures

	w.season_start = next_start
	w.today = next_start
	w.matches_played = 0
	w.total_goals = 0
	w.home_wins = 0
	w.draws = 0
	w.away_wins = 0
	w.match_injuries = 0
	w.training_injuries = 0
	w.yellow_cards = 0

	for &row, i in w.table {
		row.played = 0
		row.won = 0
		row.drawn = 0
		row.lost = 0
		row.goals_for = 0
		row.goals_against = 0
		row.points = 0
		row.home_won = 0
		row.away_won = 0
		row.position = i16(i + 1)
	}

	// Off-season rest: clear expired injuries, restore fitness & reset per-season stats
	clear(&w.injuries)
	for &p in w.players {
		p.condition = 9600
		p.jadedness = 0
		p.morale = 14
		p.injury_idx = -1
		p.last_update = next_start
	}
	for &pr in w.profiles {
		pr.appearances = 0
		pr.goals = 0
		pr.yellow_cards = 0
	}
	if w.career_enabled {
		// Season-end TV prize money + fresh FA Cup draw
		for &t in w.teams {
			t.balance += 3_000_000
			t.transfer_budget = max(t.transfer_budget, t.balance/2)
		}
		if !init_fa_cup(w, next_start) {return false}
	}
	return true
}
