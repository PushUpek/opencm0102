package main

import "core:fmt"
import "core:os"
import date "../../src/legacy/date"
import season "../../src/sim/season"

fail :: proc(msg: string, args: ..any) -> ! {
	fmt.eprintfln(msg, ..args)
	os.exit(1)
}

main :: proc() {
	start, ok := date.from_ymd(2001, 8, 18) // Saturday opening day
	if !ok {fail("from_ymd failed")}

	fixtures, gen_ok := season.generate_double_round_robin(20, start)
	if !gen_ok || len(fixtures) != 380 {
		fail("expected 380 fixtures, got %d", len(fixtures))
	}
	defer delete(fixtures)

	// Verify every ordered pair (home, away) with home != away occurs exactly once
	seen: [20][20]int
	round_seen: [38][20]int
	for f in fixtures {
		if f.home_idx == f.away_idx {fail("team plays itself")}
		seen[f.home_idx][f.away_idx] += 1
		round_seen[f.round-1][f.home_idx] += 1
		round_seen[f.round-1][f.away_idx] += 1
	}
	for i in 0..<20 {
		for j in 0..<20 {
			expected := i == j ? 0 : 1
			if seen[i][j] != expected {
				fail("pair (%d, %d) occurred %d times (expected %d)", i, j, seen[i][j], expected)
			}
		}
	}
	for r in 0..<38 {
		for t in 0..<20 {
			if round_seen[r][t] != 1 {
				fail("round %d team %d played %d times", r+1, t, round_seen[r][t])
			}
		}
	}

	// Simulate deterministic scores and verify table invariants + sorting
	rows := make([]season.Table_Row, 20)
	defer delete(rows)
	for &r, i in rows {
		r = season.Table_Row{team_idx = i, club_id = i32(1000 + i)}
	}
	for &f, idx in fixtures {
		hg := i16((idx*3 + f.home_idx) % 4)
		ag := i16((idx*5 + f.away_idx) % 3)
		if !season.record_result(rows, &f, hg, ag) {fail("record_result failed at %d", idx)}
	}
	if !season.verify_table_invariants(rows, 380) {
		fail("table invariants failed")
	}

	sorted := make([]season.Table_Row, 20)
	defer delete(sorted)
	copy(sorted, rows)
	season.sort_table(sorted)
	for i in 0..<19 {
		if !season.table_row_less(sorted[i], sorted[i+1]) {
			fail("table not strictly sorted at pos %d", i)
		}
	}
	for r, i in sorted {
		if int(r.played) != 38 || int(r.position) != i+1 {
			fail("bad played/pos at %d: %v", i, r)
		}
	}

	fmt.printfln("league_table=true teams=20 rounds=38 fixtures=380 invariants=true mismatches=0")
}
