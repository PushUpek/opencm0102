package match

// 005B73A0 — role bitmask to the two role indices.
//
// first (priority ladder): bit0->1, bit1->2, bit2->4, bit3->8, bit4->0x10,
// bit5->0x20, bit6->0x40; otherwise the original aborts.
// second: bit7->0x80, bit8->0x100, (bit9 or bit0)->0x200, bit10->0x400,
// bit11->0x800; otherwise it aborts.
// The port reports ok=false instead of aborting.

role_pair_indices :: proc(mask: u32) -> (first: u16, second: u16, ok: bool) {
	switch {
	case mask&1 != 0:
		first = 1
	case mask&2 != 0:
		first = 2
	case mask&4 != 0:
		first = 4
	case mask&8 != 0:
		first = 8
	case mask&0x10 != 0:
		first = 0x10
	case mask&0x20 != 0:
		first = 0x20
	case mask&0x40 != 0:
		first = 0x40
	case:
		return 0, 0, false
	}
	switch {
	case mask&0x80 != 0:
		second = 0x80
	case mask&0x100 != 0:
		second = 0x100
	case mask&0x200 != 0 || mask&1 != 0:
		second = 0x200
	case mask&0x400 != 0:
		second = 0x400
	case mask&0x800 != 0:
		second = 0x800
	case:
		return 0, 0, false
	}
	return first, second, true
}
