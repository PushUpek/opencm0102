package match

// 00716630 — the double side loop that pulls players into the actor's cell.
//
// For both sides and all 20 players:
//   slot in 0..10, busy < 2, player != actor and 007164B0(player, 1, 0) != 0
//   -> 006F46B0(player, actor.x, actor.y)
// The attempt roll uses the other player as `this`, code 1 and param_2 = 0.

pull_players_to_cell :: proc(
	arena: []u8,
	match_at: int,
	actor_at: int,
	rng: proc "contextless" (int) -> int,
) -> (moved: int, ok: bool) {
	if match_at < 0 || actor_at+0x104 > len(arena) {return 0, false}
	target_x := i8(arena[actor_at+0x102])
	target_y := i8(arena[actor_at+0x103])
	for side in 0 ..< 2 {
		for index in 0 ..< 20 {
			at := 0x4796+side*0x22D8+index*0x1BE
			if at+0x104 > len(arena) {return 0, false}
			if at == actor_at {continue}
			slot := i8(arena[at+0x19])
			if slot < 0 || slot >= 11 {continue}
			if i8(arena[at+0x2B]) >= 2 {continue}
			success, roll_ok := attempt_roll(arena, at, 1, 0, rng)
			if !roll_ok {continue}
			if !success {continue}
			move := grid_move(arena, at, target_x, target_y)
			if !move.ok {continue}
			moved += 1
		}
	}
	return moved, true
}
