package geometry

import r "../random"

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
	text: []u8,
}

Commentary_Glyph_Metrics :: struct {
	width_26_6, bearing_pixels, advance_16_16: i32,
}

// 005E5060 widens each byte and decodes #dddd# before measuring with 005B18A0.
commentary_text_width :: proc(text: []u8, glyphs: map[u16]Commentary_Glyph_Metrics) -> (i16, bool) {
	total: u32
	last: Commentary_Glyph_Metrics
	have_last := false
	for at := 0; at < len(text); {
		code := u16(text[at])
		at += 1
		if code == '#' && at+4 < len(text) && text[at+4] == '#' {
			number: u16
			valid := true
			for digit in text[at:at+4] {
				if digit < '0' || digit > '9' {
					valid = false
					break
				}
				number = number*10+u16(digit-'0')
			}
			if valid {
				code = number
				at += 5
			}
		}
		if code == 0 {break}
		glyph, found := glyphs[code]
		if !found {return 0, false}
		if have_last {total += u32(last.advance_16_16)}
		last = glyph
		have_last = true
	}
	if have_last {
		total += ((u32(last.width_26_6)+(u32(last.bearing_pixels)<<6))<<10)-1
	}
	return i16(transmute(i32)(total+0x8000)>>16), true
}

// 006DB2D0 chooses name mode 1 on a zero roll for a narrow fragment.
// The UI supplies the signed pixel width measured by 005E5AD0.
commentary_name_mode :: proc(width: i16, random: ^r.State, table: []i32, precision: r.Precision) -> (u8, bool) {
	if width >= 300 {return 5, true}
	draw, ok := r.bounded(random, table, 5, precision)
	if !ok {return 0, false}
	return draw == 0 ? 1 : 5, true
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
	last_fragment, start, finish := 0, 0, len(template)
	for byte, at in template {
		if byte != '|' {continue}
		if last_fragment == int(fragment) {start = at+1}
		if last_fragment == int(fragment)+1 {finish = at}
		last_fragment += 1
	}
	if last_fragment > 127 || fragment < -1 || int(fragment) >= last_fragment {return out, false}
	out.text = template[start:finish]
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

// Name-mode side effects for player substitutions. Color and referee markers
// leave the recorded width input intact and consume no random draws.
commentary_display_names :: proc(text, entry: []u8, glyphs: map[u16]Commentary_Glyph_Metrics,
	random: ^r.State, table: []i32, precision: r.Precision) -> (width_calls: int, ok: bool) {
	for at := 0; at < len(text); at += 1 {
		if text[at] != '<' {continue}
		//006D822B: <N> reads entry+9 and joins the same decimal formatter.
		if at+2 < len(text) && text[at+1] == 'N' && text[at+2] == '>' {
			at += 2
			continue
		}
		//006D81E9: <d> formats entry+9 (the <d1> form adds one).
		// This numeric expansion consumes no name-mode draw or width call.
		if at+2 < len(text) && text[at+1] == 'd' && text[at+2] == '>' {
			at += 2
			continue
		}
		if at+3 < len(text) && text[at+1] == 'd' && text[at+2] == '1' && text[at+3] == '>' {
			at += 3
			continue
		}
		// 006D8034: <t>/<T> expands the team name, without a name-mode roll.
		if at+2 < len(text) && (text[at+1] == 't' || text[at+1] == 'T') && text[at+2] == '>' {
			at += 2
			continue
		}
		//006D8043 chooses the opposing team for suffix2;006D8193..006D81E4
		// uppercases suffixc/C through0090C2D0. These team expansions leave
		// the original width input intact and draw no name-mode RNG.
		if at+3 < len(text) && (text[at+1] == 't' || text[at+1] == 'T') &&
			(text[at+2] == '1' || text[at+2] == '2' || text[at+2] == 'c' || text[at+2] == 'C') && text[at+3] == '>' {
			at += 3
			continue
		}
		if at+2 < len(text) && (text[at+1] == 'Y' || text[at+1] == 'O') && text[at+2] == '>' {
			at += 2
			continue
		}
		if at+3 < len(text) && (text[at+1] == 'R' || text[at+1] == 'r') && text[at+2] == 'f' && text[at+3] == '>' {
			at += 3
			continue
		}
		if at+3 >= len(text) || (text[at+1] != 'p' && text[at+1] != 'P') || text[at+3] != '>' {
			return 0, false
		}
		player_at: int
		switch text[at+2] {
		case '1': player_at = 5
		case '2': player_at = 7
		case: return 0, false
		}
		at += 3
		if entry[player_at] == 255 {continue}
		width, known := commentary_text_width(text, glyphs)
		if !known {return 0, false}
		if _, valid := commentary_name_mode(width, random, table, precision); !valid {return 0, false}
		width_calls += 1
	}
	return width_calls, true
}
