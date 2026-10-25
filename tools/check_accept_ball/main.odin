package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	c := proc(name: string, got, want: m.Accept_Ball_Result) {
		if got.assigned != want.assigned || got.dispatch_called != want.dispatch_called || got.counter != want.counter {
			fmt.eprintf("accept %s got=%v want=%v\n", name, got, want);os.exit(3)
		}
	}
	c("rejected", m.accept_ball({accepted = false}), {})
	cases += 1
	c("state", m.accept_ball({accepted = true, match_state = 3}), {})
	cases += 1
	c("param3", m.accept_ball({accepted = true, param3 = 0}), {})
	cases += 1
	c("assigned", m.accept_ball({accepted = true, match_state = 0, param3 = 1, side = 0, counter = {5, 3}}), {assigned = true, counter = {6, -7}})
	cases += 1
	c("dispatch", m.accept_ball({accepted = true, match_state = 0, param3 = 1, side = 0, second_present = true, second_105 = 10, second_107 = 10, draw_50 = 100}), {assigned = true, dispatch_called = true, counter = {1, 0}})
	cases += 1
	c("no dispatch", m.accept_ball({accepted = true, match_state = 0, param3 = 1, side = 1, second_present = true, second_busy = 1, second_105 = 10, second_107 = 10, draw_50 = 0}), {assigned = true, counter = {0, 1}})
	cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
