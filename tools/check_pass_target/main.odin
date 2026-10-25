package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	c := proc(name: string, got, want: m.Pass_Target_Result) {
		if got.rejected != want.rejected || got.status != want.status || got.proceed != want.proceed {
			fmt.eprintf("pass %s got=%v want=%v\n", name, got, want);os.exit(3)
		}
	}
	c("busy", m.pass_target_gate({side = 0, busy = 2, role_ok = true}), {rejected = true})
	cases += 1
	c("role", m.pass_target_gate({side = 0, role_ok = false}), {rejected = true})
	cases += 1
	c("side1 early", m.pass_target_gate({side = 1, y = 4, target_y = 5, role_ok = true}), {status = 1})
	cases += 1
	c("side0 early", m.pass_target_gate({side = 0, y = 6, target_y = 5, role_ok = true}), {status = 1})
	cases += 1
	c("side1 x", m.pass_target_gate({side = 1, x = 1, y = 10, target_y = 5, role_ok = true}), {status = 3})
	cases += 1
	c("side1 y", m.pass_target_gate({side = 1, x = 4, y = 12, target_y = 5, role_ok = true}), {status = 3})
	cases += 1
	c("side0 y", m.pass_target_gate({side = 0, x = 4, y = 2, target_y = 5, role_ok = true}), {status = 3})
	cases += 1
	c("proceed", m.pass_target_gate({side = 1, x = 4, y = 10, target_y = 5, role_ok = true}), {proceed = true})
	cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
