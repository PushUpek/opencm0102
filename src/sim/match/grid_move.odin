package match

// 006F46B0 — occupancy-grid move for one player (620 B).
//
// The grid lives at match+0x215E with 0x5A-byte cells, 12 columns, indexed by
// (y + x*12). Per side each cell keeps a count byte at +side+0x58 and eleven
// player pointers at +side*0xB*4 + index*4. Moving a player already in the grid
// compacts the old cell (last slot into the removed slot, count - 1) and adjusts
// the displaced player's +0x28 index. The carrier also updates match+0x8EA7/8.
// The two fatal paths (count > 11 or 0) exit the original process; the port
// returns fatal instead of exiting.

Grid_Move :: struct {
	ok: bool,
	fatal: bool,
}

@(private)
grid_cell :: proc(arena: []u8, match_at: int, x, y: i8) -> (int, bool) {
	if x < 0 || y < 0 {return 0, false}
	index := i32(y)+i32(x)*12
	at := match_at+0x215E+int(index)*0x5A
	if at < 0 || at+0x5A > len(arena) {return 0, false}
	return at, true
}

grid_move :: proc(arena: []u8, player_at: int, new_x, new_y: i8) -> Grid_Move {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || player_at+0x104 > len(arena) {return {}}
	side := i8(arena[player_at+0x27])
	if side < 0 || side > 1 {return {}}
	x := i8(arena[player_at+0x102])
	y := i8(arena[player_at+0x103])
	if new_x == x && new_y == y {return {ok = true}}
	slot := i8(arena[player_at+0x28])
	pointer := FIXTURE_BASE+u32(player_at)

	if slot < 0 {
		cell, cell_ok := grid_cell(arena, match_at, new_x, new_y)
		if !cell_ok {return {}}
		count_at := cell+int(side)+0x58
		count := i8(arena[count_at])
		if count+1 > 11 {return {fatal = true}}
		arena[player_at+0x28] = u8(count)
		arena[count_at] = u8(count+1)
		put_u32(arena, cell+int(side)*0xB*4+int(count)*4, pointer)
	} else {
		old_cell, old_ok := grid_cell(arena, match_at, x, y)
		if !old_ok {return {}}
		new_cell, new_ok := grid_cell(arena, match_at, new_x, new_y)
		if !new_ok {return {}}
		old_count_at := old_cell+int(side)+0x58
		count := i8(arena[old_count_at])
		if count == 0 {return {fatal = true}}
		base := old_cell+int(side)*0xB*4
		put_u32(arena, base+int(slot)*4, read_u32(arena, base+int(count-1)*4))
		arena[old_count_at] = u8(count-1)
		moved := read_u32(arena, base+int(slot)*4)
		if moved >= FIXTURE_BASE {
			displaced := int(moved-FIXTURE_BASE)
			if displaced+0x29 <= len(arena) {arena[displaced+0x28] = u8(slot)}
		}
		new_count_at := new_cell+int(side)+0x58
		new_count := i8(arena[new_count_at])
		if new_count+1 > 11 {return {fatal = true}}
		arena[player_at+0x28] = u8(new_count)
		arena[new_count_at] = u8(new_count+1)
		put_u32(arena, new_cell+int(side)*0xB*4+int(new_count)*4, pointer)
	}

	arena[player_at+0x102] = u8(new_x)
	arena[player_at+0x103] = u8(new_y)
	carrier := read_u32(arena, match_at+0xF582)
	if carrier >= FIXTURE_BASE && int(carrier-FIXTURE_BASE) == player_at {
		arena[match_at+0x8EA7] = u8(new_x)
		arena[match_at+0x8EA8] = u8(new_y)
	}
	return {ok = true}
}
