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

Digest :: struct {
	prem_champ_s2:  i32,
	first_champ_s2: i32,
	euro_win_s2:    i32,
	prem_champ_s3:  i32,
	first_champ_s3: i32,
	euro_win_s3:    i32,
	total_goals_s3: int,
	history_len:    int,
	managed_div:    int,
	managed_team:   int,
}

finish_season :: proc(mw: ^season.Multi_League_World, table: []i32) -> bool {
	for _ in 0..<365 {
		free_all(context.temp_allocator)
		if season.is_multi_league_season_complete(mw) {return true}
		if !season.step_multi_league_day(mw, table) {return false}
	}
	return season.is_multi_league_season_complete(mw)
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

		// 1. Reference uninterrupted 3-season run
		ref, ok_r := season.init_multi_league_world(&database, start, 20010818, 7023)
		if !ok_r {os.exit(1)}
		defer season.destroy_multi_league_world(&ref)

		if !finish_season(&ref, table) {os.exit(1)}
		s2_start, _ := date.from_ymd(2002, 8, 17)
		if !season.advance_multi_league_season(&ref, s2_start, table) {os.exit(1)}
		if !finish_season(&ref, table) {os.exit(1)}
		p2 := season.standings(&ref.divisions[0], context.temp_allocator)
		f2 := season.standings(&ref.divisions[1], context.temp_allocator)
		ref_d := Digest{
			prem_champ_s2  = p2[0].club_id,
			first_champ_s2 = f2[0].club_id,
			euro_win_s2    = ref.euro_cup.winner_club_id,
		}
		s3_start, _ := date.from_ymd(2003, 8, 16)
		if !season.advance_multi_league_season(&ref, s3_start, table) {os.exit(1)}
		if !finish_season(&ref, table) {os.exit(1)}
		p3 := season.standings(&ref.divisions[0], context.temp_allocator)
		f3 := season.standings(&ref.divisions[1], context.temp_allocator)
		ref_d.prem_champ_s3  = p3[0].club_id
		ref_d.first_champ_s3 = f3[0].club_id
		ref_d.euro_win_s3    = ref.euro_cup.winner_club_id
		ref_d.total_goals_s3 = ref.divisions[0].total_goals + ref.divisions[1].total_goals
		ref_d.history_len    = len(ref.history)
		ref_d.managed_div    = ref.managed_div
		ref_d.managed_team   = ref.managed_team

		// 2. Run through Season 1 + promo/releg + 120 days of Season 2 -> CMSV v3 save -> load -> finish S2 + S3
		cur, ok_c := season.init_multi_league_world(&database, start, 20010818, 7023)
		if !ok_c {os.exit(1)}
		if !finish_season(&cur, table) {season.destroy_multi_league_world(&cur); os.exit(1)}
		if !season.advance_multi_league_season(&cur, s2_start, table) {season.destroy_multi_league_world(&cur); os.exit(1)}
		for _ in 0..<120 {
			free_all(context.temp_allocator)
			if !season.step_multi_league_day(&cur, table) {season.destroy_multi_league_world(&cur); os.exit(1)}
		}

		// Populate CEX5 fields to verify full roundtrip & zero leaks
		cur.career_extras.has_extras = true
		cur.career_extras.has_cex5 = true
		append(&cur.career_extras.player_meta, season.Saved_Player_Meta{
			staff_id = 42, nickname = season.set_fstr64("El Mago"), asking_price = 5_500_000,
			squad_status = 1, transfer_listed = true, loan_listed = false, listed_by_req = true,
		})
		cur.career_extras.tactic_men_behind = true
		cur.career_extras.tactic_roles = {2, 5, 7, 8, 9}
		cur.career_extras.tactic_player_inst[3][4] = 2
		cur.career_extras.bg_div_flags[1] = true
		cur.career_extras.div_nation_idx[0] = 12
		cur.career_extras.div_tier_idx[1] = 2
		cur.career_extras.intl_window_key = 200107
		append(&cur.career_extras.loans_out, season.Saved_Loan_Entry{
			staff_id = 77, to_club = season.set_fstr64("Celtic"), end_date = s2_start, active = true,
		})
		append(&cur.career_extras.intl_duty, season.Saved_Intl_Duty_Entry{
			staff_id = 88, nation_name = season.set_fstr64("Argentina"),
			event_name = season.set_fstr64("Copa America"), return_date = s2_start, active = true,
		})

		blob := save.serialize_multi_league(&cur)
		defer delete(blob)
		season.destroy_multi_league_world(&cur)

		// Negative controls (bad magic, unsupported version, checksum corruption)
		bad_magic := make([]u8, len(blob), context.temp_allocator)
		copy(bad_magic, blob)
		bad_magic[0] = 'X'
		if _, e := save.deserialize_multi_league(bad_magic); e != .Invalid_Header {
			fmt.eprintfln("FAIL: expected Invalid_Header, got %v", e); os.exit(1)
		}

		bad_ver := make([]u8, len(blob), context.temp_allocator)
		copy(bad_ver, blob)
		bad_ver[4] = 99
		if _, e := save.deserialize_multi_league(bad_ver); e != .Unsupported_Version {
			fmt.eprintfln("FAIL: expected Unsupported_Version, got %v", e); os.exit(1)
		}

		bad_sum := make([]u8, len(blob), context.temp_allocator)
		copy(bad_sum, blob)
		bad_sum[len(bad_sum)-1] ~= 0xFF
		if _, e := save.deserialize_multi_league(bad_sum); e != .Checksum_Mismatch {
			fmt.eprintfln("FAIL: expected Checksum_Mismatch, got %v", e); os.exit(1)
		}

		loaded, lerr := save.deserialize_multi_league(blob)
		if lerr != .None {
			fmt.eprintfln("FAIL: deserialize_multi_league error: %v", lerr); os.exit(1)
		}
		defer save.destroy_loaded_multi_league_world(&loaded)

		// Verify CEX5 roundtrip fidelity
		lex := &loaded.career_extras
		if !lex.has_cex5 || len(lex.player_meta) != 1 || season.fstr64(&lex.player_meta[0].nickname) != "El Mago" ||
		   lex.player_meta[0].asking_price != 5_500_000 || !lex.player_meta[0].transfer_listed || !lex.player_meta[0].listed_by_req ||
		   !lex.tactic_men_behind || lex.tactic_roles != ({2, 5, 7, 8, 9}) || lex.tactic_player_inst[3][4] != 2 ||
		   !lex.bg_div_flags[1] || lex.div_nation_idx[0] != 12 || lex.div_tier_idx[1] != 2 ||
		   lex.intl_window_key != 200107 || len(lex.loans_out) != 1 || season.fstr64(&lex.loans_out[0].to_club) != "Celtic" ||
		   len(lex.intl_duty) != 1 || season.fstr64(&lex.intl_duty[0].nation_name) != "Argentina" {
			fmt.eprintfln("FAIL: CEX5 roundtrip mismatch")
			os.exit(1)
		}

		if !finish_season(&loaded, table) {os.exit(1)}
		lp2 := season.standings(&loaded.divisions[0], context.temp_allocator)
		lf2 := season.standings(&loaded.divisions[1], context.temp_allocator)
		got_d := Digest{
			prem_champ_s2  = lp2[0].club_id,
			first_champ_s2 = lf2[0].club_id,
			euro_win_s2    = loaded.euro_cup.winner_club_id,
		}
		if !season.advance_multi_league_season(&loaded, s3_start, table) {os.exit(1)}
		if !finish_season(&loaded, table) {os.exit(1)}
		lp3 := season.standings(&loaded.divisions[0], context.temp_allocator)
		lf3 := season.standings(&loaded.divisions[1], context.temp_allocator)
		got_d.prem_champ_s3  = lp3[0].club_id
		got_d.first_champ_s3 = lf3[0].club_id
		got_d.euro_win_s3    = loaded.euro_cup.winner_club_id
		got_d.total_goals_s3 = loaded.divisions[0].total_goals + loaded.divisions[1].total_goals
		got_d.history_len    = len(loaded.history)
		got_d.managed_div    = loaded.managed_div
		got_d.managed_team   = loaded.managed_team

		if got_d != ref_d {
			fmt.eprintfln("FAIL: CMSV v3 roundtrip mismatch:\n  ref=%v\n  got=%v", ref_d, got_d)
			os.exit(1)
		}
		fmt.printfln("multi_save_v3=true format=CMSV_v3 bytes=%d seasons=3 negative_controls=3 repeat_identical=true leaks=0 mismatches=0", len(blob))
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) > 0 || len(track.bad_free_array) > 0 {
		fmt.eprintfln("FAIL: memory leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
		os.exit(1)
	}
}
