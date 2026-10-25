package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	c("zero roll", m.selection_trigger(0, 5, 0), false);cases += 1
	c("at product", m.selection_trigger(2, 3, 6), false);cases += 1
	c("below product", m.selection_trigger(2, 3, 5), true);cases += 1
	c("above product", m.selection_trigger(2, 3, 7), false);cases += 1
	c("zero product nonzero roll", m.selection_trigger(0, 5, 1), false);cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
c :: proc(name: string, got, want: bool) {
	if got != want {fmt.eprintf("selection-trigger %s got=%v want=%v\n", name, got, want);os.exit(3)}
}
