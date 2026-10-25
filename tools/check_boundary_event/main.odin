package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	c :: proc(name: string, got, want: m.Boundary_Event) {
		if got != want {fmt.eprintf("boundary-event %s got=%v want=%v\n", name, got, want);os.exit(3)}
	}
	c("no boundary", m.boundary_event({}), .None);cases += 1
	c("state7", m.boundary_event({boundary_ok = true, player_found = true, reaction_roll = 1}), .State7);cases += 1
	c("commentary8", m.boundary_event({boundary_ok = true, player_found = true, reaction_roll = 0}), .Commentary8);cases += 1
	c("param1=6 selection", m.boundary_event({boundary_ok = true, param1_is_6 = true, selection_product = 5, selection_roll = 4}), .Selection);cases += 1
	c("selection at product", m.boundary_event({boundary_ok = true, selection_product = 5, selection_roll = 5}), .None);cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
