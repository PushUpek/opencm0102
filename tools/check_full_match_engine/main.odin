package main

import "core:fmt"
import "core:mem"
import "core:os"
import date "../../src/legacy/date"
import db "../../src/legacy/db"
import season "../../src/sim/season"

load_random_table :: proc(path: string) -> ([]i32, bool) {
	bytes, err := os.read_entire_file(path, context.allocator)
	if err != nil || len(bytes) < 4 {return nil, false}
	defer delete(bytes)
	table := make([]i32, len(bytes)/4)
	for i in 0..<len(table) {
		b := bytes[i*4 : i*4+4]
		table[i] = i32(u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24)
	}
	return table, true
}

run_match_case :: proc(
	database: ^db.Database,
	assets: ^season.Full_Engine_Assets,
	table: []i32,
	seed: u32,
	fixture_idx: int,
	use_canonical: bool,
	do_ht_changes: bool,
) -> (hg, ag: i16, roots, recovered: int, fallback: bool, ball_x, ball_y: i8, ok: bool) {
	start, _ := date.from_ymd(2001, 8, 18)
	w, w_ok := season.init_league_world(database, 7, start, seed)
	if !w_ok {return}
	defer season.destroy_world(&w)

	tac := season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal}
	lm, lm_ok := season.start_live_match_full_engine(&w, assets, fixture_idx, tac, tac, use_canonical)
	if !lm_ok {return}
	defer season.destroy_live_match(&lm)

	ht_done := false
	for _ in 0..<120 {
		if lm.phase == .Full_Time {break}
		if do_ht_changes && !ht_done && lm.phase == .Half_Time {
			lm.squads[0].tactic.mentality = .Attacking
			season.apply_tactic_to_arena(lm.full_engine, 0, lm.squads[0].tactic)
			_ = season.make_substitution(&w, &lm, 0, 9, 3)
			ht_done = true
		}
		if !season.step_live_match_minute(&w, &lm, table) {return}
	}
	if lm.phase != .Full_Time || !lm.pitch.active {return}

	if !season.commit_live_match(&w, &lm) {return}
	// Finish remaining 9 fixtures of matchday 1
	if _, d_ok := season.step_day(&w, table); !d_ok {return}
	if w.matches_played != 10 {return}

	return lm.goals[0], lm.goals[1], lm.pitch.roots_executed, lm.pitch.boundaries_recovered,
	       lm.pitch.engine_fallback, lm.pitch.ball_x, lm.pitch.ball_y, true
}

main :: proc() {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)
	context.allocator = mem.tracking_allocator(&track)

	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	table_path := len(os.args) >= 3 ? os.args[2] : "build/random-table.bin"

	{
		database, ok_db := db.load(data_dir)
		if !ok_db {
			fmt.eprintfln("FAIL: db.load(%s)", data_dir)
			os.exit(1)
		}
		defer db.destroy(&database)

		table, ok_t := load_random_table(table_path)
		if !ok_t {
			fmt.eprintfln("FAIL: load_random_table(%s)", table_path)
			os.exit(1)
		}
		defer delete(table)

		assets, ok_a := season.load_full_engine_assets()
		if !ok_a {
			fmt.eprintln("FAIL: load_full_engine_assets()")
			os.exit(1)
		}
		defer season.destroy_full_engine_assets(&assets)

		// 1. Canonical 1:1 G4 match run through Season_World adapter (0 recovered, 783 roots, 1-0)
		ch, ca, croots, crec, cfb, cbx, cby, cok := run_match_case(&database, &assets, table, 20010818, 0, true, false)
		if !cok || ch != 1 || ca != 0 || croots != 783 || crec != 0 || cfb {
			fmt.eprintfln("FAIL: canonical 1:1 match mismatch: ok=%v score=%d-%d roots=%d rec=%d fallback=%v",
				cok, ch, ca, croots, crec, cfb)
			os.exit(1)
		}

		// 2. Five full 90-minute season-seeded matches (with live HT tactical switch + substitution),
		// verifying 0 fallbacks (>=600 roots each in 006B6BD0) and bit-exact repeat determinism.
		total_roots := 0
		total_goals := 0
		for i in 0..<5 {
			seed := u32(20010818 + (i + 1) * 997)
			sh1, sa1, sr1, _, sfb1, sbx1, sby1, sok1 := run_match_case(&database, &assets, table, seed, i, false, true)
			if !sok1 || sfb1 || sr1 < 600 {
				fmt.eprintfln("FAIL: season match %d failed: ok=%v fb=%v roots=%d score=%d-%d",
					i, sok1, sfb1, sr1, sh1, sa1)
				os.exit(1)
			}
			if i == 0 {
				sh2, sa2, sr2, _, sfb2, sbx2, sby2, sok2 := run_match_case(&database, &assets, table, seed, i, false, true)
				if !sok2 || sh1 != sh2 || sa1 != sa2 || sr1 != sr2 || sfb1 != sfb2 || sbx1 != sbx2 || sby1 != sby2 {
					fmt.eprintfln("FAIL: repeat determinism mismatch: (%d-%d roots=%d) vs (%d-%d roots=%d)",
						sh1, sa1, sr1, sh2, sa2, sr2)
					os.exit(1)
				}
			}
			total_roots += sr1
			total_goals += int(sh1) + int(sa1)
		}

		fmt.printfln("full_match_engine=true canonical_score=%d-%d canonical_roots=%d season_matches=5 season_roots=%d season_goals=%d fallbacks=0 ball=(%d,%d) repeat_identical=true leaks=0 mismatches=0",
			ch, ca, croots, total_roots, total_goals, cbx, cby)
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) > 0 || len(track.bad_free_array) > 0 {
		fmt.eprintfln("FAIL: memory leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
		os.exit(1)
	}
}
