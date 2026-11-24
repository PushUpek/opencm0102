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
	save_path := "build/stage7-roundtrip-test.cmsv"

	{
		database, db_ok := db.load(data_dir)
		if !db_ok {fail("failed to load %s", data_dir)}
		defer db.destroy(&database)

		table := load_random_table(table_path)
		defer delete(table)

		start, _ := date.from_ymd(2001, 8, 18)
		w1, ok1 := season.init_league_world(&database, 7, start, 20010818)
		if !ok1 {fail("init_league_world failed")}
		defer season.destroy_world(&w1)

		// Advance 120 days (~mid-season)
		for _ in 0..<120 {
			_, ok := season.step_day(&w1, table)
			if !ok {fail("step_day failed before save")}
		}
		mid_matches := w1.matches_played
		if mid_matches < 100 || mid_matches >= 380 {
			fail("unexpected mid-season matches: %d", mid_matches)
		}

		// Save to disk
		if err := save.save_to_file(save_path, &w1); err != .None {
			fail("save_to_file failed: %v", err)
		}
		defer os.remove(save_path)

		raw_save, read_err := os.read_entire_file(save_path, context.allocator)
		if read_err != nil {fail("read saved file failed")}
		defer delete(raw_save)

		// Negative controls: bad magic, unsupported version, checksum corruption
		bad_magic := make([]u8, len(raw_save))
		copy(bad_magic, raw_save)
		bad_magic[0] = 'X'
		if _, err := save.deserialize(bad_magic); err != .Invalid_Header {
			fail("expected Invalid_Header, got %v", err)
		}
		delete(bad_magic)

		bad_ver := make([]u8, len(raw_save))
		copy(bad_ver, raw_save)
		bad_ver[4] = 99
		if _, err := save.deserialize(bad_ver); err != .Unsupported_Version {
			fail("expected Unsupported_Version, got %v", err)
		}
		delete(bad_ver)

		bad_sum := make([]u8, len(raw_save))
		copy(bad_sum, raw_save)
		bad_sum[len(bad_sum)-1] ~= 0x01
		if _, err := save.deserialize(bad_sum); err != .Checksum_Mismatch {
			fail("expected Checksum_Mismatch, got %v", err)
		}
		delete(bad_sum)

		// Load world back and finish both w1 and w2 to 380 matches
		w2, load_err := save.load_from_file(save_path)
		if load_err != .None {fail("load_from_file failed: %v", load_err)}
		defer save.destroy_loaded_world(&w2)

		for w1.matches_played < 380 {
			if _, ok := season.step_day(&w1, table); !ok {fail("w1 step_day failed")}
		}
		for w2.matches_played < 380 {
			if _, ok := season.step_day(&w2, table); !ok {fail("w2 step_day failed")}
		}

		if w1.rng != w2.rng || w1.total_goals != w2.total_goals || w1.days_simulated != w2.days_simulated {
			fail("post-load divergence: rng %v vs %v", w1.rng, w2.rng)
		}
		for i in 0..<len(w1.fixtures) {
			if w1.fixtures[i].home_goals != w2.fixtures[i].home_goals ||
			   w1.fixtures[i].away_goals != w2.fixtures[i].away_goals {
				fail("fixture %d diverged after load", i)
			}
		}

		fmt.printfln(
			"save_roundtrip=true format=CMSV_v1 bytes=%d mid_matches=%d final_matches=380 negative_controls=3 leaks=0 mismatches=0",
			len(raw_save), mid_matches,
		)
	}

	free_all(context.temp_allocator)
	if len(track.allocation_map) != 0 || len(track.bad_free_array) != 0 {
		fail("memory leak detected: leaks=%d bad_frees=%d", len(track.allocation_map), len(track.bad_free_array))
	}
}
