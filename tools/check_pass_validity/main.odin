package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	c := proc(name: string, got, want: bool) {
		if got != want {fmt.eprintf("validity %s got=%v want=%v\n", name, got, want);os.exit(3)}
	}
	c("same cell", m.pass_validity({same_cell = true}), true);cases += 1
	c("too far", m.pass_validity({choice_distance = 20, player_distance = 5, field_10c = 2}), false);cases += 1
	c("threshold equal", m.pass_validity({choice_distance = 15, player_distance = 3, field_10c = 2}), false);cases += 1
	c("path too short", m.pass_validity({choice_distance = 5, player_distance = 3, field_10c = 2, path_distance = 1, table_distance = 2}), false);cases += 1
	c("valid", m.pass_validity({choice_distance = 5, player_distance = 3, field_10c = 2, path_distance = 2, table_distance = 2}), true);cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
