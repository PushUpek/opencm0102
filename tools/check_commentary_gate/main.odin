package main

import "core:fmt"
import "core:os"

import g "../../src/sim/geometry"

main :: proc() {
	cases := 0
	c :: proc(name: string, got, want: bool) {
		if got != want {fmt.eprintf("gate %s got=%v want=%v\n", name, got, want);os.exit(3)}
	}
	c("upper true", g.commentary_gate_006cb960(1, 2, 10), true);cases += 1
	c("upper c=9", g.commentary_gate_006cb960(1, 2, 9), false);cases += 1
	c("upper b=1", g.commentary_gate_006cb960(1, 1, 10), false);cases += 1
	c("upper b=7", g.commentary_gate_006cb960(1, 7, 10), false);cases += 1
	c("lower true", g.commentary_gate_006cb960(0, 2, 0), true);cases += 1
	c("lower c=2", g.commentary_gate_006cb960(0, 2, 2), false);cases += 1
	c("lower b=7", g.commentary_gate_006cb960(0, 7, 1), false);cases += 1
	c("a=2 lower", g.commentary_gate_006cb960(2, 2, 0), true);cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
