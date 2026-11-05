package match

import g "../geometry"

// Raw arena adapter for the already validated keeper/nearest modules. Keeper
// lookup may change slots and both caches; copy those writes back immediately.
loop_keeper :: proc(a: []u8, side: int) -> (int, bool) {
	i, known := loop_keeper_input(a)
	if !known {return -1, false}
	i.side = i8(side)
	out, valid := g.keeper_lookup(i);if !valid || out.selected == 0 {return -1, false}
	loop_keeper_store(a, &out)
	p := PLAYERS+int(out.selected-1)*STRIDE
	return p,true
}

loop_keeper_input :: proc(a: []u8) -> (i:g.Keeper_Lookup_Input, ok:bool) {
	for &player, j in i.players {copy(player[:], a[PLAYERS+j*STRIDE:PLAYERS+(j+1)*STRIDE])}
	for team in 0..<2 {
		pointer := read_u32(a, 0x8EBC+team*4)
		if pointer < FIXTURE_BASE || u64(pointer-FIXTURE_BASE)+22 > u64(len(a)) {return {}, false}
		for &role, slot in i.tactics[team] {role = read_u16(a, int(pointer-FIXTURE_BASE)+slot*2)}
		cached := read_u32(a, 0xF59E+team*4)
		if cached != 0 {
			if cached < FIXTURE_BASE+PLAYERS {return {}, false}
			delta := cached-FIXTURE_BASE-PLAYERS
			if delta%STRIDE != 0 || delta/STRIDE >= 40 {return {}, false}
			i.cached[team] = delta/STRIDE+1
		}
	}
	return i, true
}

loop_keeper_store :: proc(a:[]u8, out:^g.Keeper_Lookup_Result) {
	for &player, j in out.players {copy(a[PLAYERS+j*STRIDE:PLAYERS+(j+1)*STRIDE], player[:])}
	for cached, team in out.cached {
		pointer := u32(0);if cached != 0 {pointer = FIXTURE_BASE+PLAYERS+(cached-1)*STRIDE}
		put_u32(a, 0xF59E+team*4, pointer)
	}
}

loop_keeper_nearest :: proc(a: []u8, side: int, x,y:i8)->(bool,bool){
 p,valid:=loop_keeper(a,side);if !valid{return false,false}
	subject := g.Selection_Subject{identity = u32((p-PLAYERS)/STRIDE+1), x = i8(a[p+0x102]), y = i8(a[p+0x103]), tactical_word = role_query(a, 0, p)}
	candidates: [20]g.Selection_Candidate
	owner := int(a[p+0x27]);if owner > 1 {return false, false}
	for &candidate, j in candidates {
		q := PLAYERS+(owner*20+j)*STRIDE
		candidate = {identity = u32(owner*20+j+1), slot = i8(a[q+0x19]), busy = a[q+0x2B], x = i8(a[q+0x102]), y = i8(a[q+0x103])}
	}
	return g.is_nearest_candidate(subject, candidates, x, y)
}

loop_nearest_setup :: proc(a: []u8, reset_flags: bool = true) -> bool {
	distance: [108]f32
	for bits, j in g.DISTANCE_BITS {distance[j] = transmute(f32)bits}
	x, y := i8(a[0x8EA7]), i8(a[0x8EA8])
	for side in 0..<2 {
		box := x >= 2 && x <= 6 && (side == 0 ? y >= 0 && y <= 1 : y >= 10 && y <= 11)
		p, found, valid := nearest_side_player(a, 0, i8(side), x, y, !box, distance[:])
		if !valid {return false}
		pointer := u32(0);if found {pointer = FIXTURE_BASE+u32(p)}
		put_u32(a, 0xF586+side*4, pointer)
	}
	for side in 0..<2 {
		nearest, valid := loop_keeper_nearest(a, side, x, y);if !valid {return false}
		a[0x8EAC+side] = u8(nearest)
	}
	if reset_flags {a[2], a[3] = 255, 255}
	return true
}
