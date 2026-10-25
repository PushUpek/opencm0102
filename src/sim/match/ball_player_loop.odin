package match

// Per-player loop of 006CD770 (param_6 != 0): 40 roster slots, two sides.
// For each slot: if slot >= 0, player+0x105 == 0 and rng(3) == 0, draw
// rng(2) and call 007160D0(player, value). The callback itself is outside.

Player_Loop_Input :: struct {
	slot: [40]i16,
	flag_105: [40]u8,
	draw3: [40]i32,
	draw2: [40]i32,
}

Player_Loop_Result :: struct {
	moved: [40]bool,
	value: [40]i32,
}

ball_player_loop :: proc(input: Player_Loop_Input) -> Player_Loop_Result {
	out := Player_Loop_Result{}
	for i in 0..<40 {
		if input.slot[i] < 0 || input.flag_105[i] != 0 || input.draw3[i] != 0 {continue}
		out.moved[i] = true
		out.value[i] = input.draw2[i]
	}
	return out
}

// Apply the selected 007160D0 calls: add the draw value to player+0x2B.
apply_player_loop :: proc(arena: []u8, loop: Player_Loop_Result) -> (applied: int, ok: bool) {
	for i in 0..<40 {
		if !loop.moved[i] {continue}
		at := PLAYERS + i*STRIDE
		if !player_busy_add(arena, at, u8(loop.value[i])) {return applied, false}
		applied += 1
	}
	return applied, true
}
