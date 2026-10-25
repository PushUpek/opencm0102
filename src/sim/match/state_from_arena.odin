package match

import g "../geometry"

// Arena → Role_State / neighbor cells (infrastructure for the dispatcher and
// the 006BCE80 neighbor path).
//
// Players: i < 20 → side 0 (0x4796 + i*0x1BE), i >= 20 → side 1
// (0x6A6E + (i-20)*0x1BE). Fields map directly: +0x19 slot, +0x1A alternate,
// +0x20 field, +0x2B busy, +0x102/3 x/y. Every match participant has
// has_match = 1 (the game never clears the record inside a match).
// Tactics come from the u16 tables at match+0x8EBC/+0x8EC0.
// cached is not used by 006BCE80 and stays 0.
//
// Cells: 0x215E + (y + x*12)*0x5A, per side count at +side+0x58 and up to 11
// FIXTURE_BASE pointers at +side*0xB*4 + k*4; the ids are the 0..39 player
// indices.

Arena_State :: struct {
	ok: bool,
	state: g.Role_State,
}

arena_state :: proc(arena: []u8) -> (out: Arena_State) {
	if len(arena) < 0x6A6E+20*0x1BE {return {}}
	for side in 0 ..< 2 {
		pointer := read_u32(arena, 0x8EBC+side*4)
		if pointer < FIXTURE_BASE {return {}}
		table := int(pointer-FIXTURE_BASE)
		if table+22 > len(arena) {return {}}
		for slot in 0 ..< 11 {
			out.state.tactics[side][slot] = read_u16(arena, table+slot*2)
		}
	}
	for index in 0 ..< 40 {
		side := index/20
		at := 0x4796+side*0x22D8+(index%20)*0x1BE
		if at+0x104 > len(arena) {return {}}
		p: g.Role_Player
		p.side = i8(side)
		p.slot = i8(arena[at+0x19])
		p.alternate_slot = i8(arena[at+0x1A])
		p.field_20 = i8(arena[at+0x20])
		p.busy = arena[at+0x2B]
		p.x = i8(arena[at+0x102])
		p.y = i8(arena[at+0x103])
		p.has_match = 1
		out.state.players[index] = p
	}
	out.ok = true
	return out
}

Arena_Cells :: struct {
	ok: bool,
	cells: [2][108]g.Neighbor_Cell,
}

@(private)
cell_player_index :: proc(pointer: u32) -> (int, bool) {
	if pointer == 0 {return 0, false}
	offset := int(pointer-FIXTURE_BASE)
	if offset < 0 {return 0, false}
	if offset >= 0x6A6E {
		delta := offset-0x6A6E
		if delta%0x1BE != 0 {return 0, false}
		index := delta/0x1BE
		if index < 20 {return 20+index, true}
		return 0, false
	}
	delta := offset-0x4796
	if delta < 0 || delta%0x1BE != 0 {return 0, false}
	index := delta/0x1BE
	if index < 20 {return index, true}
	return 0, false
}

arena_cells :: proc(arena: []u8) -> (out: Arena_Cells) {
	if len(arena) < 0x215E+108*0x5A {return {}}
	for y in 0 ..< 12 {
		for x in 0 ..< 9 {
			cell_at := 0x215E+(y+x*12)*0x5A
			for side in 0 ..< 2 {
				count := i8(arena[cell_at+side+0x58])
				if count < 0 || count > 11 {return {}}
				out.cells[side][y+x*12].count = count
				for k in 0 ..< int(count) {
					pointer := read_u32(arena, cell_at+side*0xB*4+k*4)
					index, valid := cell_player_index(pointer)
					if !valid {return {}}
					out.cells[side][y+x*12].ids[k] = u8(index)
				}
			}
		}
	}
	out.ok = true
	return out
}
