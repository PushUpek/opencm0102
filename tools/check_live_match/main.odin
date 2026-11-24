package main

import "core:fmt"
import "core:mem"
import "core:os"
import date "../../src/legacy/date"
import db "../../src/legacy/db"
import season "../../src/sim/season"

fail :: proc(msg: string, args: ..any) -> ! {
	fmt.eprintfln(msg, ..args)
	os.exit(1)
}

load_random_table :: proc(path: string, allocator := context.allocator) -> []i32 {
	bytes, err := os.read_entire_file(path, context.temp_allocator)
	if err != nil || len(bytes) < 4 {fail("cannot read %s", path)}
	table := make([]i32, len(bytes)/4, allocator)
	for i in 0..<len(table) {
		b := bytes[i*4 : i*4+4]
		table[i] = i32(u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24)
	}
	return table
}

run_match_once :: proc(database: ^db.Database, table: []i32, seed: u32) -> (hg, ag: i16, events: int, rng_crt: u32, rng_idx: int) {
	start, _ := date.from_ymd(2001, 8, 18)
	w, ok := season.init_league_world(database, 7, start, seed)
	if !ok {fail("init_league_world failed")}
	defer season.destroy_world(&w)

	f_idx, found := season.find_team_fixture_today(&w, 0)
	if !found {fail("no fixture on opening day for team 0")}

	home_tac := season.Team_Tactic{formation = .F_442, mentality = .Attacking, tackling = .Normal}
	away_tac := season.Team_Tactic{formation = .F_451, mentality = .Defensive, tackling = .Hard}
	lm, lm_ok := season.start_live_match(&w, f_idx, home_tac, away_tac)
	if !lm_ok {fail("start_live_match failed")}
	defer season.destroy_live_match(&lm)

	// Kick off + First Half
	for lm.phase != .Half_Time {
		if !season.step_live_match_minute(&w, &lm, table) {fail("step_live_match_minute 1H failed")}
	}
	if lm.minute != 45 {fail("expected minute 45 at HT, got %d", lm.minute)}

	// Half-time tactical switch + 2 substitutions
	lm.squads[0].tactic.mentality = .Normal
	if !season.make_substitution(&w, &lm, 0, 9, 3) {fail("sub 1 failed")}
	if !season.make_substitution(&w, &lm, 1, 8, 2) {fail("sub 2 failed")}
	if lm.squads[0].subs_made != 1 || lm.squads[1].subs_made != 1 {fail("subs_made mismatch")}

	// Resume + Second Half to Full Time
	for lm.phase != .Full_Time {
		if !season.step_live_match_minute(&w, &lm, table) {fail("step_live_match_minute 2H failed")}
	}
	if lm.minute != 90 {fail("expected minute 90 at FT, got %d", lm.minute)}

	// Commit live match, then finish remaining 9 matches of the day via step_day
	if !season.commit_live_match(&w, &lm) {fail("commit_live_match failed")}
	sum, d_ok := season.step_day(&w, table)
	if !d_ok {fail("step_day after live match failed")}
	if sum.matches_played != 9 || w.matches_played != 10 {
		fail("expected 9 remaining + 1 live = 10 matches, got %d + 1 = %d", sum.matches_played, w.matches_played)
	}
	if !season.verify_table_invariants(w.table[:], 10) {fail("table invariants failed after live matchday")}

	return lm.goals[0], lm.goals[1], len(lm.events), w.rng.crt, w.rng.index
}

main :: proc() {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)
	context.allocator = mem.tracking_allocator(&track)

	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	table_path := len(os.args) >= 3 ? os.args[2] : "build/random-table.bin"

	{
		database, db_ok := db.load(data_dir)
		if !db_ok {fail("failed to load %s", data_dir)}
		defer db.destroy(&database)

		table := load_random_table(table_path)
		defer delete(table)

		hg1, ag1, ev1, crt1, idx1 := run_match_once(&database, table, 20010818)
		hg2, ag2, ev2, crt2, idx2 := run_match_once(&database, table, 20010818)
		if hg1 != hg2 || ag1 != ag2 || ev1 != ev2 || crt1 != crt2 || idx1 != idx2 {
			fail("live match repeat diverged")
		}

		fmt.printfln(
			"live_match=true score=%d-%d events=%d subs_tested=2 repeat_identical=true leaks=0 mismatches=0",
			hg1, ag1, ev1,
		)
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) != 0 || len(track.bad_free_array) != 0 {
		fail("memory leak detected: leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
	}
}
