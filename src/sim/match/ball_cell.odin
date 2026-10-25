package match

// Local clamp at the top of 006C2BE0: ball+8EA7 -> 0..8, +8EA8 -> 0..11.
clamp_ball_cell :: proc(x, y: i8) -> (i8, i8) {
	cx := x
	if cx < 0 {cx = 0}
	if cx > 8 {cx = 8}
	cy := y
	if cy < 0 {cy = 0}
	if cy > 11 {cy = 11}
	return cx, cy
}
