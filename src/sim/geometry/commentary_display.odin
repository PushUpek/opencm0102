package geometry

COMMENTARY_RING_BYTES :: 0xD8
COMMENTARY_ENTRY_BYTES :: 14

Commentary_Display_Template :: struct {
	code: u16,
	variant: i16,
	text: []u8,
}

Commentary_Display_Take :: struct {
	slot: int,
	found, reset_period: bool,
}

// 006D78B0 advances the display cursor and marks the next text fragment.
// The renderer receives the returned slot after these writes.
commentary_display_take :: proc(queue: []u8, templates: []Commentary_Display_Template) -> (out: Commentary_Display_Take, ok: bool) {
	if len(queue) < COMMENTARY_RING_BYTES {return}
	if queue[5] == 0 {return out, true}
	write, end, slot := int(commentary_word(queue, 8)), int(commentary_word(queue, 10)), int(commentary_word(queue, 12))
	if write < 0 || write >= 12 || end < 0 || end >= 12 || slot < 0 || slot >= 12 {return}
	advance :: proc(queue: []u8, write, end, slot: int) -> (next: int, reset_period: bool) {
		next = (slot+1)%12
		commentary_put(queue, 12, i16(next))
		at := 0x30+next*COMMENTARY_ENTRY_BYTES
		queue[at+13] = 255
		commentary_put(queue, at, i16(u16(commentary_word(queue, at))&0x7FFF))
		if next == write || next == end {queue[5] = 0}
		return next, next == write
	}
	at := 0x30+slot*COMMENTARY_ENTRY_BYTES
	for commentary_word(queue, at) == 0 {
		slot, out.reset_period = advance(queue, write, end, slot)
		if queue[5] == 0 {return out, true}
		at = 0x30+slot*COMMENTARY_ENTRY_BYTES
	}
	code := u16(commentary_word(queue, at))&0x7FFF
	variant := commentary_word(queue, at+2)
	template: []u8
	found := false
	for row in templates {
		if row.code == code && row.variant == variant {
			template = row.text
			found = true
			break
		}
	}
	if !found {return out, false}
	fragment := i8(queue[at+13])
	last_fragment := 0
	for byte in template {
		if byte == '|' {last_fragment += 1}
	}
	if last_fragment > 127 || fragment < -1 || int(fragment) >= last_fragment {return out, false}
	if last_fragment > 0 {
		if fragment != -1 {commentary_put(queue, at, i16(code|0x8000))}
		queue[at+13] = u8(fragment+1)
	}
	if int(fragment)+1 >= last_fragment {
		_, out.reset_period = advance(queue, write, end, slot)
	}
	out.slot, out.found = slot, true
	return out, true
}
