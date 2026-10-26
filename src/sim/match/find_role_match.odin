package match

// 006D4330 — role-compatible player lookup across the sides.
//
// 1) If the source player is active and role&1 == 0, scan the OPPOSITE side
//    (match+0x4796 + (side==0 ? 0x22D8 : 0)) while each candidate is
//    incompatible; the first compatible candidate's index is returned.
//    Compatibility is the negated mismatch set: source slot < 0, the
//    (0x02|0x04 -> 0x40), (0x08 -> 0x20), (0x10 -> 0x10), (0x20 -> 0x08),
//    (0x40 -> 0x04|0x02) pairs, and the five mirrored 0x80..0x800 pairs.
// 2) When all 20 candidates mismatch, 005B73A0 maps the source role to a
//    (first, second) pair; the scan repeats and picks the candidate with the
//    smallest distance-table value for |first - candidate_first| and
//    |source_second - candidate_second| (1000.0 out of range).
//
// The fallback uses the two different 005B73A0 mappings (source vs candidate)
// exactly as the original.

@(private)
role_compatible :: proc(source_slot: i8, source_role, candidate_role: u16) -> bool {
	if source_slot < 0 {return false}
	s := source_role
	c := candidate_role
	if (s&0x02 != 0 || s&0x04 != 0) && c&0x40 == 0 {return false}
	if s&0x08 != 0 && c&0x20 == 0 {return false}
	if s&0x10 != 0 && c&0x10 == 0 {return false}
	if s&0x20 != 0 && c&0x08 == 0 {return false}
	if s&0x40 != 0 && c&0x04 == 0 && c&0x02 == 0 {return false}
	if (s&0x80 == 0 || c&0x800 == 0) &&
	   (s&0x100 == 0 || c&0x400 == 0) &&
	   (s&0x200 == 0 || c&0x200 == 0) &&
	   (s&0x400 == 0 || c&0x100 == 0) &&
	   (s&0x800 == 0 || c&0x80 == 0) {return false}
	return true
}

@(private)
source_first :: proc(value: u16) -> i8 {
	switch value {
	case 2: return 0
	case 4: return 1
	case 8: return 2
	case 0x10: return 3
	case 0x20: return 4
	case 0x40: return 5
	}
	return 0
}

@(private)
source_second :: proc(value: u16) -> i8 {
	switch value {
	case 0x200: return 4
	case 0x80: return 1
	case 0x100: return 3
	case 0x400: return 5
	case 0x800: return 7
	}
	return 0
}

@(private)
candidate_first :: proc(value: u16) -> i8 {
	switch value {
	case 2: return 6
	case 4: return 5
	case 8: return 4
	case 0x10: return 3
	case 0x20: return 2
	case 0x40: return 1
	}
	return 0
}

@(private)
candidate_second :: proc(value: u16) -> i8 {
	switch value {
	case 0x200: return 4
	case 0x80: return 7
	case 0x100: return 5
	case 0x400: return 3
	case 0x800: return 1
	}
	return 0
}

find_role_match :: proc(
	arena: []u8,
	match_at: int,
	side: i8,
	index: i8,
	distance_table: []f32,
) -> (result: i8, ok: bool) {
	if side < 0 || side > 1 || index < 0 || index >= 20 {return -1, false}
	source_at := 0x4796+int(side)*0x22D8+int(index)*0x1BE
	if source_at+0x1A2 > len(arena) {return -1, false}
	if i8(arena[source_at+0x19]) < 0 {return -1, true}
	source_role := role_query(arena, match_at, source_at)
	if source_role&1 != 0 {return -1, true}
	base := 0x4796
	if side == 0 {base = 0x6A6E}
	for candidate_index in 0 ..< 20 {
		at := base+candidate_index*0x1BE
		if at+0x1A2 > len(arena) {return -1, false}
		candidate_role := role_query(arena, match_at, at)
		if role_compatible(i8(arena[source_at+0x19]), source_role, candidate_role) {
			return i8(candidate_index), true
		}
	}
	first, second, map_ok := role_pair_indices(u32(source_role))
	if !map_ok {return -1, false}
	sea := source_first(first)
	seb := source_second(second)
	result = -1
	best := f32(1000.0)
	for candidate_index in 0 ..< 20 {
		at := base+candidate_index*0x1BE
		if at+0x1A2 > len(arena) {return -1, false}
		if i8(arena[at+0x19]) < 0 {continue}
		candidate_role := role_query(arena, match_at, at)
		if candidate_role&1 != 0 {continue}
		cf, cs, candidate_ok := role_pair_indices(u32(candidate_role))
		if !candidate_ok {continue}
		pa := candidate_first(cf)
		pb := candidate_second(cs)
		delta_second := i32(seb)-i32(pb)
		if delta_second < 0 {delta_second = -delta_second}
		delta_first := i32(sea)-i32(pa)
		if delta_first < 0 {delta_first = -delta_first}
		value := f32(1000.0)
		if delta_second <= 8 && delta_first <= 11 {
			distance, distance_ok := table_distance(distance_table, i8(delta_second), i8(delta_first), 0, 0)
			if distance_ok {value = distance}
		}
		if result == -1 || value < best {
			result = i8(candidate_index)
			best = value
		}
	}
	return result, true
}
