package match
import r "../random"

// 00716C90: reached protest after a special reception, with command 6.
// The discipline decision is 006EAB60; the caller maps its out byte to the
// final commentary code: 2 -> 0x1FF9 (first yellow), 3 -> 0x1FF7 (second
// yellow), 4 -> 0x1FF8 (serious foul), 9 -> 0x210A (warning). Codes 3 and 4
// continue into 006CDA20, which is still an explicit boundary.
loop_receive_foul_warning :: proc(s: ^Match_State, table: []i32, p: int) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	pc := s.model.precision
	message := loop_commentary_apply(s, table, p, {0x20DD, FIXTURE_BASE, u32(a[p+0x2E]), u32(a[p+0x27]), 255, 255, 0, 1})
	if !message.ok || message.boundary != 0 {return message}
	out, discipline_ok := foul_discipline(s, table, p, 6, 0)
	if !discipline_ok {return {subject=p}}
	code: u32
	switch out {
	case 0:
		return {ok = true, subject = p}
	case 2:
		code = 0x1FF9
	case 3:
		code = 0x1FF7
	case 4:
		code = 0x1FF8
	case:
		code = 0x210A
	}
	more, valid := r.bounded(&s.model.random, table, 8, pc)
	if !valid {return {subject=p}}
	if more != 0 {
		nation_roll, nation_ok := r.bounded(&s.model.random, table, 3, pc)
		if !nation_ok {return {subject=p}}
		if nation_roll != 0 {
			meta, meta_ok := loop_record(a, read_u32(a, 0x4792), 0x24)
			if !meta_ok {return {subject=p}}
			club, club_ok := loop_record(a, read_u32(meta, 0x1C+int(a[p+0x27]==0)*4), 0x57)
			if !club_ok {return {subject=p}}
			if token := read_u32(club, 0x53); token != 0 {
				nation, known := loop_record(a, token, 0x78)
				if !known {return {subject=p}}
				if nation[0x77] == 8 {
					message = loop_commentary_apply(s, table, p, {0x20F5, FIXTURE_BASE, 0, 0, 255, 255, 0, 1})
					if !message.ok || message.boundary != 0 {return message}
				}
			}
		}
		message = loop_commentary_apply(s, table, p, {0x2109, FIXTURE_BASE, u32(a[p+0x2E]), u32(a[p+0x27]), 255, 255, 0, 1})
		if !message.ok || message.boundary != 0 {return message}
	}
	message = loop_commentary_apply(s, table, p, {code, FIXTURE_BASE, u32(a[p+0x2E]), u32(a[p+0x27]), 255, 255, 0, 1})
	if !message.ok || message.boundary != 0 {return message}
	if out == 3 || out == 4 {return {ok = true, subject = p, boundary = 0x006CDA20}}
	return {ok = true, subject = p}
}
