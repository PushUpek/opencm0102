package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import save "../sim/save"
import season "../sim/season"

// Authentic CM 01/02 Pre-Match, Post-Match, and Sidebar Flow (Stages 1, 4, 5):
//   - Evening / Afternoon Fixtures (before team selection)
//   - Next Match briefing (Date, Venue, Match Rules, Weather, Pitch, Referee, Club News)
//   - Please Confirm (Squad Validation: captain, subs count, injuries -> No | Yes)
//   - Evening / Afternoon Results (after Full Time -> clickable scores -> back to Squad)
//   - Nations & Clubs browser
//   - Authentic game.mbr 8-box sidebar with green flyout menus (Manager, Competitions, Find, Game Options)
//   - Smart Continue Game (advances AM -> PM -> EVE -> next day, stops on unread News / Matchday)

Sidebar_Popup :: enum {
	None,
	Manager,
	Competitions,
	Find,
	Options,
}

Pre_Match_Stage :: enum {
	None,
	Fixtures_Preview, // Evening / Afternoon Fixtures
	Squad_Selection,  // Club Squad with flashing match box
	Confirm_Screen,   // Please Confirm (No | Yes)
}

Pending_Match_Info :: struct {
	active:       bool,
	stage:        Pre_Match_Stage,
	kind:         season.Match_Kind,
	div_idx:      int,
	fixture_idx:  int, // League fixture index, or -1
	friendly_idx: int, // app.friendlies index, or -1
	cup_tie_idx:  int, // divisions[0].cup.ties index, or -1
	euro_tie_idx: int, // mw.euro_cup.ties index, or -1
	home_idx:     int,
	away_idx:     int,
	ctx:          season.Match_Context,
	validation:   season.Squad_Validation,
}

Matchday_Row :: struct {
	home_tag:   string,
	away_tag:   string,
	home_name:  string,
	away_name:  string,
	home_goals: i16,
	away_goals: i16,
	played:     bool,
	is_user:    bool,
	fixture_i:  int,
}

@(private)
app_player_name_cb :: proc(user_data: rawptr, staff_id: i32) -> string {
	app := cast(^App_State)user_data
	return player_name(app, staff_id)
}

// Pick an authentic CM 01/02 referee from game/Data/officials.dat
pick_official_referee :: proc(app: ^App_State, match_date: date.CM_Date, home_id, away_id: i32) -> string {
	n := db.official_count(&app.database)
	if n <= 0 {return ""}
	_, month, dom, _ := date.to_ymd(match_date)
	h := u32(home_id)*2654435761 + u32(away_id)*40503 + u32(month)*31 + u32(dom)*17
	for tries in 0..<16 {
		idx := int((h + u32(tries)*97) % u32(n))
		off, ok := db.official_at(&app.database, idx)
		if !ok {continue}
		fn, ok1 := db.first_name(&app.database, off.first_name_id)
		sn, ok2 := db.second_name(&app.database, off.second_name_id)
		if ok2 && len(sn) > 0 {
			if ok1 && len(fn) > 0 {
				return fmt.tprintf("%c. %s", fn[0], sn)
			}
			return sn
		}
	}
	return ""
}

div_short_tag :: proc(comp_name: string, div_idx: int) -> string {
	if strings.contains(comp_name, "Premier") {return "PRM"}
	if strings.contains(comp_name, "First")   {return "D1"}
	if strings.contains(comp_name, "Second")  {return "D2"}
	if strings.contains(comp_name, "Third")   {return "D3"}
	return fmt.tprintf("D%d", div_idx + 1)
}

// Find the next upcoming match for the managed club (today or future) for the Next Match screen.
find_next_user_match_info :: proc(app: ^App_State) -> (found: bool, mdate: date.CM_Date, kind: season.Match_Kind, ctx: season.Match_Context, is_home: bool, opp_name: string) {
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	today := mw_div.today

	best_found := false
	best_date := today

	// 1. Check unplayed Pre-Season Friendlies
	for fr in app.friendlies {
		if fr.played {continue}
		if date.compare(fr.match_date, today) < 0 {continue}
		if !best_found || date.compare(fr.match_date, best_date) < 0 {
			best_found = true
			best_date = fr.match_date
			kind = .Friendly
			is_home = fr.is_home
			opp_name = fr.opponent
			h_name := fr.is_home ? mt.name : fr.opponent
			a_name := fr.is_home ? fr.opponent : mt.name
			det := lookup_club_detail(&app.database, mt.club_id)
			venue := fr.is_home ? det.stadium_name : fmt.tprintf("%s Stadium", fr.opponent)
			ref := pick_official_referee(app, fr.match_date, mt.club_id, mt.club_id + 17)
			ctx = season.build_match_context(.Friendly, "Friendly", h_name, a_name, mt.club_id, mt.club_id + 17, venue, int(det.capacity), fr.match_date, ref)
		}
	}

	// 2. Check unplayed Domestic Cup ties (Premier / div 0)
	if app.mw.managed_div == 0 {
		for tie in app.mw.divisions[0].cup.ties {
			if tie.played {continue}
			if tie.home_idx != app.mw.managed_team && tie.away_idx != app.mw.managed_team {continue}
			if date.compare(tie.match_date, today) < 0 {continue}
			if !best_found || date.compare(tie.match_date, best_date) < 0 {
				best_found = true
				best_date = tie.match_date
				kind = .Domestic_Cup
				is_home = tie.home_idx == app.mw.managed_team
				ht := mw_div.teams[tie.home_idx]
				at := mw_div.teams[tie.away_idx]
				opp_name = is_home ? at.name : ht.name
				det := lookup_club_detail(&app.database, ht.club_id)
				ref := pick_official_referee(app, tie.match_date, ht.club_id, at.club_id)
				ctx = season.build_match_context(.Domestic_Cup, season.cup_round_name(tie.round), ht.name, at.name, ht.club_id, at.club_id, det.stadium_name, int(det.capacity), tie.match_date, ref)
			}
		}
	}

	// 3. Check unplayed League fixtures
	for f in mw_div.fixtures {
		if f.played {continue}
		if f.home_idx != app.mw.managed_team && f.away_idx != app.mw.managed_team {continue}
		if date.compare(f.match_date, today) < 0 {continue}
		if !best_found || date.compare(f.match_date, best_date) < 0 {
			best_found = true
			best_date = f.match_date
			kind = .League
			is_home = f.home_idx == app.mw.managed_team
			ht := mw_div.teams[f.home_idx]
			at := mw_div.teams[f.away_idx]
			opp_name = is_home ? at.name : ht.name
			det := lookup_club_detail(&app.database, ht.club_id)
			ref := pick_official_referee(app, f.match_date, ht.club_id, at.club_id)
			ctx = season.build_match_context(.League, mw_div.competition_name, ht.name, at.name, ht.club_id, at.club_id, det.stadium_name, int(det.capacity), f.match_date, ref)
		}
	}

	return best_found, best_date, kind, ctx, is_home, opp_name
}

// Check if the managed club has a playable match TODAY (Friendly, Cup, or League) and enter Fixtures Preview!
detect_user_match_today :: proc(app: ^App_State) -> bool {
	if app.has_live_match || app.pending.active {return true}
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	today := mw_div.today

	// 1. Playable Pre-Season Friendly today?
	for fr, fi in app.friendlies {
		if !fr.played && date.compare(fr.match_date, today) == 0 {
			opp_idx := (app.mw.managed_team + 3 + fi*4) % max(2, len(mw_div.teams))
			if opp_idx == app.mw.managed_team {opp_idx = (opp_idx + 1) % len(mw_div.teams)}
			h_idx := fr.is_home ? app.mw.managed_team : opp_idx
			a_idx := fr.is_home ? opp_idx : app.mw.managed_team
			h_name := fr.is_home ? mt.name : fr.opponent
			a_name := fr.is_home ? fr.opponent : mt.name
			det := lookup_club_detail(&app.database, mt.club_id)
			venue := fr.is_home ? det.stadium_name : fmt.tprintf("%s Stadium", fr.opponent)
			ref := pick_official_referee(app, today, mt.club_id, mw_div.teams[opp_idx].club_id)
			app.day_phase = .EVE
			app.pending = Pending_Match_Info{
				active       = true,
				stage        = .Fixtures_Preview,
				kind         = .Friendly,
				div_idx      = app.mw.managed_div,
				fixture_idx  = -1,
				friendly_idx = fi,
				cup_tie_idx  = -1,
				euro_tie_idx = -1,
				home_idx     = h_idx,
				away_idx     = a_idx,
				ctx          = season.build_match_context(.Friendly, "Friendlies", h_name, a_name, mt.club_id, mw_div.teams[opp_idx].club_id, venue, int(det.capacity), today, ref),
			}
			populate_matchday_rows(app)
			ensure_custom_xi_for_match(app, 9, 9)
			switch_view(app, .Matchday_Fixtures)
			set_status(app, fmt.tprintf("Friendly Matchday: %s v %s — Click Continue Game to pick your team.", h_name, a_name))
			return true
		}
	}

	// 2. Playable Domestic Cup tie today?
	if app.mw.managed_div == 0 {
		for tie, ti in app.mw.divisions[0].cup.ties {
			if tie.played {continue}
			if date.compare(tie.match_date, today) != 0 {continue}
			if tie.home_idx == app.mw.managed_team || tie.away_idx == app.mw.managed_team {
				ht := mw_div.teams[tie.home_idx]
				at := mw_div.teams[tie.away_idx]
				det := lookup_club_detail(&app.database, ht.club_id)
				ref := pick_official_referee(app, today, ht.club_id, at.club_id)
				app.day_phase = .PM
				app.pending = Pending_Match_Info{
					active       = true,
					stage        = .Fixtures_Preview,
					kind         = .Domestic_Cup,
					div_idx      = 0,
					fixture_idx  = -1,
					friendly_idx = -1,
					cup_tie_idx  = ti,
					euro_tie_idx = -1,
					home_idx     = tie.home_idx,
					away_idx     = tie.away_idx,
					ctx          = season.build_match_context(.Domestic_Cup, season.cup_round_name(tie.round), ht.name, at.name, ht.club_id, at.club_id, det.stadium_name, int(det.capacity), today, ref),
				}
				populate_matchday_rows(app)
				ensure_custom_xi_for_match(app, 5, 3)
				switch_view(app, .Matchday_Fixtures)
				set_status(app, fmt.tprintf("%s: %s v %s — Click Continue Game to pick your team.", season.cup_round_name(tie.round), ht.name, at.name))
				return true
			}
		}
	}

	// 3. League match today?
	f_idx, found := season.find_team_fixture_today(mw_div, app.mw.managed_team)
	if found {
		f := mw_div.fixtures[f_idx]
		ht := mw_div.teams[f.home_idx]
		at := mw_div.teams[f.away_idx]
		det := lookup_club_detail(&app.database, ht.club_id)
		ref := pick_official_referee(app, today, ht.club_id, at.club_id)
		app.day_phase = .PM
		app.pending = Pending_Match_Info{
			active       = true,
			stage        = .Fixtures_Preview,
			kind         = .League,
			div_idx      = app.mw.managed_div,
			fixture_idx  = f_idx,
			friendly_idx = -1,
			cup_tie_idx  = -1,
			euro_tie_idx = -1,
			home_idx     = f.home_idx,
			away_idx     = f.away_idx,
			ctx          = season.build_match_context(.League, mw_div.competition_name, ht.name, at.name, ht.club_id, at.club_id, det.stadium_name, int(det.capacity), today, ref),
		}
		populate_matchday_rows(app)
		ensure_custom_xi_for_match(app, 5, 3)
		switch_view(app, .Matchday_Fixtures)
		set_status(app, fmt.tprintf("Match Day: %s v %s — Click Continue Game to select your squad.", ht.name, at.name))
		return true
	}

	return false
}

ensure_custom_xi_for_match :: proc(app: ^App_State, max_named, max_used: int) {
	// Never auto-pick the user's squad — only sync matchday sub limits and keep manual selection!
	app.custom_xi_ready = true
	app.custom_xi.max_subs_named = max_named
	app.custom_xi.max_subs_used = max_used
	if app.custom_xi.bench_n > max_named {app.custom_xi.bench_n = max_named}
}

populate_matchday_rows :: proc(app: ^App_State) {
	clear(&app.matchday_rows)
	mw_div := managed_world(app)
	tag := div_short_tag(mw_div.competition_name, app.mw.managed_div)
	p := &app.pending

	switch p.kind {
	case .Friendly:
		append(&app.matchday_rows, Matchday_Row{
			home_tag  = p.home_idx == app.mw.managed_team ? tag : "INT",
			away_tag  = p.away_idx == app.mw.managed_team ? tag : "INT",
			home_name = season.ctx_home(&p.ctx),
			away_name = season.ctx_away(&p.ctx),
			is_user   = true,
			fixture_i = -1,
		})
		// Add a few realistic concurrent club friendlies from the same division
		n_t := len(mw_div.teams)
		added := 0
		for i := 0; i + 1 < n_t && added < 6; i += 2 {
			if i == app.mw.managed_team || i + 1 == app.mw.managed_team {continue}
			append(&app.matchday_rows, Matchday_Row{
				home_tag  = tag,
				away_tag  = tag,
				home_name = mw_div.teams[i].name,
				away_name = mw_div.teams[i + 1].name,
				is_user   = false,
				fixture_i = -1,
			})
			added += 1
		}
	case .Domestic_Cup:
		for tie, ti in app.mw.divisions[0].cup.ties {
			if date.compare(tie.match_date, mw_div.today) != 0 {continue}
			append(&app.matchday_rows, Matchday_Row{
				home_tag   = tag,
				away_tag   = tag,
				home_name  = mw_div.teams[tie.home_idx].name,
				away_name  = mw_div.teams[tie.away_idx].name,
				home_goals = tie.home_goals,
				away_goals = tie.away_goals,
				played     = tie.played,
				is_user    = tie.home_idx == app.mw.managed_team || tie.away_idx == app.mw.managed_team,
				fixture_i  = ti,
			})
		}
	case .League, .Euro_Cup:
		for f, fi in mw_div.fixtures {
			if date.compare(f.match_date, mw_div.today) != 0 {continue}
			append(&app.matchday_rows, Matchday_Row{
				home_tag   = tag,
				away_tag   = tag,
				home_name  = mw_div.teams[f.home_idx].name,
				away_name  = mw_div.teams[f.away_idx].name,
				home_goals = f.home_goals,
				away_goals = f.away_goals,
				played     = f.played,
				is_user    = f.home_idx == app.mw.managed_team || f.away_idx == app.mw.managed_team,
				fixture_i  = fi,
			})
		}
	}
}

// Launch the actual Match Day after user clicks "Yes" on Please Confirm!
launch_confirmed_match :: proc(app: ^App_State) -> bool {
	if !app.pending.active {return false}
	p := app.pending
	w := &app.mw.divisions[p.div_idx]
	ai_tac := season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal}
	h_tac := p.home_idx == app.mw.managed_team ? app.user_tactic : ai_tac
	a_tac := p.away_idx == app.mw.managed_team ? app.user_tactic : ai_tac

	lm: season.Live_Match_State
	ok: bool
	if p.kind == .League && p.fixture_idx >= 0 {
		lm, ok = season.start_live_match_full_engine(w, &app.engine_assets, p.fixture_idx, h_tac, a_tac)
	} else {
		lm, ok = season.start_live_match_full_engine_custom(w, &app.engine_assets, p.kind, p.home_idx, p.away_idx, h_tac, a_tac, p.ctx.max_subs_named, p.ctx.max_subs_used)
	}
	if !ok {return false}

	user_side := p.home_idx == app.mw.managed_team ? 0 : 1
	lm.user_side = user_side
	lm.kind = p.kind
	lm.ctx = p.ctx
	lm.friendly_idx = p.friendly_idx
	lm.cup_tie_idx = p.cup_tie_idx
	lm.euro_tie_idx = p.euro_tie_idx
	// Enable authentic CM 01/02 stoppage time (1..3 min 1st half, 2..4 min 2nd half) for interactive matches
	sh := u32(p.home_idx + 3)*37 + u32(p.away_idx + 7)*73 + u32(w.days_simulated)*19
	lm.stoppage_1st = 1 + int(sh % 3)
	lm.stoppage_2nd = 2 + int((sh >> 3) % 3)

	app.custom_xi.tactic = app.user_tactic
	app.custom_xi.captain_slot = app.captain_slot
	app.custom_xi.max_subs_named = p.ctx.max_subs_named
	app.custom_xi.max_subs_used = p.ctx.max_subs_used
	lm.squads[user_side] = app.custom_xi

	// Populate concurrent live matches for authentic Latest Scores tab!
	for row, ri in app.matchday_rows {
		cm := season.Concurrent_Match_Live{
			fixture_idx = row.fixture_i,
			home_name   = row.home_name,
			away_name   = row.away_name,
			home_tag    = row.home_tag,
			away_tag    = row.away_tag,
			is_user     = row.is_user,
		}
		if !row.is_user {
			// Deterministic preview goals & minutes for concurrent matches
			seed_v := u32(ri + 1)*2654435761 + u32(w.days_simulated + 7)*40503 + u32(len(row.home_name))*131
			gh := int(seed_v % 3)
			ga := int((seed_v >> 4) % 3)
			cm.final_h = i16(gh)
			cm.final_a = i16(ga)
			sample_names := [8]string{"Smith", "Jones", "Taylor", "Davies", "Wright", "Phillips", "Cole", "Owen"}
			for k in 0..<min(6, gh) {
				cm.goal_mins_h[k] = 10 + int((seed_v + u32(k*29)) % 76)
				cm.scorer_h[k] = sample_names[(int(seed_v) + k*3) % 8]
				cm.scorer_h_n += 1
			}
			for k in 0..<min(6, ga) {
				cm.goal_mins_a[k] = 12 + int((seed_v + u32(k*37 + 11)) % 75)
				cm.scorer_a[k] = sample_names[(int(seed_v) + k*5 + 2) % 8]
				cm.scorer_a_n += 1
			}
		}
		append(&lm.concurrent, cm)
	}

	app.live_match = lm
	app.live_match_div = p.div_idx
	app.has_live_match = true
	app.pending.active = false
	app.pending.stage = .None
	app.has_pre_match = false
	app.last_sfx_ev_count = 0
	app.match_playing = false
	app.match_accum = 0
	app.sub_out_slot = -1
	app.match_sub_view = .Overview
	app.in_match_tactics_side = -1
	app.match_speed_popup = false
	switch_view(app, .Match_Day)
	set_status(app, fmt.tprintf("%s v %s — Click Kick Off Match (or SPACE)!", season.ctx_home(&p.ctx), season.ctx_away(&p.ctx)))
	return true
}

// Capture a real Match_Report_Summary at Full Time and transition to Evening/Afternoon Results!
finish_live_match_to_results :: proc(app: ^App_State) {
	if !app.has_live_match {return}
	lw := &app.mw.divisions[app.live_match_div]
	lm := &app.live_match

	// Persist Match_Context inside app.results_ctx so all report strings remain valid across frames!
	app.results_ctx = lm.ctx

	// Save real Match_Report_Summary for Last Match & clickable Results/Fixtures
	season.destroy_match_report_summary(&app.last_match_report)
	rep := season.Match_Report_Summary{
		valid            = true,
		match_date       = lw.today,
		kind             = lm.kind,
		competition_name = season.ctx_comp(&app.results_ctx),
		venue_name       = season.ctx_venue(&app.results_ctx),
		referee_name     = season.ctx_referee(&app.results_ctx),
		weather_desc     = season.ctx_weather(&app.results_ctx),
		attendance       = lm.ctx.attendance,
		home_name        = season.ctx_home(&app.results_ctx),
		away_name        = season.ctx_away(&app.results_ctx),
		home_club_id     = lm.ctx.home_club_id,
		away_club_id     = lm.ctx.away_club_id,
		home_goals       = lm.goals[0],
		away_goals       = lm.goals[1],
		ht_home_goals    = lm.ht_goals[0],
		ht_away_goals    = lm.ht_goals[1],
		shots            = lm.shots,
		shots_on         = lm.shots_on_target,
		corners          = lm.corners,
		free_kicks       = lm.free_kicks,
		throw_ins        = lm.throw_ins,
		fouls            = lm.fouls,
		offsides         = lm.offsides,
		yellows          = lm.yellows,
		reds             = lm.reds,
		zone_ticks       = lm.zone_ticks,
		zone_poss        = lm.zone_poss,
		possession_ticks = lm.possession_ticks,
		home_pstats      = lm.pstats[0],
		away_pstats      = lm.pstats[1],
		events           = make([dynamic]season.Match_Event, len(lm.events)),
	}
	for side in 0..<2 {
		rep.pass_pct[side]   = lm.passes_att[side] > 0 ? lm.passes_cmp[side]*100/lm.passes_att[side] : 72
		rep.tackle_pct[side] = lm.tackles_att[side] > 0 ? lm.tackles_won[side]*100/lm.tackles_att[side] : 50
		rep.header_pct[side] = lm.headers_att[side] > 0 ? lm.headers_won[side]*100/lm.headers_att[side] : 50
	}
	copy(rep.events[:], lm.events[:])
	for s in 0..<lm.squads[0].starter_n {
		g := lm.squads[0].starters[s]
		rep.home_staff_ids[s] = lw.profiles[g].staff_id
		rep.home_ratings[s] = compute_live_rating(lm, 0, lw.profiles[g].staff_id, s)
		rep.home_lineup_n = s + 1
	}
	for s in 0..<lm.squads[1].starter_n {
		g := lm.squads[1].starters[s]
		rep.away_staff_ids[s] = lw.profiles[g].staff_id
		rep.away_ratings[s] = compute_live_rating(lm, 1, lw.profiles[g].staff_id, s)
		rep.away_lineup_n = s + 1
	}
	app.last_match_report = rep

	// Commit result according to match kind
	switch lm.kind {
	case .League:
		app.report_div = app.live_match_div
		app.report_fixture = lm.fixture_idx
		_ = season.commit_live_match(lw, lm)
	case .Friendly:
		_ = season.commit_live_match_non_league(lw, lm)
		if lm.friendly_idx >= 0 && lm.friendly_idx < len(app.friendlies) {
			app.friendlies[lm.friendly_idx].home_goals = lm.goals[0]
			app.friendlies[lm.friendly_idx].away_goals = lm.goals[1]
			app.friendlies[lm.friendly_idx].played = true
		}
	case .Domestic_Cup:
		_ = season.commit_live_match_non_league(lw, lm)
		if lm.cup_tie_idx >= 0 && lm.cup_tie_idx < len(lw.cup.ties) {
			tie := &lw.cup.ties[lm.cup_tie_idx]
			tie.home_goals = lm.goals[0]
			tie.away_goals = lm.goals[1]
			if tie.home_goals == tie.away_goals {
				tie.penalties = true
				tie.home_pen = 5
				tie.away_pen = 4
				tie.winner_idx = tie.home_idx
			} else {
				tie.winner_idx = tie.home_goals > tie.away_goals ? tie.home_idx : tie.away_idx
			}
			tie.played = true
		}
	case .Euro_Cup:
		_ = season.commit_live_match_non_league(lw, lm)
	}

	// Update Matchday_Rows with final scores for Evening / Afternoon Results!
	for &row, ri in app.matchday_rows {
		if row.is_user {
			row.home_goals = lm.goals[0]
			row.away_goals = lm.goals[1]
			row.played = true
		} else if ri < len(lm.concurrent) {
			row.home_goals = lm.concurrent[ri].final_h
			row.away_goals = lm.concurrent[ri].final_a
			row.played = true
		}
	}

	// Queue authentic post-match Inbox news (result + red card / injury notices)
	append(&app.mw.inbox, season.News_Item{
		item_date = lw.today,
		kind      = lm.kind == .League ? .Board_Update : .Cup_Update,
		read      = false,
		title     = fmt.aprintf("%s %d - %d %s (%s)", season.ctx_home(&lm.ctx), lm.goals[0], lm.goals[1], season.ctx_away(&lm.ctx), season.ctx_comp(&lm.ctx)),
		body      = fmt.aprintf("Full Time at %s (Attendance: %d). %s %d - %d %s (HT %d-%d). Referee: %s. Weather: %s.",
			season.ctx_venue(&lm.ctx), lm.ctx.attendance, season.ctx_home(&lm.ctx), lm.goals[0], lm.goals[1], season.ctx_away(&lm.ctx),
			lm.ht_goals[0], lm.ht_goals[1], season.ctx_referee(&lm.ctx), season.ctx_weather(&lm.ctx)),
	})
	if lm.user_side >= 0 && lm.reds[lm.user_side] > 0 {
		append(&app.mw.inbox, season.News_Item{
			item_date = lw.today,
			kind      = .Injury_Report,
			read      = false,
			title     = strings.clone("Disciplinary update: Red card in match"),
			body      = fmt.aprintf("Your side received %d red card(s) against %s. Review your squad selection before the next match.",
				lm.reds[lm.user_side], lm.user_side == 0 ? season.ctx_away(&lm.ctx) : season.ctx_home(&lm.ctx)),
		})
	}

	app.results_comp_name = season.ctx_comp(&app.results_ctx)
	app.results_kind = lm.kind

	season.destroy_live_match(lm)
	app.has_live_match = false
	app.in_match_tactics_side = -1
	app.post_match_results_active = true
	switch_view(app, .Matchday_Results)
	set_status(app, fmt.tprintf("Full Time: %s %d - %d %s — Click Continue Game to return to Squad.",
		app.last_match_report.home_name, app.last_match_report.home_goals, app.last_match_report.away_goals, app.last_match_report.away_name))
}

// =========================================================================
// Stage 5: Smart Continue Game (AM -> PM -> EVE -> Next Day)
// =========================================================================

// Remove injured, loaned-out, or international-duty players from a matchday squad.
prune_unavailable_from_squad :: proc(app: ^App_State, sq: ^season.Live_Squad) {
	mw_div := managed_world(app)
	is_unavail :: proc(app: ^App_State, mw_div: ^season.Season_World, g: int) -> bool {
		if g < 0 || g >= len(mw_div.profiles) {return true}
		pr := mw_div.profiles[g]
		if pr.retired || mw_div.players[g].injury_idx >= 0 {return true}
		if _, on_loan := season.is_player_on_loan_out(&app.player_setup, pr.staff_id); on_loan {return true}
		if _, on_intl := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id); on_intl {return true}
		return false
	}
	ns := 0
	for s in 0..<sq.starter_n {
		if !is_unavail(app, mw_div, sq.starters[s]) {
			sq.starters[ns] = sq.starters[s]
			ns += 1
		}
	}
	sq.starter_n = ns
	nb := 0
	for b in 0..<sq.bench_n {
		if !is_unavail(app, mw_div, sq.bench[b]) {
			sq.bench[nb] = sq.bench[b]
			nb += 1
		}
	}
	sq.bench_n = nb
}

// Prune unavailable players after Auto Pick and backfill any open slots with highest-CA available squad players.
prune_and_fill_available_xi :: proc(app: ^App_State, sq: ^season.Live_Squad, max_subs: int) {
	prune_unavailable_from_squad(app, sq)
	mw_div := managed_world(app)
	used := make(map[int]bool, 32, context.temp_allocator)
	for s in 0..<sq.starter_n {used[sq.starters[s]] = true}
	for b in 0..<sq.bench_n   {used[sq.bench[b]] = true}

	cands := make([dynamic]int, 0, 32, context.temp_allocator)
	for pr, g in mw_div.profiles {
		if pr.retired || pr.team_idx != app.mw.managed_team {continue}
		if used[g] || mw_div.players[g].injury_idx >= 0 {continue}
		if _, on_loan := season.is_player_on_loan_out(&app.player_setup, pr.staff_id); on_loan {continue}
		if _, on_intl := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id); on_intl {continue}
		append(&cands, g)
	}
	// Sort candidates by current_ability descending
	for i := 1; i < len(cands); i += 1 {
		key := cands[i]
		j := i - 1
		for j >= 0 && mw_div.profiles[cands[j]].current_ability < mw_div.profiles[key].current_ability {
			cands[j+1] = cands[j]
			j -= 1
		}
		cands[j+1] = key
	}
	ci := 0
	for sq.starter_n < 11 && ci < len(cands) {
		sq.starters[sq.starter_n] = cands[ci]
		sq.starter_n += 1
		ci += 1
	}
	sub_cap := min(max_subs, len(sq.bench))
	for sq.bench_n < sub_cap && ci < len(cands) {
		sq.bench[sq.bench_n] = cands[ci]
		sq.bench_n += 1
		ci += 1
	}
}

continue_game_smart :: proc(app: ^App_State) {
	// 1. If on Evening / Afternoon Fixtures preview -> move to Club Squad for team selection!
	if app.pending.active && app.pending.stage == .Fixtures_Preview {
		app.pending.stage = .Squad_Selection
		app.selected_div = app.mw.managed_div
		app.selected_team = app.mw.managed_team
		app.squad_view_mode = 2 // Position(s) authentic pre-match view!
		app.squad_reserves_mode = false
		switch_view(app, .Squad)
		set_status(app, fmt.tprintf("Select your squad for %s v %s, then click Continue Game.", season.ctx_home(&app.pending.ctx), season.ctx_away(&app.pending.ctx)))
		return
	}

	// 2. If in Squad Selection on matchday -> validate squad & open Please Confirm!
	if app.pending.active && app.pending.stage == .Squad_Selection {
		mw_div := managed_world(app)
		app.pending.validation = season.validate_matchday_squad(
			mw_div, app.mw.managed_team, &app.custom_xi,
			app.captain_slot, app.pending.ctx.max_subs_named,
			app_player_name_cb, app, &app.intl_state,
		)
		app.pending.stage = .Confirm_Screen
		switch_view(app, .Pre_Match_Confirm)
		return
	}

	// 3. If on Post-Match Evening/Afternoon Results -> return to Club Squad (same day phase, showing Tir/Inj!)
	if app.post_match_results_active {
		app.post_match_results_active = false
		// Step the rest of today's league/cup matches in background while keeping date synced
		_ = season.step_multi_league_day(&app.mw, app.random_table)
		app.selected_div = app.mw.managed_div
		app.selected_team = app.mw.managed_team
		app.squad_view_mode = 2
		switch_view(app, .Squad)
		set_status(app, "Returned to Squad — check Tired (Tir) and Injured (Inj) players before continuing.")
		return
	}

	// 4. Normal career progression: auto-advance AM -> PM -> EVE -> next day up to 7 days until
	//    unread News arrives, a user Matchday occurs, or season completes!
	if season.is_multi_league_season_complete(&app.mw) {
		next_start, _ := date.from_ymd(u16(2001 + app.mw.season_num), 8, 17)
		if season.advance_multi_league_season(&app.mw, next_start, app.random_table) {
			app.view_div = app.mw.managed_div
			app.selected_div = app.mw.managed_div
			app.selected_team = app.mw.managed_team
			app.day_phase = .AM
			init_preseason_friendlies(app)
			if app.opt_autosave_idx == 1 || app.opt_autosave_idx == 2 {
				_ = save.save_multi_league_to_file("opencm0102-autosave.cmsv", &app.mw)
			}
			set_status(app, fmt.tprintf("Season %d started! Promotion/Relegation & new Champions Cup drawn.", app.mw.season_num))
		}
		return
	}

	// First check if today already has a user match
	if detect_user_match_today(app) {return}

	// Authentic CM 01/02 stop gate (FUN_005cccd0 -> FUN_005cde40 / FUN_0054c770):
	// Advance AM -> PM -> EVE -> next day until a user matchday, new unread news,
	// season completion, or the 7-day weekly stop cap is reached.
	unread_before := season.unread_news_count(&app.mw)
	days_advanced := 0
	for days_advanced < 7 {
		if app.day_phase == .AM {
			app.day_phase = .PM
			if detect_user_match_today(app) {return}
		} else if app.day_phase == .PM {
			app.day_phase = .EVE
			if detect_user_match_today(app) {return}
		} else {
			app.day_phase = .AM
			if !season.step_multi_league_day(&app.mw, app.random_table) {break}
			days_advanced += 1
			mw_div := managed_world(app)
			season.step_player_setup_loans(&app.player_setup, mw_div.today)
			called_intl, _ := season.step_international_duty(&app.mw, &app.intl_state, &app.player_setup, mw_div.today, app_player_name_cb, app)
			if called_intl > 0 {
				prune_unavailable_from_squad(app, &app.custom_xi)
			}
			_, m_now, _, _ := date.to_ymd(mw_div.today)
			if app.opt_autosave_idx == 1 && int(m_now) != app.last_autosave_month {
				app.last_autosave_month = int(m_now)
				_ = save.save_multi_league_to_file("opencm0102-autosave.cmsv", &app.mw)
			}
			if detect_user_match_today(app) {return}
			has_new_news := season.unread_news_count(&app.mw) > unread_before
			if !has_new_news && len(app.mw.inbox) > 0 {
				newest := app.mw.inbox[len(app.mw.inbox) - 1]
				if !newest.read && date.compare(newest.item_date, mw_div.today) == 0 {
					has_new_news = true
				}
			}
			if has_new_news {
				app.selected_news_idx = max(0, len(app.mw.inbox) - 1)
				switch_view(app, .Inbox)
				set_status(app, fmt.tprintf("%s AM — You have new messages!", fmt_cm_date(mw_div.today)))
				return
			}
			if season.is_multi_league_season_complete(&app.mw) {
				set_status(app, fmt.tprintf("Season %d complete! Click Continue Game to begin Season %d.", app.mw.season_num, app.mw.season_num + 1))
				return
			}
		}
	}

	mw_div := managed_world(app)
	set_status(app, fmt.tprintf("%s %s — %s (%d/%d played)",
		fmt_cm_date(mw_div.today), season.day_phase_name(app.day_phase),
		mw_div.competition_name, mw_div.matches_played, len(mw_div.fixtures)))
}

// =========================================================================
// Stage 1 Views: Evening/Afternoon Fixtures, Next Match, Please Confirm
// =========================================================================

draw_matchday_fixtures_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	p := &app.pending
	if p.kind == .Friendly {
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 146, 0, 255}, rl.WHITE, "Friendlies")
	} else if p.kind == .Euro_Cup {
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{8, 10, 14, 255}, rl.Color{235, 36, 36, 255}, season.ctx_comp(&p.ctx))
	} else {
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, season.ctx_comp(&p.ctx))
	}

	sub_title := app.day_phase == .EVE ? "Evening Fixtures" : "Afternoon Fixtures"
	rl.DrawRectangle(i32(cx), 78, i32(cw), 38, rl.Color{14, 18, 26, 175})
	ui_text_center(&app.media, sub_title, cx + cw * 0.5, 84, 24, th.text_yellow, .Bold, true)

	py: f32 = 126
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 165})

	mw_div := managed_world(app)
	mt_name := mw_div.teams[app.mw.managed_team].name
	for row, ri in app.matchday_rows {
		ry := py + 16 + f32(ri * 30)
		if ry + 26 > py + ph {break}
		draw_cm_blue_badge(&app.media, {cx + 12, ry, 52, 23}, row.home_tag)
		h_col := row.home_name == mt_name ? th.text_yellow : rl.WHITE
		a_col := row.away_name == mt_name ? th.text_yellow : rl.WHITE
		ui_text(&app.media, row.home_name, cx + 82, ry + 3, 18, h_col, .Bold, true)
		ui_text_center(&app.media, "v", cx + cw * 0.50, ry + 3, 18, th.text_cyan, .Bold, true)
		ui_text(&app.media, row.away_name, cx + cw * 0.54, ry + 3, 18, a_col, .Bold, true)
		draw_cm_blue_badge(&app.media, {cx + cw - 64, ry, 52, 23}, row.away_tag)
	}
}

draw_matchday_results_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	if app.results_kind == .Friendly {
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{0, 146, 0, 255}, rl.WHITE, "Friendlies")
	} else {
		draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, app.results_comp_name)
	}

	sub_title := app.day_phase == .EVE ? "Evening Results" : "Afternoon Results"
	rl.DrawRectangle(i32(cx), 78, i32(cw), 38, rl.Color{14, 18, 26, 175})
	ui_text_center(&app.media, sub_title, cx + cw * 0.5, 84, 24, th.text_yellow, .Bold, true)

	py: f32 = 126
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{10, 14, 20, 165})

	mw_div := managed_world(app)
	mt_name := mw_div.teams[app.mw.managed_team].name
	for row, ri in app.matchday_rows {
		ry := py + 16 + f32(ri * 30)
		if ry + 26 > py + ph {break}
		rr := rl.Rectangle{cx + 8, ry, cw - 16, 26}
		hov := row.is_user && !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		if hov && rl.IsMouseButtonPressed(.LEFT) && app.last_match_report.valid {
			switch_view(app, .Match_Report)
		}
		draw_cm_blue_badge(&app.media, {cx + 12, ry, 52, 23}, row.home_tag)
		h_col := row.home_name == mt_name ? th.text_yellow : rl.WHITE
		a_col := row.away_name == mt_name ? th.text_yellow : rl.WHITE
		ui_text(&app.media, row.home_name, cx + 82, ry + 3, 18, h_col, .Bold, true)
		ui_text_center(&app.media, fmt.tprintf("%d : %d", row.home_goals, row.away_goals), cx + cw * 0.50, ry + 3, 18, th.text_cyan, .Bold, true)
		ui_text(&app.media, row.away_name, cx + cw * 0.54, ry + 3, 18, a_col, .Bold, true)
		draw_cm_blue_badge(&app.media, {cx + cw - 64, ry, 52, 23}, row.away_tag)
	}
	ui_text_center(&app.media, "Click your match row for full Match Report, or click Continue Game to return to Squad.",
		cx + cw * 0.5, py + ph - 24, 13, th.text_muted, .Narrow_Bold, true)
}

draw_next_match_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	sw := &app.mw.divisions[app.selected_div]
	t := sw.teams[app.selected_team]
	kit := club_kit_colors(&app.media, t.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, t.name)

	t5 := (cw - 12) / 5
	if draw_cm_purple_tab(&app.media, {cx, tab_y, t5, tab_h}, "Squad") && !app.confirm_quit {switch_view(app, .Squad)}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, tab_y, t5, tab_h}, "Transfers") && !app.confirm_quit {switch_view(app, .Transfers)}
	_ = draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, tab_y, t5, tab_h}, "Next Match", true)
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, tab_y, t5, tab_h}, "Fixtures") && !app.confirm_quit {switch_view(app, .Fixtures)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, tab_y, t5, tab_h}, "Finances & Info") && !app.confirm_quit {switch_view(app, .Finances)}

	tb_y := tab_y + tab_h + 4
	_ = draw_cm_grey_btn(&app.media, {cx, tb_y, 130, 22}, "<< Date", false, 12)
	_ = draw_cm_grey_btn(&app.media, {cx + 134, tb_y, 130, 22}, "Date >>", false, 12)
	_ = draw_cm_grey_btn(&app.media, {cx + cw - 144, tb_y, 144, 22}, "Past Meetings", false, 12)

	found, mdate, _, ctx, is_home, opp_name := find_next_user_match_info(app)
	sub_y := tb_y + 26
	rl.DrawRectangle(i32(cx), i32(sub_y), i32(cw), 32, rl.Color{72, 76, 82, 185})
	if found {
		ui_text_center(&app.media, fmt.tprintf("%s (%s)", opp_name, is_home ? "Home" : "Away"), cx + cw * 0.5, sub_y + 6, 20, th.text_yellow, .Bold, true)
	} else {
		ui_text_center(&app.media, "No Upcoming Match Scheduled", cx + cw * 0.5, sub_y + 6, 18, th.text_yellow, .Bold, true)
	}

	py := sub_y + 36
	ph := bot_tab_y - py - 6
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)

	if found {
		// Orange underlined competition link (authentic CM 01/02 Next Match!)
		comp_s := season.ctx_comp(&ctx)
		ui_text(&app.media, comp_s, cx + 14, py + 10, 18, rl.Color{255, 148, 32, 255}, .Bold, true)
		rl.DrawLine(i32(cx + 14), i32(py + 31), i32(cx + 14 + ui_measure(&app.media, comp_s, 18, .Bold)), i32(py + 31), rl.Color{255, 148, 32, 255})

		is_today := date.compare(mdate, sw.today) == 0
		date_str := is_today ? fmt.tprintf("%s (today)", fmt_cm_date(mdate)) : fmt_cm_date(mdate)
		lx := cx + 22
		vx := cx + cw * 0.42
		rows := [7][2]string{
			{"Date",            date_str},
			{"Venue",           season.ctx_venue(&ctx)},
			{"Match Rules",     season.ctx_rules1(&ctx)},
			{"",                season.ctx_rules2(&ctx)},
			{"Last Meeting",    "-"},
			{"Weather",         season.ctx_weather(&ctx)},
			{"Pitch Condition", season.ctx_pitch(&ctx)},
		}
		y_cur := py + 52
		for r in rows {
			if len(r[0]) > 0 {
				ui_text(&app.media, r[0], lx, y_cur, 17, rl.WHITE, .Bold, true)
			}
			ui_text(&app.media, r[1], vx, y_cur + 2, 14, th.text_yellow, .Narrow_Bold, true)
			y_cur += 25
		}
		ui_text(&app.media, "Referee", lx, y_cur, 17, rl.WHITE, .Bold, true)
		ui_text(&app.media, season.ctx_referee(&ctx), vx, y_cur + 2, 14, th.text_yellow, .Narrow_Bold, true)
		y_cur += 28

		// Club Injury / International Duty News (exact CM 01/02 "<Club> News" section!)
		ui_text(&app.media, fmt.tprintf("%s News", t.name), lx, y_cur, 17, rl.WHITE, .Bold, true)
		inj_shown := 0
		for pr, g in sw.profiles {
			if pr.retired || pr.team_idx != app.selected_team {continue}
			if sw.players[g].injury_idx >= 0 {
				inj_lbl := season.player_injury_label(&app.player_setup, pr.staff_id)
				ui_text(&app.media, fmt.tprintf("%s out (%s)", player_name(app, pr.staff_id), inj_lbl), vx, y_cur + 2 + f32(inj_shown * 21), 14, th.text_yellow, .Narrow_Bold, true)
				inj_shown += 1
				if inj_shown >= 5 {break}
			} else if st, on_intl := season.is_player_on_intl_duty(&app.intl_state, pr.staff_id); on_intl {
				ui_text(&app.media, fmt.tprintf("%s away on international duty (%s)", player_name(app, pr.staff_id), season.fstr64(&st.nation_name)), vx, y_cur + 2 + f32(inj_shown * 21), 14, rl.Color{130, 195, 255, 255}, .Narrow_Bold, true)
				inj_shown += 1
				if inj_shown >= 5 {break}
			}
		}
		if inj_shown == 0 {
			ui_text(&app.media, "Full squad available — no injury concerns.", vx, y_cur + 2, 14, rl.Color{136, 240, 168, 255}, .Narrow_Bold, true)
		}
	}

	// Bottom 5 authentic CM 01/02 club tabs (with right-pointing triangle!)
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t5, bot_tab_h}, "Tactics >") && !app.confirm_quit {switch_view(app, .Tactics)}
	if draw_cm_purple_tab(&app.media, {cx + t5 + 3, bot_tab_y, t5, bot_tab_h}, "Training >") && !app.confirm_quit {switch_view(app, .Training)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*2, bot_tab_y, t5, bot_tab_h}, "Last Match >") && !app.confirm_quit {
		if app.last_match_report.valid {switch_view(app, .Match_Report)} else {switch_view(app, .Fixtures)}
	}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*3, bot_tab_y, t5, bot_tab_h}, sw.competition_name) && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + (t5 + 3)*4, bot_tab_y, t5, bot_tab_h}, "History >") && !app.confirm_quit {switch_view(app, .Club_Info)}
}

draw_pre_match_confirm_view :: proc(app: ^App_State, cx, cw, bot_bar_y: f32) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	kit := club_kit_colors(&app.media, mt.club_id)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, kit.bg, kit.fg, mt.name)

	rl.DrawRectangle(i32(cx), 78, i32(cw), 38, rl.Color{14, 18, 26, 175})
	ui_text_center(&app.media, "Please Confirm", cx + cw * 0.5, 84, 24, th.text_yellow, .Bold, true)

	py: f32 = 126
	ph := bot_bar_y - py - 10
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), rl.Color{12, 16, 22, 185})

	v := &app.pending.validation
	y_cur := py + 24
	if v.error_n > 0 {
		for i in 0..<v.error_n {
			lines := ui_text_wrapped(&app.media, season.validation_error(v, i), cx + 24, y_cur, cw - 48, 24, 18, rl.Color{255, 96, 96, 255}, .Bold, true, 3)
			y_cur += f32(max(1, lines)) * 24 + 14
		}
		ui_text(&app.media, "Please return to your Squad screen and resolve the issue(s) above.", cx + 24, y_cur + 8, 16, th.text_yellow, .Bold, true)
	} else {
		for i in 0..<v.warning_n {
			lines := ui_text_wrapped(&app.media, season.validation_warning(v, i), cx + 24, y_cur, cw - 48, 24, 18, rl.WHITE, .Bold, true, 3)
			y_cur += f32(max(1, lines)) * 24 + 16
		}
		if v.warning_n == 0 {
			ui_text(&app.media, fmt.tprintf("Your squad is ready for %s v %s (%s).", season.ctx_home(&app.pending.ctx), season.ctx_away(&app.pending.ctx), season.ctx_comp(&app.pending.ctx)),
				cx + 24, y_cur, 18, rl.WHITE, .Bold, true)
			y_cur += 36
		}
		ui_text(&app.media, "Proceed to the match ?", cx + 24, y_cur + 6, 19, rl.WHITE, .Bold, true)
	}
}

draw_nations_clubs_view :: proc(app: ^App_State, cx, cw, tab_y, tab_h, bot_tab_y, bot_tab_h: f32) {
	th := current_theme(&app.media)
	draw_cm_floating_banner(&app.media, {cx, 10, cw, 60}, rl.Color{242, 244, 248, 255}, rl.Color{0, 56, 172, 255}, "Nations & Clubs")

	dn := max(1, app.mw.active_divisions)
	tw := (cw - f32((min(4, dn) - 1) * 3)) / f32(min(4, dn))
	for d in 0..<min(4, dn) {
		if draw_cm_purple_tab(&app.media, {cx + f32(d)*(tw + 3), tab_y, tw, tab_h}, app.mw.divisions[d].competition_name, app.view_div == d) && !app.confirm_quit {
			app.view_div = d
			app.list_scroll = 0
		}
	}

	dw := &app.mw.divisions[clamp(app.view_div, 0, dn - 1)]
	py := tab_y + tab_h + 8
	ph := bot_tab_y - py - 8
	rl.DrawRectangle(i32(cx), i32(py), i32(cw), i32(ph), th.panel_bg)
	ui_text_center(&app.media, fmt.tprintf("%s — Select a Club to Inspect", dw.competition_name), cx + cw * 0.5, py + 8, 17, th.text_yellow, .Bold, true)

	col_w := (cw - 36) * 0.5
	for tm, ti in dw.teams {
		col := ti % 2
		row := ti / 2
		ry := py + 38 + f32(row * 28)
		if ry + 26 > py + ph {break}
		rx := cx + 12 + f32(col) * (col_w + 12)
		rr := rl.Rectangle{rx, ry, col_w, 24}
		hov := !app.confirm_quit && rl.CheckCollisionPointRec(rl.GetMousePosition(), rr)
		if hov {rl.DrawRectangleRec(rr, th.row_hover)}
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			app.selected_div = app.view_div
			app.selected_team = ti
			switch_view(app, .Squad)
		}
		kit := club_kit_colors(&app.media, tm.club_id)
		draw_bevel_rect({rx + 2, ry + 3, 24, 18}, kit.bg, rl.WHITE, rl.BLACK)
		is_my := app.view_div == app.mw.managed_div && ti == app.mw.managed_team
		ui_text(&app.media, tm.name, rx + 34, ry + 4, 15, is_my ? th.text_yellow : rl.WHITE, .Narrow_Bold, true)
		ui_text_right(&app.media, fmt.tprintf("Rep %d", tm.reputation), rx + col_w - 8, ry + 5, 12, th.text_cyan, .Narrow_Bold)
	}

	t4 := (cw - 9) / 4
	if draw_cm_purple_tab(&app.media, {cx, bot_tab_y, t4, bot_tab_h}, "League Table") && !app.confirm_quit {switch_view(app, .Table)}
	if draw_cm_purple_tab(&app.media, {cx + t4 + 3, bot_tab_y, t4, bot_tab_h}, "Player Search") && !app.confirm_quit {switch_view(app, .Transfers)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*2, bot_tab_y, t4, bot_tab_h}, "Domestic Cup") && !app.confirm_quit {switch_view(app, .Cup)}
	if draw_cm_purple_tab(&app.media, {cx + (t4 + 3)*3, bot_tab_y, t4, bot_tab_h}, "Champions Cup") && !app.confirm_quit {switch_view(app, .Europe)}
}

// =========================================================================
// Stage 5: Authentic CM 01/02 game.mbr 8-Box Sidebar + Green Flyout Menus
// =========================================================================

draw_authentic_game_sidebar :: proc(app: ^App_State, sb_w, H: f32, advance_one: bool) {
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	unread := season.unread_news_count(&app.mw)
	can_back := nav_can_back(&app.nav)
	bx: f32 = 5
	bw := sb_w - 11
	modal_blk := app.confirm_quit || app.save_dialog.mode != .None

	// Box 1: Date + AM/PM/EVE (alternates with "<Home> v / <Away>" on matchday!)
	day_str, date_short := fmt_cm_sidebar_date(mw_div.today)
	l1 := day_str
	l2 := fmt.tprintf("%s %s", date_short, season.day_phase_name(app.day_phase))
	if app.pending.active && (app.pending.stage == .Squad_Selection || app.pending.stage == .Confirm_Screen) {
		if int(rl.GetTime() * 0.5) % 2 == 1 {
			hn := season.ctx_home(&app.pending.ctx)
			an := season.ctx_away(&app.pending.ctx)
			h_s := len(hn) > 12 ? hn[:12] : hn
			a_s := len(an) > 12 ? an[:12] : an
			l1 = fmt.tprintf("%s v", h_s)
			l2 = a_s
		}
	}
	_ = draw_cm_sidebar_box(&app.media, {bx, 10, bw, 46}, l1, l2, th.text_yellow)

	// Box 2: Split <- | -> yellow navigation arrows
	if draw_cm_arrow_box(&app.media, {bx, 60, bw * 0.5 - 1, 42}, false, can_back) && !modal_blk {
		if e, ok := nav_go_back(&app.nav); ok {apply_nav_entry(app, e)}
	}
	if draw_cm_arrow_box(&app.media, {bx + bw * 0.5 + 1, 60, bw * 0.5 - 1, 42}, true, nav_can_forward(&app.nav)) && !modal_blk {
		if e, ok := nav_go_forward(&app.nav); ok {apply_nav_entry(app, e)}
	}

	// Box 3: Continue Game (disabled on Please Confirm screen, just like CrossOver!)
	can_cont := app.view != .Pre_Match_Confirm
	if app.has_live_match {
		if draw_cm_sidebar_box(&app.media, {bx, 106, bw, 46}, "Match", "Live!", th.text_yellow, app.view == .Match_Day) && !modal_blk {
			switch_view(app, .Match_Day)
		}
	} else {
		if (draw_cm_sidebar_box(&app.media, {bx, 106, bw, 46}, "Continue", "Game", can_cont ? th.text_white : rl.Color{32, 38, 68, 255}, false, can_cont) && !modal_blk && can_cont) || (advance_one && can_cont) {
			app.sidebar_popup = .None
			continue_game_smart(app)
		}
	}

	// Box 4: Manager Name in BRIGHT CYAN -> Authentic 14-item Manager green flyout!
	f_nm := string(app.mgr_first_buf[:app.mgr_first_len])
	s_nm := string(app.mgr_second_buf[:app.mgr_second_len])
	if len(f_nm) == 0 {f_nm = "Manager"}
	if draw_cm_sidebar_box(&app.media, {bx, 156, bw, 46}, f_nm, s_nm, th.text_cyan, app.sidebar_popup == .Manager) && !modal_blk {
		app.sidebar_popup = app.sidebar_popup == .Manager ? .None : .Manager
	}

	// Box 5: Competitions -> Green flyout menu!
	if draw_cm_sidebar_box(&app.media, {bx, 206, bw, 46}, "Competitions", "", th.text_white, app.sidebar_popup == .Competitions) && !modal_blk {
		app.sidebar_popup = app.sidebar_popup == .Competitions ? .None : .Competitions
	}

	// Box 6: Nations & Clubs
	if draw_cm_sidebar_box(&app.media, {bx, 256, bw, 46}, "Nations", "& Clubs", th.text_white, app.view == .Nations_Clubs) && !modal_blk {
		app.sidebar_popup = .None
		switch_view(app, .Nations_Clubs)
	}

	// Box 7: Find -> Green flyout menu!
	if draw_cm_sidebar_box(&app.media, {bx, 306, bw, 46}, "Find", "", th.text_white, app.sidebar_popup == .Find) && !modal_blk {
		app.sidebar_popup = app.sidebar_popup == .Find ? .None : .Find
	}

	// Box 8: Game Options (YELLOW -> authentic 10-item green flyout!)
	if draw_cm_sidebar_box(&app.media, {bx, 356, bw, 46}, "Game", "Options", th.text_yellow, app.sidebar_popup == .Options) && !modal_blk {
		app.sidebar_popup = app.sidebar_popup == .Options ? .None : .Options
	}

	// Iconic CM 01/02 BRIGHT RED "You Have News" indicator at bottom of game.mbr!
	// Clicking it switches to News (if needed) AND advances to the next unread message (marking it read)!
	if unread > 0 {
		news_r := rl.Rectangle{4, H - 54, sb_w - 9, 44}
		hov_n := !modal_blk && rl.CheckCollisionPointRec(rl.GetMousePosition(), news_r)
		if hov_n {
			rl.DrawRectangleLinesEx(news_r, 1, rl.Color{255, 80, 80, 210})
		}
		if hov_n && rl.IsMouseButtonPressed(.LEFT) {
			open_next_unread_news(app)
		}
		col_n := hov_n ? rl.Color{255, 96, 96, 255} : rl.Color{255, 32, 32, 255}
		ui_text_center(&app.media, "You Have", sb_w * 0.5, H - 48, 14, col_n, .Narrow_Bold, true)
		ui_text_center(&app.media, fmt.tprintf("News (%d)", unread), sb_w * 0.5, H - 30, 14, col_n, .Narrow_Bold, true)
	} else {
		news_r := rl.Rectangle{4, H - 46, sb_w - 9, 34}
		hov_n := !modal_blk && rl.CheckCollisionPointRec(rl.GetMousePosition(), news_r)
		if hov_n && rl.IsMouseButtonPressed(.LEFT) {
			app.sidebar_popup = .None
			switch_view(app, .Inbox)
		}
		ui_text_center(&app.media, "News", sb_w * 0.5, H - 34, 13, hov_n ? th.text_white : th.text_muted, .Narrow_Bold, true)
	}
}

// Switch to News and advance to the next unread message, marking it read and scrolling it into view.
open_next_unread_news :: proc(app: ^App_State) {
	was_in_inbox := app.view == .Inbox
	app.sidebar_popup = .None
	if !was_in_inbox {
		switch_view(app, .Inbox)
	}
	app.inbox_tab = 0 // Ensure "All" tab is active so any unread message is visible
	total := len(app.mw.inbox)
	if total == 0 {return}

	// If already viewing an unread message in Inbox, mark it read first so the click immediately advances!
	if was_in_inbox && app.selected_news_idx >= 0 && app.selected_news_idx < total {
		app.mw.inbox[app.selected_news_idx].read = true
	}

	// Scan top-to-bottom (newest -> oldest, matching Inbox display order), starting after current selection.
	picked := -1
	start_i := total - 1
	if was_in_inbox && app.selected_news_idx >= 0 && app.selected_news_idx < total {
		start_i = app.selected_news_idx - 1
	}
	for i := start_i; i >= 0; i -= 1 {
		if !app.mw.inbox[i].read {
			picked = i
			break
		}
	}
	if picked < 0 {
		// Wrap around from newest down to start_i
		for i := total - 1; i > start_i; i -= 1 {
			if !app.mw.inbox[i].read {
				picked = i
				break
			}
		}
	}
	if picked >= 0 {
		app.selected_news_idx = picked
		app.mw.inbox[picked].read = true
		row_pos := (total - 1) - picked
		vis_n := 6
		if row_pos < app.list_scroll || row_pos >= app.list_scroll + vis_n {
			app.list_scroll = clamp(row_pos - 1, 0, max(0, total - vis_n))
		}
	} else {
		season.mark_all_news_read(&app.mw)
	}
}

draw_sidebar_popups :: proc(app: ^App_State, sb_w: f32) {
	if app.sidebar_popup == .None || app.confirm_quit || app.save_dialog.mode != .None {return}
	th := current_theme(&app.media)
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]

	pop_x := sb_w
	pop_y: f32 = 156
	pop_w: f32 = 220

	items := make([dynamic]string, 0, 16, context.temp_allocator)
	switch app.sidebar_popup {
	case .Manager:
		pop_y = 156
		append(&items, fmt.tprintf("%s Squad", mt.name))
		append(&items, fmt.tprintf("%s Reserves", mt.name))
		append(&items, fmt.tprintf("%s Tactics", mt.name))
		append(&items, fmt.tprintf("%s Training", mt.name))
		append(&items, "Board Confidence")
		append(&items, "News")
		append(&items, "Player & Staff Search")
		append(&items, "Manager Stats")
		append(&items, "Job Information")
		append(&items, "Transfers")
		append(&items, "Fixtures")
		append(&items, "Go on Holiday")
		append(&items, "Resign from Club")
	case .Competitions:
		pop_y = 206
		append(&items, "European Champions Cup")
		append(&items, "Domestic Cup (FA Cup)")
		append(&items, "League Player Stats")
		for d in 0..<min(8, app.mw.active_divisions) {
			append(&items, app.mw.divisions[d].competition_name)
		}
	case .Find:
		pop_y = 286
		append(&items, "Nation")
		append(&items, "Club")
		append(&items, "Player")
		append(&items, "Wonderkids (<=21)")
		append(&items, "Bosman Free Agents")
		append(&items, "Shortlist")
	case .Options:
		pop_y = 310
		append(&items, "Save Game")
		append(&items, "Load Game")
		append(&items, "Manager Status")
		append(&items, "Game Settings")
		append(&items, "Hall of Fame")
		append(&items, "Change Skin (K)")
		append(&items, app.media.sfx_enabled ? "Sound: ON (V)" : "Sound: OFF (V)")
		append(&items, "Game Credits")
		append(&items, "Web Sites")
		append(&items, "Restart Game")
		append(&items, "Exit Game")
	case .None:
		return
	}

	pop_h := f32(len(items) * 24 + 8)
	pop_r := rl.Rectangle{pop_x, pop_y, pop_w, pop_h}
	draw_bevel_rect(pop_r, th.cm_green, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})

	clicked_item := -1
	for it, idx in items {
		ir := rl.Rectangle{pop_x + 3, pop_y + 4 + f32(idx * 24), pop_w - 6, 22}
		hov := rl.CheckCollisionPointRec(rl.GetMousePosition(), ir)
		if hov {rl.DrawRectangleRec(ir, rl.Color{0, 168, 0, 255})}
		ui_text(&app.media, it, ir.x + 10, ir.y + 3, 13, hov ? th.text_yellow : rl.BLACK, .Narrow_Bold)
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			clicked_item = idx
		}
	}

	if clicked_item >= 0 {
		which := app.sidebar_popup
		app.sidebar_popup = .None
		switch which {
		case .Manager:
			switch clicked_item {
			case 0: app.selected_div = app.mw.managed_div; app.selected_team = app.mw.managed_team; app.squad_reserves_mode = false; switch_view(app, .Squad)
			case 1: app.selected_div = app.mw.managed_div; app.selected_team = app.mw.managed_team; app.squad_reserves_mode = true; switch_view(app, .Squad)
			case 2: switch_view(app, .Tactics)
			case 3: switch_view(app, .Training)
			case 4: app.selected_div = app.mw.managed_div; app.selected_team = app.mw.managed_team; switch_view(app, .Finances)
			case 5: switch_view(app, .Inbox)
			case 6: app.search_tab = 0; switch_view(app, .Transfers)
			case 7, 8, 11, 12: switch_view(app, .Manager_Profile)
			case 9: switch_view(app, .Transfers)
			case 10: app.fixtures_my_only = true; switch_view(app, .Fixtures)
			}
		case .Competitions:
			switch clicked_item {
			case 0: switch_view(app, .Europe)
			case 1: switch_view(app, .Cup)
			case 2: switch_view(app, .League_Stats)
			case:
				d_i := clicked_item - 3
				if d_i >= 0 && d_i < app.mw.active_divisions {
					app.view_div = d_i
					switch_view(app, .Table)
				}
			}
		case .Find:
			switch clicked_item {
			case 0, 1: switch_view(app, .Nations_Clubs)
			case 2: app.search_tab = 0; app.scout_wonderkids = false; app.scout_bosman = false; switch_view(app, .Transfers)
			case 3: app.search_tab = 0; app.scout_wonderkids = true; app.scout_bosman = false; switch_view(app, .Transfers)
			case 4: app.search_tab = 0; app.scout_wonderkids = false; app.scout_bosman = true; switch_view(app, .Transfers)
			case 5: app.search_tab = 1; switch_view(app, .Transfers)
			}
		case .Options:
			switch clicked_item {
			case 0: if !app.has_live_match {open_save_dialog(&app.save_dialog, .Save, app.save_path)}
			case 1: if !app.has_live_match {open_save_dialog(&app.save_dialog, .Load, app.save_path)}
			case 2: switch_view(app, .Manager_Profile)
			case 3: app.settings_return_view = app.view; switch_view(app, .Game_Settings)
			case 4: switch_view(app, .Hall_Of_Fame)
			case 5: cycle_skin(&app.media)
			case 6: app.media.sfx_enabled = !app.media.sfx_enabled
			case 7: switch_view(app, .Credits)
			case 8: switch_view(app, .Websites)
			case 9: if !app.has_live_match {switch_view(app, .Main_Menu)}
			case 10: app.confirm_quit = true
			}
		case .None:
		}
		return
	}

	// Dismiss popup if clicking outside sidebar & popup
	if rl.IsMouseButtonPressed(.LEFT) &&
	   !rl.CheckCollisionPointRec(rl.GetMousePosition(), pop_r) &&
	   rl.GetMousePosition().x > sb_w {
		app.sidebar_popup = .None
	}
}
