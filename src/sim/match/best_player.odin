package match

// 006D0F80 — best-player scan by a weighted score (280 B).
//
// columns = (u8[match+0x4792]'s byte +0x4D & 0xF) + 11, scanned for both sides
// from 0x4796 / 0x6A6E. A player is considered when slot >= 0 or
// field +0x20 != -1. Score (signed short arithmetic):
//   u8[+6]*0x23 + i16[+0x35] + (u8[+0x10] + u8[+0x0C]*2)*0x7D + u8[+3]*0x32
// float part = trunc(i16[+0x35] * 0.001)       # 0.001 @0x0096A350
// The best is replaced when it is the first or (score greater AND the previous
// float <= the new signed-short float). Finally the u32 at match+0x477A is set
// to the first dword of the record pointed to by best+0x69; a pointer outside
// the arena is reported as a boundary instead of being dereferenced.

Best_Player :: struct {
	ok: bool,
	found: bool,
	best: int,
	score: i16,
	float_part: i32,
	stored: u32,
	stored_ok: bool,
}

best_player_score :: proc(arena: []u8) -> (out: Best_Player) {
	if len(arena) < 0x8EA0 {return {}}
	score_pointer := read_u32(arena, 0x4792)
	if score_pointer < FIXTURE_BASE {return {}}
	score_at := int(score_pointer-FIXTURE_BASE)
	if score_at+0x4E > len(arena) {return {}}
	columns := i32(arena[score_at+0x4D]&0x0F)+11
	best := 0
	best_score := i16(0)
	best_float := i32(0)
	for side in 0 ..< 2 {
		base := 0x4796+side*0x22D8
		for index in 0 ..< int(columns) {
			at := base+index*0x1BE
			if at+0x104 > len(arena) {break}
			slot := i8(arena[at+0x19])
			field20 := i8(arena[at+0x20])
			if !(slot >= 0 || field20 != -1) {continue}
			float_part := i32(f64(i16(transmute(i16)read_u16(arena, at+0x35)))*0.001)
			raw := i32(u16(arena[at+6]))*0x23+
				i32(transmute(i16)read_u16(arena, at+0x35))+
				(i32(u16(arena[at+0x10]))+i32(u16(arena[at+0x0C]))*2)*0x7D+
				i32(u16(arena[at+3]))*0x32
			score := transmute(i16)u16(raw)
			if best == 0 || (best_score < score && best_float <= i32(transmute(i16)u16(u16(float_part)))) {
				best = at
				best_score = score
				best_float = float_part
			}
		}
	}
	out.ok = true
	if best == 0 {return out}
	out.found = true
	out.best = best
	out.score = best_score
	out.float_part = best_float
	record_pointer := read_u32(arena, best+0x69)
	if record_pointer < FIXTURE_BASE {return out}
	record_at := int(record_pointer-FIXTURE_BASE)
	if record_at+4 > len(arena) {return out}
	out.stored = read_u32(arena, record_at)
	put_u32(arena, 0x477A, out.stored)
	out.stored_ok = true
	return out
}
