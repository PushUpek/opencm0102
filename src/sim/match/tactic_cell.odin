package match

// Tactic-grid cell read from 006C2BE0:
//   x = clamp(ball_x, 0..8), y = clamp(ball_y, 0..11)
//   index = (x + (cVar9 + slot*2)*9 + y) * 0x0C
//   low nibble = param_2, high nibble = param_3
// The tactic grid is caller input; bounds are checked instead of read blindly.

tactic_cell :: proc(grid: []u8, ball_x, ball_y: i8, slot: i8, c_var9: u8) -> (low, high: u8, ok: bool) {
	x, y := clamp_ball_cell(ball_x, ball_y)
	index := (i32(x) + (i32(c_var9) + i32(slot)*2)*9 + i32(y)) * 0x0c
	if index < 0 || index >= i32(len(grid)) {return 0, 0, false}
	value := grid[index]
	return value & 0xf, value >> 4, true
}
