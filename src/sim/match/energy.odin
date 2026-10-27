package match

import "core:math"

import p "../penalty"
import r "../random"

// 006F55C0 — energy/condition update (255 B).
//
// First executes 006F44A0: consumes auxiliary rolls and writes +104..+10D,
// then draws rng(11). A non-zero draw preserves the energy fields. On zero:
//   threshold = i8(match+0x100)/2 + 10 + i8(club+0x25)
//   if threshold/4 < i8(match+0xFF): match[0xFF] -= 1
//   f32[+0x4D] += f32[+0x59]
//   f32[+0x59] = (bits == 0x3F800000) ? 0 : f32[+0x59]*0.5
//   if u8[match+1] > 50: f32[+0x4D] -= min(pow(u8[match+1]-50, 1.25)*0.25, 25)
//   clamp f32[+0x4D] to 1..10000
// The pow exponent is the double 1.25 at 0x00968928 and the 0.25/25.0 constants
// are 0x0096D22C / 0x00968890+0x0096AF88. Binary64 pow is a documented
// approximation here; the stored field is f32 either way.

Energy_Result :: struct {
	ok: bool,
	changed: bool,
	energy: f32,
}

energy_update :: proc(
	arena: []u8,
	match_at: int,
	state: ^r.State,
	table: []i32,
	precision: r.Precision,
) -> (out: Energy_Result, ok: bool) {
	if match_at < 0 || match_at+0x118 > len(arena) {return {}, false}
	aux: p.Auxiliary_Bytes
	for i in 0 ..< 10 {aux[i] = arena[match_at+0x10E+i]}
	energy := transmute(f32)read_u32(arena, match_at+0x4D)
	rolls, rolls_ok := p.auxiliary_rolls(aux, energy, state, table, p.Precision(precision))
	if !rolls_ok {return {}, false}
	copy(arena[match_at+0x104:match_at+0x10E], rolls.values[:])
	draw, draw_ok := r.bounded(state, table, 11, precision)
	if !draw_ok {return {}, false}
	out.energy = energy
	out.ok = true
	if draw != 0 {return out, true}
	club_pointer := read_u32(arena, match_at+0x6D)
	if club_pointer < FIXTURE_BASE {return {}, false}
	club := int(club_pointer-FIXTURE_BASE)
	if club+0x26 > len(arena) {return {}, false}
	threshold := i32(i8(arena[match_at+0x100]))/2+10+i32(i8(arena[club+0x25]))
	if threshold/4 < i32(i8(arena[match_at+0xFF])) {
		arena[match_at+0xFF] = u8(i32(i8(arena[match_at+0xFF]))-1)
	}
	multiplier := transmute(f32)read_u32(arena, match_at+0x59)
	energy = energy+multiplier
	if read_u32(arena, match_at+0x59) == 0x3F800000 {
		put_u32(arena, match_at+0x59, 0)
	} else {
		put_u32(arena, match_at+0x59, transmute(u32)f32(f64(multiplier)*0.5))
	}
	aggression := u8(arena[match_at+1])
	if aggression > 0x32 {
		value := math.pow(f64(aggression-0x32), 1.25)*0.25
		if value > 25.0 {value = 25.0}
		energy = f32(f64(energy)-value)
	}
	if energy < 1.0 {energy = 1.0}
	if energy > 10000.0 {energy = 10000.0}
	put_u32(arena, match_at+0x4D, transmute(u32)energy)
	out.changed = true
	out.energy = energy
	return out, true
}
