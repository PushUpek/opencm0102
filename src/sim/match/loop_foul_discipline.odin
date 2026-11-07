package match
import n "../numeric"
import r "../random"

// 006EAB60: discipline decision for a foul. The only caller (006CFD40, reached
// from 00716CCF) passes foul type 6 and flag 0; the this pointer is
// match+0xF5B2, the referee record token sits at +4 and the match base
// pointer at +0. Card codes written to the caller's out byte: 2 first
// yellow, 3 second yellow, 4 serious foul, 9 warning.
@(private)
w8 :: proc(v: i32) -> i32 {return i32(transmute(i8)(u8(u32(v) & 0xff)))}

foul_card_rating_delta :: proc(a: []u8, pc: n.Precision) -> (delta: i16, ok: bool) {
	minute := i32(i16(read_u16(a, 0x8ED0))) / 11
	scale, scale_ok := n.sb_f32(0x3F800000)
	if !scale_ok {return 0, false}
	if minute > 45 {
		forty_five, forty_five_ok := n.sb_f32(0x42340000)
		if !forty_five_ok {return 0, false}
		quotient, quotient_ok := n.sb_div(forty_five, n.sb_int(minute), pc)
		if !quotient_ok {return 0, false}
		scale = quotient
	}
	minus_two_twenty_five, minus_ok := n.sb_f32(0xC3610000)
	if !minus_ok {return 0, false}
	value := n.sb_mul(scale, minus_two_twenty_five, pc)
	return i16(n.sb_ftol(value)), true
}

foul_discipline :: proc(s: ^Match_State, table: []i32, p: int, foul_type: u8, flag: u8) -> (out: u8, ok: bool) {
	a := s.fixture.arena[:]
	pc := s.model.precision
	roll, roll_ok := r.bounded(&s.model.random, table, i32(a[p+0x14]), pc)
	if !roll_ok {return 0, false}
	severity := i32(i8(roll))
	referee := read_u32(a, 0xF5B6)
	referee_record: []u8
	if referee != 0 {
		record, known := loop_record(a, referee, 0x29)
		if !known {return 0, false}
		referee_record = record
		attribute := i8(record[0x25])
		if attribute > 18 {
			severity = w8(severity + 2)
		} else if attribute > 12 {
			severity = w8(severity + 1)
		} else if attribute <= 2 {
			severity = w8(severity - 2)
		} else if attribute <= 6 {
			severity = w8(severity - 1)
		}
	}
	card_type: u8
	switch foul_type {
	case 1, 6:
		severity = w8(severity + 4)
		card_type = 5
	case 2:
		severity = w8(severity + 10)
		card_type = 8
	case 3:
		severity = w8(severity + 7)
		card_type = 1
	case 4, 5:
		severity = w8(severity + 100)
		card_type = 12
	}
	if a[p+0x24] != 0 {
		if referee == 0 {return 0, false}
		trial, trial_ok := r.bounded(&s.model.random, table, i32(i8(referee_record[0x24])), pc)
		if !trial_ok {return 0, false}
		if trial != 0 {return 9, true}
	}
	yellow_branch := foul_type == 1
	if !yellow_branch {
		red, red_ok := r.bounded(&s.model.random, table, 15, pc)
		if !red_ok {return 0, false}
		yellow_branch = severity <= red+7
	}
	allowed := i8(a[p+0x19]) >= 0 && flag == 0
	if yellow_branch {
		yellow, yellow_ok := r.bounded(&s.model.random, table, 3*i32(i8(a[p+0x24]))+5, pc)
		if !yellow_ok {return 0, false}
		if severity > yellow+2 {
			if !allowed {return 0, true}
			delta, delta_ok := foul_card_rating_delta(a, pc)
			if !delta_ok {return 0, false}
			rating := (u32(read_u16(a, p+0x35)) + (u32(i32(delta)) & 0xffff)) & 0xffff
			put_u16(a, p+0x35, u16(rating))
			if a[p+0x24] == 0 {
				a[p+0x24] = 1
				out = 2
			} else {
				a[p+0x24] = u8((u32(a[p+0x24]) + 1) & 0xff)
				out = 3
			}
			total := i32(i8(a[p+0x23])) + i32(i8(a[p+0x24]))
			if total == 1 {
				a[p+0x25] = card_type
			} else if total != 0 {
				a[p+0x26] = card_type
			}
			return out, true
		}
		if !allowed {return 0, true}
		return 9, true
	}
	if allowed {
		rating := (u32(read_u16(a, p+0x35)) + 0xfc18) & 0xffff
		put_u16(a, p+0x35, u16(rating))
		total := i32(i8(a[p+0x23])) + i32(i8(a[p+0x24]))
		if total == 0 {
			a[p+0x25] = card_type
		} else {
			a[p+0x26] = card_type
		}
		return 4, true
	}
	if card_type == 0x0C || card_type == 8 {
		total := i32(i8(a[p+0x23])) + i32(i8(a[p+0x24]))
		if total < 2 {
			a[p+0x25] = card_type
		} else if total != 0 {
			a[p+0x26] = card_type
		}
	}
	return 0, true
}
