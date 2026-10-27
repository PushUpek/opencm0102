package match

import g "../geometry"
import rn "../numeric"
import r "../random"

// Arena → 006BCE80 (neighbor_choice_zero) input assembly.
//
// The subject is located from its pointer (side base + index*0x1BE);
// attribute_105/107 come from +0x105/+0x107. The original caller passes
// uninitialised locals as the incoming cell; the wrapper documents the choice
// of the subject's own cell instead, which only matters on the early
// "no attributes" return of the ported flags-0 path.

neighbor_from_arena :: proc(
	arena: []u8,
	player_at: int,
	state: r.State,
	table: []i32,
	precision: rn.Precision,
	flags: u8 = 0,
) -> (out: g.Neighbor_Result, ok: bool) {
	st := arena_state(arena)
	if !st.ok {return {}, false}
	cells := arena_cells(arena)
	if !cells.ok {return {}, false}
	side := i8(arena[player_at+0x27])
	if side < 0 || side > 1 {return {}, false}
	base := 0x4796+int(side)*0x22D8
	delta := player_at-base
	if delta < 0 || delta%0x1BE != 0 {return {}, false}
	local := delta/0x1BE
	if local < 0 || local >= 20 {return {}, false}
	input := g.Neighbor_Input{
		state = st.state,
		cells = cells.cells,
		subject_index = u8(int(side)*20+local),
		attribute_105 = arena[player_at+0x105],
		attribute_107 = arena[player_at+0x107],
		incoming_x = arena[player_at+0x102],
		incoming_y = arena[player_at+0x103],
		random = state,
		precision = precision,
		flags = flags,
		attribute_106 = arena[player_at+0x106],
		line_af = i8(arena[0x8EAF]),
		line_b0 = i8(arena[0x8EB0]),
		opposing_flags = read_u32(arena,0x9766+int(side==0)*0x18E3),
	}
	return g.neighbor_choice(input, table)
}
