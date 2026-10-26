package match

// 00716630 — final commentary decision after a successful cell resolution.
//
//   if candidate == 0: return 0
//   u16[match+0x198] = state
//   if param_1 < 2 || rng(5) == 0:
//       if param_1 >= -1: queue(uVar9, actor[0x2E], side, candidate[0x2E], side)
//   else:
//       if i8[match+0x1A3] < rng(3) + 2: queue(uVar9, ...)
//       else: queue(0x210C, -1, side, -1, -1); param_1 = -0x32
//
// The queue call itself is reported (code + the 0x2E/side bytes), not executed.

Final_Commentary :: struct {
	ok: bool,
	queued: bool,
	code: u16,
	first_2e: i8,
	second_2e: i8,
	side: i8,
	param_after: i8,
	boundary: u32,
}

FINAL_QUEUE :: 0x006D6F70

final_commentary :: proc(
	arena: []u8,
	match_at: int,
	actor_at: int,
	candidate_at: int,
	code: u16,
	state: u16,
	param: i8,
	rng: proc "contextless" (int) -> int,
) -> (out: Final_Commentary) {
	if candidate_at <= 0 || match_at < 0 || match_at+0x1A4 > len(arena) {return {}}
	out.ok = true
	out.param_after = param
	put_u16(arena, match_at+0x198, state)
	if param < 2 || rng(5) == 0 {
		if param >= -1 {
			out.queued = true
			out.code = code
			out.first_2e = i8(arena[actor_at+0x2E])
			out.second_2e = i8(arena[candidate_at+0x2E])
			out.side = i8(arena[actor_at+0x27])
			out.boundary = FINAL_QUEUE
		}
		return out
	}
	count := i8(arena[match_at+0x1A3])
	if i32(count) < i32(rng(3))+2 {
		if param >= -1 {
			out.queued = true
			out.code = code
			out.first_2e = i8(arena[actor_at+0x2E])
			out.second_2e = i8(arena[candidate_at+0x2E])
			out.side = i8(arena[actor_at+0x27])
			out.boundary = FINAL_QUEUE
		}
		return out
	}
	out.queued = true
	out.code = 0x210C
	out.first_2e = -1
	out.second_2e = -1
	out.side = i8(arena[actor_at+0x27])
	out.param_after = -0x32
	out.boundary = FINAL_QUEUE
	return out
}
