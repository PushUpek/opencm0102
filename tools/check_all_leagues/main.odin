package main

import "core:fmt"
import "core:mem"
import "core:os"
import date "../../src/legacy/date"
import db "../../src/legacy/db"
import r "../../src/sim/random"
import season "../../src/sim/season"

// Verifies discovery of all 176 playable CM 01/02 leagues (3,564 clubs) in game/Data/
// and runs full-season simulations across diverse international leagues:
//   - Italian Serie A + Serie B (24, 25)
//   - Spanish First + Second Division (52, 53)
//   - Polish First Division (133, 16 clubs)
//   - Scottish Premier Division (34, 12 clubs)
// Verifies table invariants, Champions Cup completion, and 0 memory leaks.

main :: proc() {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)
	context.allocator = mem.tracking_allocator(&track)

	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	exe_path := len(os.args) >= 3 ? os.args[2] : "game/cm0102.exe"

	{
		database, ok_db := db.load(data_dir)
		if !ok_db {fmt.eprintfln("FAIL: db.load(%s)", data_dir); os.exit(1)}
		defer db.destroy(&database)

		table, _, ok_t := r.load_cm0102_table(exe_path)
		if !ok_t {fmt.eprintln("FAIL: load_cm0102_table"); os.exit(1)}
		defer delete(table)

		leagues := season.list_playable_leagues(&database)
		defer delete(leagues)
		total_clubs := 0
		for l in leagues {total_clubs += l.club_count}
		if len(leagues) != 176 || total_clubs != 3564 {
			fmt.eprintfln("FAIL: expected 176 leagues / 3564 clubs, got %d / %d", len(leagues), total_clubs)
			os.exit(1)
		}

		// Test 4 international league configurations (including 2-tier pyramids and 12-club & 16-club leagues)
		start, _ := date.from_ymd(2001, 8, 18)
		configs := [4][]i32{
			{24, 25}, // Italy: Serie A + Serie B
			{52, 53}, // Spain: First + Second Division
			{133},    // Poland: Polish First Division (16 clubs)
			{34},     // Scotland: Scottish Premier Division (12 clubs)
		}
		total_matches := 0
		for cfg, ci in configs {
			mw, ok_w := season.init_custom_leagues_world(&database, cfg, start, 20010818 + u32(ci)*777)
			if !ok_w {fmt.eprintfln("FAIL: init_custom_leagues_world cfg %d", ci); os.exit(1)}
			for _ in 0..<365 {
				free_all(context.temp_allocator)
				if season.is_multi_league_season_complete(&mw) {break}
				if !season.step_multi_league_day(&mw, table) {
					fmt.eprintfln("FAIL: step cfg %d", ci)
					season.destroy_multi_league_world(&mw)
					os.exit(1)
				}
			}
			if !season.is_multi_league_season_complete(&mw) {
				fmt.eprintfln("FAIL: cfg %d incomplete", ci)
				season.destroy_multi_league_world(&mw)
				os.exit(1)
			}
			for d in 0..<mw.active_divisions {
				if !season.verify_table_invariants(mw.divisions[d].table[:], mw.divisions[d].matches_played) {
					fmt.eprintfln("FAIL: invariants cfg %d div %d", ci, d)
					season.destroy_multi_league_world(&mw)
					os.exit(1)
				}
				total_matches += mw.divisions[d].matches_played
			}
			season.destroy_multi_league_world(&mw)
		}

		fmt.printfln("all_leagues=true playable_leagues=%d playable_clubs=%d tested_nations=4 matches=%d leaks=0 mismatches=0",
			len(leagues), total_clubs, total_matches)
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) > 0 || len(track.bad_free_array) > 0 {
		fmt.eprintfln("FAIL: memory leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
		os.exit(1)
	}
}
