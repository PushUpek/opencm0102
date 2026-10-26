package match

// 00716630 — action queue update after 006CFC60.
//
// The list lives at match+0xB1 with 11-byte entries (actor pointer +0, candidate
// pointer +4, delta +8, state +9, flag +10) and the count at match+0x1A3.
// If the actor is already present its delta byte (+8) is incremented; otherwise
// the entry is appended at count and the count grows by one.

QUEUE_ENTRY_BASE :: 0x00B1
QUEUE_ENTRY_STRIDE :: 0x0B
QUEUE_COUNT :: 0x01A3

queue_action_entry :: proc(
	arena: []u8,
	match_at: int,
	actor_at: int,
	candidate_at: int,
	state: i8,
	delta: i8,
	flag: i8,
) -> (appended: bool, index: int, ok: bool) {
	if match_at < 0 || match_at+QUEUE_COUNT+1 > len(arena) {return false, 0, false}
	count := int(i8(arena[match_at+QUEUE_COUNT]))
	if count < 0 || count > 63 {return false, 0, false}
	for i in 0 ..< count {
		entry := match_at+QUEUE_ENTRY_BASE+i*QUEUE_ENTRY_STRIDE
		pointer := read_u32(arena, entry)
		if pointer < FIXTURE_BASE || int(pointer-FIXTURE_BASE) != actor_at {continue}
		delta_at := entry+8
		if delta_at >= len(arena) {return false, 0, false}
		arena[delta_at] = u8(i32(i8(arena[delta_at]))+i32(delta))
		return false, i, true
	}
	entry := match_at+QUEUE_ENTRY_BASE+count*QUEUE_ENTRY_STRIDE
	if entry+QUEUE_ENTRY_STRIDE > len(arena) {return false, 0, false}
	put_u32(arena, entry, FIXTURE_BASE+u32(actor_at))
	put_u32(arena, entry+4, FIXTURE_BASE+u32(candidate_at))
	arena[entry+8] = u8(delta)
	arena[entry+9] = u8(state)
	arena[entry+10] = u8(flag)
	arena[match_at+QUEUE_COUNT] = u8(count+1)
	return true, count, true
}
