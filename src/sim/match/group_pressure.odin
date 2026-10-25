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

// Arena reader for the 006C3AA0 prefix. Roles are still supplied by the
// caller (cm_role_query is not re-executed here); markers/values come from
// the match buffer at +0x6A87/+0x6B71 with stride 0x1BE.
group_pressure_arena :: proc(arena: []u8, roles: [20]u32) -> (out: u8, ok: bool) {
	if len(arena) < 0x8acd {return 0, false}
	input: Group_Pressure_Input
	for i in 0..<20 {
		at := 0x6a87 + i*0x1be
		input.present[i] = i8(arena[at]) >= 0
		input.value[i] = arena[0x6b71+i*0x1be]
		input.role[i] = roles[i]
	}
	return group_pressure_max(input), true
}
