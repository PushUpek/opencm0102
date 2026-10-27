package match

import r "../random"
import n "../numeric"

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

build_player_list :: proc(arena: []u8, rng: proc "contextless" (int) -> int, random: ^r.State = nil, table: []i32 = nil, pc: r.Precision = .Bits_24) -> (out: Player_List) {
	if len(arena) < PLAYER_LIST_BASE+40*4 {return {}}
	out.sort_boundary = PLAYER_LIST_SORT
	out.global_write = true
	count := 0
	for index in 0 ..< 20 {
		first := 0
		if random != nil {
			draw, valid := r.bounded(random, table, 2, pc);if !valid {return {}}
			if draw != 0 {first = 20}
		} else {if rng == nil {return {}};if rng(2) != 0 {first = 20}}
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

// 006BD840. The original comparator prioritizes the restart carrier, then
// match+91DE, then descending truncated weighted ability. No RNG is drawn.
@(private)
player_list_weight :: proc(a: []u8, p: int, pc: r.Precision) -> (i32, bool) {
	weight, valid := n.sb_f32(read_u32(a, p+0x4D));if !valid {return 0, false}
	v := n.sb_add(n.sb_mul(n.sb_int(i32(i16(read_u16(a, p+0x3B)))), n.sb_f64(0x3F747AE147AE147B), pc), n.sb_f64(0x3FE0000000000000), pc)
	v = n.sb_mul(n.sb_mul(n.sb_int(i32(i8(a[p+0x104]))+i32(i8(a[p+0x105]))), v, pc), weight, pc)
	return n.sb_ftol(v), true
}

@(private)
player_list_compare :: proc(a: []u8, left, right: int, pc: r.Precision) -> i32 {
	if a[0x8EB2] != 0 {
		carrier := read_u32(a, 0xF582)
		if FIXTURE_BASE+u32(left) == carrier {return -1}
		if FIXTURE_BASE+u32(right) == carrier {return 1}
	}
	priority := read_u32(a, 0x91DE)
	if FIXTURE_BASE+u32(left) == priority {return -1}
	if FIXTURE_BASE+u32(right) == priority {return 1}
	l, _ := player_list_weight(a, left, pc)
	right_weight, _ := player_list_weight(a, right, pc)
	return i32(u32(right_weight)-u32(l))
}

// 00945333/00945487 specialized for 4-byte pointers. Its tie permutation is
// observable in the action loop, so a host-library sort cannot substitute.
@(private)
player_list_qsort :: proc(a: []u8, list: []int, low, high: int, pc: r.Precision) {
	if high <= low {return}
	if high-low+1 <= 8 {
		for end := high; end > low; end -= 1 {
			largest := low
			for j in low+1..=end {if player_list_compare(a, list[j], list[largest], pc) > 0 {largest = j}}
			list[largest], list[end] = list[end], list[largest]
		}
		return
	}
	mid := low+(high-low+1)/2
	list[mid], list[low] = list[low], list[mid]
	l, h := low, high+1
	for {
		for {l += 1;if l > high || player_list_compare(a, list[l], list[low], pc) > 0 {break}}
		for {h -= 1;if h <= low || player_list_compare(a, list[h], list[low], pc) < 0 {break}}
		if h < l {break}
		list[l], list[h] = list[h], list[l]
	}
	list[low], list[h] = list[h], list[low]
	player_list_qsort(a, list, low, h-1, pc)
	player_list_qsort(a, list, l, high, pc)
}

sort_player_list :: proc(a: []u8, list: ^Player_List, pc: r.Precision) -> bool {
	if !list.ok || list.count < 0 || list.count > 40 {return false}
	for p in list.list[:list.count] {_, valid := player_list_weight(a, p, pc);if !valid {return false}}
	player_list_qsort(a, list.list[:], 0, list.count-1, pc)
	for p, j in list.list[:list.count] {put_u32(a, PLAYER_LIST_BASE+j*4, FIXTURE_BASE+u32(p))}
	list.sort_boundary = 0
	// DAT_00B67A64 is the comparator's match context, represented by a.
	list.global_write = false
	return true
}
