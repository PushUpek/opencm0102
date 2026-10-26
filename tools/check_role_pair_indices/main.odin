package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

fail :: proc(what: string) {
	fmt.eprintf("role-pair-indices: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

main :: proc() {
	cases := 0

	// 1. First ladder from bit0 to bit6 (second stays 0x80).
	for i in 0 ..< 7 {
		mask := u32(1)<<uint(i) | 0x80
		first, second, ok := m.role_pair_indices(mask)
		want: u16 = 1<<uint(i)
		expect(ok && first == want && second == 0x80, "case1 ladder")
	}
	cases += 1

	// 2. Second ladder.
	mask2 := u32(0x1)
	_, second, ok := m.role_pair_indices(mask2 | 0x100)
	expect(ok && second == 0x100, "case2 0x100")
	_, second, ok = m.role_pair_indices(mask2 | 0x200)
	expect(ok && second == 0x200, "case2 0x200")
	_, second, ok = m.role_pair_indices(0x2 | 0x400)
	expect(ok && second == 0x400, "case2 0x400")
	_, second, ok = m.role_pair_indices(0x2 | 0x800)
	expect(ok && second == 0x800, "case2 0x800")
	cases += 1

	// 3. bit9 uses 0x200 with a non-bit0 first.
	first3, second3, ok3 := m.role_pair_indices(0x202)
	expect(ok3 && first3 == 2 && second3 == 0x200, "case3 bit9")
	cases += 1

	// 4. Missing first bit aborts.
	_, _, ok4 := m.role_pair_indices(0x80)
	expect(!ok4, "case4 no first")
	cases += 1

	// 5. Missing second bit aborts.
	_, _, ok5 := m.role_pair_indices(0x2)
	expect(!ok5, "case5 no second")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
