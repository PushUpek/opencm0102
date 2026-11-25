package sim_season

import date "../../legacy/date"
import r "../random"

// Domestic Knockout Cup (FA Cup) for the 20 Premier Division clubs:
//   Round 1 (Preliminary): 8 teams -> 4 ties (4 winners + 12 byes = 16 teams)
//   Round 2 (Round of 16): 16 teams -> 8 ties
//   Round 3 (Quarter-Finals): 8 teams -> 4 ties
//   Round 4 (Semi-Finals): 4 teams -> 2 ties
//   Round 5 (Final): 2 teams -> 1 tie (winner crowned!)
// Draws after 90' go to extra time and penalty shootout on the CM 01/02 PRNG.

Cup_Tie :: struct {
	round:      int, // 1..5
	match_date: date.CM_Date,
	home_idx:   int,
	away_idx:   int,
	home_goals: i16,
	away_goals: i16,
	extra_time: bool,
	penalties:  bool,
	home_pen:   i16,
	away_pen:   i16,
	winner_idx: int,
	played:     bool,
}

Cup_State :: struct {
	name:            string,
	current_round:   int, // 1..5, 6 = completed
	round_dates:     [5]date.CM_Date,
	byes_for_r2:     [dynamic]int,
	ties:            [dynamic]Cup_Tie,
	winner_team_idx: int, // -1 until Final completed
}

cup_round_name :: proc "contextless" (round: int) -> string {
	switch round {
	case 1: return "Preliminary Round"
	case 2: return "Round of 16"
	case 3: return "Quarter-Final"
	case 4: return "Semi-Final"
	case 5: return "FA Cup Final"
	}
	return "FA Cup"
}

init_fa_cup :: proc(w: ^Season_World, season_start: date.CM_Date) -> bool {
	destroy_cup(&w.cup)
	w.cup.name = "FA Cup"
	w.cup.current_round = 1
	w.cup.winner_team_idx = -1
	// Spread 5 cup rounds across the season (+95, +130, +165, +200, +235 days from Aug 18)
	offsets := [5]i16{95, 130, 165, 200, 235}
	for i in 0..<5 {
		w.cup.round_dates[i] = date.add_days(season_start, offsets[i])
	}

	n := len(w.teams)
	if n < 8 {return false}
	order := make([]int, n, context.temp_allocator)
	for i in 0..<n {order[i] = i}

	// Deterministic Fisher-Yates shuffle using CM 01/02 PRNG (crt LCG fallback if no table yet)
	for i := n - 1; i > 0; i -= 1 {
		w.rng.crt = w.rng.crt*214013 + 2531011
		j := int((w.rng.crt >> 16) % u32(i + 1))
		order[i], order[j] = order[j], order[i]
	}

	if n < 16 {
		// 8..15 teams: start directly at Quarter-Finals (round 3) with 8 teams
		w.cup.current_round = 3
		for i in 0..<4 {
			append(&w.cup.ties, Cup_Tie{
				round      = 3,
				match_date = w.cup.round_dates[2],
				home_idx   = order[i*2],
				away_idx   = order[i*2+1],
				winner_idx = -1,
			})
		}
		return true
	}

	// Preliminary round: (n - 16) * 2 teams play -> (n - 16) winners + (32 - n) byes = 16 teams
	prelim_ties := min(n - 16, n / 2)
	prelim_teams := prelim_ties * 2
	for i in 0..<prelim_ties {
		append(&w.cup.ties, Cup_Tie{
			round      = 1,
			match_date = w.cup.round_dates[0],
			home_idx   = order[i*2],
			away_idx   = order[i*2+1],
			winner_idx = -1,
		})
	}
	for i in prelim_teams..<n {
		append(&w.cup.byes_for_r2, order[i])
	}
	return true
}

destroy_cup :: proc(c: ^Cup_State) {
	delete(c.byes_for_r2)
	delete(c.ties)
	c^ = {}
}

@(private)
resolve_cup_tie :: proc(w: ^Season_World, tie: ^Cup_Tie, table: []i32) -> bool {
	dummy := Fixture{
		round      = tie.round,
		match_date = tie.match_date,
		home_idx   = tie.home_idx,
		away_idx   = tie.away_idx,
	}
	hg, ag, ok := simulate_fixture(w, &dummy, table)
	if !ok {return false}

	// Extra time if level after 90'
	if hg == ag {
		tie.extra_time = true
		et_h, ok1 := r.bounded(&w.rng, table, 100, w.precision)
		et_a, ok2 := r.bounded(&w.rng, table, 100, w.precision)
		if !ok1 || !ok2 {return false}
		if et_h < 28 {hg += 1}
		if et_a < 24 {ag += 1}
	}

	// Penalty shootout if still level after extra time
	if hg == ag {
		tie.penalties = true
		hp, ap: i16
		for _ in 0..<5 {
			r1, ok1 := r.bounded(&w.rng, table, 100, w.precision)
			r2, ok2 := r.bounded(&w.rng, table, 100, w.precision)
			if !ok1 || !ok2 {return false}
			if r1 < 76 {hp += 1}
			if r2 < 76 {ap += 1}
		}
		// Sudden death
		for hp == ap {
			r1, ok1 := r.bounded(&w.rng, table, 100, w.precision)
			r2, ok2 := r.bounded(&w.rng, table, 100, w.precision)
			if !ok1 || !ok2 {return false}
			if r1 < 76 {hp += 1}
			if r2 < 76 {ap += 1}
		}
		tie.home_pen = hp
		tie.away_pen = ap
		tie.winner_idx = hp > ap ? tie.home_idx : tie.away_idx
	} else {
		tie.winner_idx = hg > ag ? tie.home_idx : tie.away_idx
	}

	tie.home_goals = hg
	tie.away_goals = ag
	tie.played = true
	if tie.round < 5 {
		credit_home_gate_receipts(w, tie.home_idx)
	}
	return true
}

// Advance FA Cup if today matches the scheduled date of the current round.
step_fa_cup_day :: proc(w: ^Season_World, table: []i32) -> (ties_played: int, ok: bool) {
	if w.cup.current_round < 1 || w.cup.current_round > 5 {return 0, true}
	r_idx := w.cup.current_round - 1
	if date.compare(w.today, w.cup.round_dates[r_idx]) != 0 {return 0, true}

	winners := make([dynamic]int, 0, 16, context.temp_allocator)
	for &tie in w.cup.ties {
		if tie.round != w.cup.current_round || tie.played {continue}
		if !resolve_cup_tie(w, &tie, table) {return ties_played, false}
		append(&winners, tie.winner_idx)
		ties_played += 1
	}

	if w.cup.current_round == 1 {
		for b in w.cup.byes_for_r2 {append(&winners, b)}
	}

	if w.cup.current_round == 5 {
		if len(winners) == 1 {
			w.cup.winner_team_idx = winners[0]
			append(&w.cup_winners, winners[0])
		}
		w.cup.current_round = 6
	} else {
		next_r := w.cup.current_round + 1
		next_date := w.cup.round_dates[next_r-1]
		for i := 0; i+1 < len(winners); i += 2 {
			append(&w.cup.ties, Cup_Tie{
				round      = next_r,
				match_date = next_date,
				home_idx   = winners[i],
				away_idx   = winners[i+1],
				winner_idx = -1,
			})
		}
		w.cup.current_round = next_r
	}
	return ties_played, true
}
