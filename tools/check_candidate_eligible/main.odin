package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	ctx := m.Candidate_Context{carrier_index = 2, second_index = 3, state = 0, tactical_flag = 0}
	base := m.Player_View{x = 1, y = 2, busy = 0, flag_108 = 1, flag_10a = 1}
	cases := 0
	check :: proc(name: string, got, want: bool) {
		if got != want {fmt.eprintf("candidate %s got=%v want=%v\n", name, got, want);os.exit(3)}
	}
	check("valid", m.candidate_eligible(ctx, 0, base, 4, 5), true);cases += 1
	{
		p := base;p.x = 4;p.y = 5
		check("same cell", m.candidate_eligible(ctx, 0, p, 4, 5), false);cases += 1
	}
	{
		p := base;p.busy = 2
		check("busy", m.candidate_eligible(ctx, 0, p, 4, 5), false);cases += 1
	}
	check("carrier", m.candidate_eligible(ctx, 2, base, 4, 5), false);cases += 1
	check("second", m.candidate_eligible(ctx, 3, base, 4, 5), false);cases += 1
	{
		p := base;p.flag_108 = 0;p.flag_10a = 1
		check("flag 108 zero", m.candidate_eligible(ctx, 0, p, 4, 5), false);cases += 1
	}
	{
		p := base;p.flag_108 = 0;p.flag_10a = 1
		ctx2 := ctx;ctx2.tactical_flag = 2
		check("flag 10a selected", m.candidate_eligible(ctx2, 0, p, 4, 5), true);cases += 1
	}
	{
		ctx2 := ctx;ctx2.state = 1
		check("state nonzero", m.candidate_eligible(ctx2, 0, base, 4, 5), false);cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
