package match

// Exact cm_choice_caller_006cb6c0: angle between two cells.
// Same cell -> match+0x8ED8. Otherwise DAT_00B67C30[(dy + dx*0x18)] as i16.
// The table is a caller input; no bounds clamp is invented (ok=false instead).

choice_angle :: proc(table: []i16, match_angle: i16, x1, y1, x3, y3: i8) -> (angle: i16, ok: bool) {
	if x3 == x1 && y3 == y1 {return match_angle, true}
	index := i32(y3) - i32(y1) + (i32(x3)-i32(x1))*0x18
	if index < 0 || index >= i32(len(table)) {return 0, false}
	return table[index], true
}
