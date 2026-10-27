package match

// 00713FC0 — target cell before the decision tail.
//
//   1. (x, y) = 006C2BE0 tactic_cell_resolve
//   2. x = 006C38C0 role_adjust(player, x)
//   3. bits = 005B5270(...); bit 0x400000000 enables the role overrides:
//      (role & 0x80) && (role & 0x78):
//          side 0: (mx<2 || (mx<7 && (my<10 || my>11))) && mx<6 -> (0,11)
//          side 1: mx <= 1                                      -> (8,0)
//      else (role & 0x800) && (role & 0x78):
//          side 0: outside box and mx < 2 -> (8,11)
//          side 1: outside box and mx < 6 -> (0,0)
//   The later 0x9766 / 0x800000 gate and the y-adjust block are outside this
//   port (they feed the decision tail separately).

TARGET_CELL_BIT :: u64(0x400000000)

selection_target_cell :: proc(
	arena: []u8,
	player_at: int,
	rng: proc "contextless" (int) -> int,
	source: ^Match_Random_Source = nil,
) -> (x, y: i8, ok: bool) {
	match_at, valid := player_match(arena, player_at)
	if !valid || match_at+0x8EA9 > len(arena) || player_at+0x104 > len(arena) {return 0, 0, false}
	side := i8(arena[player_at+0x27])
	slot := i8(arena[player_at+0x19])
	if side < 0 || side > 1 || slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return 0, 0, false}
	gx, gy, cell_ok := tactic_cell_resolve(arena, player_at)
	if !cell_ok {return 0, 0, false}
	adjusted, adjust_ok := role_adjust(arena, player_at, gx, rng, source)
	if !adjust_ok {return 0, 0, false}
	x = i8(adjusted)
	y = i8(gy)
	bits, bits_ok := tactic_bits(arena, match_at+int(side)*TACTIC_FLAGS_STRIDE+0x91E2, slot)
	if !bits_ok {return 0, 0, false}
	if bits&TARGET_CELL_BIT == 0 {return x, y, true}
	role := role_query(arena, match_at, player_at)
	mx := i8(arena[match_at+0x8EA7])
	my := i8(arena[match_at+0x8EA8])
	// 00714442..00714643: the two sides have different lateral overrides.
	box := mx>=2 && mx<=6 && (side==0 ? my>=10 && my<=11 : my>=0 && my<=1)
	if !box && role&0x78!=0 {
		if side==0 {
			if role&0x80!=0 && mx<6 {x=0;y=11
			}else if role&0x80==0 && role&0x800!=0 && mx<2 {x=8;y=11}
		}else {
			if role&0x80!=0 && mx<2 {x=8;y=0
			}else if role&0x80==0 && role&0x800!=0 && mx<6 {x=0;y=0}
		}
	}
	return x, y, true
}
