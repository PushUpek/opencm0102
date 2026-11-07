package match

import n "../numeric"

CLUB_HISTORY_ROW_SIZE :: 40

// 00896436..0089653C. The caller has already selected a club's history row
// and oriented the score to that club. The intermediate x87 spills are f64.
club_history_after_match :: proc(row: ^[CLUB_HISTORY_ROW_SIZE]u8, goals_for, goals_against: i8, pc: n.Precision) {
	data := row[:]
	put_u16(data, 2, read_u16(data, 2) + 1)
	switch {
	case goals_for > goals_against:
		put_u16(data, 4, read_u16(data, 4) + 1)
		put_u16(data, 14, read_u16(data, 14) + 3)
	case goals_for == goals_against:
		put_u16(data, 6, read_u16(data, 6) + 1)
		put_u16(data, 14, read_u16(data, 14) + 1)
	case:
		put_u16(data, 8, read_u16(data, 8) + 1)
	}
	put_u16(data, 10, read_u16(data, 10) + u16(i16(goals_for)))
	put_u16(data, 12, read_u16(data, 12) + u16(i16(goals_against)))

	games := n.sb_int(max(1, i32(i16(read_u16(data, 2)))))
	for_total := n.sb_int(max(1, i32(i16(read_u16(data, 10)))))
	against_total := n.sb_int(max(1, i32(i16(read_u16(data, 12)))))
	points := n.sb_int(max(1, i32(i16(read_u16(data, 14)))))
	points_rate, _ := n.sb_div(points, games, pc)
	points_square := n.sb_mul(points_rate, points_rate, pc)
	for_rate, _ := n.sb_div(for_total, games, pc)
	inverse_against, _ := n.sb_div(games, against_total, pc)

	rate := n.sb_f64(n.action_direction_double_bits(for_rate))
	square := n.sb_f64(n.action_direction_double_bits(points_square))
	points_stored := n.sb_f64(n.action_direction_double_bits(points_rate))
	weighted := n.sb_f64(n.action_direction_double_bits(n.sb_mul(for_rate, points_square, pc)))
	values := [3]n.Shot_Binary{
		n.sb_mul(n.sb_mul(inverse_against, weighted, pc), rate, pc),
		n.sb_mul(n.sb_mul(n.sb_mul(inverse_against, rate, pc), square, pc), points_stored, pc),
		n.sb_mul(n.sb_mul(inverse_against, inverse_against, pc), weighted, pc),
	}
	for value, index in values {
		bits := n.action_direction_double_bits(value)
		at := 16 + index * 8
		put_u32(data, at, u32(bits))
		put_u32(data, at + 4, u32(bits >> 32))
	}
}
