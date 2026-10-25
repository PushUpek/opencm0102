package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

arena: []u8
rng_count: int
rng_bounds: [16]int
rng_values: [16]int

rng :: proc "contextless" (bound: int) -> int {
	i := rng_count
	rng_count += 1
	rng_bounds[i] = bound
	return rng_values[i]
}

fail :: proc(what: string) {
	fmt.eprintf("period-reset: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

set_i32 :: proc(at: int, v: i32) {
	arena[at] = u8(v)
	arena[at+1] = u8(u32(v) >> 8)
	arena[at+2] = u8(u32(v) >> 16)
	arena[at+3] = u8(u32(v) >> 24)
}

get_u16 :: proc(at: int) -> u16 {return u16(arena[at]) | u16(arena[at+1]) << 8}

get_i16 :: proc(at: int) -> i16 {return transmute(i16)get_u16(at)}

get_f32 :: proc(at: int) -> f32 {
	bits := u32(arena[at]) | u32(arena[at+1])<<8 | u32(arena[at+2])<<16 | u32(arena[at+3])<<24
	return transmute(f32)bits
}

put_f32 :: proc(at: int, v: f32) {
	bits := transmute(u32)v
	arena[at] = u8(bits)
	arena[at+1] = u8(bits >> 8)
	arena[at+2] = u8(bits >> 16)
	arena[at+3] = u8(bits >> 24)
}

set_player :: proc(side: u8, index: int, condition: i16) {
	at := m.player_at(side, index)
	arena[at+0x35] = u8(condition)
	arena[at+0x36] = u8(u16(condition) >> 8)
}

reset :: proc(period: i16) {
	for i in 0 ..< len(arena) {arena[i] = 0}
	arena[0x8ED4] = u8(period)
	arena[0x8ED5] = u8(u16(period) >> 8)
	rng_count = 0
	for i in 0 ..< 16 {rng_bounds[i] = 0; rng_values[i] = 0}
}

main :: proc() {
	arena = make([]u8, 0x10000)
	cases := 0

	// 1. param 0, period 495: two 7-bounds and one 5-bound draw, score sum < 10.
	reset(495)
	arena[0xF5BD] = 0
	arena[0xF5F3] = 0
	set_player(0, 0, 550) // rating 1
	set_player(0, 1, 9600) // rating 10
	set_player(0, 2, 15000) // clamp to 10
	set_player(0, 3, -400) // rating 0 -> clamp to 1
	at := m.player_at(0, 0)
	arena[at+0x01] = 2
	arena[at+0x02] = 3
	arena[at+0x04] = 4
	arena[at+0x05] = 5
	arena[at+0x07] = 6
	arena[at+0x08] = 7
	arena[at+0x09] = 8
	arena[at+0x12] = 9
	arena[at+0x0A] = 10
	arena[at+0x0B] = 11
	arena[at+0x0D] = 12
	arena[at+0x0E] = 13
	arena[at+0x0F] = 14
	arena[at+0x23] = 15
	arena[at+0x24] = 16
	rng_values[0] = 0
	rng_values[1] = 6
	rng_values[2] = 0
	expect(m.period_reset(arena, 0, rng), "case1 ok")
	expect(rng_count == 3 && rng_bounds[0] == 7 && rng_bounds[1] == 7 && rng_bounds[2] == 5, "case1 draws")
	expect(get_f32(0xF628) == 3.0 && get_f32(0xF62C) == 9.0 && get_f32(0xF630) == 10.0, "case1 floats")
	expect(arena[m.player_at(0, 0)+0x1B] == 1, "case1 rating 1")
	expect(arena[m.player_at(0, 1)+0x1B] == 10, "case1 rating 10")
	expect(arena[m.player_at(0, 2)+0x1B] == 10, "case1 rating clamp high")
	expect(arena[m.player_at(0, 3)+0x1B] == 1, "case1 rating clamp low")
	expect(arena[0xF5C0] == 12 && arena[0xF5C1] == 13 && arena[0xF5C2] == 14, "case1 byte sums")
	expect(arena[0xF5BE] == 10 && arena[0xF5BF] == 11, "case1 leading bytes")
	expect(get_u16(0xF5E2) == 2 && get_u16(0xF5E4) == 3 && get_u16(0xF5E6) == 4 && get_u16(0xF5E8) == 5, "case1 u16 sums a")
	expect(get_u16(0xF5EA) == 6 && get_u16(0xF5EC) == 7 && get_u16(0xF5EE) == 8 && get_u16(0xF5F0) == 9, "case1 u16 sums b")
	expect(arena[0xF5CB] == 15 && arena[0xF5CC] == 16, "case1 tail bytes")
	cases += 1

	// 2. param 1, period 990: four draws, score sum >= 10, class 1 percentages.
	reset(990)
	arena[0xF5BD] = 5
	arena[0xF5F3] = 4
	rng_values[0] = 3
	rng_values[1] = 2
	rng_values[2] = 4
	rng_values[3] = 1
	expect(m.period_reset(arena, 1, rng), "case2 ok")
	expect(rng_count == 4 && rng_bounds[3] == 5, "case2 draws")
	expect(get_f32(0xF628) == 6.0 && get_f32(0xF62C) == 5.0, "case2 floats")
	expect(get_f32(0xF630) == 10.0, "case2 score float")
	expect(arena[0xF5CE+1] == 50 && arena[0xF604+1] == 50, "case2 class 1 percentages")
	cases += 1

	// 3. param 990 on period 1155: no rng, no float init, aggregation only, class 2.
	reset(1155)
	put_f32(0xF628, 123.0)
	rng_values[0] = 99
	expect(m.period_reset(arena, 990, rng), "case3 ok")
	expect(rng_count == 0, "case3 no draws")
	expect(get_f32(0xF628) == 123.0, "case3 float untouched")
	expect(arena[0xF5CE+2] == 50, "case3 class 2 percentages")
	cases += 1

	// 4. Unknown param: only 006CE9C0 runs.
	reset(495)
	set_player(0, 0, 9600)
	rng_values[0] = 99
	expect(m.period_reset(arena, 7, rng), "case4 ok")
	expect(rng_count == 0, "case4 no draws")
	expect(arena[m.player_at(0, 0)+0x1B] == 0, "case4 no aggregate")
	expect(arena[0xF5CE] == 50, "case4 percentages")
	cases += 1

	// 5. Score sum >= 10 uses signed bytes for the stored value.
	reset(1155)
	arena[0xF5BD] = 200
	arena[0xF5F3] = 100
	rng_values[2] = 0
	rng_values[3] = 2
	expect(m.period_reset(arena, 0, rng), "case5 ok")
	// 2 + 200 + 100 = 302 -> 46
	expect(get_f32(0xF630) == 46.0, "case5 wrapped score")
	cases += 1

	// 6. Byte accumulation wraps at 256.
	reset(1155)
	set_player(0, 0, 0)
	set_player(0, 1, 0)
	arena[m.player_at(0, 0)+0x0F] = 200
	arena[m.player_at(0, 1)+0x0F] = 100
	expect(m.period_reset(arena, 990, rng), "case6 ok")
	expect(arena[0xF5C2] == 44, "case6 byte wrap")
	cases += 1

	// 7. u16 accumulation of zero-extended bytes.
	reset(1155)
	set_player(0, 0, 0)
	set_player(0, 1, 0)
	arena[m.player_at(0, 0)+0x01] = 200
	arena[m.player_at(0, 1)+0x01] = 200
	expect(m.period_reset(arena, 990, rng), "case7 ok")
	expect(get_u16(0xF5E2) == 400, "case7 u16 sum")
	cases += 1

	// 8. Short arena is rejected before any write.
	small := make([]u8, 0x1000)
	expect(!m.period_reset(small, 0, rng), "case8 reject")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
