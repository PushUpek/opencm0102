package match

// Tactic-grid cell read from 006C2BE0:
//   x = clamp(ball_x, 0..8), y = clamp(ball_y, 0..11)
//   index = (x + (cVar9 + slot*2)*9) * 0x0C + y   (disassembly 006C2D03..006C2D35)
//   low nibble = param_2, high nibble = param_3
// The tactic grid is caller input; bounds are checked instead of read blindly.

tactic_cell :: proc(grid: []u8, ball_x, ball_y: i8, slot: i8, c_var9: u8) -> (low, high: u8, ok: bool) {
	x, y := clamp_ball_cell(ball_x, ball_y)
	index := (i32(x) + (i32(c_var9) + i32(slot)*2)*9)*0x0c + i32(y)
	if index < 0 || index >= i32(len(grid)) {return 0, 0, false}
	value := grid[index]
	return value & 0xf, value >> 4, true
}

// 005B5270: the 8-byte role bitfield for a tactic slot, at
// match_side_base + 0x188B + slot*8. The original reads two overlapping
// dwords; higher bits (0x20000, 0x40000000, 0x80000000, 0x80000) used by
// 00716270/00716310 all live in the low dword.
tactic_bits :: proc(arena: []u8, at: int, slot: i8) -> (value: u64, ok: bool) {
	off := at+0x188B+int(slot)*8
	if slot < 0 || off < 0 || off+8 > len(arena) {return 0, false}
	low := read_u32(arena, off)
	high := read_u32(arena, off+4)
	return u64(low)|u64(high)<<32, true
}
