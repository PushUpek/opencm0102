package sim_season

import date "../../legacy/date"
import r "../random"

// Club finances, player valuation, weekly wages, gate receipts, and transfer market.

Transfer_Record :: struct {
	transfer_date: date.CM_Date,
	staff_id:      i32,
	from_team_idx: int,
	to_team_idx:   int,
	fee:           i64,
}

Transfer_Result :: enum {
	Accepted,
	Invalid_Player,
	Same_Club,
	Insufficient_Funds,
	Seller_Squad_Too_Small,
	Offer_Rejected,
}

player_age :: proc "contextless" (pr: Player_Profile, today: date.CM_Date) -> int {
	if pr.dob.year == 0 {return 24}
	age := int(today.year) - int(pr.dob.year)
	if today.day < pr.dob.day {age -= 1}
	return clamp(age, 15, 48)
}

// Market value in GBP based on CA, PA, and age (CM 01/02 scale: ~£100k .. £35M).
estimate_player_value :: proc "contextless" (pr: Player_Profile, today: date.CM_Date) -> i64 {
	ca := max(i64(40), i64(pr.current_ability))
	pa := max(ca, i64(pr.potential))
	age := player_age(pr, today)

	// Base quadratic curve on CA: CA=100 -> ~£1.0M, CA=150 -> ~£5.5M, CA=180 -> ~£16M
	base := (ca - 35) * (ca - 35) * 750
	if age <= 23 && pa > ca {
		base += (pa - ca) * 180_000
	}
	// Age multiplier
	age_mult := i64(100)
	if age <= 21 {
		age_mult = 120
	} else if age <= 27 {
		age_mult = 110
	} else if age <= 30 {
		age_mult = 85
	} else if age <= 33 {
		age_mult = 50
	} else {
		age_mult = 20
	}
	val := base * age_mult / 100
	// Round to nearest £25k, min £50k
	val = max(i64(50_000), (val / 25_000) * 25_000)
	return val
}

// Weekly wage in GBP (~£1k .. £75k/week in 2001 Premier Division).
estimate_player_wage :: proc "contextless" (pr: Player_Profile) -> i64 {
	ca := max(i64(40), i64(pr.current_ability))
	wage := (ca - 30) * (ca - 30) * 2
	return max(i64(1_000), (wage / 250) * 250)
}

// Initialize club balances and transfer budgets from club reputation.
init_club_finances :: proc(w: ^Season_World) {
	for &t, tidx in w.teams {
		rep := max(i64(3000), i64(t.reputation))
		// Top clubs (rep ~9000-10000): ~£35-45M balance, ~£18-25M transfer budget
		// Mid/lower clubs (rep ~5500-7500): ~£8-18M balance, ~£4-9M transfer budget
		t.balance = (rep - 2500) * (rep - 2500) / 1200 * 1000
		t.balance = clamp(t.balance, 4_000_000, 50_000_000)
		t.transfer_budget = t.balance / 2
		t.weekly_wage_bill = compute_team_wage_bill(w, tidx)
	}
}

compute_team_wage_bill :: proc(w: ^Season_World, team_idx: int) -> i64 {
	total: i64 = 0
	for pr in w.profiles {
		if pr.retired || pr.team_idx != team_idx {continue}
		total += pr.weekly_wage
	}
	return total
}

count_active_squad :: proc(w: ^Season_World, team_idx: int) -> int {
	n := 0
	for pr in w.profiles {
		if !pr.retired && pr.team_idx == team_idx {n += 1}
	}
	return n
}

// Pay weekly wages every Monday and add gate receipts after home matches.
step_weekly_finances :: proc(w: ^Season_World) {
	if date.day_of_week(w.today) != 0 {return} // Monday only
	for &t, tidx in w.teams {
		bill := compute_team_wage_bill(w, tidx)
		t.weekly_wage_bill = bill
		// Weekly TV/commercial base income offsets part of wage bill
		commercial := max(i64(150_000), i64(t.reputation) * 55)
		t.balance += commercial - bill
		if t.transfer_budget > t.balance {
			t.transfer_budget = max(i64(0), t.balance)
		}
	}
}

credit_home_gate_receipts :: proc(w: ^Season_World, home_idx: int) {
	if home_idx < 0 || home_idx >= len(w.teams) {return}
	t := &w.teams[home_idx]
	// Typical 2001 Premier Division matchday revenue: £350k .. £1.4M
	gate := max(i64(350_000), i64(t.reputation) * 140)
	t.balance += gate
}

// Execute a transfer bid from buyer_idx for player global index player_g.
attempt_transfer :: proc(
	w: ^Season_World,
	buyer_idx: int,
	player_g: int,
	offer: i64,
) -> Transfer_Result {
	if buyer_idx < 0 || buyer_idx >= len(w.teams) {return .Invalid_Player}
	if player_g < 0 || player_g >= len(w.profiles) {return .Invalid_Player}
	pr := &w.profiles[player_g]
	if pr.retired {return .Invalid_Player}
	seller_idx := pr.team_idx
	if seller_idx == buyer_idx {return .Same_Club}
	if seller_idx < 0 || seller_idx >= len(w.teams) {return .Invalid_Player}

	buyer := &w.teams[buyer_idx]
	seller := &w.teams[seller_idx]
	if offer <= 0 || offer > buyer.transfer_budget || offer > buyer.balance {
		return .Insufficient_Funds
	}
	if count_active_squad(w, seller_idx) <= 16 {
		return .Seller_Squad_Too_Small
	}

	asking := estimate_player_value(pr^, w.today)
	if offer < asking {
		return .Offer_Rejected
	}

	// Execute transfer
	buyer.balance -= offer
	buyer.transfer_budget -= offer
	seller.balance += offer
	seller.transfer_budget += offer / 2

	pr.team_idx = buyer_idx
	w.players[player_g].club_id = buyer.club_id
	buyer.player_count = count_active_squad(w, buyer_idx)
	seller.player_count = count_active_squad(w, seller_idx)
	buyer.weekly_wage_bill = compute_team_wage_bill(w, buyer_idx)
	seller.weekly_wage_bill = compute_team_wage_bill(w, seller_idx)

	append(&w.transfers, Transfer_Record{
		transfer_date = w.today,
		staff_id      = pr.staff_id,
		from_team_idx = seller_idx,
		to_team_idx   = buyer_idx,
		fee           = offer,
	})
	return .Accepted
}

// Occasional AI-to-AI transfers during the season (skipping managed_team as seller so user keeps control).
step_ai_transfers :: proc(w: ^Season_World, table: []i32, protected_team_idx: int = -1) -> bool {
	// Only check once a week (Wednesdays)
	if date.day_of_week(w.today) != 2 {return true}
	if len(w.teams) < 2 || len(w.profiles) == 0 {return true}

	roll, ok1 := r.bounded(&w.rng, table, 100, w.precision)
	if !ok1 {return false}
	if roll >= 28 {return true} // ~28% chance of an AI deal per week (~10 deals/season)

	buyer_r, ok2 := r.bounded(&w.rng, table, i32(len(w.teams)), w.precision)
	if !ok2 {return false}
	buyer_idx := int(buyer_r)
	if buyer_idx == protected_team_idx {return true}

	cand_r, ok3 := r.bounded(&w.rng, table, i32(len(w.profiles)), w.precision)
	if !ok3 {return false}
	pg := int(cand_r)
	pr := w.profiles[pg]
	if pr.retired || pr.team_idx == buyer_idx || pr.team_idx == protected_team_idx {return true}

	val := estimate_player_value(pr, w.today)
	if val <= w.teams[buyer_idx].transfer_budget && val >= 250_000 {
		_ = attempt_transfer(w, buyer_idx, pg, val)
	}
	return true
}
