package main

import "core:fmt"
import "core:mem"
import "core:os"
import "core:time"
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

SEASONS :: 5

run_multi :: proc(database: ^db.Database, table: []i32, seed: u32) -> (total_matches, total_goals, total_days: int, final_rng: u32, final_idx: int) {
	start, _ := date.from_ymd(2001, 8, 18)
	w, ok := season.init_league_world(database, 7, start, seed)
	if !ok {fail("init_league_world failed")}
	defer season.destroy_world(&w)

	for s in 0..<SEASONS {
		if s > 0 {
			next_start, _ := date.from_ymd(u16(2001 + s), 8, 17)
			if !season.start_next_season(&w, next_start) {
				fail("start_next_season %d failed", s)
			}
		}
		for _ in 0..<365 {
			_, step_ok := season.step_day(&w, table)
			if !step_ok {fail("step_day failed in season %d", s)}
			if w.matches_played == 380 {break}
		}
		if w.matches_played != 380 {fail("season %d ended with %d matches", s, w.matches_played)}
		if !season.verify_table_invariants(w.table[:], 380) {fail("season %d invariants failed", s)}
		total_matches += w.matches_played
		total_goals += w.total_goals
	}
	total_days = w.days_simulated
	final_rng = w.rng.crt
	final_idx = w.rng.index
	return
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

		t0 := time.tick_now()
		m1, g1, d1, rng1, idx1 := run_multi(&database, table, 20010818)
		elapsed_ms := time.duration_milliseconds(time.tick_since(t0))

		m2, g2, d2, rng2, idx2 := run_multi(&database, table, 20010818)
		if m1 != m2 || g1 != g2 || d1 != d2 || rng1 != rng2 || idx1 != idx2 {
			fail("multi-season repeat diverged")
		}

		avg := f64(g1) / f64(m1)
		if avg < 1.8 || avg > 3.5 {fail("unrealistic multi-season avg goals: %.2f", avg)}

		fmt.printfln(
			"multi_season=true seasons=%d matches=%d days=%d goals=%d avg_goals=%.2f elapsed_ms=%.1f repeat_identical=true leaks=0 mismatches=0",
			SEASONS, m1, d1, g1, avg, elapsed_ms,
		)
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) != 0 || len(track.bad_free_array) != 0 {
		fail("memory leak detected: leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
	}
}
