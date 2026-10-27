package match

// 00714D40 — entry prefix (port blokowy).
//
// Ported here: the -1 match-side branch with its rng(0x14) draw and the
// 006CFDA0 offside test, the 005B57C0 bit-4 flag, the 0xFFFF state write, the
// role query, and the fully portable offside path (006C2A40 grid cell +
// 006F46B0 grid move with state 0x68). Every remaining path reaches
// 006F09F0, which is the explicit boundary; the port records its x/y arguments
// and the 0x100 state instead of calling it.

Selection_Entry :: struct {
	ok: bool,
	boundary: u32,
	bit4: bool,
	role: u16,
	x: i8,
	y: i8,
	offside: bool,
}

SELECTION_ENTRY_ANGLE :: 0x006F09F0

selection_entry :: proc(arena: []u8, player_at: int, rng: proc "contextless" (int) -> int, source: ^Match_Random_Source = nil) -> (out: Selection_Entry) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || match_at+0x8EB3 > len(arena) || player_at+0x199 > len(arena) {return {}}
	out.ok = true
	match_side := i8(arena[match_at+0x8EAE])
	last := -1
	if pointer := read_u32(arena, match_at+0xF57A); pointer >= FIXTURE_BASE {last = int(pointer-FIXTURE_BASE)}
	if match_side == -1 {
		if last == player_at {
			draw := match_roll(rng,source,0x14)
			if i32(draw)+i32(i8(arena[player_at+0x107])) != 0 {
				out.boundary = SELECTION_ENTRY_ANGLE
				out.x = i8(arena[match_at+0x8EA7])
				out.y = i8(arena[match_at+0x8EA8])
				put_u16(arena, player_at+0x198, 0x0100)
				return out
			}
		}
		offside, offside_ok := offside_flag(arena, match_at, player_at)
		if offside_ok && last < 0 && offside != 0 && i8(arena[match_at+0x1C5]) == 0 {
			out.boundary = SELECTION_ENTRY_ANGLE
			out.x = i8(arena[match_at+0x8EA7])
			out.y = i8(arena[match_at+0x8EA8])
			put_u16(arena, player_at+0x198, 0x0100)
			return out
		}
	}
	side := i8(arena[player_at+0x27])
	slot := i8(arena[player_at+0x19])
	if side < 0 || side > 1 || slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return {}}
	bits := arena[match_at+int(side)*TACTIC_FLAGS_STRIDE+TACTIC_BITS_OFFSET+ROLE_BITS_OFFSET+int(slot)]
	out.bit4 = bits&4 != 0
	put_u16(arena, player_at+0x198, 0xFFFF)
	out.role = role_query(arena, match_at, player_at)
	if i8(arena[match_at+0x8EA9]) == -1 && match_side != -1 {
		x, y, cell_ok := tactic_cell_for_player(arena, match_at, player_at)
		if !cell_ok {return {}}
		put_u16(arena, player_at+0x198, 0x0068)
		move := grid_move(arena, player_at, i8(x), i8(y))
		out.offside = move.ok
		out.x = i8(x)
		out.y = i8(y)
		return out
	}
	out.boundary = SELECTION_ENTRY_ANGLE
	out.x = i8(arena[match_at+0x8EA7])
	out.y = i8(arena[match_at+0x8EA8])
	return out
}
