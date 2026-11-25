package sim_season

import date "../../legacy/date"
import day "../day"
import r "../random"

// Off-season player development, aging, retirements, and youth regen generation.

Development_Summary :: struct {
	improved:    int,
	declined:    int,
	retired:     int,
	regens_born: int,
}

// Apply end-of-season attribute progression, retirements, and youth regen intake.
apply_offseason_development :: proc(
	w: ^Season_World,
	next_start: date.CM_Date,
	table: []i32,
) -> (sum: Development_Summary, ok: bool) {
	retired_slots := make([dynamic]int, 0, 32, context.temp_allocator)

	for &pr, g in w.profiles {
		if pr.retired {continue}
		age := player_age(pr, next_start)

		// 1. Retirement check for veterans (35+: increasing chance; 39+: mandatory)
		retire := false
		if age >= 39 {
			retire = true
		} else if age >= 35 {
			roll, ok_r := r.bounded(&w.rng, table, 100, w.precision)
			if !ok_r {return sum, false}
			chance := i32((age - 34) * 22) // 22%, 44%, 66%, 88%
			if roll < chance {retire = true}
		}

		if retire && count_active_squad(w, pr.team_idx) > 16 {
			pr.retired = true
			sum.retired += 1
			append(&retired_slots, g)
			continue
		}

		// 2. Attribute development (CA progression toward PA for <=24; decline for >=32)
		if age <= 24 && pr.current_ability < pr.potential {
			gap := int(pr.potential) - int(pr.current_ability)
			gain_roll, ok_g := r.bounded(&w.rng, table, 5, w.precision)
			if !ok_g {return sum, false}
			apps_bonus := int(pr.appearances) / 8
			delta := min(gap, 2 + int(gain_roll) + apps_bonus)
			if delta > 0 {
				pr.current_ability += i16(delta)
				sum.improved += 1
			}
		} else if age >= 32 {
			drop_roll, ok_d := r.bounded(&w.rng, table, 4, w.precision)
			if !ok_d {return sum, false}
			delta := 1 + int(drop_roll) + max(0, age-33)
			pr.current_ability = max(i16(50), pr.current_ability - i16(delta))
			sum.declined += 1
		}

		// Decrement contract duration and recompute weekly wage after progression
		if pr.contract_years_left > 0 {
			pr.contract_years_left -= 1
		}
		pr.weekly_wage = estimate_player_wage(pr)
	}

	// 3. Generate 16-18yo youth regens for every retired player to keep squads healthy
	for old_g in retired_slots {
		old := w.profiles[old_g]
		t_idx := old.team_idx
		if t_idx < 0 || t_idx >= len(w.teams) {continue}

		age_off, ok1 := r.bounded(&w.rng, table, 3, w.precision)
		if !ok1 {return sum, false}
		dob_day, ok2 := r.bounded(&w.rng, table, 365, w.precision)
		if !ok2 {return sum, false}
		ca_r, ok3 := r.bounded(&w.rng, table, 35, w.precision)
		if !ok3 {return sum, false}
		pa_r, ok4 := r.bounded(&w.rng, table, 60, w.precision)
		if !ok4 {return sum, false}

		new_id := w.next_regen_staff_id
		w.next_regen_staff_id += 1
		ca := i16(75 + ca_r)
		pa := clamp(i16(int(ca) + 25 + int(pa_r)), ca, i16(195))
		dob := date.Raw_Date{day = i16(dob_day), year = next_start.year - u16(16 + age_off)}

		new_pr := Player_Profile{
			staff_id        = new_id,
			team_idx        = t_idx,
			dob             = dob,
			current_ability = ca,
			potential       = pa,
			gk              = old.gk,
			defender        = old.defender,
			midfielder      = old.midfielder,
			attacker            = old.attacker,
			contract_years_left = 4,
			is_regen            = true,
		}
		new_pr.weekly_wage = estimate_player_wage(new_pr)

		append(&w.players, day.Player_Daily_State{
			staff_id         = new_id,
			club_id          = w.teams[t_idx].club_id,
			condition        = 9600,
			jadedness        = 0,
			morale           = 15,
			natural_fitness  = i8(clamp(int(ca)/8, 10, 19)),
			stamina          = i8(clamp(int(ca)/8, 10, 19)),
			injury_proneness = 7,
			injury_idx       = -1,
			last_update      = next_start,
		})
		append(&w.profiles, new_pr)
		sum.regens_born += 1
	}

	// Update active squad counts and wage bills
	for &t, tidx in w.teams {
		t.player_count = count_active_squad(w, tidx)
		t.weekly_wage_bill = compute_team_wage_bill(w, tidx)
	}
	return sum, true
}
