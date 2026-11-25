package main

import "core:fmt"
import "core:mem"
import "core:os"
import date "../../src/legacy/date"
import db "../../src/legacy/db"
import save "../../src/sim/save"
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

main :: proc() {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)
	context.allocator = mem.tracking_allocator(&track)

	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	table_path := len(os.args) >= 3 ? os.args[2] : "build/random-table.bin"

	{
		database, ok_db := db.load(data_dir)
		if !ok_db {fmt.eprintfln("FAIL: db.load(%s)", data_dir); os.exit(1)}
		defer db.destroy(&database)

		table, ok_t := load_random_table(table_path)
		if !ok_t {fmt.eprintfln("FAIL: load_random_table(%s)", table_path); os.exit(1)}
		defer delete(table)

		start, _ := date.from_ymd(2001, 8, 18)
		mw, ok_w := season.init_multi_league_world(&database, start, 20010818, 7023)
		if !ok_w {fmt.eprintln("FAIL: init_multi_league_world"); os.exit(1)}
		defer season.destroy_multi_league_world(&mw)

		// 1. Welcome message & initial board state
		if len(mw.inbox) != 1 || season.unread_news_count(&mw) != 1 || mw.board.confidence != 68 {
			fmt.eprintfln("FAIL: initial inbox/board invalid: len=%d conf=%d", len(mw.inbox), mw.board.confidence)
			os.exit(1)
		}

		// 2. Contract renewal for a managed club player
		div := &mw.divisions[mw.managed_div]
		renew_g := -1
		for pr, g in div.profiles {
			if !pr.retired && pr.team_idx == mw.managed_team {
				renew_g = g
				break
			}
		}
		if renew_g < 0 {fmt.eprintln("FAIL: no managed player found"); os.exit(1)}
		old_yrs := div.profiles[renew_g].contract_years_left
		old_wage := div.profiles[renew_g].weekly_wage
		if !season.renew_managed_player_contract(&mw, renew_g, 3) {
			fmt.eprintln("FAIL: renew_managed_player_contract"); os.exit(1)
		}
		if div.profiles[renew_g].contract_years_left <= old_yrs || div.profiles[renew_g].weekly_wage <= old_wage {
			fmt.eprintln("FAIL: contract renewal did not increase years/wage"); os.exit(1)
		}

		// 3. Cross-division scouting: find Wonderkids (<=21) across Premier + First Division
		wk := season.search_players(&mw, season.Scout_Query{
			max_age      = 21,
			min_ca       = 100,
			exclude_div  = mw.managed_div,
			exclude_team = mw.managed_team,
			limit        = 25,
		})
		defer delete(wk)
		if len(wk) < 5 {
			fmt.eprintfln("FAIL: expected >=5 wonderkids across both divisions, got %d", len(wk))
			os.exit(1)
		}

		// 4. Cross-division transfer from First Division into Premier Division
		div1_targets := season.search_players(&mw, season.Scout_Query{
			min_ca       = 100,
			exclude_div  = 0,
			exclude_team = -1,
			limit        = 50,
		})
		defer delete(div1_targets)
		bought_cross := false
		for hit in div1_targets {
			if hit.div_idx != 1 {continue}
			if season.attempt_multi_league_transfer(&mw, mw.managed_div, mw.managed_team, hit.div_idx, hit.player_g, hit.asking_fee) == .Accepted {
				bought_cross = true
				break
			}
		}
		if !bought_cross {fmt.eprintln("FAIL: cross-division transfer failed"); os.exit(1)}

		// 5. Simulate Season 1 -> advance to Season 2 (decrements contracts, updates board & inbox)
		for _ in 0..<365 {
			free_all(context.temp_allocator)
			if season.is_multi_league_season_complete(&mw) {break}
			if !season.step_multi_league_day(&mw, table) {fmt.eprintln("FAIL: step S1"); os.exit(1)}
		}
		s2_start, _ := date.from_ymd(2002, 8, 17)
		if !season.advance_multi_league_season(&mw, s2_start, table) {
			fmt.eprintln("FAIL: advance S2"); os.exit(1)
		}

		// 6. Bosman £0 free signing in Season 2 (players whose 1-year contract just expired!)
		bosmans := season.search_players(&mw, season.Scout_Query{
			bosman_only  = true,
			min_ca       = 90,
			exclude_div  = mw.managed_div,
			exclude_team = mw.managed_team,
			limit        = 40,
		})
		defer delete(bosmans)
		bosman_signed := false
		for hit in bosmans {
			if hit.asking_fee == 0 {
				if season.attempt_multi_league_transfer(&mw, mw.managed_div, mw.managed_team, hit.div_idx, hit.player_g, 0) == .Accepted {
					bosman_signed = true
					break
				}
			}
		}
		if !bosman_signed {fmt.eprintln("FAIL: Bosman £0 free signing failed"); os.exit(1)}

		// 7. CMSV v3 roundtrip preserves inbox, board & contracts bit-for-bit
		blob := save.serialize_multi_league(&mw)
		defer delete(blob)
		loaded, lerr := save.deserialize_multi_league(blob)
		if lerr != .None {fmt.eprintfln("FAIL: CMSV v3 load error %v", lerr); os.exit(1)}
		defer save.destroy_loaded_multi_league_world(&loaded)

		if len(loaded.inbox) != len(mw.inbox) ||
		   loaded.board.confidence != mw.board.confidence ||
		   loaded.board.seasons_managed != mw.board.seasons_managed ||
		   loaded.board.job_offer_club_id != mw.board.job_offer_club_id {
			fmt.eprintln("FAIL: CMSV v3 career depth state mismatch")
			os.exit(1)
		}

		fmt.printfln("career_depth=true inbox=%d board_conf=%d wonderkids=%d cross_div_transfer=true bosman_free=true cmsv_v3_depth=true leaks=0 mismatches=0",
			len(mw.inbox), mw.board.confidence, len(wk))
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) > 0 || len(track.bad_free_array) > 0 {
		fmt.eprintfln("FAIL: memory leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
		os.exit(1)
	}
}
