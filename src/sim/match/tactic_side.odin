package match

// cVar9 gate at the top of 006C2BE0. Inputs are the match side (+8EAE),
// player side (00714D30), second/carrier side, ball cell and +8EA9.
// 1 = use the "other/zone" grid half, 0 = zero it.

Tactic_Side_Input :: struct {
	match_side: i8,
	player_side: i8,
	second_present: bool,
	second_side: i8,
	state_byte: i8, // match+8EA9
	ball_x, ball_y: i8,
}

tactic_side_flag :: proc(input: Tactic_Side_Input) -> u8 {
	if input.match_side == (input.player_side == 0 ? 1 : 0) {return 0}
	if input.player_side == input.match_side {return 1}
	if input.second_present && input.second_side == input.player_side {return 1}
	if input.player_side == 0 {
		if input.ball_x > 1 && input.ball_x < 7 && input.ball_y > 9 && input.ball_y < 12 {
			return input.state_byte != -1 ? 1 : 0
		}
		return 0
	}
	if input.ball_x > 1 && input.ball_x < 7 && input.ball_y >= 0 && input.ball_y < 2 {
		return input.state_byte != -1 ? 1 : 0
	}
	return 0
}
