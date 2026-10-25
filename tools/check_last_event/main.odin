package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
rng_count: int
rng_bound: int
rng_value: int
PENDING :: 0x5000

rng :: proc "contextless" (bound: int) -> int {
	rng_count += 1
	rng_bound = bound
	return rng_value
}

fail :: proc(what: string) {
	fmt.eprintf("last-event: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

get_u32_at :: proc(at: int) -> u32 {
	return u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
}

put_u32_at :: proc(at: int, v: u32) {
	arena[at] = u8(v)
	arena[at+1] = u8(v >> 8)
	arena[at+2] = u8(v >> 16)
	arena[at+3] = u8(v >> 24)
}

reset :: proc(side: u8) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	arena[0x8EAE] = side
	rng_count = 0
	rng_bound = 0
	rng_value = 0
}

set_pending :: proc(flag: u8, pending: u32, x, y: i8, player_side: u8) {
	arena[0x475A] = flag
	put_u32_at(0x4761, pending)
	arena[0x475B] = u8(x)
	arena[0x475C] = u8(y)
	if pending != 0 && int(pending)+0x28 < len(arena) {
		arena[int(pending)+0x27] = player_side
	}
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. No pending flag -> 1 without a draw.
	reset(0)
	code, ok := m.last_event_code(arena, rng)
	expect(ok && code == 1 && rng_count == 0, "case1 no flag")
	cases += 1

	// 2. Flag set but no pending player -> 1.
	reset(0)
	set_pending(8, 0, 0, 0, 0)
	code, ok = m.last_event_code(arena, rng)
	expect(ok && code == 1 && rng_count == 0, "case2 no player")
	cases += 1

	// 3. Pending player of the match side -> 2.
	reset(0)
	set_pending(8, PENDING, 0, 0, 0)
	code, ok = m.last_event_code(arena, rng)
	expect(ok && code == 2 && rng_count == 0, "case3 side match")
	cases += 1

	// 4. Different side, flag != 8, side-0 opponent box -> 2.
	reset(0)
	set_pending(7, PENDING, 4, 10, 1)
	code, ok = m.last_event_code(arena, rng)
	expect(ok && code == 2 && rng_count == 0, "case4 side-0 box")
	cases += 1

	// 5. Side 1, opponent box -> 2.
	reset(1)
	set_pending(7, PENDING, 4, 1, 0)
	code, ok = m.last_event_code(arena, rng)
	expect(ok && code == 2 && rng_count == 0, "case5 side-1 box")
	cases += 1

	// 6. Outside the box, draw 0 -> 2 and the slot stays.
	reset(0)
	set_pending(7, PENDING, 4, 5, 1)
	rng_value = 0
	code, ok = m.last_event_code(arena, rng)
	expect(ok && code == 2 && rng_count == 1 && rng_bound == 200, "case6 draw zero")
	expect(arena[0x475A] == 7 && get_u32_at(0x4761) == PENDING, "case6 slot kept")
	cases += 1

	// 7. Outside the box, non-zero draw -> 1 and the slot is cleared.
	reset(0)
	set_pending(7, PENDING, 4, 5, 1)
	rng_value = 5
	code, ok = m.last_event_code(arena, rng)
	expect(ok && code == 1 && rng_count == 1, "case7 draw non-zero")
	expect(arena[0x475A] == 0 && get_u32_at(0x4761) == 0 && arena[0x475C] == 0xFF && arena[0x4769] == 0, "case7 slot cleared")
	cases += 1

	// 8. Flag 8 skips the box test and goes to the draw.
	reset(0)
	set_pending(8, PENDING, 4, 10, 1)
	rng_value = 5
	code, ok = m.last_event_code(arena, rng)
	expect(ok && code == 1 && rng_count == 1, "case8 flag 8")
	cases += 1

	// 9. Pending offset outside the arena -> ok=false.
	reset(0)
	set_pending(7, 0xFFFFFF, 0, 0, 0)
	_, ok = m.last_event_code(arena, rng)
	expect(!ok, "case9 bad pointer")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
