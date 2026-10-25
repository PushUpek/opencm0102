package match

// Static port of the clock control fragment of 006B98C0:
//   6B9E72 inc word [match+8ED2]
//   6B9E79 cmp word [match+8ED2],1 / jge
//   6B9E91 dec byte [esp+224]              (budget, handled by the caller)
//   6B9EB5 cmp dx,[match+8ED0]             (scheduled byte * 11)
//   6B9ED8 inc word [match+8ED0]; [8ED2]=0; call 006BD930
// The period helper and the 006CE460 call are explicit boundaries, not
// reimplemented here. No oracle yet: this is a static arithmetic port.

Clock_State :: struct {
	unit, sub, period: i16,
	period_boundary: i16,
	sched_byte: i8, // match+0xF638, -1 disables the check
	flag_1a8: i8,   // match+0x1A8, forces the slow branch
	flag_8ebb: i8,  // match+0x8EBB, calls 006CE460(0x3DE)
}

Clock_Kind :: enum {
	None,
	Period,
	ScheduledEnd,
	Flagged,
}

Clock_Result :: struct {
	kind: Clock_Kind,
	unit: i16,
	address: u32,
	code: u32,
	reason: string,
}

clock_tick :: proc(c: ^Clock_State) -> Clock_Result {
	c.sub += 1
	if c.sub <= 0 && c.flag_1a8 == 0 {
		return {kind = .None, unit = c.unit}
	}
	if c.sched_byte != -1 && i16(c.sched_byte)*11 < c.unit {
		return {
			kind = .ScheduledEnd,
			unit = c.unit,
			address = 0x006b9eb5,
			code = 0x217b,
			reason = "scheduled byte * 11 is below the clock; 006B98C0 returns 8 after 0x217b",
		}
	}
	if c.flag_8ebb != 0 {
		return {
			kind = .Flagged,
			unit = c.unit,
			address = 0x006ce460,
			code = 0x3de,
			reason = "006CE460(0x3DE) is not ported",
		}
	}
	c.unit += 1
	c.sub = 0
	return {
		kind = .Period,
		unit = c.unit,
		address = 0x006bd930,
		reason = "006BD930 period transition is not ported",
	}
}

// Clock view of the loaded fixture. The fixture's captured +8ED2 is -1 in the
// extracted decision case, so the first tick forces the slow branch.
clock_from_state :: proc(s: ^Match_State) -> Clock_State {
	a := s.fixture.arena[:]
	return Clock_State{
		unit = s.clock,
		sub = i16(read_u16(a, 0x8ed2)),
		period = i16(read_u16(a, 0x8ed4)),
		period_boundary = i16(read_u16(a, 0x8ed4)),
		sched_byte = i8(a[0xf638]),
		flag_1a8 = i8(a[0x1a8]),
		flag_8ebb = i8(a[0x8ebb]),
	}
}

// Compose the clock ticks with the ported period transitions. The caller owns
// both states; this stops at the first real period transition or unported
// boundary and never invents a period effect.
Clock_Advance :: struct {
	ticks, units, period_calls: int,
	kind: Period_Kind,
	address: u32,
	reason: string,
}

advance_clock :: proc(c: ^Clock_State, p: ^Period_State, ticks: int) -> Clock_Advance {
	out := Clock_Advance{}
	for _ in 0..<ticks {
		r := clock_tick(c)
		out.ticks += 1
		out.units = int(c.unit)
		if r.kind != .Period {continue}
		p.clock = c.unit
		pr := period_transition(p)
		out.period_calls += 1
		switch pr.kind {
		case .HalfTime, .FullTime, .ExtraTime:
			p.period = pr.period
			p.clock = pr.clock
			p.state = pr.state
			p.side = pr.side
			p.period_byte = pr.period_byte
			out.kind = pr.kind
			out.address = pr.address
			out.reason = pr.reason
			return out
		case .Unported:
			out.kind = .Unported
			out.address = pr.address
			out.reason = pr.reason
			return out
		case .None:
		}
	}
	return out
}
