package match

import r "../random"

// RNG-driven per-player loop of 006CD770 (param_6 != 0).
// For every roster slot: skip if slot < 0 or player+0x105 != 0; otherwise
// draw rng(3); on zero draw rng(2) and mark the 007160D0 call.
// The trace is not used because up to 80 draws exceed random.Draw_Trace's
// 8-record budget; the draw count is reported instead.

Player_Loop_RNG_Result :: struct {
	moved: [40]bool,
	value: [40]i32,
	draws: int,
	ok: bool,
}

ball_player_loop_rng :: proc(state: ^r.State, table: []i32, precision: r.Precision, input: Player_Loop_Input) -> Player_Loop_RNG_Result {
	out := Player_Loop_RNG_Result{}
	for i in 0..<40 {
		if input.slot[i] < 0 || input.flag_105[i] != 0 {continue}
		d3, ok := r.bounded(state, table, 3, precision)
		if !ok {return out}
		out.draws += 1
		if d3 != 0 {continue}
		d2, ok2 := r.bounded(state, table, 2, precision)
		if !ok2 {return out}
		out.draws += 1
		out.moved[i] = true
		out.value[i] = d2
	}
	out.ok = true
	return out
}
