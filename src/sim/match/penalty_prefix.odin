package match

import r "../random"

// RNG prefix of 0070C040/0070A910:
//   a = rng(2000), b = rng(1000), delta = (b-a) * (match+8EAA + 1).
// The keeper lookup, 00700420 and the long branch table are not ported.

Penalty_Prefix_Result :: struct {
	delta: i32,
	draw_2000, draw_1000: i32,
	draws: r.Draw_Trace,
	ok: bool,
}

penalty_prefix :: proc(state: ^r.State, table: []i32, precision: r.Precision, extra_byte: i8) -> Penalty_Prefix_Result {
	out := Penalty_Prefix_Result{}
	a, ok1 := r.bounded_traced(state, table, 2000, precision, &out.draws, 0x70c05a)
	b, ok2 := r.bounded_traced(state, table, 1000, precision, &out.draws, 0x70c068)
	if !ok1 || !ok2 {return out}
	out.draw_2000 = a
	out.draw_1000 = b
	out.delta = (b-a) * i32(extra_byte+1)
	out.ok = true
	return out
}
