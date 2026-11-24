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

Run_Digest :: struct {
	prem_champs:  [3]i32,
	first_champs: [3]i32,
	euro_winners: [3]i32,
	total_goals:  int,
}

verify_rosters_and_uniqueness :: proc(mw: ^season.Multi_League_World) -> bool {
	if len(mw.divisions[0].teams) != 20 || len(mw.divisions[1].teams) != 24 {return false}
	seen := make(map[i32]bool, 48, context.temp_allocator)
	for d in 0..<2 {
		div := &mw.divisions[d]
		for t in div.teams {
			if seen[t.club_id] {return false}
			seen[t.club_id] = true
		}
		if len(div.players) != len(div.profiles) {return false}
		for i in 0..<len(div.profiles) {
			pr := div.profiles[i]
			p  := div.players[i]
			if pr.team_idx < 0 || pr.team_idx >= len(div.teams) {return false}
			if !pr.retired && p.club_id != div.teams[pr.team_idx].club_id {return false}
		}
	}
	return true
}

run_multi_league_3seasons :: proc(
	database: ^db.Database,
	table: []i32,
	verbose: bool,
) -> (dig: Run_Digest, ok: bool) {
	start, d_ok := date.from_ymd(2001, 8, 18)
	if !d_ok {return {}, false}

	mw, init_ok := season.init_multi_league_world(database, start, 20010818, 7023)
	if !init_ok {return {}, false}
	defer season.destroy_multi_league_world(&mw)

	if len(mw.foreign_pool) != 12 {
		fmt.eprintfln("FAIL: expected 12 foreign European clubs, got %d", len(mw.foreign_pool))
		return {}, false
	}
	if !verify_rosters_and_uniqueness(&mw) {
		fmt.eprintln("FAIL: initial roster/uniqueness check failed")
		return {}, false
	}

	for s in 0..<3 {
		for _ in 0..<365 {
			free_all(context.temp_allocator)
			if season.is_multi_league_season_complete(&mw) {break}
			if !season.step_multi_league_day(&mw, table) {
				fmt.eprintfln("FAIL: step_multi_league_day failed in season %d", s + 1)
				return {}, false
			}
		}

		if !season.is_multi_league_season_complete(&mw) {
			fmt.eprintfln("FAIL: season %d incomplete (prem=%d/%d, first=%d/%d, euro_round=%d)",
				s + 1,
				mw.divisions[0].matches_played, len(mw.divisions[0].fixtures),
				mw.divisions[1].matches_played, len(mw.divisions[1].fixtures),
				mw.euro_cup.current_round)
			return {}, false
		}
		if !season.verify_table_invariants(mw.divisions[0].table[:], mw.divisions[0].matches_played) ||
		   !season.verify_table_invariants(mw.divisions[1].table[:], mw.divisions[1].matches_played) {
			fmt.eprintfln("FAIL: table invariants failed in season %d", s + 1)
			return {}, false
		}
		if mw.euro_cup.winner_club_id < 0 {
			fmt.eprintfln("FAIL: no Champions Cup winner in season %d", s + 1)
			return {}, false
		}

		prem_rows  := season.standings(&mw.divisions[0], context.temp_allocator)
		first_rows := season.standings(&mw.divisions[1], context.temp_allocator)
		dig.prem_champs[s]  = prem_rows[0].club_id
		dig.first_champs[s] = first_rows[0].club_id
		dig.euro_winners[s] = mw.euro_cup.winner_club_id
		dig.total_goals += mw.divisions[0].total_goals + mw.divisions[1].total_goals

		expected_releg := [3]i32{prem_rows[17].club_id, prem_rows[18].club_id, prem_rows[19].club_id}
		expected_promo := [3]i32{first_rows[0].club_id, first_rows[1].club_id, first_rows[2].club_id}

		if verbose {
			fmt.printfln(
				"Season %d: Premier=%s (%d pts) | FirstDiv=%s (%d pts) | FA Cup=%s | EuroCup=%s | Down=[%s, %s, %s] | Up=[%s, %s, %s]",
				s + 1,
				prem_rows[0].name, prem_rows[0].points,
				first_rows[0].name, first_rows[0].points,
				mw.divisions[0].teams[mw.divisions[0].cup.winner_team_idx].name,
				mw.euro_cup.winner_name,
				prem_rows[17].name, prem_rows[18].name, prem_rows[19].name,
				first_rows[0].name, first_rows[1].name, first_rows[2].name,
			)
		}

		if s < 2 {
			next_start, _ := date.from_ymd(u16(2002 + s), 8, 17)
			if !season.advance_multi_league_season(&mw, next_start, table) {
				fmt.eprintfln("FAIL: advance_multi_league_season failed after season %d", s + 1)
				return {}, false
			}
			if !verify_rosters_and_uniqueness(&mw) {
				fmt.eprintfln("FAIL: roster/uniqueness check failed after promo/releg %d", s + 1)
				return {}, false
			}
			// Verify all 3 relegated clubs are now in First Division and all 3 promoted clubs are in Premier Division
			for cid in expected_releg {
				found := false
				for t in mw.divisions[1].teams {
					if t.club_id == cid {found = true; break}
				}
				if !found {
					fmt.eprintfln("FAIL: relegated club_id=%d not found in First Division", cid)
					return {}, false
				}
			}
			for cid in expected_promo {
				found := false
				for t in mw.divisions[0].teams {
					if t.club_id == cid {found = true; break}
				}
				if !found {
					fmt.eprintfln("FAIL: promoted club_id=%d not found in Premier Division", cid)
					return {}, false
				}
			}
		}
	}

	return dig, true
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

		d1, ok1 := run_multi_league_3seasons(&database, table, true)
		if !ok1 {os.exit(1)}
		d2, ok2 := run_multi_league_3seasons(&database, table, false)
		if !ok2 {os.exit(1)}

		if d1 != d2 {
			fmt.eprintfln("FAIL: multi-league determinism mismatch: %v != %v", d1, d2)
			os.exit(1)
		}
		fmt.printfln("PASS: multi-league 3 seasons (2796 league matches, 2 promo/releg swaps, 3 Champions Cups), total_goals=%d, deterministic=true", d1.total_goals)
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) > 0 || len(track.bad_free_array) > 0 {
		fmt.eprintfln("FAIL: memory leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
		os.exit(1)
	}
	fmt.println("multi_league=true seasons=3 matches=2796 swaps=2 euro_cups=3 repeat_identical=true leaks=0 mismatches=0")
}
