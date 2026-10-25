package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	base := m.First_Branch_Input{
		role_flag = 0,
		field_4d = 0,
		draw_41 = 100,
		draw_10 = 0,
		count = 2,
		linked = {0, 1, -1, -1},
		views = {{x = 1, y = 2, busy = 0, flag_108 = 1, flag_10a = 1}, {x = 2, y = 3, busy = 0, flag_108 = 1, flag_10a = 1}, {}, {}},
		draw_900 = {100, 100, 0, 0},
		field_104 = 10,
		field_107 = 10,
		target_x = 5,
		target_y = 5,
		state = 0,
		carrier_index = 5,
		second_index = 6,
	}
	{
		r := m.dispatch_first_branch(base)
		if !r.entered || !r.marked || !r.moved[0] || !r.moved[1] {fmt.eprintf("base got %v\n", r);os.exit(3)}
		cases += 1
	}
	{
		i := base;i.is_carrier = true
		r := m.dispatch_first_branch(i)
		if r.entered || r.marked {os.exit(3)};cases += 1
	}
	{
		i := base;i.role_flag = 1
		r := m.dispatch_first_branch(i)
		if r.entered {os.exit(3)};cases += 1
	}
	{
		i := base;i.draw_41 = 0;i.draw_10 = 1
		r := m.dispatch_first_branch(i)
		if r.entered {os.exit(3)};cases += 1
	}
	{
		i := base;i.draw_900[0] = 0
		r := m.dispatch_first_branch(i)
		if !r.entered || r.moved[0] || !r.moved[1] {fmt.eprintf("product gate got %v\n", r);os.exit(3)}
		cases += 1
	}
	{
		i := base;i.views[0].busy = 2
		r := m.dispatch_first_branch(i)
		if r.moved[0] {os.exit(3)};cases += 1
	}
	{
		i := base;i.views[0].flag_108 = 0
		r := m.dispatch_first_branch(i)
		if r.moved[0] {os.exit(3)};cases += 1
	}
	{
		i := base;i.views[0].flag_108 = 0;i.tactical_flag = 2
		r := m.dispatch_first_branch(i)
		if !r.moved[0] {os.exit(3)};cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
