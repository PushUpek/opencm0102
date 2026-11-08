package match

import n "../random"

// 006D26B0: final rating publication, ported from the checked EXE.
// The oracle harness (tools/penalty_oracle/full_time_publication.c) runs the
// original on the same synthetic records and check_full_time_rating compares
// both case by case.
Full_Time_Publication_Input :: struct {
	flags, team, fixture, staff, player, person, match: u32, // arena offsets; flags==0 means NULL
	score: f32,
	flag:  u8,
}

// Global inputs the original reads outside the arena.
Full_Time_Publication_Globals :: struct {
	world_match:    bool, // DAT_00b74318 != 0
	club_count:     i32,  // [0xAE2350]
	club_limit:     i32,  // [0xAE235C]
}

@(private) ftol :: proc(v: f32) -> i32 {return i32(v)} // x87 truncation toward zero

full_time_publication :: proc(a: []u8, input: Full_Time_Publication_Input, g: Full_Time_Publication_Globals, rng: ^n.State) -> (out: [3]i16) {
	flags := int(input.flags)
	team := int(input.team)
	staff := int(input.staff)
	player := int(input.player)
	person := int(input.person)
	score := int(input.score)

	local_34 := input.score
	local_2c, local_30, local_28: i16 = 1, 1, 1
	base := i8(read_u32(a, player))
	if base == -2 {
		a[player] = 5
	} else {
		if a[player+0x10] == 0 {
			uVar3 := u16(a[person+0x69])
			if g.world_match {
				uVar3 = read_u16(a, person+0x69)
				if i16(uVar3) < 0x10 {a[player] = 0x0F;base = 0x0F;uVar3 = 0x10}
			}
			a[player] = u8(uVar3)
		} else {
			v := (i32(i16(read_u16(a, staff+0x80)))/500 + i32(i16(read_u16(a, person+0x69))))/2
			a[player] = u8(v)
		}
		if i8(a[player]) > 0x14 {a[player] = 0x14}
		base = i8(a[player])
	}
	if flags != 0 && local_34 >= 0.0 {
		if a[flags+0xc] == 0 {local_34 *= 0.9090908765792847}
		if a[flags+0x10] == 0 {local_34 *= 0.9523810148239136}
		if a[flags+0xd] != a[flags+0xe] {local_34 *= 0.9523810148239136}
		if a[flags+0x23] != 0 {local_34 *= 0.9090908765792847}
	}
	score_rec := int(read_u32(a, team+0x61))
	cVar10 := u8((i32(i16(read_u16(a, score_rec+0xb)))/1000) + 0x10)
	if cVar10 < 0x16 {cVar10 = 0x16}
	local_c := i16(i16(cVar10) - i16(base))
	_ = local_c
	delta := local_34 * (f32(base)*0.5 + 5.0) * 50.0
	sv9 := i16(read_u16(a, score_rec+9))
	svb := i16(read_u16(a, score_rec+0xb))
	svd := i16(read_u16(a, score_rec+0xd))
	sa := i16(rating_clamp(ftol(delta + f32(sv9)), -30000, 30000))
	sb := i16(rating_clamp(ftol(delta + f32(svb)), -30000, 30000))
	sc := i16(rating_clamp(ftol(delta + f32(svd)), -30000, 30000))
	if flags == 0 {
		put_u16(a, score_rec+0xb, u16(sb))
		put_u16(a, score_rec+9, u16(sa))
		put_u16(a, score_rec+0xd, u16(sc))
	} else {
		put_u16(a, flags+0x4b, u16(sc))
		put_u16(a, flags+0x47, u16(sa))
		put_u16(a, flags+0x49, u16(sb))
	}
	return {sa, sb, sc}
}

@(private) rating_clamp :: proc(v, lo, hi: i32) -> i32 {
	if v < lo {return lo}
	if v > hi {return hi}
	return v
}
