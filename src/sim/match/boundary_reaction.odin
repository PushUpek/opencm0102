package match

// Reduced state-7 branch of 006FA250. The authoritative port (all branches,
// fallthrough and 006BB9A0) is boundary_effect.odin; this helper stays only for
// the two isolated checks it already covers.
//
// Correction (2026-10-25, disassembly): the roll bound is
// rng(int(2 * distance * distance)), not rng(int(distance)) — the original
// computes cm_distance twice, FMULs the results and doubles the product before
// __ftol. A zero bound performs no draw (FUN_0090cfc0 returns 0 for rng(0)).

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
	dist, ok := table_distance(distance_table, player_x, player_y, 4, lane)
	if !ok {return {distance = dist}}
	bound := int(f64(dist) * f64(dist) * 2.0) // __ftol of 2*d*d
	r := 0
	if bound != 0 {r = roll(bound)}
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

boundary_state7_apply :: proc(match: []u8, player: []u8, side: u8, x, y: i8, defer_carrier_clear:bool=false) -> (effects: Boundary_State7, ok: bool) {
	if len(match) < 0xF586 || len(player) < 0x104 {return {}, false}
	counter_at := 0xF5CA + int(side)*0x36
	if counter_at >= len(match) {return {}, false}
	match[counter_at] += 1
	player[0x13] += 1
	match[0x8EA7] = u8(x)
	match[0x8EA8] = u8(y)
	match[0x8EB2] = 7
	match[0x8EAE] = side == 0 ? 1 : 0
	if !defer_carrier_clear {put_u32(match,0xF582,0)}
	return {commentary = 0x1F78, ball_x = x, ball_y = y, state = 7, match_side = side == 0, f582 = 0}, true
}
