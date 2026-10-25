package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	base := m.Second_Branch_Input{
		role_flag = 0, side = 0, match_side = 1,
		filter_allows = false, match_state = 0,
		draw_14 = 0, field_10d = 0, busy = 0,
		count = 1, linked = {0, -1, -1, -1},
		views = {{x = 1, y = 2, busy = 0, flag_108 = 1, flag_10a = 1}, {}, {}, {}},
		draw_900 = {100, 0, 0, 0},
		field_104 = 10, field_107 = 10, target_x = 5, target_y = 5,
		carrier_index = 5, second_index = 6,
		field_35 = 100, field_4d = 0, draw_5 = 3,
	}
	check :: proc(name: string, got, want: bool) {
		if got != want {fmt.eprintf("second %s got=%v want=%v\n", name, got, want);os.exit(3)}
	}
	{
		r := m.dispatch_second_branch(base)
		check("base", r.entered && r.marked && r.moved[0] && r.busy_set, true)
		if r.new_35 != 85 || r.new_4d != 8 {os.exit(3)}
		cases += 1
	}
	{
		i := base;i.side = 1;i.match_side = 1
		check("same side", m.dispatch_second_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.side = 1;i.match_side = -1;i.second_present = false
		check("other side", m.dispatch_second_branch(i).entered, true);cases += 1
	}
	{
		i := base;i.side = 0;i.match_side = -1;i.filter_allows = true;i.match_state = 0
		check("filter blocks", m.dispatch_second_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.side = 0;i.match_side = -1;i.filter_allows = true;i.match_state = -1
		check("filter state -1", m.dispatch_second_branch(i).entered, true);cases += 1
	}
	{
		i := base;i.draw_14 = 1
		check("draw14", m.dispatch_second_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.field_10d = 1
		check("field10d", m.dispatch_second_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.draw_900[0] = 0
		r := m.dispatch_second_branch(i)
		check("product gate", r.entered && !r.moved[0], true);cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
