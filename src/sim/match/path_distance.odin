package match

// Exact 006CC4E0: Manhattan lookup in DAT_00A15E44.
// dx = |x-x3|, dy = |y-y3|; if dx < 9 and dy < 12 -> table[dy*9+dx],
// otherwise 1000.0.

path_distance :: proc(table: []f32, x, y, x3, y3: i8) -> f32 {
	dx := i32(x) - i32(x3)
	if dx < 0 {dx = -dx}
	dy := i32(y) - i32(y3)
	if dy < 0 {dy = -dy}
	if dx < 9 && dy < 12 {
		index := dy*9 + dx
		if index < i32(len(table)) {return table[index]}
	}
	return 1000.0
}

// Direct DAT_00A15E44 lookup used by 00700420: table[dy*9+dx], no 1000.0
// fallback. Out-of-range returns ok=false; the caller decides the boundary.
table_distance :: proc(table: []f32, x, y, x3, y3: i8) -> (f32, bool) {
	dx := i32(x) - i32(x3)
	if dx < 0 {dx = -dx}
	dy := i32(y) - i32(y3)
	if dy < 0 {dy = -dy}
	if dx >= 9 || dy >= 12 {return 0, false}
	index := dy*9 + dx
	if index >= i32(len(table)) {return 0, false}
	return table[index], true
}
