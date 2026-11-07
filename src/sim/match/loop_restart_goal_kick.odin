package match

// 006C4EC0 places both sides from the goal-kick column of their tactics grids.
loop_restart_goal_kick :: proc(s: ^Match_State) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	side := int(a[0x8EAE])
	if side > 1 {return {}}
	token := read_u32(a, 0xF59E+side*4)
	if token == 0 {return {ok=true, boundary=0x006C5053}}
	keeper, valid := link_pointer(a, 0xF59E+side*4, STRIDE)
	if !valid {return {}}

	goal_y := i8(side*11)
	a[0x8EA7], a[0x8EA8] = 4, u8(goal_y)
	if carrier := read_u32(a, 0xF582); carrier != 0 {
		player, valid := link_pointer(a, 0xF582, STRIDE)
		if !valid || !carrier_release(a, player) {return {}}
	}
	for index in 0..<40 {
		player := PLAYERS+index*STRIDE
		slot := int(i8(a[player+0x19]))
		if slot < 0 {continue}
		player_side := int(a[player+0x27])
		if player_side > 1 || slot > 10 {return {}}
		grid, valid := loop_record(a, read_u32(a, 0xF56E+player_side*4), 2376)
		if !valid {return {}}
		cell := grid[slot*216+0xA2]
		move := grid_move(a, player, i8(cell&15), i8(cell>>4))
		if !move.ok || move.fatal || !update_y_max(a, 0) {return {}}
		if index/20 == side && lane_delta(a, 0, i8(player_side), i8(a[player+0x103])) >= 0 {
			_, _, _, valid := step_vertical(a, player, true)
			if !valid {return {}}
		}
		a[player+0x2B] = 0
	}

	a[0x8EA9] = 0
	move := grid_move(a, keeper, 4, goal_y)
	if !move.ok || move.fatal || !set_carrier(a, keeper) {return {}}
	put_u16(a, keeper+0x19C, 200)
	put_u16(a, keeper+0x19A, u16(side*180))
	return {ok=true}
}
