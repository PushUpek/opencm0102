package match

import g "../geometry"

// 006C51E0: lay out both teams, turn the players, and select the nearest taker.
loop_restart_kickoff :: proc(s: ^Match_State, table: []i32) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	side := int(a[0x8EAE])
	if side > 1 {side = 0}
	ball_y := i8(5 + side)
	a[0x8EAE], a[0x8EA7], a[0x8EA8] = 255, 4, u8(ball_y)

	last_x, last_y: i8
	for team in 0..<2 {
		grid, valid := loop_record(a, read_u32(a, 0xF56E + team * 4), 2376)
		if !valid {return {}}
		for slot in 0..<20 {
			p := PLAYERS + (team * 20 + slot) * STRIDE
			role := int(i8(a[p + 0x19]))
			if role < 0 {continue}
			if role > 10 || a[p + 0x27] != u8(team) {return {subject = p}}
			target := grid[role * 216 + (team == 0 ? 0x9E : 0xA6)]
			x, y := i8(target & 15), i8(target >> 4)
			y = team == 0 ? min(y, i8(5)) : max(y, i8(6))
			moved := grid_move(a, p, x, y)
			if !moved.ok || moved.fatal {return {subject = p}}
			facing_y := team == 0 ? min(i8(11), y + 3) : max(i8(0), y - 3)
			if !loop_turn(s, table, p, 4, facing_y) {return {subject = p}}
			last_x, last_y = x, y
		}
	}

	taker := -1
	nearest := f32(10000)
	for slot in 0..<20 {
		p := PLAYERS + (side * 20 + slot) * STRIDE
		if i8(a[p + 0x19]) < 0 || read_u32(a, p + 0x19E) == 0 {continue}
		distance, valid := g.pitch_distance(i8(a[p + 0x102]), i8(a[p + 0x103]), 4, ball_y)
		if !valid {return {subject = p}}
		if distance < nearest {taker, nearest = p, distance}
	}
	if taker < 0 {
		a[0] = 1
		return {ok = true}
	}
	if !set_carrier(a, taker) {return {subject = taker}}
	dx, dy := 4 - int(last_x), (side == 0 ? 11 : 0) - int(last_y)
	angle := read_u16(a, 0x8ED8)
	if dx != 0 || dy != 0 {
		index := 203 + dx * 24 + dy
		if index < 0 || index >= len(s.model.angles) {return {subject = taker}}
		angle = u16(s.model.angles[index])
	}
	put_u16(a, taker + 0x19A, u16(i16(i8(u8(angle)))))
	return {ok = true}
}
