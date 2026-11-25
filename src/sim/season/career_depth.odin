package sim_season

import "core:fmt"
import "core:slice"
import "core:strings"
import date "../../legacy/date"

// Classic CM 01/02 Career Depth Systems (headless, zero GUI/raylib deps):
//   - Manager Inbox / News feed (welcome, injuries, contracts, board, transfers, season summaries, job offers)
//   - Board Confidence, Expectations & Manager Job Offers
//   - Contract Renewals & Bosman (Free Agent) transfers
//   - Cross-Division Scouting & Player Search (Premier Division + First Division)

News_Kind :: enum {
	Welcome,
	Injury_Report,
	Contract_Expiring,
	Transfer_News,
	Board_Update,
	Cup_Update,
	Season_Summary,
	Job_Offer,
}

News_Item :: struct {
	item_date: date.CM_Date,
	kind:      News_Kind,
	read:      bool,
	title:     string,
	body:      string,
}

Board_Expectation :: enum {
	Win_Title,
	European_Spot,
	Top_Half,
	Avoid_Relegation,
	Promotion,
}

Board_State :: struct {
	confidence:          i32, // 0..100
	expectation:         Board_Expectation,
	warnings:            int,
	seasons_managed:     int,
	trophies_won:        int,
	job_offer_club_id:   i32, // -1 if none
	job_offer_div:       int,
	job_offer_team:      int,
	job_offer_club_name: string, // owned string when non-empty
}

Scout_Query :: struct {
	pos_filter:  int,  // 0=ALL, 1=GK, 2=DEF, 3=MID, 4=FWD
	max_age:     int,  // 0 = any, e.g. 21 for Wonderkids
	min_ca:      i16,
	bosman_only: bool, // contract_years_left <= 1
	exclude_div: int,  // -1 to include all
	exclude_team: int, // team_idx to exclude inside exclude_div
	limit:       int,
}

Scout_Hit :: struct {
	div_idx:             int,
	team_idx:            int,
	player_g:            int,
	staff_id:            i32,
	club_name:           string,
	pos_id:              int,
	age:                 int,
	ca:                  i16,
	pa:                  i16,
	contract_years_left: i8,
	asking_fee:          i64, // 0 if Bosman free (contract_years_left == 0)
}

board_expectation_name :: proc "contextless" (exp: Board_Expectation) -> string {
	switch exp {
	case .Win_Title:        return "Challenge for Title"
	case .European_Spot:    return "Qualify for Europe"
	case .Top_Half:         return "Top-Half Finish"
	case .Avoid_Relegation: return "Avoid Relegation"
	case .Promotion:        return "Win Promotion"
	}
	return "Mid-Table"
}

@(private)
compute_board_expectation :: proc(mw: ^Multi_League_World) -> Board_Expectation {
	div := &mw.divisions[mw.managed_div]
	t := div.teams[mw.managed_team]
	if mw.managed_div == 1 {
		if t.reputation >= 5500 {return .Promotion}
		return .Top_Half
	}
	if t.reputation >= 8500 {return .Win_Title}
	if t.reputation >= 7400 {return .European_Spot}
	if t.reputation >= 6400 {return .Top_Half}
	return .Avoid_Relegation
}

push_news :: proc(mw: ^Multi_League_World, item_date: date.CM_Date, kind: News_Kind, title, body: string) {
	// Keep inbox bounded (max 120 items) so memory stays lean across long careers
	if len(mw.inbox) >= 120 {
		old := mw.inbox[0]
		delete(old.title)
		delete(old.body)
		ordered_remove(&mw.inbox, 0)
	}
	append(&mw.inbox, News_Item{
		item_date = item_date,
		kind      = kind,
		read      = false,
		title     = strings.clone(title),
		body      = strings.clone(body),
	})
}

unread_news_count :: proc(mw: ^Multi_League_World) -> int {
	n := 0
	for item in mw.inbox {
		if !item.read {n += 1}
	}
	return n
}

mark_all_news_read :: proc(mw: ^Multi_League_World) {
	for &item in mw.inbox {item.read = true}
}

set_job_offer :: proc(mw: ^Multi_League_World, club_id: i32, div_idx, team_idx: int, club_name: string) {
	if len(mw.board.job_offer_club_name) > 0 {
		delete(mw.board.job_offer_club_name)
	}
	mw.board.job_offer_club_id = club_id
	mw.board.job_offer_div = div_idx
	mw.board.job_offer_team = team_idx
	mw.board.job_offer_club_name = len(club_name) > 0 ? strings.clone(club_name) : ""
}

clear_job_offer :: proc(mw: ^Multi_League_World) {
	set_job_offer(mw, -1, 0, 0, "")
}

init_career_depth :: proc(mw: ^Multi_League_World) {
	mw.board = Board_State{
		confidence        = 68,
		expectation       = compute_board_expectation(mw),
		job_offer_club_id = -1,
	}
	div := &mw.divisions[mw.managed_div]
	club := div.teams[mw.managed_team]
	push_news(
		mw,
		div.season_start,
		.Welcome,
		fmt.tprintf("Welcome to %s!", club.name),
		fmt.tprintf("The board expects you to %s in %s. Transfer budget: £%.2fM.",
			board_expectation_name(mw.board.expectation), div.competition_name, f64(club.transfer_budget)/1_000_000.0),
	)
}

destroy_career_depth :: proc(mw: ^Multi_League_World) {
	for item in mw.inbox {
		delete(item.title)
		delete(item.body)
	}
	delete(mw.inbox)
	mw.inbox = nil
	if len(mw.board.job_offer_club_name) > 0 {
		delete(mw.board.job_offer_club_name)
		mw.board.job_offer_club_name = ""
	}
}

@(private)
managed_league_position :: proc(mw: ^Multi_League_World) -> int {
	div := &mw.divisions[mw.managed_div]
	rows := standings(div, context.temp_allocator)
	for row in rows {
		if row.team_idx == mw.managed_team {return int(row.position)}
	}
	return len(rows)
}

evaluate_board_confidence :: proc(mw: ^Multi_League_World, today: date.CM_Date, end_of_season: bool) {
	div := &mw.divisions[mw.managed_div]
	if div.matches_played < 30 && !end_of_season {return}
	pos := managed_league_position(mw)
	target_pos := 10
	switch mw.board.expectation {
	case .Win_Title:        target_pos = 2
	case .European_Spot:    target_pos = 4
	case .Top_Half:         target_pos = 10
	case .Avoid_Relegation: target_pos = 17
	case .Promotion:        target_pos = 3
	}

	delta: i32 = 0
	if pos <= target_pos {
		delta = end_of_season ? 12 : 4
	} else if pos <= target_pos + 3 {
		delta = end_of_season ? -4 : -1
	} else {
		delta = end_of_season ? -15 : -5
	}
	mw.board.confidence = clamp(mw.board.confidence + delta, 5, 100)
	if mw.board.confidence < 35 {
		mw.board.warnings += 1
	}

	club := div.teams[mw.managed_team]
	mood := mw.board.confidence >= 75 ? "delighted" : (mw.board.confidence >= 50 ? "satisfied" : "concerned")
	push_news(
		mw,
		today,
		.Board_Update,
		fmt.tprintf("Board Confidence Update (%d%%)", mw.board.confidence),
		fmt.tprintf("The %s board is %s with position #%d (Target: %s).",
			club.name, mood, pos, board_expectation_name(mw.board.expectation)),
	)

	// High-performing managers attract job offers from top Premier Division clubs
	if mw.board.confidence >= 78 && mw.board.job_offer_club_id < 0 {
		prem := &mw.divisions[0]
		best_idx := -1
		best_rep := i16(-1)
		for t, i in prem.teams {
			if t.club_id == mw.managed_club_id {continue}
			if t.reputation > best_rep {
				best_rep = t.reputation
				best_idx = i
			}
		}
		if best_idx >= 0 {
			offer_club := prem.teams[best_idx]
			set_job_offer(mw, offer_club.club_id, 0, best_idx, offer_club.name)
			push_news(
				mw,
				today,
				.Job_Offer,
				fmt.tprintf("Job Offer from %s!", offer_club.name),
				fmt.tprintf("%s are impressed by your record and have offered you the manager's job. Review in Inbox.", offer_club.name),
			)
		}
	}
}

accept_job_offer :: proc(mw: ^Multi_League_World) -> bool {
	if mw.board.job_offer_club_id < 0 {return false}
	mw.managed_club_id = mw.board.job_offer_club_id
	locate_managed_club(mw)
	mw.board.confidence = 70
	mw.board.warnings = 0
	mw.board.expectation = compute_board_expectation(mw)
	div := &mw.divisions[mw.managed_div]
	club := div.teams[mw.managed_team]
	clear_job_offer(mw)
	push_news(
		mw,
		div.today,
		.Welcome,
		fmt.tprintf("Appointed Manager of %s", club.name),
		fmt.tprintf("You have taken charge of %s! Target: %s.", club.name, board_expectation_name(mw.board.expectation)),
	)
	return true
}

// Daily career depth check (no PRNG consumption so league determinism stays 100% unchanged).
step_career_depth_day :: proc(mw: ^Multi_League_World, today: date.CM_Date) {
	_, _, dom, _ := date.to_ymd(today)
	// Monthly board review on the 1st of each month
	if dom == 1 {
		evaluate_board_confidence(mw, today, false)
	}
	// Contract expiry warning once per season on January 1st (Bosman window opens!)
	_, mon, _, _ := date.to_ymd(today)
	if mon == 1 && dom == 1 {
		div := &mw.divisions[mw.managed_div]
		expiring := 0
		for pr in div.profiles {
			if !pr.retired && pr.team_idx == mw.managed_team && pr.contract_years_left <= 1 {
				expiring += 1
			}
		}
		if expiring > 0 {
			push_news(
				mw,
				today,
				.Contract_Expiring,
				fmt.tprintf("%d Player Contracts Expiring", expiring),
				fmt.tprintf("%d squad players have <=1 year left. Open Squad to renew or Transfers to scout Bosman targets.", expiring),
			)
		}
	}
}

step_career_depth_end_of_season :: proc(mw: ^Multi_League_World, hon: ^Season_Honours, next_start: date.CM_Date) {
	mw.board.seasons_managed += 1
	if hon.premier_champion_id == mw.managed_club_id || hon.first_div_champion_id == mw.managed_club_id {
		mw.board.trophies_won += 1
	}
	evaluate_board_confidence(mw, next_start, true)
	mw.board.expectation = compute_board_expectation(mw)

	push_news(
		mw,
		next_start,
		.Season_Summary,
		fmt.tprintf("Season %d Review — Champions: %s", hon.season_num, hon.premier_champion),
		fmt.tprintf("Div1: %s | FA Cup: %s | Euro: %s | Promoted: %s, %s, %s.",
			hon.first_div_champion, hon.fa_cup_winner, hon.euro_cup_winner,
			hon.promoted_names[0], hon.promoted_names[1], hon.promoted_names[2]),
	)
}

// Renew a player's contract for +years (wage +10%, morale +2).
renew_player_contract :: proc(w: ^Season_World, player_g: int, years: i8 = 3) -> bool {
	if player_g < 0 || player_g >= len(w.profiles) {return false}
	pr := &w.profiles[player_g]
	if pr.retired || years <= 0 {return false}
	pr.contract_years_left = min(i8(5), max(pr.contract_years_left, 0) + years)
	pr.weekly_wage = max(pr.weekly_wage + 250, pr.weekly_wage * 110 / 100)
	w.players[player_g].morale = min(i8(20), w.players[player_g].morale + 2)
	if pr.team_idx >= 0 && pr.team_idx < len(w.teams) {
		w.teams[pr.team_idx].weekly_wage_bill = compute_team_wage_bill(w, pr.team_idx)
	}
	return true
}

renew_managed_player_contract :: proc(mw: ^Multi_League_World, player_g: int, years: i8 = 3) -> bool {
	div := &mw.divisions[mw.managed_div]
	if player_g < 0 || player_g >= len(div.profiles) {return false}
	if div.profiles[player_g].team_idx != mw.managed_team {return false}
	if !renew_player_contract(div, player_g, years) {return false}
	pr := div.profiles[player_g]
	push_news(
		mw,
		div.today,
		.Contract_Expiring,
		fmt.tprintf("Contract Renewed (Staff #%d)", pr.staff_id),
		fmt.tprintf("New %d-year deal agreed at £%dk/wk.", pr.contract_years_left, pr.weekly_wage/1000),
	)
	return true
}

// Estimate asking fee: £0 if contract has expired (Bosman free transfer), else market value.
estimate_asking_fee :: proc "contextless" (pr: Player_Profile, today: date.CM_Date) -> i64 {
	if pr.contract_years_left <= 0 {return 0}
	val := estimate_player_value(pr, today)
	if pr.contract_years_left == 1 {
		return max(i64(50_000), val * 65 / 100) // discounted final-year valuation
	}
	return val
}

// Search players across all active divisions (Premier..Third Division).
search_players :: proc(mw: ^Multi_League_World, q: Scout_Query, allocator := context.allocator) -> []Scout_Hit {
	hits := make([dynamic]Scout_Hit, 0, 64, context.temp_allocator)
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	for d in 0..<n_div {
		div := &mw.divisions[d]
		for pr, g in div.profiles {
			if pr.retired {continue}
			if d == q.exclude_div && (q.exclude_team < 0 || pr.team_idx == q.exclude_team) {continue}
			if pr.current_ability < q.min_ca {continue}
			if q.bosman_only && pr.contract_years_left > 1 {continue}
			pos_id := pr.gk >= 15 ? 1 : (pr.defender >= 15 ? 2 : (pr.midfielder >= 15 ? 3 : 4))
			if q.pos_filter != 0 && q.pos_filter != pos_id {continue}
			age := player_age(pr, div.today)
			if q.max_age > 0 && age > q.max_age {continue}
			append(&hits, Scout_Hit{
				div_idx             = d,
				team_idx            = pr.team_idx,
				player_g            = g,
				staff_id            = pr.staff_id,
				club_name           = div.teams[pr.team_idx].name,
				pos_id              = pos_id,
				age                 = age,
				ca                  = pr.current_ability,
				pa                  = pr.potential,
				contract_years_left = pr.contract_years_left,
				asking_fee          = estimate_asking_fee(pr, div.today),
			})
		}
	}
	slice.sort_by(hits[:], proc(a, b: Scout_Hit) -> bool {
		if a.ca != b.ca {return a.ca > b.ca}
		if a.asking_fee != b.asking_fee {return a.asking_fee < b.asking_fee}
		return a.staff_id < b.staff_id
	})
	lim := q.limit > 0 ? min(q.limit, len(hits)) : len(hits)
	out := make([]Scout_Hit, lim, allocator)
	copy(out, hits[:lim])
	return out
}

// Execute a transfer within or across divisions (including £0 Bosman signings when contract_years_left == 0).
attempt_multi_league_transfer :: proc(
	mw: ^Multi_League_World,
	buyer_div, buyer_team: int,
	seller_div, player_g: int,
	offer: i64,
) -> Transfer_Result {
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	if buyer_div < 0 || buyer_div >= n_div || seller_div < 0 || seller_div >= n_div {return .Invalid_Player}
	bdiv := &mw.divisions[buyer_div]
	sdiv := &mw.divisions[seller_div]
	if buyer_team < 0 || buyer_team >= len(bdiv.teams) {return .Invalid_Player}
	if player_g < 0 || player_g >= len(sdiv.profiles) {return .Invalid_Player}
	pr := &sdiv.profiles[player_g]
	if pr.retired {return .Invalid_Player}
	seller_team := pr.team_idx
	if buyer_div == seller_div && buyer_team == seller_team {return .Same_Club}
	if seller_team < 0 || seller_team >= len(sdiv.teams) {return .Invalid_Player}

	buyer := &bdiv.teams[buyer_team]
	seller := &sdiv.teams[seller_team]
	asking := estimate_asking_fee(pr^, bdiv.today)
	if offer < 0 || offer > buyer.transfer_budget || offer > buyer.balance {
		return .Insufficient_Funds
	}
	if offer < asking {return .Offer_Rejected}
	if count_active_squad(sdiv, seller_team) <= 16 {
		return .Seller_Squad_Too_Small
	}

	// Settle fee (may be £0 for Bosman free signing)
	buyer.balance -= offer
	buyer.transfer_budget -= offer
	seller.balance += offer
	seller.transfer_budget += offer / 2

	moved_staff_id := pr.staff_id
	seller_name := seller.name
	if buyer_div == seller_div {
		pr.team_idx = buyer_team
		pr.contract_years_left = 3
		sdiv.players[player_g].club_id = buyer.club_id
	} else {
		// Cross-division transfer: copy active player to buyer division and mark old slot retired
		new_p := sdiv.players[player_g]
		new_p.club_id = buyer.club_id
		new_p.injury_idx = -1
		new_pr := pr^
		new_pr.team_idx = buyer_team
		new_pr.contract_years_left = 3
		pr.retired = true
		append(&bdiv.players, new_p)
		append(&bdiv.profiles, new_pr)
	}

	buyer.player_count = count_active_squad(bdiv, buyer_team)
	seller.player_count = count_active_squad(sdiv, seller_team)
	buyer.weekly_wage_bill = compute_team_wage_bill(bdiv, buyer_team)
	seller.weekly_wage_bill = compute_team_wage_bill(sdiv, seller_team)

	if buyer_div == seller_div {
		append(&bdiv.transfers, Transfer_Record{
			transfer_date = bdiv.today,
			staff_id      = moved_staff_id,
			from_team_idx = seller_team,
			to_team_idx   = buyer_team,
			fee           = offer,
		})
	}
	if buyer_div == mw.managed_div && buyer_team == mw.managed_team {
		tag := offer == 0 ? "Bosman Free Transfer" : fmt.tprintf("£%.2fM", f64(offer)/1_000_000.0)
		push_news(
			mw,
			bdiv.today,
			.Transfer_News,
			fmt.tprintf("Signing Complete (Staff #%d)", moved_staff_id),
			fmt.tprintf("Signed from %s (%s) on a 3-year contract.", seller_name, tag),
		)
	}
	return .Accepted
}
