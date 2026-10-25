package match

// Boundary-success reaction from 006FA250: after FUN_006fad40 returns true and
// param_1 != '6', find the player at the target cell, roll
// rng(int(cm_distance(player, 4, lane))) where lane is 11 for side 0 else 0.
// A non-zero roll queues commentary 0x1F78, sets match+8EB2 = 7 and
// match+8EAE = (player.side == 0), then returns.

Boundary_Reaction :: struct {
	triggered: bool,
	state: u8,
	match_side: bool,
	ball_x, ball_y: i8,
	roll: int,
	distance: f32,
}

boundary_reaction :: proc(distance_table: []f32, player_x, player_y, side: i8, roll: proc "contextless" (int) -> int) -> Boundary_Reaction {
	lane: i8 = 0
	if side == 0 {lane = 11}
	dist := path_distance(distance_table, player_x, player_y, 4, lane)
	r := roll(int(dist))
	if r == 0 {return {triggered = false, distance = dist, roll = r}}
	return {
		triggered = true,
		state = 7,
		match_side = side == 0,
		ball_x = player_x,
		ball_y = player_y,
		roll = r,
		distance = dist,
	}
}

// Counters written by the state-7 branch of 006FA250:
//   match+0xF5CA + side*0x36 += 1
//   player+0x13 += 1
//   this+1 -= 1
boundary_counters :: proc(counter: ^u8, player_apps: ^u8, busy: ^i8) {
	counter^ += 1
	player_apps^ += 1
	busy^ -= 1
}

// Full state-7 side effects of 006FA250, minus the commentary queue/006BB9A0
// calls (the caller performs them using the returned commentary code).
Boundary_State7 :: struct {
	commentary: u16,
	ball_x, ball_y: i8,
	state: u8,
	match_side: bool,
	f582: u32,
}

boundary_state7_apply :: proc(match: []u8, player: []u8, side: u8, x, y: i8) -> (effects: Boundary_State7, ok: bool) {
	if len(match) < 0xF586 || len(player) < 0x104 {return {}, false}
	counter_at := 0xF5CA + int(side)*0x36
	if counter_at >= len(match) {return {}, false}
	match[counter_at] += 1
	player[0x13] += 1
	match[0x8EA7] = u8(x)
	match[0x8EA8] = u8(y)
	match[0x8EB2] = 7
	match[0x8EAE] = side == 0 ? 1 : 0
	match[0xF582] = 0
	match[0xF583] = 0
	match[0xF584] = 0
	match[0xF585] = 0
	return {commentary = 0x1F78, ball_x = x, ball_y = y, state = 7, match_side = side == 0, f582 = 0}, true
}
