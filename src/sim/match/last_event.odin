package match

// 006BBA80 — last-event/commentary selector (211 B, one nested RNG(200)).
//
// Returns 1 (no event), 2 (keep/accept the pending event), and clears the
// commentary slot when the 200-bound draw is non-zero. The pending player is an
// arena offset (match+0x4761), consistent with commentary_slot_write.

last_event_code :: proc(match: []u8, rng: proc "contextless" (int) -> int) -> (code: u8, ok: bool) {
	if match[0x475A] == 0 {return 1, true}
	pending := int(read_u32(match, 0x4761))
	if pending == 0 {return 1, true}
	if pending < 0 || pending+0x28 >= len(match) {return 0, false}
	if i8(match[pending+0x27]) == i8(match[0x8EAE]) {return 2, true}
	if match[0x475A] != 8 {
		y := i8(match[0x475C])
		x := i8(match[0x475B])
		in_zone := false
		if i8(match[0x8EAE]) == 0 {
			in_zone = 1 < x && x < 7 && 9 < y && y < 12
		} else {
			in_zone = 1 < x && x < 7 && y > -1 && y < 2
		}
		if in_zone {return 2, true}
	}
	if rng(200) == 0 {return 2, true}
	put_u16(match, 0x475F, 0xFFFF)
	put_u32(match, 0x4761, 0)
	put_u32(match, 0x4765, 0)
	match[0x4769] = 0
	match[0x475A] = 0
	match[0x475B] = 0xFF
	match[0x475C] = 0xFF
	match[0x475D] = 0xFF
	match[0x475E] = 0xFF
	return 1, true
}
