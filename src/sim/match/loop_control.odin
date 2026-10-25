package match

// Control skeleton for the 006B98C0 loop: clock ticks + period transitions.
// Dispatch, queue body and 006CE460 are explicit boundaries; this is not a
// full match loop.

Loop_Control_Result :: struct {
	ticks: int,
	units: int,
	period_calls: int,
	kind: Period_Kind,
	address: u32,
	stopped: bool,
}

loop_control :: proc(clock: ^Clock_State, period: ^Period_State, ticks: int) -> Loop_Control_Result {
	out := Loop_Control_Result{}
	for _ in 0..<ticks {
		advance := advance_clock(clock, period, 1)
		out.ticks += advance.ticks
		out.units = int(clock.unit)
		out.period_calls += advance.period_calls
		if advance.kind != .None {
			out.kind = advance.kind
			out.address = advance.address
			out.stopped = true
			return out
		}
	}
	return out
}
