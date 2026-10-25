package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	c :: proc(name: string, got, want: u8) {
		if got != want {fmt.eprintf("tactic-side %s got=%d want=%d\n", name, got, want);os.exit(3)}
	}
	c("side0 match1", m.tactic_side_flag({match_side = 1, player_side = 0}), 0);cases += 1
	c("side1 match0", m.tactic_side_flag({match_side = 0, player_side = 1}), 0);cases += 1
	c("side1 match1", m.tactic_side_flag({match_side = 1, player_side = 1}), 1);cases += 1
	c("side0 match0", m.tactic_side_flag({match_side = 0, player_side = 0}), 1);cases += 1
	c("side0 zone active", m.tactic_side_flag({match_side = 2, player_side = 0, ball_x = 4, ball_y = 10, state_byte = 0}), 1);cases += 1
	c("side0 zone inactive", m.tactic_side_flag({match_side = 2, player_side = 0, ball_x = 4, ball_y = 10, state_byte = -1}), 0);cases += 1
	c("side1 zone", m.tactic_side_flag({match_side = -1, player_side = 1, ball_x = 4, ball_y = 1, state_byte = 0}), 1);cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
