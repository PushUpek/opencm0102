package match

import n "../numeric"

// 00713FC0 — entry prefix (port blokowy).
//
// Same shape as the 00714D40 prefix: 005B57C0 bit 4, state 0xFFFF, the
// +0x8EA9/+0x8EAE combinations, the rng(0x14) branch, the portable offside
// path (006C2A40 + 006F46B0) and the main distance gate:
//   ((side != 1 || y > 2) && (side != 0 || y < 9))
//   || ((x < 2 || x > 6) && distance_to_ball <= 2.0)
// When the gate opens the flow enters the cm_neighbor_choice block
// (006BCE80), which is the boundary here; otherwise it continues at
// 0x007143A7. Neither continuation is executed or faked.

SELECTION2_ANGLE :: 0x006F09F0
SELECTION2_NEIGHBOR :: 0x006BCE80
SELECTION2_CONTINUE :: 0x007143A7

Selection_Entry2 :: struct {
	ok: bool,
	boundary: u32,
	bit4: bool,
	neighbor_flags: u8,
	direction_action: i16,
	x: i8,
	y: i8,
	offside: bool,
}

selection_entry_2 :: proc(
	arena: []u8,
	player_at: int,
	distance_table: []f32,
	rng: proc "contextless" (int) -> int,
	source: ^Match_Random_Source = nil,
) -> (out: Selection_Entry2) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || match_at+0x8EB3 > len(arena) || player_at+0x199 > len(arena) {return {}}
	out.ok = true
	out.direction_action = -1
	side := i8(arena[player_at+0x27])
	slot := i8(arena[player_at+0x19])
	if side < 0 || side > 1 || slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return {}}
	bits := arena[match_at+int(side)*TACTIC_FLAGS_STRIDE+TACTIC_BITS_OFFSET+ROLE_BITS_OFFSET+int(slot)]
	out.bit4 = bits&4 != 0
	put_u16(arena, player_at+0x198, 0xFFFF)

	lab := false
	if i8(arena[match_at+0x8EA9]) == -1 {
		if i8(arena[match_at+0x8EAE]) != -1 {
			x, y, cell_ok := tactic_cell_for_player(arena, match_at, player_at)
			if !cell_ok {return {}}
			put_u16(arena, player_at+0x198, 0x0068)
			move := grid_move(arena, player_at, i8(x), i8(y))
			out.offside = move.ok
			out.x = i8(x)
			out.y = i8(y)
			return out
		}
		lab = true
	} else if i8(arena[match_at+0x8EAE]) == -1 {
		lab = true
	}
	if lab {
		last := -1
		if pointer := read_u32(arena, match_at+0xF57A); pointer >= FIXTURE_BASE {last = int(pointer-FIXTURE_BASE)}
		if last == player_at {
			draw := match_roll(rng, source, 0x14)
			if i32(draw)+i32(i8(arena[player_at+0x107])) != 0 {
				out.direction_action = 0x100
				out.boundary = SELECTION2_ANGLE
				out.x = i8(arena[match_at+0x8EA7])
				out.y = i8(arena[match_at+0x8EA8])
				return out
			}
		}
		offside, offside_ok := offside_flag(arena, match_at, player_at)
		if offside_ok && last < 0 && offside != 0 && i8(arena[match_at+0x1C5]) == 0 {
			out.direction_action = 0x100
			out.boundary = SELECTION2_ANGLE
			out.x = i8(arena[match_at+0x8EA7])
			out.y = i8(arena[match_at+0x8EA8])
			return out
		}
	}

	x := i8(arena[player_at+0x102])
	y := i8(arena[player_at+0x103])
	gate := (side != 1 || y > 2) && (side != 0 || y < 9)
	if !gate {
		if x < 2 || x > 6 {
			distance, distance_ok := table_distance(distance_table, x, y, i8(arena[match_at+0x8EA7]), i8(arena[match_at+0x8EA8]))
			if !distance_ok {return {}}
			gate = f64(distance) <= 2.0
		}
	}
	out.x = x
	out.y = y
	if gate {
		bits, bits_ok := tactic_role_bits(arena,player_at);if !bits_ok {return {}}
		if bits&0x200000 != 0 {
			aux, aux_ok := link_pointer(arena,player_at+0x6D,0x1B);if !aux_ok {return {}}
			first := match_roll(rng,source,int(i8(arena[aux+0x1A])))
			second := match_roll(rng,source,5)
			if second <= first {
				out.neighbor_flags=12
				if source == nil || source.stop_before == SELECTION2_NEIGHBOR {out.boundary=SELECTION2_NEIGHBOR;return out}
				neighbor, valid := neighbor_from_arena(arena,player_at,source.state^,source.table,source.precision,12);if !valid {return {}}
				source.state^ = neighbor.random
				if neighbor.accepted {
					put_u16(arena,player_at+0x198,0x6A)
					out.boundary=SELECTION2_ANGLE;out.x=i8(neighbor.x);out.y=i8(neighbor.y);return out
				}
			}
		}
	}
	// Both paths reach 007142E8. The coordinate gate alone never calls
	// neighbor_choice: a stored condition/count threshold controls that call.
	pc: n.Precision = .Bits_24;if source != nil {pc=source.precision}
	condition := i32(i16(read_u16(arena,player_at+0x35)))
	product := i32(i8(arena[player_at+0x101]))*i32(i8(arena[player_at+0x107]))
	threshold := n.sb_mul(n.sb_sub(n.sb_f64(0x4004000000000000),n.sb_mul(n.sb_int(condition),n.sb_f64(0x3F2A36E2EB1C432D),pc),pc),n.sb_int(product),pc)
	stored, stored_ok := n.action_risk_store(threshold);if !stored_ok {return {}}
	bound := 50;if role_query(arena,match_at,player_at)&0x40 != 0 {bound=20}
	draw := match_roll(rng,source,bound)
	if f32(draw) < transmute(f32)stored {
		out.neighbor_flags=4
		if source == nil || source.stop_before == SELECTION2_NEIGHBOR {out.boundary=SELECTION2_NEIGHBOR;return out}
		neighbor, valid := neighbor_from_arena(arena,player_at,source.state^,source.table,source.precision,4);if !valid {return {}}
		source.state^ = neighbor.random
		if neighbor.accepted {
			put_u16(arena,player_at+0x35,u16(i32(i16(read_u16(arena,player_at+0x35)))+7))
			put_u16(arena,player_at+0x198,0x6A)
			out.boundary=SELECTION2_ANGLE;out.x=i8(neighbor.x);out.y=i8(neighbor.y);return out
		}
		out.boundary=SELECTION2_CONTINUE
	} else {out.boundary=SELECTION2_CONTINUE}
	return out
}
