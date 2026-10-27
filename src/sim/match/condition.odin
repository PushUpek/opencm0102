package match

import r "../random"
import n "../numeric"

// 006F4AA0 including the role-dependent continuation. Every condition store
// truncates to a signed word, as on x86. The caller owns the shared PRNG.
condition_update :: proc(a: []u8, p: int, random: ^r.State, table: []i32, pc: r.Precision) -> bool {
	ma, valid := player_match_offset(a, p)
	if !valid || random == nil {return false}
	side := int(a[p+0x27])
	slot := int(i8(a[p+0x19]))
	if side > 1 {return false}
	if slot >= 0 && slot < 11 {
		pointer := read_u32(a, ma+0x8EBC+side*4)
		if pointer < FIXTURE_BASE || u64(pointer-FIXTURE_BASE)+u64(slot*2+2) > u64(len(a)) {return false}
	}
	ok, _ := condition_prefix(a, p, nil, random, table, pc)
	if !ok {return false}
	role := role_query(a, ma, p)
	c := i32(i16(read_u16(a, p+0x35)))
	defer put_u16(a, p+0x35, u16(c))
	score_at := ma+0xF5BD
	if side == 0 {score_at = ma+0xF5F3}
	score := i32(i8(a[score_at]))
	quiet := a[p+6] == 0 && a[p+9] == 0 && a[p+3] == 0 && a[p+0x10] == 0
	quiet_c := quiet && a[p+0xC] == 0
	if role&1 != 0 {
		b := i32(a[p+0xF])
		draw, good := r.bounded(random, table, b*b, pc);if !good {return false}
		if draw == 0 && c < 7350 {c = i32(i16(c+1))}
		if i8(a[p+0x1F]) >= 31 {
			if b == 0 && c < 7000 {c += 1}
			return true
		}
		q_at := ma+0xF5BF;if side == 0 {q_at += 0x36}
		q := i32(a[q_at])
		c = i32(i16(min(c, (q+14)*500)))
		if b == 0 {
			c = i32(i16(max(c, (q+20)*300)))
			limit := i32(7500);if q < 2 {limit = (q+28)*250}
			if c < limit {c += 1}
			return true
		}
		if c < 4251 {return true}
		zero := b < 2
		if !zero {draw, good = r.bounded(random, table, b, pc);if !good {return false};zero = draw == 0}
		if zero {
			if c <= (q+25)*250 {return true}
			draw, good = r.bounded(random, table, 90-i32(i16(read_u16(a, ma+0x8ED0)))/11, pc)
			if !good {return false};if draw == 0 {c -= 1}
		} else if b > 2 && c > 7750 {c = 7750
		} else if c > 8750 {c -= 25
		} else if c > 7250 {c -= b
		} else {c -= 1}
		return true
	}
	bound := i32(0)
	if role&2 != 0 || role&4 != 0 {bound = 75
	} else if role&8 != 0 {bound = 500
	} else if role&0x10 != 0 {bound = 1000
	} else if role&0x20 != 0 {bound = 500
	} else if role&0x40 != 0 {bound = 150
	} else {return true}
	draw, good := r.bounded(random, table, bound, pc);if !good {return false}
	if draw == 0 {c = i32(i16(c-1))}
	if role&2 != 0 {
		if quiet && c > 7500 {c -= 10}
		if score == 0 && c < 5750 {c += 1}
		return true
	}
	if role&4 != 0 {
		if i32(a[p+4])+i32(a[p+7]) > 9 {
			ratio, ratio_ok := n.sb_div(n.sb_int(i32(a[p+8])+i32(a[p+5])), n.sb_int(i32(a[p+4])+i32(a[p+7])), pc)
			if !ratio_ok {return false}
			stored, store_ok := n.action_risk_store(ratio);if !store_ok {return false}
			ratio = n.action_target_reload(stored)
			sum := i32(a[p+9])+i32(a[p+6])
			if sum != 0 {
				stored, store_ok = n.action_risk_store(n.sb_add(n.sb_mul(n.sb_int(sum), n.sb_f64(0x3F9999999999999A), pc), ratio, pc))
				if !store_ok {return false};ratio = n.action_target_reload(stored)
			}
			for j in 0..<2 {
				d := i32(a[p+4+j*3]);if d <= 4 {continue}
				v, div_ok := n.sb_div(n.sb_int(i32(a[p+5+j*3])), n.sb_int(d), pc);if !div_ok {return false}
				stored, store_ok = n.action_risk_store(v);if !store_ok {return false}
				threshold := n.sb_f64(0x3FE4CCCCCCCCCCCD)
				// fsts leaves the unrounded division on the x87 stack for comparison.
				if n.sb_compare(v, threshold) >= 0 {continue}
				factor := n.sb_f64(0x3FD0000000000000)
				if role&0x880 != 0 {factor = n.sb_f64(j == 0 ? 0x3FC999999999999A : 0x3FB999999999999A)}
				v = n.sb_mul(n.sb_sub(n.action_target_reload(stored), threshold, pc), factor, pc)
				stored, store_ok = n.action_risk_store(n.sb_sub(ratio, v, pc));if !store_ok {return false}
				ratio = n.action_target_reload(stored)
			}
			target := i32(i16((29-score)*250+i32(a[p+0xC])*500+i32(a[p+0x10])*250))
			if (n.sb_compare(ratio, n.sb_f64(0x3FE4000000000000)) < 0 && c > target) || (n.sb_compare(ratio, n.sb_f64(0x3FEA666666666666)) > 0 && c < target) {c = target}
		}
		if quiet && c > 7500 {c -= 10}
		if score != 0 && score != 1 {
			cap := max(i32(i16((31-score)*250)), 6750)
			if c > cap {
				if role&0x880 == 0 && quiet_c {c -= score*5
				} else if role&0x880 != 0 && !quiet_c {c -= 1
				} else {c -= score}
			}
		} else if score == 1 {
			if !quiet_c {if c < 6250 {c += 1}
			} else if c >= 7251 {c -= 1}
		} else if quiet_c && (a[p+2] < 21 || f64(a[p+1])/f64(a[p+2]) <= 0.75) {
			if c < 5750 {c += 1}
		} else if c < 5750 {c += 5
		} else if c < 6750 {c += 1}
		return true
	}
	if role&8 != 0 {
		if a[p+6] == 0 && a[p+9] == 0 && a[p+3] == 0 && c > 7500 {c -= 10}
		if score != 0 {return true}
		if quiet {if c < 6250 {c += 1}
		} else if c < 5750 {c += 5
		} else if c < 6750 {c += 1}
		return true
	}
	if role&0x10 == 0 && a[p+0xC] != 0 {
		if c < 6750+i32(a[p+0xC])*500 {c += i32(a[p+0xC])*5}
		return true
	}
	if a[p+0xC] != 0 || a[p+0x10] != 0 {return true}
	if role&0x30 == 0 { // role 0x40, after higher-priority role tests.
		if a[p+0xB] != 0 {return true}
		if a[p+3] != 0 || a[p+9] != 0 {if c >= 7751 {c -= 5}
		} else if c >= 7251 {c -= 10}
	} else if c >= 7251 {
		if a[p+3] != 0 || a[p+0xB] != 0 {c -= 5} else {c -= 10}
	}
	return true
}
