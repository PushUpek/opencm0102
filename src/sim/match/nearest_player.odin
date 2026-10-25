package match

// 006C30E0 — nearest player of a side (2 011 B, unrolled 20 iterations).
//
// The original scans the side's 20 players (base 0x4796 + side*0x22D8, stride
// 0x1BE) and returns the first player whose distance to (param_2, param_3) is
// exactly 0, otherwise the closest one below 5000. A player is skipped when
// slot < 0, when his role word is 1, or (param_4 == 0) when busy >= 2.
// cm_distance (006F09B0) is the ported distance table.

nearest_side_player :: proc(
	arena: []u8,
	match_at: int,
	side: i8,
	target_x, target_y: i8,
	allow_busy: bool,
	distance_table: []f32,
) -> (player: int, found: bool, ok: bool) {
	if side < 0 || side > 1 {return 0, false, false}
	base := 0x4796+int(side)*0x22D8
	best_player := 0
	best_distance := f64(5000.0)
	for index in 0 ..< 20 {
		at := base+index*0x1BE
		if at+0x104 > len(arena) {return 0, false, false}
		if i8(arena[at+0x19]) < 0 {continue}
		if role_query(arena, match_at, at) == 1 {continue}
		if !allow_busy && i8(arena[at+0x2B]) >= 2 {continue}
		distance, distance_ok := table_distance(distance_table, i8(arena[at+0x102]), i8(arena[at+0x103]), target_x, target_y)
		if !distance_ok {return 0, false, false}
		if f64(distance) == 0.0 {return at, true, true}
		if f64(distance) < best_distance {
			best_distance = f64(distance)
			best_player = at
		}
	}
	if best_player == 0 {return 0, false, true}
	return best_player, true, true
}
