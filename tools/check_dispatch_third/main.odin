package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	base := m.Third_Branch_Input{
		role_flag = 0, match_flag = 5, distance = 3, draw_c = 4, draw_10 = 1,
		field_10d = 0, busy = 0, count = 1, linked = {0, -1, -1, -1},
		views = {{x = 1, y = 2, busy = 0, flag_108 = 1, flag_10a = 1}, {}, {}, {}},
		draw_900 = {100, 0, 0, 0}, field_104 = 10, field_107 = 10,
		carrier_index = 5, second_index = 6, target_x = 5, target_y = 5,
		field_4d = 0, draw_5 = 3,
	}
	check :: proc(name: string, got, want: bool) {
		if got != want {fmt.eprintf("third %s got=%v want=%v\n", name, got, want);os.exit(3)}
	}
	{
		r := m.dispatch_third_branch(base)
		check("base", r.entered && r.marked && r.moved[0] && r.busy_set, true)
		if r.new_4d != 8 {os.exit(3)}
		cases += 1
	}
	{
		i := base;i.is_carrier = true
		check("carrier", m.dispatch_third_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.role_flag = 1
		check("role", m.dispatch_third_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.match_flag = 4
		check("flag", m.dispatch_third_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.distance = 4
		check("distance equal", m.dispatch_third_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.field_10d = 1
		check("10d equal", m.dispatch_third_branch(i).entered, false);cases += 1
	}
	{
		i := base;i.draw_900[0] = 0
		r := m.dispatch_third_branch(i)
		check("product gate", r.entered && !r.moved[0], true);cases += 1
	}
	{
		i := base;i.busy = 1
		r := m.dispatch_third_branch(i)
		check("busy already", r.entered && !r.busy_set, true);cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
