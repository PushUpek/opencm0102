package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

fail :: proc(what: string) {
	fmt.eprintf("action-risk-modifier: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

close :: proc(a, b: f32) -> bool {
	d := a-b
	if d < 0 {d = -d}
	return d < 0.00005
}

main :: proc() {
	cases := 0

	v, d, ok := m.action_risk_modifier(0x01, 10.0, 4.0)
	expect(ok && !d && close(v, 1.4285715), "case 0x01")
	cases += 1

	v, d, ok = m.action_risk_modifier(0x13, 10.0, 4.0)
	expect(ok && !d && close(v, 4.0), "case 0x13")
	cases += 1

	v, d, ok = m.action_risk_modifier(0x15, 10.0, 4.0)
	expect(ok && !d && close(v, 2.6666667), "case 0x15")
	cases += 1

	v, d, ok = m.action_risk_modifier(0x2C, 10.0, 4.0)
	expect(ok && d && close(v, 22.222223), "case 0x2C")
	cases += 1

	v, d, ok = m.action_risk_modifier(0x2F, 10.0, 4.0)
	expect(ok && d && close(v, 19.047619), "case 0x2F")
	cases += 1

	v, d, ok = m.action_risk_modifier(99, 10.0, 4.0)
	expect(ok && !d && close(v, 8.0), "case default")
	cases += 1

	_, _, ok = m.action_risk_modifier(0x22, 10.0, 4.0)
	expect(!ok, "case 0x22 boundary")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
