package match

// Port of 006BD930 (2 025 B) — the period state machine.
//
// Branches 495 (half-time), 990 (second-half end: full time or extra time),
// 1155 (extra-time half-time/full-time) and 1320 (extra-time end: markers or
// ratings update) are ported, including the score-dependent decisions from the
// scoreboard object at match+0x4792 (+0x38 flags, +0x43/+0x44 ninety-minute
// score, +0x4B/+0x4C handicap bytes, +0x47/+0x48 extra-time score).
//
// Boundaries: 006BE120 (two calls), 006CE460(period), 40x 006F5810 and the
// 006D6F70 commentary request are returned as Period_Effects; 006F0970
// (possession release) is reported as a flag. No effect is executed here.
// Periods 2..494, 496..989, 991..1154, 1156..1319 and >1320 reach the original
// error call 00944C9F and are reported as Unported.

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
	next_side: i8, // +8EB6
	meta_flags: u16,
	home, away, previous_home, previous_away: i8,
	score_90_home, score_90_away: i8, // meta+0x43/+0x44
	cvar1: i8, // meta+0x4B
	score_c: i8, // meta+0x4C
	has_possession: bool,
}

// Calls the original makes around the transition. The caller may execute them;
// the port itself only reports them.
Period_Effects :: struct {
	marker: u8, // match+0x8EB3 (0, 1 or 4)
	commentary: u16, // 0x20F1 / 0x20F2 / 0x20F3
	player_resets: u8, // 006F5810 calls, 40 per team loop
	reset_arg: u8, // 006F5810 argument
	ratings_updates: u8, // 006BE120 calls (0 or 2)
	period_reset: i16, // 006CE460 argument
	period_reset_called: bool,
	possession_release: bool, // 006F0970 when +0xF582 was set
	next_side_after: i8, // +8EB6 after the toggle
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
	effects: Period_Effects,
}

toggle_side :: proc(side: i8) -> i8 {return side == 0 ? 1 : 0}

period_transition :: proc(p: ^Period_State) -> Period_Result {
	none := Period_Result{
		kind = .None,
		code = 0,
		period = p.period,
		clock = p.clock,
		state = p.state,
		side = p.side,
		period_byte = p.period_byte,
	}
	if p.state == 5 {return none}
	switch p.period {
	case 0, 1:
		return {kind = .None, code = 4, period = p.period, clock = p.clock, state = p.state, side = p.side}
	case 495:
		if i32(p.clock) <= i32(p.period_byte) + 495 {return none}
		return {
			kind = .HalfTime,
			code = 1,
			period = 990,
			clock = 495,
			state = 8,
			side = p.next_side,
			address = 0x006bde5c,
			reason = "half-time: 0x20F1 commentary, 006CE460(990) and 40x 006F5810(0) are boundaries",
			effects = {
				commentary = 0x20F1,
				period_reset = 990,
				period_reset_called = true,
				player_resets = 40,
				reset_arg = 0,
				possession_release = p.has_possession,
				next_side_after = toggle_side(p.next_side),
			},
		}
	case 990:
		if i32(p.clock) <= i32(p.period_byte) + 990 {return none}
		return second_half_end(p)
	case 1155:
		if p.flag_1a8 != 0 {
			return {
				kind = .FullTime,
				code = 4,
				period = 1,
				clock = p.clock,
				state = 8,
				side = p.side,
				address = 0x006bdfe5,
				reason = "extra-time full time after +0x1A8: 40x 006F5810(1) and 006CE460(1) are boundaries",
				effects = {
					player_resets = 40,
					reset_arg = 1,
					period_reset = 1,
					period_reset_called = true,
					ratings_updates = 2,
				},
			}
		}
		if i32(p.clock) <= i32(p.period_byte) + 1155 {return none}
		return {
			kind = .ExtraTime,
			code = 3,
			period = 1320,
			clock = 1155,
			state = 8,
			side = p.next_side,
			address = 0x006bdfe5,
			reason = "extra-time half-time: 0x20F3 commentary and 006F0970 are boundaries",
			effects = {
				commentary = 0x20F3,
				possession_release = p.has_possession,
				next_side_after = toggle_side(p.next_side),
			},
		}
	case 1320:
		if p.flag_1a8 == 0 && i32(p.clock) <= i32(p.period_byte) + 1320 {return none}
		marker, ratings := extra_time_end_marker(p)
		return {
			kind = .FullTime,
			code = 4,
			period = 1,
			clock = p.clock,
			state = 8,
			side = p.side,
			address = 0x006bdfe5,
			reason = "extra-time end: 40x 006F5810(1) and 006CE460(1) are boundaries",
			effects = {
				marker = marker,
				ratings_updates = ratings,
				player_resets = 40,
				reset_arg = 1,
				period_reset = 1,
				period_reset_called = true,
			},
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
		address = 0x00944c9f,
		reason = "period value reaches the original error call",
	}
}

@(private)
full_time_end :: proc(p: ^Period_State, marker: u8) -> Period_Result {
	ratings: u8 = 2
	if marker != 0 {ratings = 0}
	return {
		kind = .FullTime,
		code = 4,
		period = 0,
		clock = p.clock,
		state = 8,
		side = p.side,
		address = 0x006bde5c,
		reason = "full-time: 006BE120, 40x 006F5810(1) and 006CE460(0) are boundaries",
		effects = {
			marker = marker,
			ratings_updates = ratings,
			player_resets = 40,
			reset_arg = 1,
			period_reset = 0,
			period_reset_called = true,
		},
	}
}

@(private)
extra_time_start :: proc(p: ^Period_State) -> Period_Result {
	return {
		kind = .ExtraTime,
		code = 2,
		period = 1155,
		clock = 990,
		state = 8,
		side = p.next_side,
		address = 0x006bde5c,
		reason = "extra time: 0x20F2 commentary, 006CE460(990) and 006F0970 are boundaries",
		effects = {
			commentary = 0x20F2,
			period_reset = 990,
			period_reset_called = true,
			possession_release = p.has_possession,
			next_side_after = toggle_side(p.next_side),
		},
	}
}

// 990: flags bit 2 allows extra time. Without it the score/handicap comparison
// only selects the 0x8EB3 marker (4 or 1) before the ratings update.
@(private)
second_half_end :: proc(p: ^Period_State) -> Period_Result {
	flags := p.meta_flags
	c1 := i32(p.cvar1)
	home := i32(p.home)
	away := i32(p.away)
	against := i32(p.score_c) + away
	if flags & 2 != 0 {
		if p.cvar1 == -1 {
			if home != away {return full_time_end(p, 0)}
			return extra_time_start(p)
		}
		if home+c1 != against {return full_time_end(p, 0)}
		if flags&4 == 0 && p.away != p.cvar1 && flags&0x4000 == 0 {return full_time_end(p, 0)}
		return extra_time_start(p)
	}
	marker: u8 = 0
	if p.cvar1 == -1 || flags&4 != 0 || p.away == p.cvar1 || home+c1 != against {
		if flags&1 != 0 && home+c1 == against {
			marker = 4
		} else if flags&0x20 != 0 && home+c1 == against {
			marker = 1
		}
	}
	return full_time_end(p, marker)
}

// 1320: marker/ratings decision. +0x47/+0x48 hold the extra-time score just
// copied from +0xF5BD/+0xF5F3, +0x43/+0x44 the ninety-minute score.
@(private)
extra_time_end_marker :: proc(p: ^Period_State) -> (marker: u8, ratings: u8) {
	flags := p.meta_flags
	c1 := i32(p.cvar1)
	et_home := i32(p.home)
	et_away := i32(p.away)
	diff := et_home-i32(p.score_90_home) != et_away-i32(p.score_90_away)
	against := i32(p.score_c) + et_away
	level := false
	if p.cvar1 == -1 {
		level = flags&0x21 != 0
	} else if flags&0x4000 == 0 {
		level = et_home+c1 == against && flags&0x21 != 0
	} else {
		level = et_home+c1 == against && et_away == c1 && flags&0x21 != 0
	}
	if flags&1 == 0 || diff || !level {
		if flags&0x20 == 0 || diff || !level {
			return 0, 2
		}
		return 1, 0
	}
	return 4, 0
}

@(private)
period_meta_ptr :: proc(a: []u8) -> int {
	pointer := read_u32(a, 0x4792)
	if pointer < FIXTURE_BASE {return -1}
	at := int(pointer - FIXTURE_BASE)
	if at < 0 || at+0x4D > ARENA_LEN {return -1}
	return at
}

@(private)
period_meta_byte :: proc(a: []u8, at: int) -> i8 {
	meta := period_meta_ptr(a)
	if meta < 0 {return 0}
	return i8(a[meta+at])
}

@(private)
period_meta_flags :: proc(a: []u8) -> u16 {
	meta := period_meta_ptr(a)
	if meta < 0 {return 0}
	return read_u16(a, meta+0x38)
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
		score_90_home = period_meta_byte(a, 0x43),
		score_90_away = period_meta_byte(a, 0x44),
		cvar1 = period_meta_byte(a, 0x4B),
		score_c = period_meta_byte(a, 0x4C),
		has_possession = read_u32(a, 0xf582) != 0,
	}
}

// Score copies performed by 006BD930:
//   period 990  -> meta+0x43/+0x44
//   period 495  -> meta+0x45/+0x46
//   period 1155/1320 -> meta+0x47/+0x48
// The score bytes are match+0xF5BD/+0xF5F3. Returns false on bad pointers.
copy_period_scores :: proc(arena: []u8, period: i16) -> bool {
	meta := period_meta_ptr(arena)
	if meta < 0 {return false}
	base := 0
	switch period {
	case 990: base = 0x43
	case 495: base = 0x45
	case 1155, 1320: base = 0x47
	case: return false
	}
	arena[meta+base] = arena[0xf5bd]
	arena[meta+base+1] = arena[0xf5f3]
	return true
}
