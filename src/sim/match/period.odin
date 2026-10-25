package match

// Static port of the normal period transitions in 006BD930.
// Half-time:  period 495, clock > 495 + +8EB7  -> code 1, period 990, clock 495.
// Full-time:  period 990, clock > 990 + +8EB7  -> code 4, period 0.
// Extra time (1155/1320) and the score-dependent extra-time/penalty branches
// are explicit boundaries: no effect is invented for them.

Period_Kind :: enum {
	None,
	HalfTime,
	FullTime,
	ExtraTime,
	Unported,
}

Period_State :: struct {
	period, clock: i16,
	period_byte: i8,
	state: i8, // +8EB2
	flag_1a8: i8,
	side: i8,
	next_side: i8,
	meta_flags: u16,
	home, away, previous_home, previous_away: i8,
}

Period_Result :: struct {
	kind: Period_Kind,
	code: u8,
	period, clock: i16,
	state: i8,
	side: i8,
	period_byte: i8,
	address: u32,
	reason: string,
}

period_transition :: proc(p: ^Period_State) -> Period_Result {
	if p.state == 5 {
		return {kind = .None, code = 0, period = p.period, clock = p.clock, state = p.state, side = p.side, period_byte = p.period_byte}
	}
	switch p.period {
	case 0, 1:
		return {kind = .None, code = 4, period = p.period, clock = p.clock, state = p.state, side = p.side, period_byte = p.period_byte}
	case 495:
		if i32(p.clock) <= i32(p.period_byte) + 495 {
			return {kind = .None, code = 0, period = p.period, clock = p.clock, state = p.state, side = p.side, period_byte = p.period_byte}
		}
		return {
			kind = .HalfTime,
			code = 1,
			period = 990,
			clock = 495,
			state = 8,
			side = p.next_side,
			period_byte = 0,
			address = 0x006bde5c,
			reason = "half-time: 006CE460(0x3DE) and player resets are not executed",
		}
	case 990:
		if i32(p.clock) <= i32(p.period_byte) + 990 {
			return {kind = .None, code = 0, period = p.period, clock = p.clock, state = p.state, side = p.side, period_byte = p.period_byte}
		}
		return {
			kind = .FullTime,
			code = 4,
			period = 0,
			clock = p.clock,
			state = 8,
			side = p.side,
			period_byte = 0,
			address = 0x006bde5c,
			reason = "full-time: score copy, player resets and 006CE460(0) are not executed",
		}
	case 1155:
		if i32(p.clock) <= i32(p.period_byte) + 1155 {
			return {kind = .None, code = 0, period = p.period, clock = p.clock, state = p.state, side = p.side, period_byte = p.period_byte}
		}
		return {
			kind = .ExtraTime,
			code = 3,
			period = 1320,
			clock = 1155,
			state = 8,
			side = p.next_side,
			period_byte = 0,
			address = 0x006bdfe5,
			reason = "end of extra-time first half: 0x20F3 commentary and 006CE460(1) are not executed",
		}
	case 1320:
		if p.flag_1a8 == 0 && i32(p.clock) <= i32(p.period_byte) + 1320 {
			return {kind = .None, code = 0, period = p.period, clock = p.clock, state = p.state, side = p.side, period_byte = p.period_byte}
		}
		return {
			kind = .Unported,
			code = 0,
			period = p.period,
			clock = p.clock,
			state = p.state,
			side = p.side,
			period_byte = p.period_byte,
			address = 0x006bdfe5,
			reason = "penalty branch and score-dependent extra-time effects are not ported",
		}
	}
	return {
		kind = .Unported,
		code = 0,
		period = p.period,
		clock = p.clock,
		state = p.state,
		side = p.side,
		period_byte = p.period_byte,
		address = 0x006bde5c,
		reason = "period value outside the ported branches",
	}
}

@(private)
period_meta_flags :: proc(a: []u8) -> u16 {
	pointer := read_u32(a, 0x4792)
	if pointer < FIXTURE_BASE {return 0}
	at := int(pointer - FIXTURE_BASE)
	if at+0x3a > ARENA_LEN {return 0}
	return read_u16(a, at+0x38)
}

period_from_state :: proc(s: ^Match_State) -> Period_State {
	a := s.fixture.arena[:]
	return Period_State{
		period = i16(read_u16(a, 0x8ed4)),
		clock = s.clock,
		period_byte = i8(a[0x8eb7]),
		state = i8(a[0x8eb2]),
		flag_1a8 = i8(a[0x1a8]),
		side = i8(a[0x8eae]),
		next_side = i8(a[0x8eb6]),
		meta_flags = period_meta_flags(a),
		home = i8(a[0xf5bd]),
		away = i8(a[0xf5f3]),
	}
}

// Score copies performed by 006BD930:
//   period 990  -> meta+0x43/+0x44
//   period 495  -> meta+0x45/+0x46
//   period 1155/1320 -> meta+0x47/+0x48
// The score bytes are match+0xF5BD/+0xF5F3. Returns false on bad pointers.
copy_period_scores :: proc(arena: []u8, period: i16) -> bool {
	pointer := read_u32(arena, 0x4792)
	if pointer < FIXTURE_BASE {return false}
	at := int(pointer - FIXTURE_BASE)
	if at < 0 || at+0x49 > ARENA_LEN {return false}
	base := 0
	switch period {
	case 990: base = 0x43
	case 495: base = 0x45
	case 1155, 1320: base = 0x47
	case: return false
	}
	arena[at+base] = arena[0xf5bd]
	arena[at+base+1] = arena[0xf5f3]
	return true
}
