package match

// 006CB910, 006CB930, 006C4180 — small default-branch predicates, and
// 00713D90 — the position-relation predicate used before the score block.
//
// 006CB910: returns 1 when x is outside the central lanes 2..6.
// 006CB930: own-third test (side 1: y<3, side 0: y>8).
// 006C4180: lane delta (side 1: match[0x8EB0]-y, else y-match[0x8EAF]).
// 00713D90: same cell -> 1; otherwise compares two angle-table reads and the
// goal distance with the cell distance. A failed angle-table read (outside the
// caller table) returns ok=false instead of inventing a value.

outside_center :: proc(x: i8) -> bool {return !(x > 1 && x < 7)}

own_third :: proc(side: i8, y: i8) -> bool {return (side == 1 && y < 3) || (side == 0 && y > 8)}

lane_delta :: proc(arena: []u8, match_at: int, side: i8, y: i8) -> i32 {
	if side == 1 {return i32(i8(arena[match_at+0x8EB0]))-i32(y)}
	return i32(y)-i32(i8(arena[match_at+0x8EAF]))
}

relation_predicate :: proc(
	arena: []u8,
	match_at: int,
	player_at: int,
	x, y: i8,
	angle_table: []i16,
	distance_table: []f32,
) -> (u8, bool) {
	if player_at+0x10D > len(arena) || match_at+0x8ED9 > len(arena) {return 0, false}
	this_x := i8(arena[player_at+0x102])
	this_y := i8(arena[player_at+0x103])
	if x == this_x && y == this_y {return 1, true}
	side := i8(arena[player_at+0x27])
	goal: i8 = 0
	if side != 0 {goal = 11}
	match_angle := transmute(i16)read_u16(arena, match_at+0x8ED8)
	first, first_ok := choice_angle(angle_table, match_angle, x, y, 4, goal)
	if !first_ok {return 0, false}
	second, second_ok := choice_angle(angle_table, match_angle, x, y, this_x, this_y)
	if !second_ok {return 0, false}
	delta := i32(first)-i32(second)
	if delta < 0 {delta = -delta}
	if delta >= i32(i8(arena[player_at+0x10C]))+10 {return 0, true}
	table_distance_value, distance_ok := table_distance(distance_table, x, y, this_x, this_y)
	if !distance_ok {return 0, false}
	path := path_distance(distance_table, x, y, 4, goal)
	if path >= table_distance_value {return 1, true}
	return 0, true
}
