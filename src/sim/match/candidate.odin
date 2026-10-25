package match

// Port of 006BCE20 plus the 006F4600 flag selector.
// The original compares pointers; the port uses roster indices. The caller
// supplies the already-resolved player view and the carrier/second indices.
Player_View :: struct {
	x, y: i8,
	busy: u8,
	flag_108, flag_10a: u8,
}

Candidate_Context :: struct {
	carrier_index, second_index: i32,
	state: i8, // match+8EB2
	tactical_flag: u16, // bit 1 selects +0x10A instead of +0x108
}

candidate_eligible :: proc(ctx: Candidate_Context, index: i32, candidate: Player_View, target_x, target_y: i8) -> bool {
	if index < 0 {return false}
	if candidate.x == target_x && candidate.y == target_y {return false}
	if candidate.busy >= 2 {return false}
	if index == ctx.carrier_index || index == ctx.second_index {return false}
	flag := candidate.flag_108
	if ctx.tactical_flag & 2 != 0 {flag = candidate.flag_10a}
	if flag == 0 {return false}
	if ctx.state != 0 {return false}
	return true
}
