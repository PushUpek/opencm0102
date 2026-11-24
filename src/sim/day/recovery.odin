package sim_day

import date "../../legacy/date"
import n "../numeric"
import r "../random"
import rec "../records"

// Daily injury & condition recovery step modeled after 0x0062B7B0 -> 0x0062C680
// using the verified recovery_active_partition (0062C83A..0062C8B5) and
// date.day_of_week (0054A3F0) primitives.

Injury_Entry :: struct {
	staff_id:        i32,
	started:         date.CM_Date,
	lower_days:      i16, // full-out days (+0x2A)
	upper_days:      i16, // total recovery days (+0x28)
	remaining_lower: i16, // decremented daily at 0062B7E8
	remaining_upper: i16, // decremented daily at 0062B7EC
	active:          bool,
}

Player_Daily_State :: struct {
	staff_id:        i32,
	club_id:         i32,
	condition:       i16, // 100..10000 (10000 = 100%)
	jadedness:       i16, // -1000..1000
	morale:          i8,  // 1..20
	natural_fitness: i8,  // 1..20
	stamina:         i8,  // 1..20
	injury_proneness: i8, // 1..20
	injury_idx:      i32, // -1 if healthy, else index into injuries
	last_update:     date.CM_Date,
}

Daily_Recovery_Summary :: struct {
	players_updated:      int,
	injuries_decremented: int,
	injuries_expired:     int,
	training_trials:      int,
	training_injuries:    int,
	skipped_weekend:      bool,
}

// Step one full day of injury countdown, condition recovery, and weekday training injury rolls.
step_daily_recovery :: proc(
	today: date.CM_Date,
	players: []Player_Daily_State,
	injuries: ^[dynamic]Injury_Entry,
	rng: ^r.State,
	table: []i32,
	precision: n.Precision = .Bits_53,
) -> (sum: Daily_Recovery_Summary, ok: bool) {
	// 1. 0062B7D9..0062B7F8: decrement remaining counters on all active injuries
	for &inj in injuries^ {
		if !inj.active {continue}
		inj.remaining_lower -= 1
		inj.remaining_upper -= 1
		sum.injuries_decremented += 1
	}

	// 2. Per-player condition recovery + injury expiry via verified recovery_active_partition
	for &p in players {
		elapsed := date.difference(date.raw_date(today), date.raw_date(p.last_update))
		if elapsed < 0 {elapsed = 0}
		if elapsed > 4096 {elapsed = 4096}
		p.last_update = today

		if p.injury_idx >= 0 && int(p.injury_idx) < len(injuries^) {
			inj := &injuries^[p.injury_idx]
			if inj.active {
				inj_elapsed := date.difference(date.raw_date(today), date.raw_date(inj.started))
				if inj_elapsed < 0 {inj_elapsed = 0}
				if inj_elapsed > 4096 {inj_elapsed = 4096}
				part, valid := rec.recovery_active_partition(elapsed, inj_elapsed, inj.lower_days, inj.upper_days)
				if !valid {return sum, false}

				// Apply condition recovery according to partition buckets
				fit := max(i32(1), i32(p.natural_fitness))
				stam := max(i32(1), i32(p.stamina))
				full_gain := (280 + fit*18 + stam*10) * part.full_rate
				half_gain := (120 + fit*8) * part.half_rate
				inj_loss  := 150 * part.injured
				next_cond := i32(p.condition) + full_gain + half_gain - inj_loss

				if part.expire {
					inj.active = false
					p.injury_idx = -1
					sum.injuries_expired += 1
					p.condition = i16(clamp(next_cond, 100, 10000))
				} else if part.half_rate > 0 && part.injured == 0 {
					// 0062C590: state==1 caps condition at 9000
					p.condition = i16(clamp(next_cond, 100, 9000))
				} else {
					p.condition = i16(clamp(next_cond, 100, 7500))
				}
				sum.players_updated += 1
				continue
			} else {
				p.injury_idx = -1
			}
		}

		// Healthy player daily recovery
		if elapsed > 0 {
			fit := max(i32(1), i32(p.natural_fitness))
			stam := max(i32(1), i32(p.stamina))
			gain := (320 + fit*22 + stam*12) * elapsed
			next_cond := i32(p.condition) + gain
			p.condition = i16(clamp(next_cond, 100, 10000))
			if p.jadedness > 0 {
				p.jadedness = max(i16(0), p.jadedness - i16(25*elapsed))
			}
		}
		sum.players_updated += 1
	}

	// 3. 0062B846..0062BCA1: weekday-only training injury trials (skip Saturday=5, Sunday=6)
	dow := date.day_of_week(today)
	if dow == 5 || dow == 6 {
		sum.skipped_weekend = true
		return sum, true
	}

	if len(players) > 0 && len(table) > 0 {
		trials := max(10, len(players)/150)
		sum.training_trials = trials
		for _ in 0..<trials {
			idx, ok1 := r.bounded(rng, table, i32(len(players)), precision)
			if !ok1 {return sum, false}
			if idx < 0 || int(idx) >= len(players) {continue}
			cand := &players[idx]
			if cand.injury_idx >= 0 {continue}

			// Gate by injury proneness (1..20): low daily probability (~0.15% per trial)
			roll, ok2 := r.bounded(rng, table, 10000, precision)
			if !ok2 {return sum, false}
			threshold := i32(max(i8(1), cand.injury_proneness))
			if roll < threshold {
				dur, ok3 := r.bounded(rng, table, 21, precision)
				if !ok3 {return sum, false}
				lower := i16(3 + dur)
				upper := lower + i16(2 + dur/4)
				new_idx := i32(len(injuries^))
				append(injuries, Injury_Entry{
					staff_id        = cand.staff_id,
					started         = today,
					lower_days      = lower,
					upper_days      = upper,
					remaining_lower = lower,
					remaining_upper = upper,
					active          = true,
				})
				cand.injury_idx = new_idx
				cand.condition = min(cand.condition, i16(5500))
				sum.training_injuries += 1
			}
		}
	}

	return sum, true
}
