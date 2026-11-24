package sim_season

import "core:slice"
import date "../../legacy/date"

Table_Row :: struct {
	team_idx:      int,
	club_id:       i32,
	name:          string,
	played:        i16,
	won:           i16,
	drawn:         i16,
	lost:          i16,
	goals_for:     i16,
	goals_against: i16,
	points:        i16,
	home_won:      i16,
	away_won:      i16,
	position:      i16,
}

Fixture :: struct {
	round:      int,
	match_date: date.CM_Date,
	home_idx:   int,
	away_idx:   int,
	home_goals: i16,
	away_goals: i16,
	played:     bool,
}

goal_difference :: proc "contextless" (r: Table_Row) -> i32 {
	return i32(r.goals_for) - i32(r.goals_against)
}

// Premier Division tie-breaking: points DESC, GD DESC, GF DESC, club_id ASC.
table_row_less :: proc(a, b: Table_Row) -> bool {
	if a.points != b.points {return a.points > b.points}
	gda, gdb := goal_difference(a), goal_difference(b)
	if gda != gdb {return gda > gdb}
	if a.goals_for != b.goals_for {return a.goals_for > b.goals_for}
	return a.club_id < b.club_id
}

sort_table :: proc(rows: []Table_Row) {
	slice.sort_by(rows, table_row_less)
	for &r, i in rows {
		r.position = i16(i + 1)
	}
}

record_result :: proc(rows_by_team: []Table_Row, f: ^Fixture, home_goals, away_goals: i16) -> bool {
	if f.played {return false}
	if f.home_idx < 0 || f.home_idx >= len(rows_by_team) {return false}
	if f.away_idx < 0 || f.away_idx >= len(rows_by_team) {return false}
	if home_goals < 0 || away_goals < 0 {return false}

	f.home_goals = home_goals
	f.away_goals = away_goals
	f.played = true

	h := &rows_by_team[f.home_idx]
	a := &rows_by_team[f.away_idx]
	h.played += 1
	a.played += 1
	h.goals_for += home_goals
	h.goals_against += away_goals
	a.goals_for += away_goals
	a.goals_against += home_goals

	if home_goals > away_goals {
		h.won += 1
		h.home_won += 1
		h.points += 3
		a.lost += 1
	} else if away_goals > home_goals {
		a.won += 1
		a.away_won += 1
		a.points += 3
		h.lost += 1
	} else {
		h.drawn += 1
		a.drawn += 1
		h.points += 1
		a.points += 1
	}
	return true
}

// Generate a complete double round-robin schedule (Berger circle method) for an even team count.
// For 20 teams: 38 rounds x 10 fixtures = 380 fixtures across ~266 days (Aug 18 -> May 11).
generate_double_round_robin :: proc(
	n_teams: int,
	season_start: date.CM_Date,
	allocator := context.allocator,
) -> (fixtures: []Fixture, ok: bool) {
	if n_teams < 2 || n_teams%2 != 0 {return nil, false}
	half_rounds := n_teams - 1
	total_rounds := half_rounds * 2
	per_round := n_teams / 2
	fixtures = make([]Fixture, total_rounds*per_round, allocator)

	ring := make([]int, n_teams, context.temp_allocator)
	for i in 0..<n_teams {ring[i] = i}

	cur_date := season_start
	out_idx := 0

	// First half (rounds 0 .. half_rounds-1)
	for r in 0..<half_rounds {
		for m in 0..<per_round {
			t1 := ring[m]
			t2 := ring[n_teams-1-m]
			home, away := t1, t2
			// Alternate home/away for balanced schedule
			if (r+m)%2 == 1 {
				home, away = t2, t1
			}
			fixtures[out_idx] = Fixture{
				round      = r + 1,
				match_date = cur_date,
				home_idx   = home,
				away_idx   = away,
			}
			out_idx += 1
		}
		// Rotate ring[1..n_teams-1] clockwise by 1
		last := ring[n_teams-1]
		for i := n_teams - 1; i > 1; i -= 1 {
			ring[i] = ring[i-1]
		}
		ring[1] = last
		// Standard 7-day cadence with midweek rounds (more frequent for 24-team divisions)
		step: i16 = n_teams > 20 ? ((r%2 == 1) ? 4 : 7) : ((r%5 == 4) ? 4 : 7)
		cur_date = date.add_days(cur_date, step)
	}

	// Second half (reverse home/away)
	for r in 0..<half_rounds {
		for m in 0..<per_round {
			first := fixtures[r*per_round+m]
			fixtures[out_idx] = Fixture{
				round      = half_rounds + r + 1,
				match_date = cur_date,
				home_idx   = first.away_idx,
				away_idx   = first.home_idx,
			}
			out_idx += 1
		}
		step: i16 = n_teams > 20 ? ((r%2 == 1) ? 4 : 7) : ((r%5 == 4) ? 4 : 7)
		cur_date = date.add_days(cur_date, step)
	}

	return fixtures, true
}

verify_table_invariants :: proc(rows: []Table_Row, matches_played: int) -> bool {
	sum_played, sum_won, sum_drawn, sum_lost, sum_gf, sum_ga, sum_pts: int
	for r in rows {
		if int(r.won)+int(r.drawn)+int(r.lost) != int(r.played) {return false}
		if int(r.won)*3+int(r.drawn) != int(r.points) {return false}
		sum_played += int(r.played)
		sum_won += int(r.won)
		sum_drawn += int(r.drawn)
		sum_lost += int(r.lost)
		sum_gf += int(r.goals_for)
		sum_ga += int(r.goals_against)
		sum_pts += int(r.points)
	}
	if sum_played != 2*matches_played {return false}
	if sum_won != sum_lost {return false}
	if sum_drawn%2 != 0 {return false}
	if sum_gf != sum_ga {return false}
	if sum_pts != 3*sum_won+sum_drawn {return false}
	return true
}
