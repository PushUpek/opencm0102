package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

values: [12]int
bounds: [12]int
count: int

rng :: proc "contextless" (bound: int) -> int {
	i := count
	count += 1
	bounds[i] = bound
	if i < len(values) {return values[i]}
	return 0
}

fail :: proc(what: string) {
	fmt.eprintf("action-rolls: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

reset :: proc() {
	count = 0
	for i in 0 ..< 12 {values[i] = 0; bounds[i] = 0}
}

main :: proc() {
	cases := 0

	// 1. No retries; nested bounds are recorded.
	reset()
	values[0] = 100
	values[1] = 50
	values[2] = 100
	values[3] = 40
	out := m.action_rolls(rng)
	expect(out.ok && out.bytes[2] == 50 && out.bytes[3] == 40, "case1 values")
	expect(out.bytes[0] == -1 && out.bytes[1] == -1 && out.risk[0] == 4.0, "case1 constants")
	expect(count == 4 && bounds[0] == 0x66 && bounds[1] == 100, "case1 bounds")
	cases += 1

	// 2. First roll retries after rng(3) != 0.
	reset()
	values[0] = 100
	values[1] = 51
	values[2] = 1
	values[3] = 76
	values[4] = 60
	values[5] = 100
	values[6] = 20
	out = m.action_rolls(rng)
	expect(out.ok && out.bytes[2] == 60 && out.bytes[3] == 20, "case2 retry")
	expect(bounds[2] == 3 && bounds[3] == 0x4C && bounds[4] == 76, "case2 retry bounds")
	cases += 1

	// 3. rng(3) == 0 keeps the first value.
	reset()
	values[0] = 100
	values[1] = 60
	values[2] = 0
	values[3] = 100
	values[4] = 30
	out = m.action_rolls(rng)
	expect(out.ok && out.bytes[2] == 60 && out.bytes[3] == 30, "case3 keep")
	cases += 1

	// 4. A zero nested bound yields zero without a retry.
	reset()
	values[0] = 0
	values[1] = 0
	values[2] = 0
	out = m.action_rolls(rng)
	expect(out.ok && out.bytes[2] == 0 && out.bytes[3] == 0, "case4 zero bound")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
