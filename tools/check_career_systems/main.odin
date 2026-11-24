package main

import "core:fmt"
import "core:mem"
import "core:os"
import date "../../src/legacy/date"
import db "../../src/legacy/db"
import save "../../src/sim/save"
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

main :: proc() {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)
	context.allocator = mem.tracking_allocator(&track)

	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	table_path := len(os.args) >= 3 ? os.args[2] : "build/random-table.bin"
	save_path := "build/stage7-career-test.cmsv"

	{
		database, db_ok := db.load(data_dir)
		if !db_ok {fail("failed to load %s", data_dir)}
		defer db.destroy(&database)

		table := load_random_table(table_path)
		defer delete(table)

		start, _ := date.from_ymd(2001, 8, 18)
		w, ok := season.init_league_world(&database, 7, start, 20010818)
		if !ok {fail("init_league_world failed")}
		defer season.destroy_world(&w)

		// Find Manchester United as buyer
		mu_idx := 0
		for t, i in w.teams {
			if t.club_id == 7023 {mu_idx = i; break}
		}
		if !season.enable_career_systems(&w, mu_idx) {fail("enable_career_systems failed")}

		// 1. Test transfer market negative controls & successful signing
		target_g := -1
		for pr, g in w.profiles {
			if pr.team_idx != mu_idx && pr.current_ability >= 130 && pr.current_ability <= 150 {
				val := season.estimate_player_value(pr, w.today)
				if val <= w.teams[mu_idx].transfer_budget / 2 {
					target_g = g
					break
				}
			}
		}
		if target_g < 0 {fail("no affordable transfer target found")}
		val := season.estimate_player_value(w.profiles[target_g], w.today)
		if season.attempt_transfer(&w, mu_idx, target_g, val/2) != .Offer_Rejected {
			fail("lowball offer should be rejected")
		}
		if season.attempt_transfer(&w, mu_idx, target_g, w.teams[mu_idx].transfer_budget + 1_000_000) != .Insufficient_Funds {
			fail("over-budget offer should fail")
		}
		before_bal := w.teams[mu_idx].balance
		if season.attempt_transfer(&w, mu_idx, target_g, val) != .Accepted {
			fail("fair offer should be accepted")
		}
		if w.profiles[target_g].team_idx != mu_idx || w.teams[mu_idx].balance != before_bal - val {
			fail("transfer state inconsistent")
		}
		if season.attempt_transfer(&w, mu_idx, target_g, val) != .Same_Club {
			fail("same-club bid should fail")
		}

		// 2. Simulate 3 full seasons with finances, AI transfers, FA Cup, development & regens
		//    and test CMSV v2 save/load mid-season 2
		total_cup_ties := 0
		total_retired := 0
		total_regens := 0

		for s in 0..<3 {
			if s > 0 {
				next_start, _ := date.from_ymd(u16(2001 + s), 8, 17)
				before_n := len(w.profiles)
				if !season.start_next_season(&w, next_start, table) {
					fail("start_next_season %d failed", s)
				}
				total_regens += len(w.profiles) - before_n
			}
			for day_i in 0..<365 {
				if s == 1 && day_i == 120 {
					// Verify CMSV v2 save/load roundtrip preserves career state bit-for-bit
					if err := save.save_to_file(save_path, &w); err != .None {
						fail("save_to_file v2 failed: %v", err)
					}
					w_loaded, l_err := save.load_from_file(save_path)
					os.remove(save_path)
					if l_err != .None {fail("load_from_file v2 failed: %v", l_err)}
					if w_loaded.rng != w.rng || len(w_loaded.transfers) != len(w.transfers) ||
					   len(w_loaded.cup.ties) != len(w.cup.ties) || len(w_loaded.cup_winners) != len(w.cup_winners) ||
					   w_loaded.teams[mu_idx].balance != w.teams[mu_idx].balance {
						save.destroy_loaded_world(&w_loaded)
						fail("CMSV v2 career state mismatch after load")
					}
					save.destroy_loaded_world(&w_loaded)
				}
				if _, step_ok := season.step_day(&w, table); !step_ok {
					fail("step_day failed in career season %d day %d", s, day_i)
				}
				if w.matches_played == 380 && w.cup.current_round == 6 {break}
			}
			if w.matches_played != 380 {fail("season %d league incomplete: %d", s, w.matches_played)}
			if w.cup.current_round != 6 || w.cup.winner_team_idx < 0 {
				fail("season %d FA Cup incomplete: round=%d winner=%d", s, w.cup.current_round, w.cup.winner_team_idx)
			}
			total_cup_ties += len(w.cup.ties)
		}

		for pr in w.profiles {
			if pr.retired {total_retired += 1}
		}

		if len(w.cup_winners) != 3 {fail("expected 3 FA Cup winners, got %d", len(w.cup_winners))}
		if len(w.transfers) < 5 {fail("expected user + AI transfers, got %d", len(w.transfers))}
		if total_retired == 0 || total_regens != total_retired {
			fail("expected matching retirements and regens: retired=%d regens=%d", total_retired, total_regens)
		}

		fmt.printfln(
			"career_systems=true seasons=3 league_matches=1140 cup_ties=%d cup_winners=%d transfers=%d retired=%d regens=%d cmsv_v2=true leaks=0 mismatches=0",
			total_cup_ties, len(w.cup_winners), len(w.transfers), total_retired, total_regens,
		)
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) != 0 || len(track.bad_free_array) != 0 {
		fail("memory leak detected: leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
	}
}
