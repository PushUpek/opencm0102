package main

import "core:fmt"
import "core:os"
import date "../../src/legacy/date"
import day "../../src/sim/day"
import r "../../src/sim/random"

fail :: proc(msg: string, args: ..any) -> ! {
	fmt.eprintfln(msg, ..args)
	os.exit(1)
}

main :: proc() {
	table_bytes, err := os.read_entire_file("build/random-table.bin", context.allocator)
	if err != nil || len(table_bytes) < 4 {fail("cannot read build/random-table.bin")}
	defer delete(table_bytes)
	table := make([]i32, len(table_bytes)/4)
	defer delete(table)
	for i in 0..<len(table) {
		b := table_bytes[i*4 : i*4+4]
		table[i] = i32(u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24)
	}

	start, ok := date.from_ymd(2001, 8, 17) // Friday
	if !ok {fail("from_ymd failed")}

	players := make([]day.Player_Daily_State, 40)
	defer delete(players)
	for &p, i in players {
		p = day.Player_Daily_State{
			staff_id         = i32(1000 + i),
			club_id          = 7023,
			condition        = i == 0 ? 5000 : 7800,
			jadedness        = 100,
			morale           = 14,
			natural_fitness  = 15,
			stamina          = 15,
			injury_proneness = 8,
			injury_idx       = i == 0 ? 0 : -1,
			last_update      = start,
		}
	}

	injuries := make([dynamic]day.Injury_Entry)
	defer delete(injuries)
	append(&injuries, day.Injury_Entry{
		staff_id        = 1000,
		started         = start,
		lower_days      = 3,
		upper_days      = 5,
		remaining_lower = 3,
		remaining_upper = 5,
		active          = true,
	})

	rng := r.State{crt = 123456789, index = 0, bias = 0}
	cur := start
	expired_day := -1
	weekend_skips := 0
	weekday_trials := 0

	// Simulate 14 days (2 full weeks)
	for d in 1..=14 {
		cur = date.add_days(cur, 1)
		sum, step_ok := day.step_daily_recovery(cur, players, &injuries, &rng, table)
		if !step_ok {fail("step_daily_recovery failed on day %d", d)}
		if sum.players_updated != 40 {fail("expected 40 updated players, got %d", sum.players_updated)}
		if sum.skipped_weekend {
			weekend_skips += 1
			if sum.training_trials != 0 {fail("training trials ran on weekend day %d", d)}
		} else {
			weekday_trials += sum.training_trials
		}
		if sum.injuries_expired > 0 && expired_day < 0 {
			expired_day = d
		}
		for p in players {
			if p.condition < 100 || p.condition > 10000 {
				fail("condition out of bounds: %d", p.condition)
			}
		}
	}

	if weekend_skips != 4 {fail("expected 4 weekend days in 14 days, got %d", weekend_skips)}
	if expired_day != 5 {fail("expected injury 0 (upper=5) to expire on day 5, got day %d", expired_day)}
	if players[0].injury_idx != -1 {fail("player 0 still injured after expiry")}
	if players[1].condition < 9500 {fail("healthy player 1 did not recover: %d", players[1].condition)}

	fmt.printfln(
		"day_recovery=true days=14 players=40 weekend_skips=%d weekday_trials=%d expired_day=%d mismatches=0",
		weekend_skips,
		weekday_trials,
		expired_day,
	)
}
