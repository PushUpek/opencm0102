package match

import r "../random"
import n "../numeric"

// 006F4AA0 — player condition prefix (2 836 B total; the role-dependent rest
// is the boundary).
//
//   busy (+0x2B): negative -> 0, >= 1 -> -1
//   energy (+0x1A2) = energy*0.85, floored by (25 - i8[staff+0x5D])*2.0 and
//   capped at 100.0
//   if u8[0x10]+u8[0x0C] < 2 and u8[6] < 7 and u8[3] < 4 and u8[0x11] < 6
//      and s16[0x35] > rng(0x5DC) + 0x203A:
//          s16[0x35] = trunc((s16[0x35]-0x203A)*0.96 + 8250.0)   # @0x96D5C0/@0x96D760
//   b = u8[1]; if b > 0x32:
//       floor = (b + 0x113 + u8[3]*0x14)*0x14
//       if s16 < floor: s16 = floor
//       if u8[2] != 0 and b/u8[2] > 0.75 and s16 < ratio*1000+5850: s16 += 5
//   b2 = u8[0x10]; if b2 != 0: floor = b2*0x1A9 + 6000
//   if u8[0x0C] != 0 and u8[0x0C]+b2 > 1: floor = sum*0x177 + 0x1964
// The role-query block that follows starts at 0x006F4C62 (boundary).

CONDITION_BOUNDARY :: 0x006F4C62

condition_prefix :: proc(arena: []u8, player_at: int, rng: proc "contextless" (int) -> int, random: ^r.State = nil, table: []i32 = nil, precision: r.Precision = .Bits_24) -> (ok: bool, boundary: u32) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || player_at+0x1A3 > len(arena) {return false, 0}
	busy := i8(arena[player_at+0x2B])
	if busy >= 1 {
		arena[player_at+0x2B] = u8(i32(busy)-1)
	} else if busy < 0 {
		arena[player_at+0x2B] = 0
	}
	staff_pointer := read_u32(arena, player_at+0x69)
	if staff_pointer < FIXTURE_BASE {return false, 0}
	staff := int(staff_pointer-FIXTURE_BASE)
	if staff+0x5E > len(arena) {return false, 0}
	energy := transmute(f32)read_u32(arena, player_at+0x1A2)
	energy = f32(f64(energy)*f64(transmute(f32)u32(0x3F59999A)))
	floor := f32(f64(i32(0x19)-i32(i8(arena[staff+0x5D])))*2.0)
	if energy <= floor {energy = floor}
	if energy > 100.0 {energy = 100.0}
	put_u32(arena, player_at+0x1A2, transmute(u32)energy)

	condition := i32(transmute(i16)read_u16(arena, player_at+0x35))
	if i32(arena[player_at+0x10])+i32(arena[player_at+0x0C]) < 2 &&
	   arena[player_at+6] < 7 && arena[player_at+3] < 4 && arena[player_at+0x11] < 6 {
		draw: int
		if random != nil {
			value, valid := r.bounded(random, table, 0x5DC, precision)
			if !valid {return false, 0}
			draw = int(value)
		} else {
			if rng == nil {return false, 0}
			draw = rng(0x5DC)
		}
		if condition > i32(draw)+0x203A {
			value := n.sb_add(n.sb_mul(n.sb_int(condition-0x203A), n.sb_f64(0x3FEEB851EB851EB8), precision), n.sb_int(8250), precision)
			condition = n.sb_ftol(value)
			put_u16(arena, player_at+0x35, u16(condition))
		}
	}
	b := i32(arena[player_at+1])
	if b > 0x32 {
		limit := (b+0x113+i32(arena[player_at+3])*0x14)*0x14
		if condition < limit {condition = limit}
		put_u16(arena, player_at+0x35, u16(condition))
		denominator := i32(arena[player_at+2])
		if denominator != 0 {
			ratio := f64(b)/f64(denominator)
			if ratio > 0.75 && f64(condition) < ratio*1000.0+5850.0 {
				condition += 5
				put_u16(arena, player_at+0x35, u16(condition))
			}
		}
	}
	b2 := i32(arena[player_at+0x10])
	if b2 != 0 {
		limit := b2*0x1A9+6000
		if condition < limit {condition = limit}
		put_u16(arena, player_at+0x35, u16(condition))
	}
	extra := i32(arena[player_at+0x0C])
	if extra != 0 && extra+b2 > 1 {
		limit := (extra+b2)*0x177+0x1964
		if condition < limit {condition = limit}
		put_u16(arena, player_at+0x35, u16(condition))
	}
	return true, CONDITION_BOUNDARY
}
