package match

// 006CFE10 (cm_action_entry) — risk scaling after the injury branch.
//
//   f = f32[player+0x4D] * 0.5 + 5000.0
//   if f <= 1000.0: f = 1000.0
//   risk = (10000.0 / f) * risk
//   attr = i8[club+0x2D]
//   if attr < 11: risk = ((attr - 10) * 0.1 + 1.0) * risk
//   else:         risk = attr * risk * 0.1
//
// The injury/recovery branch before this block (DAT_00b63D28, player+0x69)
// stays the boundary; this part only needs the arena and the club record.
// Binary64 arithmetic approximates the x87 sequence; the stored value is f32.

action_risk_scale :: proc(arena: []u8, player_at: int, risk: f32) -> (f32, bool) {
	if player_at < 0 || player_at+0x6E > len(arena) {return 0, false}
	energy := transmute(f32)read_u32(arena, player_at+0x4D)
	f := f64(energy)*0.5+5000.0
	if f <= 1000.0 {f = 1000.0}
	scaled := (10000.0/f)*f64(risk)
	club_pointer := read_u32(arena, player_at+0x6D)
	if club_pointer < FIXTURE_BASE {return 0, false}
	club := int(club_pointer-FIXTURE_BASE)
	if club+0x2E > len(arena) {return 0, false}
	attribute := i32(i8(arena[club+0x2D]))
	if attribute < 11 {
		scaled = (f64(attribute-10)*0.1+1.0)*scaled
	} else {
		scaled = f64(attribute)*scaled*0.1
	}
	return f32(scaled), true
}
