package match

// 006C3AA0 — global maximum-y bound over both sides (1 666 B, unrolled).
//
// cVar2 starts at 6 and becomes the maximum y of every active player whose
// role word is not 1; the scan covers side 1 (0x6A6E) and then side 0
// (0x4796). The result is stored as match[0x8EB0] = cVar2 - 1.
// (A separate function maintains the minimum at 0x8EAF.)

update_y_max :: proc(arena: []u8, match_at: int) -> bool {
	if match_at < 0 || match_at+0x8EB1 > len(arena) {return false}
	cVar2 := i8(6)
	for side in 0 ..< 2 {
		for index in 0 ..< 20 {
			at := 0x4796+side*0x22D8+index*0x1BE
			if at+0x104 > len(arena) {return false}
			if i8(arena[at+0x19]) < 0 {continue}
			if role_query(arena, match_at, at) == 1 {continue}
			y := i8(arena[at+0x103])
			if cVar2 < y {cVar2 = y}
		}
	}
	arena[match_at+0x8EB0] = u8(i32(cVar2)-1)
	return true
}
