package main

import "core:fmt"
import "core:os"
import db "../../src/legacy/db"

fail :: proc(msg: string, args: ..any) -> ! {
	fmt.eprintfln(msg, ..args)
	os.exit(1)
}

main :: proc() {
	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	world, ok := db.load(data_dir)
	if !ok {fail("failed to load database from %s", data_dir)}
	defer db.destroy(&world)

	// Verify Premier Division (comp id 7) and its 20 clubs
	epl, epl_ok := db.club_comp_at(&world, 7)
	if !epl_ok || epl.id != 7 || epl.name != "English Premier Division" {
		fail("unexpected comp[7]: %v", epl)
	}

	epl_clubs := 0
	found_mu, found_leeds := false, false
	for i in 0..<db.club_count(&world) {
		c, c_ok := db.club_at(&world, i)
		if !c_ok {fail("club_at(%d) failed", i)}
		if c.division_id == epl.id {
			epl_clubs += 1
			if c.id == 7023 && c.name == "Manchester United" {found_mu = true}
			if c.id == 6435 && c.name == "Leeds United" {found_leeds = true}
		}
	}
	if epl_clubs != 20 || !found_mu || !found_leeds {
		fail("Premier Division clubs=%d mu=%v leeds=%v", epl_clubs, found_mu, found_leeds)
	}

	// Verify Manchester United staff & players
	mu_players, mu_non_players := 0, 0
	found_beckham, found_ferguson := false, false
	for i in 0..<db.staff_count(&world) {
		st, st_ok := db.staff_at(&world, i)
		if !st_ok {fail("staff_at(%d) failed", i)}
		if st.club_id != 7023 {continue}
		if st.player_data_id >= 0 {mu_players += 1}
		if st.non_player_data_id >= 0 {mu_non_players += 1}
		fn, _ := db.first_name(&world, st.first_name_id)
		sn, _ := db.second_name(&world, st.second_name_id)
		if fn == "David" && sn == "Beckham" && st.player_data_id >= 0 {found_beckham = true}
		if fn == "Alex" && sn == "Ferguson" && st.non_player_data_id >= 0 {found_ferguson = true}
	}
	if !found_beckham || !found_ferguson || mu_players < 20 {
		fail("Man Utd roster check failed: players=%d non_players=%d beckham=%v ferguson=%v",
			mu_players, mu_non_players, found_beckham, found_ferguson)
	}

	fmt.printfln(
		"db_load=true tables=22 clubs=%d staff=%d epl_clubs=%d mu_players=%d mu_non_players=%d mismatches=0",
		db.club_count(&world),
		db.staff_count(&world),
		epl_clubs,
		mu_players,
		mu_non_players,
	)
}
