package match

import r "../random"

// RNG-driven jitter prefix of 006CD770. Draw order:
//   forced branch: rng(4) once (only when param5==0 and x outside 2..6),
//                  then rng(param3+1) twice for y;
//   loop branch:   rng(param3+1) twice for x, twice for y; repeat while
//                  param5!=0 and y outside 0..11.
// The loop is capped at 8 iterations to keep the trace bounded; the caller
// can detect the cap through loops==8.

Ball_Jitter_RNG_Input :: struct {
	old_x, old_y: i8,
	param3: i32,
	param5: i8,
}

Ball_Jitter_RNG_Result :: struct {
	x, y: i8,
	forced: bool,
	loops: int,
	draws: r.Draw_Trace,
	ok: bool,
}

ball_jitter_rng :: proc(state: ^r.State, table: []i32, precision: r.Precision, input: Ball_Jitter_RNG_Input) -> Ball_Jitter_RNG_Result {
	out := Ball_Jitter_RNG_Result{}
	bound := input.param3 + 1
	if input.param5 == 0 && (input.old_x < 2 || input.old_x > 6) {
		draw4, ok := r.bounded_traced(state, table, 4, precision, &out.draws, 0x6cd82a)
		if !ok {return out}
		if draw4 != 0 {
			j1, ok1 := r.bounded_traced(state, table, bound, precision, &out.draws, 0x6cd83f)
			j2, ok2 := r.bounded_traced(state, table, bound, precision, &out.draws, 0x6cd850)
			if !ok1 || !ok2 {return out}
			out.x = i8(9)
			if input.old_x < 2 {out.x = -1}
			out.y = i8(i32(input.old_y) - j1 + j2)
			out.forced = true
			out.ok = true
			return out
		}
	}
	for out.loops < 8 {
		x1, ok1 := r.bounded_traced(state, table, bound, precision, &out.draws, 0x6cd870)
		x2, ok2 := r.bounded_traced(state, table, bound, precision, &out.draws, 0x6cd881)
		y1, ok3 := r.bounded_traced(state, table, bound, precision, &out.draws, 0x6cd892)
		y2, ok4 := r.bounded_traced(state, table, bound, precision, &out.draws, 0x6cd8a3)
		if !ok1 || !ok2 || !ok3 || !ok4 {return out}
		out.x = i8(i32(input.old_x) - x1 + x2)
		out.y = i8(i32(input.old_y) - y1 + y2)
		out.loops += 1
		if input.param5 == 0 {break}
		if out.y >= 0 && out.y <= 11 {break}
	}
	out.ok = out.loops > 0
	return out
}
