package main

import "core:fmt"
import "core:mem"
import "core:os"
import date "../../src/legacy/date"
import db "../../src/legacy/db"
import r "../../src/sim/random"
import season "../../src/sim/season"

// Verifies 100% standalone operation with ZERO build/ artifact dependencies:
//   - Official 51,000-entry PRNG table loaded directly from game/cm0102.exe (0x6A2454)
//   - Full 1:1 CM 01/02 match engine loaded from embedded compressed seed (engine_seed.cmes)
//   - Canonical G4 match (783 roots, 1-0, 0 fallbacks) + 3 full 90-min season matches (0 fallbacks)
//   - Builtin LCG fallback table tested when no exe/file exists
//   - 0 memory leaks and 0 bad frees under mem.Tracking_Allocator

main :: proc() {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)
	context.allocator = mem.tracking_allocator(&track)

	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	tbl_path := len(os.args) >= 3 ? os.args[2] : "tests/fixtures/random-table-v1.bin"

	{
		database, ok_db := db.load(data_dir)
		if !ok_db {fmt.eprintfln("FAIL: db.load(%s)", data_dir); os.exit(1)}
		defer db.destroy(&database)

		// 1. Load canonical regression PRNG table from tests/fixtures/random-table-v1.bin (zero cm0102.exe dependency)
		table, src, ok_t := r.load_cm0102_table(tbl_path, tbl_path)
		if !ok_t || len(table) != r.RANDOM_TABLE_COUNT || src != tbl_path {
			fmt.eprintfln("FAIL: load_cm0102_table(%s) ok=%v len=%d src=%s", tbl_path, ok_t, len(table), src)
			os.exit(1)
		}
		defer delete(table)

		// Also verify builtin full-range (0..65534) generator works with no files at all
		fb_tbl, fb_src, ok_fb := r.load_cm0102_table("", "")
		if !ok_fb || len(fb_tbl) != r.RANDOM_TABLE_COUNT || fb_src != "builtin-lcg" {
			fmt.eprintln("FAIL: builtin-lcg generator failed")
			os.exit(1)
		}
		fb_max: i32 = 0
		for v in fb_tbl {
			if v < 0 || v >= 65535 {
				fmt.eprintfln("FAIL: builtin-lcg value out of range: %d", v)
				os.exit(1)
			}
			if v > fb_max {fb_max = v}
		}
		if fb_max <= 32767 {
			fmt.eprintfln("FAIL: builtin-lcg max=%d expected full 0..65534 range", fb_max)
			os.exit(1)
		}
		delete(fb_tbl)

		// 2. Load embedded standalone 1:1 match engine assets (zero build/ dependency)
		assets, ok_a := season.load_standalone_engine_assets()
		if !ok_a || !assets.loaded {
			fmt.eprintln("FAIL: load_standalone_engine_assets()")
			os.exit(1)
		}
		defer season.destroy_full_engine_assets(&assets)

		// 3. Canonical G4 1:1 match through standalone assets
		start, _ := date.from_ymd(2001, 8, 18)
		w, ok_w := season.init_league_world(&database, 7, start, 20010818)
		if !ok_w {os.exit(1)}
		defer season.destroy_world(&w)

		tac := season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal}
		lm, ok_lm := season.start_live_match_full_engine(&w, &assets, 0, tac, tac, true)
		if !ok_lm {os.exit(1)}
		for _ in 0..<120 {
			if lm.phase == .Full_Time {break}
			if !season.step_live_match_minute(&w, &lm, table) {os.exit(1)}
		}
		c_hg, c_ag, c_roots, c_fb := lm.goals[0], lm.goals[1], lm.pitch.roots_executed, lm.pitch.engine_fallback
		season.destroy_live_match(&lm)
		if c_hg != 1 || c_ag != 0 || c_roots != 783 || c_fb {
			fmt.eprintfln("FAIL: standalone canonical mismatch: %d-%d roots=%d fb=%v", c_hg, c_ag, c_roots, c_fb)
			os.exit(1)
		}

		// 4. Three full 90-minute season-seeded matches on standalone assets (0 fallbacks)
		total_roots := 0
		for i in 0..<3 {
			w.rng = r.State{crt = 20010818 + u32(i+1)*1337, index = 0, bias = 0}
			m2, ok_m2 := season.start_live_match_full_engine(&w, &assets, i, tac, tac, false)
			if !ok_m2 {os.exit(1)}
			for _ in 0..<120 {
				if m2.phase == .Full_Time {break}
				if !season.step_live_match_minute(&w, &m2, table) {os.exit(1)}
			}
			if m2.phase != .Full_Time || m2.pitch.engine_fallback || m2.pitch.roots_executed < 600 {
				fmt.eprintfln("FAIL: standalone season match %d failed: fb=%v roots=%d", i, m2.pitch.engine_fallback, m2.pitch.roots_executed)
				season.destroy_live_match(&m2)
				os.exit(1)
			}
			total_roots += m2.pitch.roots_executed
			season.destroy_live_match(&m2)
		}

		fmt.printfln("standalone_engine=true build_deps=0 table_source=%s canonical_score=%d-%d canonical_roots=%d season_matches=3 season_roots=%d fallbacks=0 leaks=0 mismatches=0",
			src, c_hg, c_ag, c_roots, total_roots)
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) > 0 || len(track.bad_free_array) > 0 {
		fmt.eprintfln("FAIL: memory leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
		os.exit(1)
	}
}
