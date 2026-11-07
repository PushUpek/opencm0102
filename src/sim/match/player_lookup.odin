package match

// 006EA760 — player at / near the target cell (1 017 B, one caller: 006CFD70).
//
// Ported: the commentary gate (006BAB90), the ahead-count (006CB700), the guard
// bounds, the 20-candidate loop with its five threshold cases per side, the
// optional exclude-player branch (006F5B20 + cm_distance) and the accumulator
// at match+0xF5BA.
//
// Boundaries:
//   * RNG is injected; it must behave like FUN_0090CFC0 (bound 0 returns 0
//     without a draw, negative bounds use the signed C modulo path).
//   * match+0xF5B6 is a pointer to an outside record in the original; the port
//     takes that record's +0x29 byte as `other_byte` with `other_present`.
//   * player references are model offsets into the same arena (null = 0):
//     match+0x4761 (pending commentary), match+0xF582 (possession) and the
//     exclude argument. Player records start at 0x4796, stride 0x1BE.
//
// The fatal path for match+0x4796 == null is unreachable with a valid arena;
// it is not reproduced. Side values other than 0/1 skip the guards exactly like
// the original and find no candidate because the ahead-count stays 0.

import g "../geometry"

LOOKUP_PLAYERS :: 0x4796
LOOKUP_STRIDE :: 0x1BE
LOOKUP_COUNT :: 20
LOOKUP_SIDE_STRIDE :: 0x22D8
LOOKUP_SELF :: 0xF5B2
LOOKUP_OTHER :: 0xF5B6
LOOKUP_ACC :: 0xF5BA
LOOKUP_BOUNDARY0 :: 0x8EAF
LOOKUP_BOUNDARY1 :: 0x8EB0
LOOKUP_BALL_Y :: 0x8EA8
LOOKUP_POSSESSION :: 0xF582
LOOKUP_PENDING :: 0x4761
LOOKUP_PENDING_FLAG :: 0x475A
LOOKUP_PENDING_Y :: 0x475C
LOOKUP_MIN_LEN :: 0xF5BE

player_at :: proc(side: u8, index: int) -> int {
	return LOOKUP_PLAYERS + int(side)*LOOKUP_SIDE_STRIDE + index*LOOKUP_STRIDE
}

read_i16 :: proc(b: []u8, at: int) -> i16 {return transmute(i16)read_u16(b, at)}

// 006BAB90: returns (blocked, ok). When the pending commentary belongs to a
// player on the opposite side of possession and its pending y is behind the
// ball in that side's direction, the slot is cleared and lookup is allowed.
commentary_gate :: proc(match: []u8) -> (blocked: bool, ok: bool) {
	if match[LOOKUP_PENDING_FLAG] == 0 {return false, true}
	pending := int(read_u32(match, LOOKUP_PENDING))
	if pending == 0 {return false, true}
	if pending >= int(FIXTURE_BASE) {pending -= int(FIXTURE_BASE)}
	if pending+0x103 >= len(match) {return true, false}
	side := i8(match[pending+0x27])
	possession_pointer := read_u32(match, LOOKUP_POSSESSION)
	if possession_pointer == 0 {return true, true}
	if possession_pointer < FIXTURE_BASE {return true, false}
	possession := int(possession_pointer-FIXTURE_BASE)
	if possession+0x27 >= len(match) {return true, false}
	if i8(match[possession+0x27]) != i8(side==0) {return true, true}
	ball_y := i8(match[LOOKUP_BALL_Y])
	pending_y := i8(match[LOOKUP_PENDING_Y])
	mismatch := (pending_y < ball_y && side == 1) || (ball_y < pending_y && side == 0)
	if !mismatch {return true, true}
	put_u32(match, LOOKUP_PENDING, 0)
	put_u16(match, 0x475F, 0xFFFF)
	put_u32(match, 0x4765, 0)
	match[0x4769] = 0
	match[LOOKUP_PENDING_FLAG] = 0
	match[0x475B] = 0xFF
	match[LOOKUP_PENDING_Y] = 0xFF
	match[0x475D] = 0xFF
	match[0x475E] = 0xFF
	return false, true
}

// 006CB700: active players strictly beyond the given cell.
// The positioning caller passes param_3=1 to skip the current carrier.
count_ahead :: proc(match: []u8, side: u8, cell: i8, exclude_carrier := false) -> int {
	count := 0
	carrier := exclude_carrier ? read_u32(match, 0xF582) : 0
	for index in 0 ..< LOOKUP_COUNT {
		at := player_at(side, index)
		if i8(match[at+0x19]) < 0 || carrier == FIXTURE_BASE+u32(at) {continue}
		y := i8(match[at+0x103])
		if side == 1 {
			if y < cell {count += 1}
		} else if side == 0 {
			if cell < y {count += 1}
		}
	}
	return count
}

Player_Lookup_Input :: struct {
	side: u8, // param_1
	cell: i8, // param_2
	lane: i8, // param_3
	exclude: u32, // param_4 as arena offset, 0 = null
	other_present: bool, // *(match+0xF5B6) != 0
	other_byte: i8, // *(other+0x29)
}

Player_Lookup_Result :: struct {
	ok: bool,
	found: bool,
	player: u32, // arena offset of the chosen player
	accumulator: i16, // match+0xF5BA after the call
	gate_blocked: bool,
	ahead: int,
}

// 006EA760: find a player of `side` at or near `lane`, starting from `cell`.
player_lookup :: proc(
	match: []u8,
	table: []f32,
	input: Player_Lookup_Input,
	rng: proc "contextless" (int) -> int,
	source: ^Match_Random_Source = nil,
) -> Player_Lookup_Result {
	res: Player_Lookup_Result
	if len(match) < LOOKUP_MIN_LEN {return res}
	blocked, gate_ok := commentary_gate(match)
	if !gate_ok {return res}
	if blocked {
		res.ok = true
		res.gate_blocked = true
		res.accumulator = read_i16(match, LOOKUP_ACC)
		return res
	}
	side := input.side
	if side == 0 {
		if input.lane <= input.cell {
			res.ok = true
			res.accumulator = read_i16(match, LOOKUP_ACC)
			return res
		}
		if input.lane < i8(match[LOOKUP_BOUNDARY0]) {
			res.ok = true
			res.accumulator = read_i16(match, LOOKUP_ACC)
			return res
		}
	} else if side == 1 {
		if input.lane >= input.cell {
			res.ok = true
			res.accumulator = read_i16(match, LOOKUP_ACC)
			return res
		}
		if input.lane > i8(match[LOOKUP_BOUNDARY1]) {
			res.ok = true
			res.accumulator = read_i16(match, LOOKUP_ACC)
			return res
		}
	}

	// 006CB700 runs only on the exclude path; the original branches to the
	// outside-record check when param_4 is null.
	if input.exclude != 0 {
		res.ahead = count_ahead(match, side, input.cell)
		if res.ahead == 0 {
			res.ok = true
			res.accumulator = read_i16(match, LOOKUP_ACC)
			return res
		}
	}

	acc := i32(read_i16(match, LOOKUP_ACC))
	if input.other_present {
		if draw(rng, int(input.other_byte)+0x19, source) == 0 {
			res.ok = true
			res.accumulator = i16(acc - 75)
			put_u16(match, LOOKUP_ACC, transmute(u16)res.accumulator)
			return res
		}
	}

	for index in 0 ..< LOOKUP_COUNT {
		at := player_at(side, index)
		if i8(match[at+0x19]) < 0 {continue}
		offset := u32(at)
		if input.exclude != 0 && offset == input.exclude {continue}
		if input.exclude != 0 {
			ex := int(input.exclude)
			if ex+0x103 >= len(match) {return res}
			selector: u8 = 0
			if side == 0 {selector = 1}
			if !g.position_box_target(selector, i8(match[ex+0x102]), i8(match[ex+0x103])) {
				continue
			}
			dist, distance_ok := table_distance(table, i8(match[at+0x102]), i8(match[at+0x103]), 4, input.lane)
			if !distance_ok {return res}
			roll := draw(rng, 4, source) + 1
			if f64(dist) > f64(roll) {continue}
		}
		y := i8(match[at+0x103])
		value := int(i8(match[at+0x107]))
		if side == 0 {
			boundary := i8(match[LOOKUP_BOUNDARY0])
			if y == boundary-2 {
				if draw(rng, 6*value+500, source) == 0 {
					return lookup_hit(match, &res, at, acc-25)
				}
			}
			if y == boundary-1 {
				if draw(rng, cube(value)+25, source) == 0 {
					return lookup_hit(match, &res, at, acc-15)
				}
			}
			if y == boundary {
				if draw(rng, 3, source) != 0 {
					if value < draw(rng, 0x12, source) {
						return lookup_hit(match, &res, at, acc+15)
					}
				}
			}
			if boundary < y {
				if value < draw(rng, 100, source) {
					return lookup_hit(match, &res, at, acc)
				}
			}
		} else if side == 1 {
			boundary := i8(match[LOOKUP_BOUNDARY1])
			if y == boundary+2 {
				if draw(rng, 6*value+500, source) == 0 {
					return lookup_hit(match, &res, at, acc-15)
				}
			}
			if y == boundary+1 {
				if draw(rng, cube(value)+25, source) == 0 {
					return lookup_hit(match, &res, at, acc-15)
				}
			}
			if y == boundary {
				if draw(rng, 3, source) != 0 {
					if value < draw(rng, 0x12, source) {
						return lookup_hit(match, &res, at, acc+15)
					}
				}
			}
			if y < boundary {
				if value < draw(rng, 100, source) {
					return lookup_hit(match, &res, at, acc)
				}
			}
		}
	}
	res.ok = true
	res.accumulator = i16(acc)
	put_u16(match, LOOKUP_ACC, transmute(u16)res.accumulator)
	return res
}

lookup_hit :: proc(match: []u8, res: ^Player_Lookup_Result, at: int, acc: i32) -> Player_Lookup_Result {
	accumulator := i16(acc)
	put_u16(match, LOOKUP_ACC, transmute(u16)accumulator)
	res.ok = true
	res.found = true
	res.player = u32(at)
	res.accumulator = accumulator
	return res^
}

// FILD value, FLD 3.0, 00945FF0, FADD 25.0, __ftol: value is a signed byte, so
// v*v*v is exact in binary64 and the truncation matches __ftol.
cube :: proc(value: int) -> int {return value*value*value}

// rng(0) returns 0 without consuming a draw (FUN_0090CFC0).
draw :: proc(rng: proc "contextless" (int) -> int, bound: int, source: ^Match_Random_Source = nil) -> int {
	if source != nil {return match_roll(rng,source,bound)}
	if bound == 0 {return 0}
	return rng(bound)
}
