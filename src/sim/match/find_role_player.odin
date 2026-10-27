package match

// 007160F0 — find a player of the opposite side by his registry record (373 B).
//
// Gate: bit 2 of the 005B57C0 byte at match + side*0x18E3 + 0x91E2 + slot+0x5B4.
// 005B58E0 gives the registry pointer: for slot index >= 0 it is
// registry_base + index*0x6E, otherwise 0. The scan runs over the OPPOSITE side
// (match+0x4796 + (side==0 ? 0x22D8 : 0)) and returns the first active player
// whose +0x69 equals that pointer. Bit 4 adds the side gate and the
// role-word comparison; registry_base is injected because the registry itself
// lives outside the match arena.

ROLE_REGISTRY_STRIDE :: 0x6E
ROLE_BITS_OFFSET :: 0x5B4

Registry_Identity :: struct {index: i32, pointer: u32}

@(private)
role_bits_byte :: proc(arena: []u8, match_at: int, player_at: int) -> (u8, bool) {
	side := i8(arena[player_at+0x27])
	slot := i8(arena[player_at+0x19])
	if side < 0 || side > 1 || slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return 0, false}
	at := match_at+int(side)*TACTIC_FLAGS_STRIDE+TACTIC_BITS_OFFSET+ROLE_BITS_OFFSET+int(slot)
	if at < 0 || at >= len(arena) {return 0, false}
	return arena[at], true
}

@(private)
role_registry_target :: proc(arena: []u8, match_at: int, player_at: int, registry_base: u32) -> (u32, bool) {
	side := i8(arena[player_at+0x27])
	slot := i8(arena[player_at+0x19])
	if side < 0 || side > 1 || slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return 0, false}
	index_at := match_at+int(side)*TACTIC_FLAGS_STRIDE+0x91E2+0x5BF+int(slot)*4
	if index_at+4 > len(arena) {return 0, false}
	index := i32(read_u32(arena, index_at))
	if index < 0 {return 0, true}
	return registry_base+u32(index)*ROLE_REGISTRY_STRIDE, true
}

find_role_player :: proc(arena: []u8, player_at: int, registry_base: u32, identities: []Registry_Identity = nil) -> (candidate: int, found: bool, ok: bool) {
	match_at, valid := player_match_offset(arena, player_at)
	if !valid || player_at+0x107 > len(arena) {return 0, false, false}
	bits, bits_ok := role_bits_byte(arena, match_at, player_at)
	if !bits_ok {return 0, false, false}
	if bits&4 == 0 {return 0, false, true}
	target, target_ok := role_registry_target(arena, match_at, player_at, registry_base)
	if !target_ok {return 0, false, false}
	if identities != nil {
		index := i32(read_u32(arena, match_at+int(arena[player_at+0x27])*TACTIC_FLAGS_STRIDE+0x91E2+0x5BF+int(arena[player_at+0x19])*4))
		if index >= 0 {
			// Only pointer equality is observed here; an absent registry entry
			// cannot match a complete roster map. No record body is invented.
			target = 0x10000000+u32(index)
			for identity in identities {if identity.index == index {target = identity.pointer;break}}
		}
	}
	side := i8(arena[player_at+0x27])
	base := 0x4796
	if side == 0 {base = 0x6A6E}
	for index in 0 ..< 20 {
		at := base+index*0x1BE
		if at+0x104 > len(arena) {return 0, false, false}
		if i8(arena[at+0x19]) < 0 {continue}
		if read_u32(arena, at+0x69) != target {continue}
		if bits&0x10 != 0 {
			side_index := 1
			if side != 0 {side_index = 0}
			gate_at := match_at+side_index*TACTIC_FLAGS_STRIDE+0xAA5D
			if gate_at+4 > len(arena) {return 0, false, false}
			gated := (read_u32(arena, gate_at)&0x10000000) != 0 || i8(arena[match_at+side_index+0xAF]) > 1
			if gated && i8(arena[player_at+0x106]) != 0 {return 0, false, true}
			first := role_query_secondary(arena, match_at, at)
			second := role_query(arena, match_at, at)
			if first != second {
				if (role_query_secondary(arena, match_at, at)&0x40) == 0 && i8(arena[player_at+0x106]) != 0 {return 0, false, true}
			}
		}
		return at, true, true
	}
	return 0, false, true
}
