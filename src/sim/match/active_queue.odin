package match

// Raw active-player queue used by 006B98C0:
//   count at match+0x8EB8 (signed byte, max 0x16)
//   pointers at match+0x8F7E, each to a 446-byte player object.
// This module only models the container; the 007103E0 body and its effects
// remain outside it.

Active_Queue :: struct {
	count: int,
	slots: [22]u32,
}

queue_from_arena :: proc(arena: []u8) -> (Active_Queue, bool) {
	count := int(i8(arena[0x8eb8]))
	if count < 0 || count > 22 {return {}, false}
	q := Active_Queue{count = count}
	for i in 0..<count {
		pointer := read_u32(arena, 0x8f7e+i*4)
		if pointer < FIXTURE_BASE {return {}, false}
		at := int(pointer - FIXTURE_BASE)
		if at < PLAYERS || at+STRIDE > ARENA_LEN {return {}, false}
		if (at-PLAYERS) % STRIDE != 0 || (at-PLAYERS)/STRIDE >= 40 {return {}, false}
		q.slots[i] = pointer
	}
	return q, true
}

queue_append :: proc(q: ^Active_Queue, pointer: u32) -> bool {
	if q.count >= 22 {return false}
	q.slots[q.count] = pointer
	q.count += 1
	return true
}
