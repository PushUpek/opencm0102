package main

import "core:fmt"
import "core:os"
import date "../../src/legacy/date"
import db "../../src/legacy/db"
import season "../../src/sim/season"

fail :: proc(msg: string, args: ..any) -> ! {
	fmt.eprintfln(msg, ..args)
	os.exit(1)
}

load_random_table :: proc(path: string) -> []i32 {
	bytes, err := os.read_entire_file(path, context.allocator)
	if err != nil || len(bytes) < 4 {fail("cannot read %s", path)}
	defer delete(bytes)
	table := make([]i32, len(bytes)/4)
	for i in 0..<len(table) {
		b := bytes[i*4 : i*4+4]
		table[i] = i32(u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24)
	}
	return table
}

run_season :: proc(database: ^db.Database, table: []i32, seed: u32) -> season.Season_World {
	start, ok := date.from_ymd(2001, 8, 18) // Opening day: Saturday 18 Aug 2001
	if !ok {fail("from_ymd failed")}

	w, init_ok := season.init_league_world(database, 7, start, seed) // comp 7 = English Premier Division
	if !init_ok {fail("init_league_world failed")}

	// Run until all 380 fixtures are played (max 365 days safety guard)
	for _ in 0..<365 {
		_, step_ok := season.step_day(&w, table)
		if !step_ok {fail("step_day failed on day %d", w.days_simulated)}
		if w.matches_played == len(w.fixtures) {break}
	}
	if w.matches_played != 380 {
		fail("expected 380 played matches, got %d", w.matches_played)
	}
	if !season.verify_table_invariants(w.table[:], 380) {
		fail("final season table invariants failed")
	}
	return w
}

main :: proc() {
	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	table_path := len(os.args) >= 3 ? os.args[2] : "build/random-table.bin"

	database, db_ok := db.load(data_dir)
	if !db_ok {fail("failed to load %s", data_dir)}
	defer db.destroy(&database)

	table := load_random_table(table_path)
	defer delete(table)

	// 1. Run full season twice with identical seed -> verify bit-exact determinism
	w1 := run_season(&database, table, 20010818)
	defer season.destroy_world(&w1)
	w2 := run_season(&database, table, 20010818)
	defer season.destroy_world(&w2)

	if w1.rng != w2.rng || w1.total_goals != w2.total_goals || w1.days_simulated != w2.days_simulated {
		fail("repeat season diverged: rng %v vs %v", w1.rng, w2.rng)
	}
	for i in 0..<len(w1.fixtures) {
		if w1.fixtures[i].home_goals != w2.fixtures[i].home_goals ||
		   w1.fixtures[i].away_goals != w2.fixtures[i].away_goals {
			fail("fixture %d diverged on repeat", i)
		}
	}

	// 2. Verify standings & print summary
	s := season.standings(&w1)
	defer delete(s)

	avg_goals := f64(w1.total_goals) / f64(w1.matches_played)
	if avg_goals < 1.5 || avg_goals > 4.0 {
		fail("unrealistic goals/match average: %.2f", avg_goals)
	}

	fmt.printfln("=== %s (2001/02) — %d days, %d matches ===", w1.competition_name, w1.days_simulated, w1.matches_played)
	for row in s {
		fmt.printfln(
			"%2d. %-24s P:%2d W:%2d D:%2d L:%2d GF:%2d GA:%2d GD:%+3d Pts:%2d",
			row.position, row.name, row.played, row.won, row.drawn, row.lost,
			row.goals_for, row.goals_against, season.goal_difference(row), row.points,
		)
	}
	fmt.printfln(
		"stage6_season=true teams=%d days=%d matches=%d goals=%d avg_goals=%.2f home_wins=%d draws=%d away_wins=%d match_injuries=%d training_injuries=%d yellows=%d repeat_identical=true mismatches=0",
		len(w1.teams), w1.days_simulated, w1.matches_played, w1.total_goals, avg_goals,
		w1.home_wins, w1.draws, w1.away_wins, w1.match_injuries, w1.training_injuries, w1.yellow_cards,
	)
}
