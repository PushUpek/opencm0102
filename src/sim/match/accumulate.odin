package match

// 006CF750 — period/zone statistics accumulator (1 289 B, no callees).
//
// period index = (i16[+0x8ED4] == 495) ? 0 : (i16[+0x8ED4] == 990 ? 1 : 2)
// and every call bumps +0x214+2*i and +0x21A.
//
// param_2 == 0 adds one event to the y-zone buckets (<4, <8, else); param_1
// 0/1/other select the per-zone counters. param_2 != 0 first settles the
// previous accumulation for +0x8E9B (subtract +0x1FE/+0x208/+0x212 and
// +0x8F12/+0x8F26/+0x8F3A/+0x8F4E/+0x8F62/+0x8F76, zero the +0x8D51..
// bytes), then adds the current event, sets the zone marker and cycles
// +0x8E9B through 0..54.

@(private)
acc_add16 :: proc(a: []u8, at: int, delta: i32) {
	put_u16(a, at, u16(i32(transmute(i16)read_u16(a, at))+delta))
}

@(private)
acc_add32 :: proc(a: []u8, at: int, delta: i32) {
	put_u32(a, at, u32(i32(read_u32(a, at))+delta))
}

@(private)
acc_sub16 :: proc(a: []u8, at: int, value: i32) {
	put_u16(a, at, u16(i32(transmute(i16)read_u16(a, at))-value))
}

@(private)
acc_sub32 :: proc(a: []u8, at: int, value: i32) {
	put_u32(a, at, u32(i32(read_u32(a, at))-value))
}

accumulate :: proc(match: []u8, param_1: i8, param_2: i8) -> (ok: bool) {
	if len(match) < 0x8F80 {return false}
	timer := transmute(i16)read_u16(match, 0x8ED4)
	index := 0
	if timer != 0x1EF {
		index = 1
		if timer != 0x3DE {index = 2}
	}
	acc_add16(match, 0x214+index*2, 1)
	acc_add16(match, 0x21A, 1)
	zone := i8(match[0x8EA8])

	if param_2 == 0 {
		if param_1 == -1 {return true}
		if zone < 4 {
			if param_1 == 0 {
				acc_add32(match, 0x8F52+index*4, 1)
				acc_add32(match, 0x8F5E, 1)
			} else if param_1 == 1 {
				acc_add32(match, 0x8F16+index*4, 1)
				acc_add32(match, 0x8F22, 1)
			}
			acc_add16(match, 0x1F6+index*2, 1)
			acc_add16(match, 0x1FC, 1)
		} else if zone < 8 {
			if param_1 == 0 {
				acc_add32(match, 0x8F2A+index*4, 1)
				acc_add32(match, 0x8F36, 1)
			} else if param_1 == 1 {
				acc_add32(match, 0x8F3E+index*4, 1)
				acc_add32(match, 0x8F4A, 1)
			}
			acc_add16(match, 0x200+index*2, 1)
			acc_add16(match, 0x206, 1)
		} else {
			if param_1 == 0 {
				acc_add32(match, 0x8F02+index*4, 1)
				acc_add32(match, 0x8F0E, 1)
			} else if param_1 == 1 {
				acc_add32(match, 0x8F66+index*4, 1)
				acc_add32(match, 0x8F72, 1)
			}
			acc_add16(match, 0x20A+index*2, 1)
			acc_add16(match, 0x210, 1)
		}
		return true
	}

	k := int(i8(match[0x8E9B]))
	if k < 0 || k > 54 {return false}
	acc_sub16(match, 0x1FE, i32(i8(match[0x0A+k])))
	acc_sub16(match, 0x208, i32(i8(match[0x41+k])))
	acc_sub16(match, 0x212, i32(i8(match[0x78+k])))
	acc_sub32(match, 0x8F12, i32(i8(match[0x8D51+k])))
	acc_sub32(match, 0x8F26, i32(i8(match[0x8D88+k])))
	acc_sub32(match, 0x8F3A, i32(i8(match[0x8DBF+k])))
	acc_sub32(match, 0x8F4E, i32(i8(match[0x8DF6+k])))
	acc_sub32(match, 0x8F62, i32(i8(match[0x8E2D+k])))
	acc_sub32(match, 0x8F76, i32(i8(match[0x8E64+k])))
	match[0x8D51+k] = 0
	match[0x8D88+k] = 0
	match[0x8DBF+k] = 0
	match[0x8DF6+k] = 0
	match[0x8E2D+k] = 0
	match[0x8E64+k] = 0

	if zone < 4 {
		if param_1 == 0 {
			acc_add32(match, 0x8F52+index*4, 1)
			acc_add32(match, 0x8F5E, 1)
			acc_add32(match, 0x8F62, 1)
			match[0x8E2D+k] = 1
		} else if param_1 == 1 {
			acc_add32(match, 0x8F16+index*4, 1)
			acc_add32(match, 0x8F22, 1)
			acc_add32(match, 0x8F26, 1)
			match[0x8D88+k] = 1
		}
		acc_add16(match, 0x1F6+index*2, 1)
		acc_add16(match, 0x1FC, 1)
		acc_add16(match, 0x1FE, 1)
		match[0x0A+k] = 1
		match[0x41+k] = 0
		match[0x78+k] = 0
	} else if zone < 8 {
		if param_1 == 0 {
			acc_add32(match, 0x8F2A+index*4, 1)
			acc_add32(match, 0x8F36, 1)
			acc_add32(match, 0x8F3A, 1)
			match[0x8DBF+k] = 1
		} else if param_1 == 1 {
			acc_add32(match, 0x8F3E+index*4, 1)
			acc_add32(match, 0x8F4A, 1)
			acc_add32(match, 0x8F4E, 1)
			match[0x8DF6+k] = 1
		}
		acc_add16(match, 0x200+index*2, 1)
		acc_add16(match, 0x206, 1)
		acc_add16(match, 0x208, 1)
		match[0x0A+k] = 0
		match[0x41+k] = 1
		match[0x78+k] = 0
	} else {
		if param_1 == 0 {
			acc_add32(match, 0x8F02+index*4, 1)
			acc_add32(match, 0x8F0E, 1)
			acc_add32(match, 0x8F12, 1)
			match[0x8D51+k] = 1
		} else if param_1 == 1 {
			acc_add32(match, 0x8F66+index*4, 1)
			acc_add32(match, 0x8F72, 1)
			acc_add32(match, 0x8F76, 1)
			match[0x8E64+k] = 1
		}
		acc_add16(match, 0x20A+index*2, 1)
		acc_add16(match, 0x210, 1)
		acc_add16(match, 0x212, 1)
		match[0x0A+k] = 0
		match[0x41+k] = 0
		match[0x78+k] = 1
	}
	next := k+1
	if next >= 55 {next = 0}
	match[0x8E9B] = u8(next)
	return true
}
