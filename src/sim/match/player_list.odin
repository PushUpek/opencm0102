package match

// 006BD760 — build the active-player list (221 B).
//
// For each of 20 indices the original draws rng(2) to pick which side is
// appended first (side = draw*20), then appends the other side. A player is
// eligible when slot >= 0. Entries are FIXTURE_BASE pointers stored at
// match+0x8F7E + count*4; the count lives at match+0x8EB8.
//
// The qsort call 00945333 with the comparator at 0x006BD840 and the global
// DAT_00B67A64 write are explicit boundaries: the port returns the list and
// writes the unsorted array/count only.

PLAYER_LIST_BASE :: 0x8F7E
PLAYER_LIST_COUNT :: 0x8EB8
PLAYER_LIST_SORT :: 0x00945333

Player_List :: struct {
	ok: bool,
	count: int,
	list: [40]int, // arena offsets in pre-sort order
	sort_boundary: u32,
	global_write: bool,
}

build_player_list :: proc(arena: []u8, rng: proc "contextless" (int) -> int) -> (out: Player_List) {
	if len(arena) < PLAYER_LIST_BASE+40*4 {return {}}
	out.sort_boundary = PLAYER_LIST_SORT
	out.global_write = true
	count := 0
	for index in 0 ..< 20 {
		first := 0
		if rng(2) != 0 {first = 20}
		order := [2]int{first, 20-first}
		for side_index in order {
			at := 0x4796+side_index*0x1BE+index*0x1BE
			if i8(arena[at+0x19]) < 0 {continue}
			if count >= 40 {return {}}
			put_u32(arena, PLAYER_LIST_BASE+count*4, FIXTURE_BASE+u32(at))
			out.list[count] = at
			count += 1
		}
	}
	arena[PLAYER_LIST_COUNT] = u8(count)
	out.count = count
	out.ok = true
	return out
}
