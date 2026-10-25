package match

// Prefix of 006C3AA0: maximum of the 20 lineup-slot pressures, starting at 6.
// Slot i: marker at +0x6A87+i*0x1BE (present when >= 0), role query at
// +0x6A6E+i*0x1BE (role != 1 qualifies), value at +0x6B71+i*0x1BE.
// The caller supplies the resolved presence/role/value; no match memory is
// touched by this pure helper.

Group_Pressure_Input :: struct {
	present: [20]bool,
	role: [20]u32,
	value: [20]u8,
}

group_pressure_max :: proc(input: Group_Pressure_Input) -> u8 {
	out: u8 = 6
	for i in 0..<20 {
		if !input.present[i] || (input.role[i] & 0xffff) == 1 {continue}
		if out < input.value[i] {out = input.value[i]}
	}
	return out
}
