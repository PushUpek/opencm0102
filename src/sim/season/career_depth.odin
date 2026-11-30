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

Manager_Achievement_Kind :: enum {
	Competition,
	Award,
	Transfer,
	Job,
}

Manager_Achievement :: struct {
	ach_date:  date.CM_Date,
	club_name: string,
	kind:      Manager_Achievement_Kind,
	text:      string,
}

Manager_Note :: struct {
	note_date: date.CM_Date,
	text:      string,
}

Manager_Career_Stats :: struct {
	leagues_won:    int,
	cups_won:       int,
	awards_won:     int,
	manager_points: int,
	games_played:   int,
	games_won:      int,
	games_drawn:    int,
	games_lost:     int,
	goals_scored:   int,
	goals_conceded: int,
	players_bought: int,
	players_sold:   int,
}

Board_Request_Kind :: enum {
	Expand_Stadium,
	Youth_Development,
	Extra_Transfer_Funds,
	Extra_Wage_Funds,
	Extra_Rebuild_Time,
}

FA_Request_Kind :: enum {
	Complain_Referee,
	Postpone_Match,
}

Reserve_Match_Result :: struct {
	match_date: date.CM_Date,
	home_name:  string,
	away_name:  string,
	home_goals: i16,
	away_goals: i16,
	is_home:    bool,
}

Reserve_League_State :: struct {
	played:        int,
	won:           int,
	drawn:         int,
	lost:          int,
	goals_for:     int,
	goals_against: int,
	points:        int,
	results:       [dynamic]Reserve_Match_Result,
}

Board_State :: struct {
	confidence:                 i32, // 0..100
	expectation:                Board_Expectation,
	warnings:                   int,
	seasons_managed:            int,
	trophies_won:               int,
	job_offer_club_id:          i32, // -1 if none
	job_offer_div:              int,
	job_offer_team:             int,
	job_offer_club_name:        string, // owned string when non-empty
	control_reserves:           bool,
	unemployed:                 bool,
	retired:                    bool,
	intl_nation_id:             i32, // -1 if not managing a national team
	intl_nation_name:           string,
	career_stats:               Manager_Career_Stats,
	achievements:               [dynamic]Manager_Achievement,
	notes:                      [dynamic]Manager_Note,
	manager_nickname:           string,
	board_requests_this_season: int,
	fa_requests_this_season:    int,
	stadium_capacity_bonus:     int,
	reserves:                   Reserve_League_State,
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
		intl_nation_id    = -1,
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
	record_manager_achievement(
		mw,
		div.season_start,
		club.name,
		.Job,
		fmt.tprintf("Hired as %s manager", club.name),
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
	for ach in mw.board.achievements {
		delete(ach.club_name)
		delete(ach.text)
	}
	delete(mw.board.achievements)
	mw.board.achievements = nil
	for nt in mw.board.notes {
		delete(nt.text)
	}
	delete(mw.board.notes)
	mw.board.notes = nil
	if len(mw.board.manager_nickname) > 0 {
		delete(mw.board.manager_nickname)
		mw.board.manager_nickname = ""
	}
	if len(mw.board.intl_nation_name) > 0 {
		delete(mw.board.intl_nation_name)
		mw.board.intl_nation_name = ""
	}
	for res in mw.board.reserves.results {
		delete(res.home_name)
		delete(res.away_name)
	}
	delete(mw.board.reserves.results)
	mw.board.reserves = {}
}

apply_for_international_job :: proc(mw: ^Multi_League_World, nation_id: i32, nation_name: string) -> (accepted: bool, msg: string) {
	if nation_id < 0 || len(nation_name) == 0 {return false, "Invalid nation."}
	if len(mw.board.intl_nation_name) > 0 {
		delete(mw.board.intl_nation_name)
	}
	mw.board.intl_nation_id = nation_id
	mw.board.intl_nation_name = strings.clone(nation_name)
	div := &mw.divisions[mw.managed_div]
	record_manager_achievement(mw, div.today, nation_name, .Job, fmt.tprintf("Appointed %s national team manager", nation_name))
	push_news(mw, div.today, .Job_Offer, fmt.tprintf("%s appoint national manager", nation_name),
		fmt.tprintf("The %s Football Association have appointed you as their new national team manager.", nation_name))
	return true, fmt.tprintf("Appointed manager of %s!", nation_name)
}

resign_from_international_job :: proc(mw: ^Multi_League_World) {
	if mw.board.intl_nation_id < 0 {return}
	nname := mw.board.intl_nation_name
	div := &mw.divisions[mw.managed_div]
	record_manager_achievement(mw, div.today, nname, .Job, fmt.tprintf("Resigned as %s national team manager", nname))
	push_news(mw, div.today, .Job_Offer, fmt.tprintf("Resigned from %s", nname),
		fmt.tprintf("You have stepped down as manager of the %s national team.", nname))
	delete(mw.board.intl_nation_name)
	mw.board.intl_nation_name = ""
	mw.board.intl_nation_id = -1
}

hire_staff_member :: proc(mw: ^Multi_League_World, staff_name, role_name: string) -> (ok: bool, msg: string) {
	if mw.board.unemployed {return false, "You must be managing a club to hire staff."}
	div := &mw.divisions[mw.managed_div]
	club := &div.teams[mw.managed_team]
	fee: i64 = 50_000
	if club.balance < fee {return false, "Insufficient club balance (£50K required)."}
	club.balance -= fee
	record_manager_achievement(mw, div.today, club.name, .Transfer, fmt.tprintf("Hired %s (%s)", staff_name, role_name))
	push_news(mw, div.today, .Transfer_News, fmt.tprintf("%s joins %s", staff_name, club.name),
		fmt.tprintf("%s has joined %s as %s (£50K compensation).", staff_name, club.name, role_name))
	return true, fmt.tprintf("Hired %s as %s!", staff_name, role_name)
}

@(private)
step_reserve_league_day :: proc(mw: ^Multi_League_World, today: date.CM_Date) {
	if mw.board.unemployed || mw.managed_div < 0 || mw.managed_div >= mw.active_divisions {return}
	div := &mw.divisions[mw.managed_div]
	if len(div.teams) < 2 || div.matches_played >= len(div.fixtures) {return}
	// Play a Reserve League match every 10 days during active season (up to 24 matches per season)
	if int(today.day) % 10 != 3 || mw.board.reserves.played >= 24 {return}

	opp_idx := (mw.managed_team + 1 + mw.board.reserves.played) % len(div.teams)
	if opp_idx == mw.managed_team {opp_idx = (opp_idx + 1) % len(div.teams)}
	my_t := div.teams[mw.managed_team]
	opp_t := div.teams[opp_idx]

	// Compute reserve squad average CA for both clubs
	my_ca, my_n, opp_ca, opp_n: int
	for pr in div.profiles {
		if pr.retired || !pr.in_reserves {continue}
		if pr.team_idx == mw.managed_team {my_ca += int(pr.current_ability); my_n += 1}
		else if pr.team_idx == opp_idx    {opp_ca += int(pr.current_ability); opp_n += 1}
	}
	my_str := my_n > 0 ? my_ca / my_n : 95
	opp_str := opp_n > 0 ? opp_ca / opp_n : 95

	// Deterministic hash (does NOT touch match engine PRNG!)
	seed := u32(today.year)*1009 + u32(today.day)*37 + u32(my_t.club_id)*13 + u32(opp_t.club_id)*7
	seed = (seed ~ (seed >> 13)) * 2654435761
	is_home := (mw.board.reserves.played % 2) == 0
	my_g := int(seed % 4)
	opp_g := int((seed >> 8) % 4)
	if my_str >= opp_str + 8 && my_g < 4 {my_g += 1}
	if opp_str >= my_str + 8 && opp_g < 4 {opp_g += 1}
	if is_home && (seed & 3) == 0 && my_g < 4 {my_g += 1}

	hg := i16(is_home ? my_g : opp_g)
	ag := i16(is_home ? opp_g : my_g)
	h_nm := is_home ? fmt.tprintf("%s Res", my_t.name) : fmt.tprintf("%s Res", opp_t.name)
	a_nm := is_home ? fmt.tprintf("%s Res", opp_t.name) : fmt.tprintf("%s Res", my_t.name)

	rs := &mw.board.reserves
	rs.played += 1
	rs.goals_for += my_g
	rs.goals_against += opp_g
	if my_g > opp_g      {rs.won += 1; rs.points += 3}
	else if my_g == opp_g {rs.drawn += 1; rs.points += 1}
	else                  {rs.lost += 1}

	if len(rs.results) >= 32 {
		delete(rs.results[0].home_name)
		delete(rs.results[0].away_name)
		ordered_remove(&rs.results, 0)
	}
	append(&rs.results, Reserve_Match_Result{
		match_date = today,
		home_name  = strings.clone(h_nm),
		away_name  = strings.clone(a_nm),
		home_goals = hg,
		away_goals = ag,
		is_home    = is_home,
	})
	if mw.board.control_reserves {
		push_news(mw, today, .Cup_Update,
			fmt.tprintf("Reserves: %s %d-%d %s", h_nm, hg, ag, a_nm),
			fmt.tprintf("Reserve League record: P%d W%d D%d L%d (%d pts).", rs.played, rs.won, rs.drawn, rs.lost, rs.points))
	}
}

record_manager_achievement :: proc(mw: ^Multi_League_World, ach_date: date.CM_Date, club_name: string, kind: Manager_Achievement_Kind, text: string) {
	if len(mw.board.achievements) >= 200 {
		old := mw.board.achievements[0]
		delete(old.club_name)
		delete(old.text)
		ordered_remove(&mw.board.achievements, 0)
	}
	append(&mw.board.achievements, Manager_Achievement{
		ach_date  = ach_date,
		club_name = strings.clone(club_name),
		kind      = kind,
		text      = strings.clone(text),
	})
}

add_manager_note :: proc(mw: ^Multi_League_World, note_date: date.CM_Date, text: string) {
	if len(text) == 0 {return}
	if len(mw.board.notes) >= 64 {
		delete(mw.board.notes[0].text)
		ordered_remove(&mw.board.notes, 0)
	}
	append(&mw.board.notes, Manager_Note{
		note_date = note_date,
		text      = strings.clone(text),
	})
}

set_manager_nickname :: proc(mw: ^Multi_League_World, nick: string) {
	if len(mw.board.manager_nickname) > 0 {
		delete(mw.board.manager_nickname)
		mw.board.manager_nickname = ""
	}
	if len(nick) > 0 {
		mw.board.manager_nickname = strings.clone(nick)
	}
}

submit_board_request :: proc(mw: ^Multi_League_World, req: Board_Request_Kind) -> (approved: bool, msg: string) {
	div := &mw.divisions[mw.managed_div]
	club := &div.teams[mw.managed_team]
	b := &mw.board
	if b.board_requests_this_season >= 4 {
		push_news(mw, div.today, .Board_Update, "Board Request Rejected",
			fmt.tprintf("The %s board feel you have made too many requests this season and have turned down your latest proposal.", club.name))
		return false, "Board rejected request (too many requests this season)."
	}
	b.board_requests_this_season += 1

	switch req {
	case .Expand_Stadium:
		if b.confidence >= 65 && club.balance >= 5_000_000 {
			club.balance -= 1_500_000
			b.stadium_capacity_bonus += 4500
			push_news(mw, div.today, .Board_Update, "Stadium Expansion Approved",
				fmt.tprintf("The %s directors approved a £1.50M stadium expansion adding 4,500 extra seats!", club.name))
			return true, "Board approved stadium expansion (+4,500 capacity)!"
		}
		push_news(mw, div.today, .Board_Update, "Stadium Expansion Rejected",
			fmt.tprintf("The %s board do not feel the club currently has the funds or need to expand the stadium.", club.name))
		return false, "Board rejected stadium expansion request."
	case .Youth_Development:
		if b.confidence >= 60 && club.balance >= 2_000_000 {
			club.balance -= 500_000
			push_news(mw, div.today, .Board_Update, "Youth Facilities Investment",
				fmt.tprintf("The %s board have approved £500K for improved youth development facilities.", club.name))
			return true, "Board approved investment in youth development!"
		}
		push_news(mw, div.today, .Board_Update, "Youth Investment Rejected",
			fmt.tprintf("The %s directors feel the existing youth setup is already sufficient for the club's needs.", club.name))
		return false, "Board rejected youth development request."
	case .Extra_Transfer_Funds:
		if b.confidence >= 60 && club.balance > club.transfer_budget + 1_500_000 {
			bonus := min(i64(2_500_000), (club.balance - club.transfer_budget) / 3)
			club.transfer_budget += bonus
			push_news(mw, div.today, .Board_Update, "Extra Transfer Funds Approved",
				fmt.tprintf("The %s board have made an extra £%.2fM available for transfers.", club.name, f64(bonus)/1_000_000.0))
			return true, "Board approved extra transfer funds!"
		}
		push_news(mw, div.today, .Board_Update, "Transfer Funds Request Rejected",
			fmt.tprintf("The %s board cannot justify increasing the transfer budget at this time.", club.name))
		return false, "Board rejected extra transfer funds request."
	case .Extra_Wage_Funds:
		if b.confidence >= 55 && club.balance >= 1_000_000 {
			push_news(mw, div.today, .Board_Update, "Wage Budget Increased",
				fmt.tprintf("The %s directors have agreed to give you greater flexibility with the club's wage structure.", club.name))
			return true, "Board approved extra funds for wages!"
		}
		push_news(mw, div.today, .Board_Update, "Wage Funds Request Rejected",
			fmt.tprintf("The %s board are concerned about the wage bill and declined to increase wage funds.", club.name))
		return false, "Board rejected extra wage funds request."
	case .Extra_Rebuild_Time:
		if b.confidence >= 40 {
			b.confidence = min(i32(100), b.confidence + 6)
			push_news(mw, div.today, .Board_Update, "Board Grant Extra Time",
				fmt.tprintf("The %s board appreciate your honesty and have agreed to give you extra time to rebuild the squad.", club.name))
			return true, "Board agreed to give extra time to rebuild the squad."
		}
		b.confidence = max(i32(0), b.confidence - 5)
		push_news(mw, div.today, .Board_Update, "Board Lose Patience",
			fmt.tprintf("The %s directors were unimpressed by your request for more time and expect immediate results.", club.name))
		return false, "Board rejected your request for extra time."
	}
	return false, "Request processed."
}

submit_fa_request :: proc(mw: ^Multi_League_World, req: FA_Request_Kind) -> (approved: bool, msg: string) {
	div := &mw.divisions[mw.managed_div]
	club := &div.teams[mw.managed_team]
	mw.board.fa_requests_this_season += 1
	switch req {
	case .Complain_Referee:
		push_news(mw, div.today, .Board_Update, "FA Consider Referee Complaint",
			fmt.tprintf("The Football Association have noted %s's formal complaint regarding recent match officiating.", club.name))
		return true, "Formal complaint submitted to the Football Association."
	case .Postpone_Match:
		// Count injured players at managed club; approve postponement if >= 3 unavailable and an upcoming fixture exists
		unavail := 0
		for ps, g in div.players {
			if g < len(div.profiles) && !div.profiles[g].retired && div.profiles[g].team_idx == mw.managed_team && ps.injury_idx >= 0 {
				unavail += 1
			}
		}
		if unavail >= 3 {
			for &fx in div.fixtures {
				if !fx.played && (fx.home_idx == mw.managed_team || fx.away_idx == mw.managed_team) {
					fx.match_date = date.add_days(fx.match_date, 7)
					push_news(mw, div.today, .Board_Update, "FA Approve Match Postponement",
						fmt.tprintf("Due to %d unavailable players, the FA postponed %s's next fixture by 7 days.", unavail, club.name))
					return true, "FA approved match postponement (+7 days)!"
				}
			}
		}
		push_news(mw, div.today, .Board_Update, "FA Reject Postponement Request",
			fmt.tprintf("The Football Association rejected %s's request (need at least 3 injured players).", club.name))
		return false, "FA rejected postponement (requires >=3 injured players)."
	}
	return false, "FA request submitted."
}

resign_from_current_club :: proc(mw: ^Multi_League_World) {
	div := &mw.divisions[mw.managed_div]
	club := div.teams[mw.managed_team]
	mw.board.unemployed = true
	mw.board.control_reserves = false
	record_manager_achievement(mw, div.today, club.name, .Job, fmt.tprintf("Resigned as %s manager", club.name))
	push_news(mw, div.today, .Job_Offer, fmt.tprintf("Resigned from %s", club.name),
		fmt.tprintf("You have stepped down as manager of %s. Use Job Information to apply for available positions.", club.name))
}

retire_manager :: proc(mw: ^Multi_League_World) {
	div := &mw.divisions[mw.managed_div]
	club := div.teams[mw.managed_team]
	mw.board.retired = true
	mw.board.unemployed = true
	mw.board.control_reserves = false
	record_manager_achievement(mw, div.today, club.name, .Job, "Retired from football management")
	push_news(mw, div.today, .Job_Offer, "Manager Retired",
		"You have announced your retirement from football management.")
}

apply_for_club_job :: proc(mw: ^Multi_League_World, div_idx, team_idx: int) -> (accepted: bool, msg: string) {
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	if div_idx < 0 || div_idx >= n_div {return false, "Invalid division."}
	dw := &mw.divisions[div_idx]
	if team_idx < 0 || team_idx >= len(dw.teams) {return false, "Invalid club."}
	target := dw.teams[team_idx]
	mw.managed_club_id = target.club_id
	locate_managed_club(mw)
	mw.board.unemployed = false
	mw.board.retired = false
	mw.board.confidence = 68
	mw.board.warnings = 0
	mw.board.board_requests_this_season = 0
	mw.board.expectation = compute_board_expectation(mw)
	clear_job_offer(mw)
	record_manager_achievement(mw, dw.today, target.name, .Job, fmt.tprintf("Hired as %s manager", target.name))
	push_news(mw, dw.today, .Job_Offer, fmt.tprintf("%s appoint new manager", target.name),
		fmt.tprintf("The %s board are delighted to welcome you as their new manager. Expectation: %s.",
			target.name, board_expectation_name(mw.board.expectation)))
	return true, fmt.tprintf("Appointed manager of %s!", target.name)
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
	// Unemployed manager: generate periodic AI club job offers every 14 days
	if mw.board.unemployed && !mw.board.retired && mw.board.job_offer_club_id < 0 && int(today.day) % 14 == 5 {
		n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
		cand_d := int(today.day / 14) % n_div
		cdw := &mw.divisions[cand_d]
		if len(cdw.teams) > 0 {
			rows := standings(cdw, context.temp_allocator)
			pick := rows[len(rows) - 1]
			set_job_offer(mw, pick.club_id, cand_d, pick.team_idx, pick.name)
			push_news(mw, today, .Job_Offer, fmt.tprintf("Job Offer: %s", pick.name),
				fmt.tprintf("%s have approached you to take over as their new manager! Open Job Information to accept.", pick.name))
		}
	}
	// Step Reserve League fixtures deterministically
	step_reserve_league_day(mw, today)
}

step_career_depth_end_of_season :: proc(mw: ^Multi_League_World, hon: ^Season_Honours, next_start: date.CM_Date) {
	// Reset Reserve League table for the new season
	for res in mw.board.reserves.results {
		delete(res.home_name)
		delete(res.away_name)
	}
	clear(&mw.board.reserves.results)
	mw.board.reserves.played = 0
	mw.board.reserves.won = 0
	mw.board.reserves.drawn = 0
	mw.board.reserves.lost = 0
	mw.board.reserves.goals_for = 0
	mw.board.reserves.goals_against = 0
	mw.board.reserves.points = 0
	mw.board.seasons_managed += 1
	div := &mw.divisions[mw.managed_div]
	club_name := (mw.managed_team >= 0 && mw.managed_team < len(div.teams)) ? div.teams[mw.managed_team].name : ""
	if hon.premier_champion_id == mw.managed_club_id {
		mw.board.trophies_won += 1
		mw.board.career_stats.leagues_won += 1
		mw.board.career_stats.manager_points += 100
		record_manager_achievement(mw, next_start, club_name, .Competition, fmt.tprintf("Won Premier Division (Season %d)", hon.season_num))
	} else if hon.first_div_champion_id == mw.managed_club_id {
		mw.board.trophies_won += 1
		mw.board.career_stats.leagues_won += 1
		mw.board.career_stats.manager_points += 60
		record_manager_achievement(mw, next_start, club_name, .Competition, fmt.tprintf("Won First Division (Season %d)", hon.season_num))
	}
	if len(club_name) > 0 && hon.fa_cup_winner == club_name {
		mw.board.trophies_won += 1
		mw.board.career_stats.cups_won += 1
		mw.board.career_stats.manager_points += 75
		record_manager_achievement(mw, next_start, club_name, .Competition, fmt.tprintf("Won Domestic Cup (Season %d)", hon.season_num))
	}
	if hon.euro_cup_winner_id == mw.managed_club_id {
		mw.board.trophies_won += 1
		mw.board.career_stats.cups_won += 1
		mw.board.career_stats.manager_points += 150
		record_manager_achievement(mw, next_start, club_name, .Competition, fmt.tprintf("Won European Champions Cup (Season %d)", hon.season_num))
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
		mw.board.career_stats.players_bought += 1
		tag := offer == 0 ? "Bosman Free Transfer" : fmt.tprintf("£%.2fM", f64(offer)/1_000_000.0)
		record_manager_achievement(mw, bdiv.today, buyer.name, .Transfer, fmt.tprintf("Signed player from %s (%s)", seller_name, tag))
		push_news(
			mw,
			bdiv.today,
			.Transfer_News,
			fmt.tprintf("Signing Complete (Staff #%d)", moved_staff_id),
			fmt.tprintf("Signed from %s (%s) on a 3-year contract.", seller_name, tag),
		)
	}
	if seller_div == mw.managed_div && seller_team == mw.managed_team {
		mw.board.career_stats.players_sold += 1
	}
	return .Accepted
}
