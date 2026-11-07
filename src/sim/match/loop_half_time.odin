package match

import n "../numeric"
import records "../records"

// 006F5810. The recovery value is the signed word from
// the player's 31-byte record in 0062C3D0.
loop_period_player :: proc(s: ^Match_State, p, player: int, full_time := false) -> (condition, reserve: u32, ok: bool) {
	a := s.fixture.arena[:]
	condition = read_u32(a, p + 0x4D)
	reserve = read_u32(a, p + 0x51)
	aux_token := read_u32(a, p + 0x6D)
	if aux_token == 0 {return condition, reserve, true}

	aux, aux_ok := loop_record(a, aux_token, 0x35)
	staff, staff_ok := loop_record(a, read_u32(a, p + 0x69), 0x65)
	count, count_ok := loop_record(a, read_u32(a, 0xFF018), 4)
	if !aux_ok || !staff_ok || !count_ok {return}

	id := read_i32(staff, 0)
	if id < 0 {return}
	pc := s.model.precision
	multiplier := n.sb_int(1)
	row: []u8
	if id < read_i32(count, 0) {
		row_ok: bool
		row, row_ok = loop_record(a, read_u32(a, 0xFF040 + player * 4), 31)
		if !row_ok {return}
		recovery := i32(i16(read_u16(row, 0xC)))
		if recovery > 1000 {
			penalty := n.sb_mul(n.sb_int(recovery), n.sb_f64(0x3F3A36E2EB1C432D), pc)
			value := n.sb_sub(n.sb_f64(0x3FF6666666666666), penalty, pc)
			multiplier = n.sb_f64(n.action_direction_double_bits(value))
		}
	}

	fitness := i32(i8(aux[0x34]))
	if full_time {
		reserve, ok = loop_full_time_reserve(a, p, staff, row, fitness, multiplier, pc)
		if !ok {return}
	} else {
		keeper := role_query(a, 0, p) == 1
		if keeper || i8(a[p + 0x19]) >= 0 {
			increment := 10 * (fitness + 15)
			if !keeper && a[p + 0x1F] == 255 {increment = 12 * fitness + 325}
			condition, ok = loop_half_time_condition(condition, n.sb_mul(n.sb_int(increment), multiplier, pc), pc)
			if !ok {return}
		}
	}
	extra, extra_ok := loop_period_float(read_u32(a, p + 0x59))
	if !extra_ok {return condition, reserve, false}
	reserve, ok = loop_half_time_condition(reserve, extra, pc)
	return
}

// 006F5926..006F5AF0. This path prepares the reserve from the field
// condition and consults 0062C590 for the recovery floor.
@(private)
loop_full_time_reserve :: proc(a: []u8, p: int, staff, row: []u8, fitness: i32, multiplier: n.Shot_Binary, pc: n.Precision) -> (u32, bool) {
	condition := read_u32(a, p + 0x4D)
	minutes := i8(a[p + 0x20])
	if minutes < 0 {minutes = i8(a[p + 0x21])}
	if minutes < 0 && i8(a[p + 0x19]) < 0 {return condition, true}

	increment := n.sb_int(12 * fitness + 85)
	if minutes > 45 && minutes < 65 {
		factor := n.sb_sub(n.sb_mul(n.sb_int(i32(minutes)), n.sb_f64(0x40163D70A3D70A3D), pc), n.sb_f64(0x406FF851EB851EB8), pc)
		increment = n.sb_mul(factor, increment, pc)
	}
	base, base_ok := n.sb_f32(condition)
	if !base_ok {return 0, false}
	value := n.sb_add(base, n.sb_mul(increment, multiplier, pc), pc)
	reserve, stored := n.action_risk_store(value)
	if !stored || a[p + 0x1C] != 0 {return reserve, stored}

	floor := i32(6500)
	if len(row) != 0 {
		current, current_ok := loop_record(a, read_u32(a, 0xFF01C), 8)
		if !current_ok || (read_u32(staff, 0x61) != 0 && read_u32(current, 0) != read_u32(row, 0)) {
			return 0, false
		}
		quality := i32(i16(i32(i16(read_u16(row, 8))) * i32(i16(read_u16(row, 10))) / 10000))
		injury := read_i32(row, 14)
		if injury < -1 || injury >= read_i32(a, 0xFF02C) {return 0, false}
		if injury >= 0 {
			token := read_u32(a, 0xFF028)
			records_bytes, valid := loop_record(a, token, (int(injury) + 1) * 48)
			if !valid {return 0, false}
			record := records_bytes[int(injury) * 48:]
			from, today: [8]u8
			copy(from[:], record[0x20:0x28])
			copy(today[:], current)
			day, year, date_ok := records.recovery_date_gap(today, from)
			if !date_ok {return 0, false}
			elapsed := i32(year) * 365 + i32(day)
			if elapsed >= i32(i16(read_u16(record, 0x2A))) && elapsed < i32(i16(read_u16(record, 0x28))) {
				quality = min(9000, quality)
			}
		}
		floor = clamp(quality, 100, 6500)
	}
	if transmute(f32)reserve < f32(floor) {reserve = 0x45CB2000}
	return reserve, true
}

@(private)
loop_period_float :: proc(raw: u32) -> (n.Shot_Binary, bool) {
	exponent := (raw >> 23) & 255
	if exponent == 255 {return {}, false}
	if exponent == 0 {return {u64(raw & 0x7FFFFF), -149, raw >> 31 != 0}, true}
	return n.action_target_reload(raw), true
}

@(private)
loop_half_time_condition :: proc(bits: u32, bonus: n.Shot_Binary, pc: n.Precision) -> (u32, bool) {
	value, ok := loop_period_float(bits)
	if !ok {return 0, false}
	value = n.sb_add(value, bonus, pc)
	if n.sb_compare(value, n.sb_int(10000)) > 0 {value = n.sb_int(10000)}
	return n.action_risk_store(value)
}

// 006BD99C..006BDA67, then the root's AL=4 return at 006BAA10.
loop_half_time :: proc(s: ^Match_State, table: []i32, period: Period_Result) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	if read_u32(a, 0xFF010) != 0x31564352 {return {ok = true, boundary = 0x006F5810}}

	condition, reserve: [40]u32
	for player in 0..<40 {
		valid: bool
		condition[player], reserve[player], valid = loop_period_player(s, PLAYERS + player * STRIDE, player)
		if !valid {return {ok = true, boundary = 0x006F5810}}
	}

	if !copy_period_scores(a, 495) {return {}}
	message := loop_commentary_apply(s, table, 0, {u32(period.effects.commentary), FIXTURE_BASE, 255, 0, 255, 255, 0, 1})
	if !message.ok || message.boundary != 0 {return message}

	put_u16(a, 0x8ED0, u16(period.clock))
	a[0x8EB7] = u8(period.period_byte)
	if !period_reset(a, period.effects.period_reset, nil) {return {}}
	for player in 0..<40 {
		p := PLAYERS + player * STRIDE
		put_u32(a, p + 0x4D, condition[player])
		put_u32(a, p + 0x51, reserve[player])
	}

	put_u16(a, 0x8ED4, u16(period.period))
	a[0x8EB2] = u8(period.state)
	a[0x1CA] = 0
	if period.effects.possession_release {
		carrier := read_u32(a, 0xF582)
		if carrier < FIXTURE_BASE || !carrier_release(a, int(carrier - FIXTURE_BASE)) {return {}}
	}
	a[0x8EAE] = u8(period.side)
	a[0x8EB6] = u8(period.effects.next_side_after)
	return {ok = true}
}
