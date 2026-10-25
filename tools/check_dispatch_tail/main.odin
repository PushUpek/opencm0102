package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	c :: proc(name: string, got, want: m.Tail_Route) {
		if got != want {fmt.eprintf("tail %s got=%v want=%v\n", name, got, want);os.exit(3)}
	}
	c("carrier", m.tail_route({is_carrier = true}), .Carrier_Path);cases += 1
	c("side0 match1", m.tail_route({side = 0, match_side = 1}), .Move);cases += 1
	c("side1 match0", m.tail_route({side = 1, match_side = 0}), .Move);cases += 1
	c("side1 match-1", m.tail_route({side = 1, match_side = -1}), .Move);cases += 1
	c("side1 match1", m.tail_route({side = 1, match_side = 1}), .Other);cases += 1
	c("side0 match0", m.tail_route({side = 0, match_side = 0}), .Other);cases += 1
	c("second", m.tail_route({side = 1, match_side = -1, second_present = true, second_side = 1}), .Other);cases += 1
	c("filter", m.tail_route({side = 1, match_side = -1, filter_allows = true, match_state = 0}), .Other);cases += 1
	c("filter state -1", m.tail_route({side = 1, match_side = -1, filter_allows = true, match_state = -1}), .Move);cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
