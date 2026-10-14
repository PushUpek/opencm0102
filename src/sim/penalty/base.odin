package penalty

// Bytes at player-record offsets 0x0F..0x1A. Keep offsets explicit until every
// gameplay name is independently established. Accepted attribute range: 0..20.
Position_Attributes :: [12]u8

// Original interval 0x006EECBE..0x006EF1B4, before additional arrow penalties.
// Both masks matter even in this interval. tactical_flag is bit 0x200000 read
// through 0x005B5270. Input masks cover the low 13 bits, including combinations.
base :: proc(a: Position_Attributes, first_mask, second_mask: u16, tactical_flag: bool,
	precision: Precision) -> (result: i16, ok: bool) {
	if first_mask > 0x1fff || second_mask > 0x1fff { return 0, false }
	if precision != .Bits_24 && precision != .Bits_53 && precision != .Bits_64 { return 0, false }
	for value in a { if value > 20 { return 0, false } }
	get :: proc(a: Position_Attributes, index: int) -> int { return int(a[index]) }
	p := 0
	if first_mask & 1 != 0 {
		g := get(a,0)
		if g < 16 { g = (g*3)/4 + 5 } else { g = 20 }
		p = 2*g-40
	} else {
		skill := 20
		special := false
		if first_mask & 2 != 0 { skill = get(a,1) }
		else if first_mask & 4 != 0 { skill = get(a,2) }
		else if first_mask & 8 != 0 {
			skill = get(a,3)
			if first_mask & 0x880 != 0 && second_mask & 0x880 != 0 {
				if second_mask & 0x78 != 0 { skill = get(a,7) }
				else if second_mask & 6 != 0 { skill = get(a,2) }
			}
		} else if first_mask & 0x10 != 0 { skill = max(get(a,4),get(a,5)-5) }
		else if first_mask & 0x20 != 0 {
			if first_mask & 0x880 != 0 { skill = get(a,5) }
			else {
				// Match each x87 rounding step using exact binary64 0.05.
				d :: i128(1)<<60
				c05 :: i128(57646075230342352)
				other := get(a,6)
				if tactical_flag { other = get(a,11) }
				n := round_dyadic(i128(get(a,5)*other)*c05,precision)
				n = round_dyadic(20*d-n,precision)
				n = round_dyadic(n+d/2,precision)
				n = round_dyadic((-3*n)/2,precision)
				p = int(n/d)
				special = true
			}
		} else if first_mask & 0x40 != 0 { skill = get(a,6) }
		if !special { p = (-3*(20-skill))/2 }
	}
	if first_mask & 0x80 != 0 { p += get(a,9)-20 }
	else if first_mask & 0x100 != 0 { p += max(get(a,9)/2,get(a,10))-20 }
	else if first_mask & 0x200 != 0 { p += get(a,10)-20 }
	else if first_mask & 0x400 != 0 { p += max(get(a,8)/2,get(a,10))-20 }
	else if first_mask & 0x800 != 0 { p += get(a,8)-20 }
	if first_mask & 0x1000 != 0 { p += get(a,11)-20 }
	return i16(p), true
}
