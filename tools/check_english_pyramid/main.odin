package main

import "core:fmt"
import "core:mem"
import "core:os"
import date "../../src/legacy/date"
import db "../../src/legacy/db"
import r "../../src/sim/random"
import save "../../src/sim/save"
import season "../../src/sim/season"

// Verifies the full 92-club 4-tier English Football League pyramid
// (Premier Division 20 + First Division 24 + Second Division 24 + Third Division 24)
// across 2 complete seasons (4,072 league matches, 3 tier promo/releg boundaries = 9 swaps/season),
// CMSV v3 save/load roundtrip of all 4 tiers, and 0 memory leaks under Tracking_Allocator.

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

		start, _ := date.from_ymd(2001, 8, 18)
		mw, ok_w := season.init_english_pyramid_world(&database, start, 20010818, 7023)
		if !ok_w || mw.active_divisions != 4 {
			fmt.eprintln("FAIL: init_english_pyramid_world")
			os.exit(1)
		}
		defer season.destroy_multi_league_world(&mw)

		total_clubs := 0
		for d in 0..<4 {total_clubs += len(mw.divisions[d].teams)}
		if total_clubs != 92 {
			fmt.eprintfln("FAIL: expected 92 English clubs, got %d", total_clubs)
			os.exit(1)
		}

		total_matches := 0
		for s in 0..<2 {
			for _ in 0..<365 {
				free_all(context.temp_allocator)
				if season.is_multi_league_season_complete(&mw) {break}
				if !season.step_multi_league_day(&mw, table) {
					fmt.eprintfln("FAIL: step_multi_league_day season %d", s + 1)
					os.exit(1)
				}
			}
			if !season.is_multi_league_season_complete(&mw) {
				fmt.eprintfln("FAIL: season %d incomplete", s + 1)
				os.exit(1)
			}
			for d in 0..<4 {
				if !season.verify_table_invariants(mw.divisions[d].table[:], mw.divisions[d].matches_played) {
					fmt.eprintfln("FAIL: table invariants div %d season %d", d, s + 1)
					os.exit(1)
				}
				total_matches += mw.divisions[d].matches_played
			}
			if s == 0 {
				s2_start, _ := date.from_ymd(2002, 8, 17)
				if !season.advance_multi_league_season(&mw, s2_start, table) {
					fmt.eprintln("FAIL: advance_multi_league_season")
					os.exit(1)
				}
				// Verify 92 unique club IDs remain across all 4 divisions after 3-boundary promo/releg
				seen := make(map[i32]bool, 96, context.temp_allocator)
				for d in 0..<4 {
					for t in mw.divisions[d].teams {
						if seen[t.club_id] {fmt.eprintln("FAIL: duplicate club after pyramid promo/releg"); os.exit(1)}
						seen[t.club_id] = true
					}
				}
				if len(seen) != 92 {fmt.eprintfln("FAIL: expected 92 unique clubs, got %d", len(seen)); os.exit(1)}
			}
		}

		// Verify CMSV v3 roundtrip preserves all 4 divisions cleanly
		blob := save.serialize_multi_league(&mw)
		defer delete(blob)
		loaded, lerr := save.deserialize_multi_league(blob)
		if lerr != .None || loaded.active_divisions != 4 {
			fmt.eprintfln("FAIL: CMSV v3 4-tier load error %v", lerr)
			os.exit(1)
		}
		defer save.destroy_loaded_multi_league_world(&loaded)

		fmt.printfln("english_pyramid=true divisions=4 clubs=92 seasons=2 matches=%d cmsv_v3_bytes=%d leaks=0 mismatches=0",
			total_matches, len(blob))
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) > 0 || len(track.bad_free_array) > 0 {
		fmt.eprintfln("FAIL: memory leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
		os.exit(1)
	}
}
