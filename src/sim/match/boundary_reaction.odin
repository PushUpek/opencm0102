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
