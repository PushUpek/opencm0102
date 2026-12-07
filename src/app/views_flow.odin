package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import day "../sim/day"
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
	Nations_Clubs,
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
// Resolve a club record in CM 01/02 club.dat by name (exact case-insensitive match, then best-reputation substring match).
@(private)
find_db_club_by_name :: proc(database: ^db.Database, target_name: string) -> (club: db.Club_Info, found: bool) {
	if len(target_name) == 0 {return {}, false}
	target_lo := strings.to_lower(target_name, context.temp_allocator)
	best_sub: db.Club_Info
	best_sub_ok := false
	for i in 0..<db.club_count(database) {
		c, ok := db.club_at(database, i)
		if !ok {continue}
		cname := latin1_to_utf8(c.name, context.temp_allocator)
		if strings.equal_fold(c.name, target_name) || strings.equal_fold(cname, target_name) {
			return c, true
		}
		clo := strings.to_lower(cname, context.temp_allocator)
		if strings.contains(clo, target_lo) {
			if !best_sub_ok || c.reputation > best_sub.reputation {
				best_sub = c
				best_sub_ok = true
			}
		}
	}
	return best_sub, best_sub_ok
}

@(private)
find_team_idx_by_name :: proc(w: ^season.Season_World, target_name: string) -> (idx: int, found: bool) {
	for t, i in w.teams {
		if strings.equal_fold(t.name, target_name) {
			return i, true
		}
	}
	return -1, false
}

// Build a self-contained 2-team Season_World for a Friendly against a club outside the managed division
// (e.g. Valencia, FC Bayern, AC Milan) using its real CM 01/02 players from club.dat / staff.dat.
@(private)
build_guest_friendly_world :: proc(
	app: ^App_State,
	mw_div: ^season.Season_World,
	user_team_idx: int,
	user_side: int,
	opp_name: string,
	opp_club_id: i32,
) -> (ok: bool, remapped_xi: season.Live_Squad) {
	destroy_guest_match_world(app)

	gw := season.Season_World{
		today          = mw_div.today,
		rng            = mw_div.rng,
		precision      = mw_div.precision,
		days_simulated = mw_div.days_simulated,
		teams          = make([dynamic]season.Team_Info, 2),
		players        = make([dynamic]day.Player_Daily_State, 0, 80),
		profiles       = make([dynamic]season.Player_Profile, 0, 80),
		table          = make([dynamic]season.Table_Row, 0),
	}

	mt := mw_div.teams[user_team_idx]
	opp_club, has_opp_club := find_db_club_by_name(&app.database, opp_name)
	resolved_opp_id := opp_club_id
	opp_rep: i16 = 6000
	if has_opp_club {
		if resolved_opp_id < 0 {resolved_opp_id = opp_club.id}
		opp_rep = opp_club.reputation
	}

	old_to_new := make(map[int]int, 64, context.temp_allocator)
	for side in 0..<2 {
		if side == user_side {
			gw.teams[side] = season.Team_Info{
				team_idx     = side,
				club_id      = mt.club_id,
				name         = mt.name,
				reputation   = mt.reputation,
				player_start = len(gw.players),
			}
			for pr, g in mw_div.profiles {
				if pr.retired || pr.team_idx != user_team_idx {continue}
				new_g := len(gw.players)
				old_to_new[g] = new_g
				append(&gw.players, mw_div.players[g])
				pr_copy := pr
				pr_copy.team_idx = side
				append(&gw.profiles, pr_copy)
			}
			gw.teams[side].player_count = len(gw.players) - gw.teams[side].player_start
		} else {
			gw.teams[side] = season.Team_Info{
				team_idx     = side,
				club_id      = resolved_opp_id,
				name         = opp_name,
				reputation   = opp_rep,
				player_start = len(gw.players),
			}
			if resolved_opp_id >= 0 {
				for i in 0..<db.staff_count(&app.database) {
					st, st_ok := db.staff_at(&app.database, i)
					if !st_ok || st.player_data_id < 0 || st.club_id != resolved_opp_id {continue}
					pl, pl_ok := db.player_at(&app.database, st.player_data_id)
					if !pl_ok {continue}
					ca := pl.current_ability
					if ca <= 0 {ca = 100}
					append(&gw.players, day.Player_Daily_State{
						staff_id         = st.id,
						club_id          = st.club_id,
						condition        = 9600,
						jadedness        = 0,
						morale           = 14,
						natural_fitness  = i8(clamp(int(ca)/10, 8, 19)),
						stamina          = i8(clamp(int(ca)/10, 8, 19)),
						injury_proneness = 8,
						injury_idx       = -1,
						last_update      = mw_div.today,
					})
					append(&gw.profiles, season.Player_Profile{
						staff_id        = st.id,
						team_idx        = side,
						dob             = st.dob,
						current_ability = ca,
						potential       = pl.potential_ability,
						gk              = pl.gk,
						defender        = pl.defender,
						midfielder      = pl.midfielder,
						attacker        = pl.attacker,
					})
					// Ensure guest player's name/surname/position are available in lookup maps
					if _, exists := app.name_map[st.id]; !exists {
						fn, _ := db.first_name(&app.database, st.first_name_id)
						sn, _ := db.second_name(&app.database, st.second_name_id)
						fn_u := latin1_to_utf8(fn, context.temp_allocator)
						sn_u := latin1_to_utf8(sn, context.temp_allocator)
						app.name_map[st.id] = fmt.aprintf("%s %s", fn_u, sn_u)
						app.surname_map[st.id] = strings.clone(sn_u)
					}
					if _, exists := app.pos_map[st.id]; !exists {
						app.pos_map[st.id] = format_db_player_pos(pl)
					}
				}
			}
			// Safety pad if the database club has fewer than 16 players
			for len(gw.players) - gw.teams[side].player_start < 16 {
				k := len(gw.players) - gw.teams[side].player_start
				syn_id := i32(950_000 + abs(int(resolved_opp_id % 1000))*32 + k)
				is_gk := k == 0 || k == 11
				is_def := !is_gk && (k >= 1 && k <= 4 || k == 12)
				is_mid := !is_gk && !is_def && (k >= 5 && k <= 8 || k == 13 || k == 14)
				append(&gw.players, day.Player_Daily_State{
					staff_id = syn_id, club_id = resolved_opp_id, condition = 9500, morale = 14,
					natural_fitness = 13, stamina = 13, injury_proneness = 8, injury_idx = -1, last_update = mw_div.today,
				})
				append(&gw.profiles, season.Player_Profile{
					staff_id = syn_id, team_idx = side, current_ability = 110, potential = 120,
					gk = is_gk ? 18 : 1, defender = is_def ? 18 : 4, midfielder = is_mid ? 18 : 6, attacker = (!is_gk && !is_def && !is_mid) ? 18 : 5,
				})
				if _, exists := app.name_map[syn_id]; !exists {
					app.name_map[syn_id] = fmt.aprintf("%s #%d", opp_name, k + 1)
					app.surname_map[syn_id] = fmt.aprintf("%s #%d", opp_name, k + 1)
				}
			}
			gw.teams[side].player_count = len(gw.players) - gw.teams[side].player_start
		}
	}

	if gw.teams[user_side].player_count < 11 {
		season.destroy_world(&gw)
		return false, {}
	}

	remapped_xi = app.custom_xi
	remapped_xi.starter_n = 0
	for s in 0..<app.custom_xi.starter_n {
		if ng, found := old_to_new[app.custom_xi.starters[s]]; found {
			remapped_xi.starters[remapped_xi.starter_n] = ng
			remapped_xi.starter_n += 1
		}
	}
	remapped_xi.bench_n = 0
	for b in 0..<app.custom_xi.bench_n {
		if ng, found := old_to_new[app.custom_xi.bench[b]]; found {
			remapped_xi.bench[remapped_xi.bench_n] = ng
			remapped_xi.bench_n += 1
		}
	}

	app.guest_match_world = gw
	app.has_guest_match_world = true
	return true, remapped_xi
}

@(private)
sync_guest_world_user_players_back :: proc(app: ^App_State) {
	if !app.has_guest_match_world {return}
	mw_div := &app.mw.divisions[app.live_match_div]
	gw := &app.guest_match_world
	user_side := app.live_match.user_side
	if user_side < 0 || user_side > 1 {return}
	by_id := make(map[i32]int, 64, context.temp_allocator)
	for pr, g in mw_div.profiles {
		if pr.team_idx == app.mw.managed_team {
			by_id[pr.staff_id] = g
		}
	}
	for pr, g in gw.profiles {
		if pr.team_idx != user_side {continue}
		if dst_g, ok := by_id[pr.staff_id]; ok {
			mw_div.players[dst_g].condition = gw.players[g].condition
			mw_div.players[dst_g].jadedness = gw.players[g].jadedness
			mw_div.players[dst_g].morale = gw.players[g].morale
		}
	}
}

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
			opp_club, has_opp := find_db_club_by_name(&app.database, fr.opponent)
			opp_cid := has_opp ? opp_club.id : mt.club_id + 17
			h_cid := fr.is_home ? mt.club_id : opp_cid
			a_cid := fr.is_home ? opp_cid : mt.club_id
			det := lookup_club_detail(&app.database, h_cid)
			venue := len(det.stadium_name) > 0 ? det.stadium_name : fmt.tprintf("%s Stadium", h_name)
			cap := det.capacity > 0 ? int(det.capacity) : 25000
			ref := pick_official_referee(app, fr.match_date, h_cid, a_cid)
			ctx = season.build_match_context(.Friendly, "Friendly", h_name, a_name, h_cid, a_cid, venue, cap, fr.match_date, ref)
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
			opp_idx, opp_in_div := find_team_idx_by_name(mw_div, fr.opponent)
			if !opp_in_div {opp_idx = -1}
			opp_club, has_opp_db := find_db_club_by_name(&app.database, fr.opponent)
			opp_cid := opp_in_div ? mw_div.teams[opp_idx].club_id : (has_opp_db ? opp_club.id : -1)
			h_idx := fr.is_home ? app.mw.managed_team : opp_idx
			a_idx := fr.is_home ? opp_idx : app.mw.managed_team
			h_name := fr.is_home ? mt.name : fr.opponent
			a_name := fr.is_home ? fr.opponent : mt.name
			h_cid := fr.is_home ? mt.club_id : opp_cid
			a_cid := fr.is_home ? opp_cid : mt.club_id
			det := lookup_club_detail(&app.database, h_cid)
			venue := len(det.stadium_name) > 0 ? det.stadium_name : fmt.tprintf("%s Stadium", h_name)
			cap := det.capacity > 0 ? int(det.capacity) : 25000
			ref := pick_official_referee(app, today, h_cid, a_cid)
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
				ctx          = season.build_match_context(.Friendly, "Friendlies", h_name, a_name, h_cid, a_cid, venue, cap, today, ref),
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
	destroy_guest_match_world(app)
	ai_tac := season.Team_Tactic{formation = .F_442, mentality = .Normal, tackling = .Normal}
	user_side := p.home_idx == app.mw.managed_team ? 0 : 1
	h_tac := user_side == 0 ? app.user_tactic : ai_tac
	a_tac := user_side == 1 ? app.user_tactic : ai_tac

	match_w := w
	match_home_idx := p.home_idx
	match_away_idx := p.away_idx
	match_user_xi := app.custom_xi
	if p.kind == .Friendly && (p.home_idx < 0 || p.away_idx < 0) {
		opp_name := user_side == 0 ? season.ctx_away(&app.pending.ctx) : season.ctx_home(&app.pending.ctx)
		opp_cid := user_side == 0 ? p.ctx.away_club_id : p.ctx.home_club_id
		if g_ok, remapped := build_guest_friendly_world(app, w, app.mw.managed_team, user_side, opp_name, opp_cid); g_ok {
			match_w = &app.guest_match_world
			match_home_idx = 0
			match_away_idx = 1
			match_user_xi = remapped
		} else {
			return false
		}
	}

	lm: season.Live_Match_State
	ok: bool
	if p.kind == .League && p.fixture_idx >= 0 {
		lm, ok = season.start_live_match_full_engine(match_w, &app.engine_assets, p.fixture_idx, h_tac, a_tac)
	} else {
		lm, ok = season.start_live_match_full_engine_custom(match_w, &app.engine_assets, p.kind, match_home_idx, match_away_idx, h_tac, a_tac, p.ctx.max_subs_named, p.ctx.max_subs_used)
	}
	if !ok {return false}

	lm.user_side = user_side
	lm.kind = p.kind
	lm.ctx = p.ctx
	lm.friendly_idx = p.friendly_idx
	lm.cup_tie_idx = p.cup_tie_idx
	lm.euro_tie_idx = p.euro_tie_idx
	// Enable authentic CM 01/02 stoppage time (1..3 min 1st half, 2..4 min 2nd half) for interactive matches
	sh := u32(max(0, match_home_idx) + 3)*37 + u32(max(0, match_away_idx) + 7)*73 + u32(w.days_simulated)*19
	lm.stoppage_1st = 1 + int(sh % 3)
	lm.stoppage_2nd = 2 + int((sh >> 3) % 3)

	match_user_xi.tactic = app.user_tactic
	match_user_xi.captain_slot = app.captain_slot
	match_user_xi.max_subs_named = p.ctx.max_subs_named
	match_user_xi.max_subs_used = p.ctx.max_subs_used
	lm.squads[user_side] = match_user_xi
	season.init_live_squad_tracking(&lm.squads[user_side])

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
				cm.scorer_h[k] = sample_names[int((seed_v + u32(k*3)) % 8)]
				cm.scorer_h_n += 1
			}
			for k in 0..<min(6, ga) {
				cm.goal_mins_a[k] = 12 + int((seed_v + u32(k*37 + 11)) % 75)
				cm.scorer_a[k] = sample_names[int((seed_v + u32(k*5 + 2)) % 8)]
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
	app.pending_tactics_side = -1
	app.match_speed_popup = false
	switch_view(app, .Match_Day)
	set_status(app, fmt.tprintf("%s v %s — Click Kick Off Match (or SPACE)!", season.ctx_home(&p.ctx), season.ctx_away(&p.ctx)))
	return true
}

// Capture a real Match_Report_Summary at Full Time and transition to Evening/Afternoon Results!
finish_live_match_to_results :: proc(app: ^App_State) {
	if !app.has_live_match {return}
	lw := live_match_world(app)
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
		sync_guest_world_user_players_back(app)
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
	app.pending_tactics_side = -1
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
				_ = save_career_to_slot(app, "opencm0102-autosave.cmsv")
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
				_ = save_career_to_slot(app, "opencm0102-autosave.cmsv")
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

	draw_club_top_tabs(app, cx, cw, tab_y, tab_h, 2)

	tb_y := tab_y + tab_h + 4
	ui_blocked := app.confirm_quit || app.dropdown.open_id != .None || app.printout_modal_open
	if draw_cm_grey_btn(&app.media, {cx, tb_y, 130, 22}, "<< Date", app.next_match_offset > 0, 12) && !ui_blocked && app.next_match_offset > 0 {
		app.next_match_offset -= 1
	}
	if draw_cm_grey_btn(&app.media, {cx + 134, tb_y, 130, 22}, "Date >>", true, 12) && !ui_blocked {
		app.next_match_offset += 1
	}
	if draw_cm_grey_btn(&app.media, {cx + cw - 144, tb_y, 144, 22}, "Past Meetings", true, 12) && !ui_blocked {
		switch_view(app, .Past_Meetings)
	}

	found, mdate, _, ctx, is_home, opp_name := find_next_user_match_info(app)
	// If offset > 0, browse subsequent unplayed league fixtures
	if app.next_match_offset > 0 {
		skipped := 0
		for f in sw.fixtures {
			if f.played {continue}
			if f.home_idx != app.selected_team && f.away_idx != app.selected_team {continue}
			if skipped == app.next_match_offset - 1 {
				found = true
				mdate = f.match_date
				is_home = f.home_idx == app.selected_team
				opp_i := is_home ? f.away_idx : f.home_idx
				opp_name = sw.teams[opp_i].name
				ht := sw.teams[f.home_idx]
				at := sw.teams[f.away_idx]
				det_h := lookup_club_detail(&app.database, ht.club_id)
				ref := pick_official_referee(app, mdate, ht.club_id, at.club_id)
				ctx = season.build_match_context(.League, sw.competition_name, ht.name, at.name, ht.club_id, at.club_id, det_h.stadium_name, int(det_h.capacity), mdate, ref)
				break
			}
			skipped += 1
		}
	}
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

	draw_club_bottom_tabs(app, cx, cw, bot_tab_y, bot_tab_h, sw.competition_name)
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

	// Box 3: Continue Game (disabled on modal/confirm screens, just like CrossOver!)
	can_cont := app.view != .Pre_Match_Confirm && app.view != .Confirm_Action && app.view != .Board_Request && app.view != .FA_Request && app.view != .Go_On_Holiday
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

	// Box 6: Nations & Clubs -> Cascading continent flyout!
	if draw_cm_sidebar_box(&app.media, {bx, 256, bw, 46}, "Nations", "& Clubs", th.text_white, app.sidebar_popup == .Nations_Clubs || app.view == .Nations_Clubs) && !modal_blk {
		app.sidebar_popup = app.sidebar_popup == .Nations_Clubs ? .None : .Nations_Clubs
		app.nc_submenu_idx = -1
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

	// Scan chronologically from oldest unread to newest unread (0 -> total - 1).
	picked := -1
	for i := 0; i < total; i += 1 {
		if !app.mw.inbox[i].read {
			picked = i
			break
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

Popup_Item :: struct {
	label:       string,
	action_id:   int,
	disabled:    bool,
	is_divider:  bool,
	has_submenu: bool,
}

draw_sidebar_popups :: proc(app: ^App_State, sb_w: f32) {
	if app.sidebar_popup == .None || app.confirm_quit || app.save_dialog.mode != .None {return}
	mw_div := managed_world(app)
	mt := mw_div.teams[app.mw.managed_team]
	det := lookup_club_detail(&app.database, mt.club_id)
	short_club := len(det.short_name) > 0 ? det.short_name : mt.name
	unemp := app.mw.board.unemployed

	pop_x := sb_w
	pop_y: f32 = 156
	pop_w: f32 = 224

	items := make([dynamic]Popup_Item, 0, 20, context.temp_allocator)
	switch app.sidebar_popup {
	case .Manager:
		pop_y = 156
		// Section 1: Club Management (5 items)
		append(&items, Popup_Item{label = fmt.tprintf("%s Squad", short_club), action_id = 0, disabled = unemp})
		append(&items, Popup_Item{label = fmt.tprintf("%s Reserves", short_club), action_id = 1, disabled = unemp})
		ctrl_lbl := app.mw.board.control_reserves ? "Leave Reserve Team to Asst." : "Control Reserve Team"
		append(&items, Popup_Item{label = ctrl_lbl, action_id = 2, disabled = unemp || app.has_live_match})
		append(&items, Popup_Item{label = "Board Confidence", action_id = 3, disabled = unemp})
		append(&items, Popup_Item{label = "Resign from Club", action_id = 4, disabled = unemp || app.has_live_match})
		if app.mw.board.intl_nation_id >= 0 && len(app.mw.board.intl_nation_name) > 0 {
			append(&items, Popup_Item{is_divider = true})
			append(&items, Popup_Item{label = fmt.tprintf("%s Squad", app.mw.board.intl_nation_name), action_id = 14})
			append(&items, Popup_Item{label = fmt.tprintf("Resign from %s", app.mw.board.intl_nation_name), action_id = 15, disabled = app.has_live_match})
		}
		append(&items, Popup_Item{is_divider = true})
		// Section 2: Manager & World Tools (8 items)
		append(&items, Popup_Item{label = "News", action_id = 5})
		append(&items, Popup_Item{label = "Player & Staff Search", action_id = 6})
		append(&items, Popup_Item{label = "Compare two chosen players", action_id = 7})
		append(&items, Popup_Item{label = "Manager Stats", action_id = 8})
		append(&items, Popup_Item{label = "Job Information", action_id = 9})
		append(&items, Popup_Item{label = "Transfers", action_id = 10})
		append(&items, Popup_Item{label = "History", action_id = 11})
		append(&items, Popup_Item{label = "Go on Holiday", action_id = 12, disabled = app.has_live_match || app.has_pre_match})
		append(&items, Popup_Item{is_divider = true})
		// Section 3: Career End (1 item)
		append(&items, Popup_Item{label = "Retire", action_id = 13, disabled = app.has_live_match || app.mw.board.retired})
	case .Competitions:
		pop_y = 206
		pop_w = 172
		home_nat := len(det.nation_name) > 0 ? det.nation_name : "England"
		append(&items, Popup_Item{label = "World Cup",      action_id = 0, has_submenu = true})
		append(&items, Popup_Item{label = "International",  action_id = 1, has_submenu = true})
		append(&items, Popup_Item{label = "Worldwide Club", action_id = 2, has_submenu = true})
		append(&items, Popup_Item{label = "European",       action_id = 3, has_submenu = true})
		append(&items, Popup_Item{label = home_nat,         action_id = 4, has_submenu = true})
		append(&items, Popup_Item{is_divider = true})
		append(&items, Popup_Item{label = "Awards",         action_id = 5, has_submenu = true})
		append(&items, Popup_Item{label = "FIFA Rankings",  action_id = 119})
	case .Nations_Clubs:
		pop_y = 252
		pop_w = 156
		append(&items, Popup_Item{label = "Nations",     action_id = 0, has_submenu = true})
		append(&items, Popup_Item{label = "Under-21s",   action_id = 1, has_submenu = true})
		append(&items, Popup_Item{label = "Major Clubs", action_id = 2, has_submenu = true})
		append(&items, Popup_Item{label = "League",      action_id = 3, has_submenu = true})
		append(&items, Popup_Item{label = "Non-League",  action_id = 4, has_submenu = true})
		append(&items, Popup_Item{label = "Other",       action_id = 5, has_submenu = true})
	case .Find:
		pop_y = 286
		// Authentic CrossOver Find menu (2 sections, 1 divider)
		append(&items, Popup_Item{label = "Nation", action_id = 0})
		append(&items, Popup_Item{label = "Club", action_id = 1})
		append(&items, Popup_Item{label = "Non-Player", action_id = 2})
		append(&items, Popup_Item{label = "Player", action_id = 3})
		append(&items, Popup_Item{is_divider = true})
		append(&items, Popup_Item{label = "Written History", action_id = 4})
	case .Options:
		pop_y = 290
		// Authentic CrossOver 10-item Game Options + OpenCM0102 quick utilities
		append(&items, Popup_Item{label = "Save Game", action_id = 0, disabled = app.has_live_match})
		append(&items, Popup_Item{label = "Add Manager", action_id = 11, disabled = true})
		append(&items, Popup_Item{label = "Manager Status", action_id = 2})
		append(&items, Popup_Item{label = "Game Settings", action_id = 3})
		append(&items, Popup_Item{label = "Selected Leagues", action_id = 12})
		append(&items, Popup_Item{label = "Hall of Fame", action_id = 4})
		append(&items, Popup_Item{label = "Game Credits", action_id = 7})
		append(&items, Popup_Item{label = "Web Sites", action_id = 8})
		append(&items, Popup_Item{label = "Restart Game", action_id = 9, disabled = app.has_live_match})
		append(&items, Popup_Item{label = "Exit Game", action_id = 10})
		append(&items, Popup_Item{is_divider = true})
		append(&items, Popup_Item{label = "Load Game", action_id = 1, disabled = app.has_live_match})
		append(&items, Popup_Item{label = "Change Skin (K)", action_id = 5})
		append(&items, Popup_Item{label = app.media.sfx_enabled ? "Sound: ON (V)" : "Sound: OFF (V)", action_id = 6})
	case .None:
		return
	}

	// Calculate total height accounting for 22px rows and 12px dividers
	row_h: f32 = 22
	div_h: f32 = 12
	pop_h: f32 = 6
	for it in items {
		pop_h += it.is_divider ? div_h : row_h
	}
	pop_r := rl.Rectangle{pop_x, pop_y, pop_w, pop_h}
	if is_classic_hd_ui(&app.media) {
		draw_modern_rect(pop_r, rl.Color{16, 132, 62, 248}, rl.Color{134, 239, 172, 165}, 0.06)
	} else {
		draw_bevel_rect(pop_r, rl.Color{0, 146, 0, 252}, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})
	}

	clicked_action := -1
	cur_y := pop_y + 3
	row_band := 0
	for it in items {
		if it.is_divider {
			ly := i32(cur_y + div_h * 0.5)
			rl.DrawLine(i32(pop_x + 4), ly, i32(pop_x + pop_w - 4), ly, rl.Color{0, 82, 0, 255})
			rl.DrawLine(i32(pop_x + 4), ly + 1, i32(pop_x + pop_w - 4), ly + 1, rl.Color{88, 212, 88, 255})
			cur_y += div_h
			continue
		}
		ir := rl.Rectangle{pop_x + 2, cur_y, pop_w - 4, row_h}
		hov := !it.disabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), ir)
		if hov {
			// Authentic CM 01/02 bright yellow hover with black text!
			rl.DrawRectangleRec(ir, rl.Color{255, 255, 0, 255})
		} else if row_band % 2 == 1 {
			rl.DrawRectangleRec(ir, rl.Color{0, 130, 0, 255})
		}
		if it.disabled {
			// Embossed sunken dark-green disabled text
			ui_text(&app.media, it.label, ir.x + 13, ir.y + 4, 13, rl.Color{64, 186, 64, 210}, .Narrow_Bold)
			ui_text(&app.media, it.label, ir.x + 12, ir.y + 3, 13, rl.Color{0, 76, 0, 255}, .Narrow_Bold)
		} else {
			ui_text(&app.media, it.label, ir.x + 12, ir.y + 3, 13, rl.BLACK, .Narrow_Bold)
		}
		if it.has_submenu {
			// Right-pointing black submenu arrow ▸ (exact CrossOver menu_competitions.png!)
			ax := ir.x + ir.width - 12
			ay := ir.y + 7
			rl.DrawTriangle({ax, ay}, {ax, ay + 8}, {ax + 5, ay + 4}, rl.BLACK)
			if hov {
				if app.sidebar_popup == .Competitions {app.comp_submenu_idx = it.action_id}
				else if app.sidebar_popup == .Nations_Clubs {app.nc_submenu_idx = it.action_id}
			}
		}
		if hov && rl.IsMouseButtonPressed(.LEFT) && !it.has_submenu {
			clicked_action = it.action_id
		}
		cur_y += row_h
		row_band += 1
	}

	// Cascading submenu for Competitions & Nations & Clubs (hover opens sub-flyout to the right!)
	sub_r := rl.Rectangle{}
	if app.sidebar_popup == .Competitions && app.comp_submenu_idx >= 0 {
		sub_items := make([dynamic]Popup_Item, 0, 14, context.temp_allocator)
		switch app.comp_submenu_idx {
		case 0: // World Cup
			append(&sub_items, Popup_Item{label = "World Cup",               action_id = 110})
			append(&sub_items, Popup_Item{label = "World Cup Quals (AFR)",   action_id = 117})
			append(&sub_items, Popup_Item{label = "World Cup Quals (ASI)",   action_id = 117})
			append(&sub_items, Popup_Item{label = "World Cup Quals (CON)",   action_id = 117})
			append(&sub_items, Popup_Item{label = "World Cup Quals (EUR)",   action_id = 117})
			append(&sub_items, Popup_Item{label = "World Cup Quals (OCE)",   action_id = 117})
			append(&sub_items, Popup_Item{label = "World Cup Quals (SAM)",   action_id = 117})
			append(&sub_items, Popup_Item{is_divider = true})
			append(&sub_items, Popup_Item{label = "Awards",                  action_id = 118})
			append(&sub_items, Popup_Item{label = "FIFA Rankings",           action_id = 119})
		case 1: // International
			append(&sub_items, Popup_Item{label = "Olympics",                action_id = 115})
			append(&sub_items, Popup_Item{label = "European Championship",   action_id = 111})
			append(&sub_items, Popup_Item{label = "Euro Ch'ship Quals",      action_id = 111})
			append(&sub_items, Popup_Item{label = "African Nations",         action_id = 116})
			append(&sub_items, Popup_Item{label = "Copa America",            action_id = 112})
			append(&sub_items, Popup_Item{label = "OFC Nations Cup",         action_id = 116})
			append(&sub_items, Popup_Item{label = "Asian Cup",               action_id = 116})
			append(&sub_items, Popup_Item{label = "Confederations Cup",      action_id = 114})
			append(&sub_items, Popup_Item{is_divider = true})
			append(&sub_items, Popup_Item{label = "Awards",                  action_id = 118})
			append(&sub_items, Popup_Item{label = "FIFA Rankings",           action_id = 119})
		case 2: // Worldwide Club
			append(&sub_items, Popup_Item{label = "Intercontinental Cup",    action_id = 114})
			append(&sub_items, Popup_Item{label = "Club World Championship", action_id = 114})
		case 3: // European
			append(&sub_items, Popup_Item{label = "Champions Cup",           action_id = 102})
			append(&sub_items, Popup_Item{label = "UEFA Cup",                action_id = 113})
			append(&sub_items, Popup_Item{label = "Inter-Toto Cup",          action_id = 113})
			append(&sub_items, Popup_Item{label = "Super Cup",               action_id = 102})
			append(&sub_items, Popup_Item{is_divider = true})
			append(&sub_items, Popup_Item{label = "Awards",                  action_id = 105})
			append(&sub_items, Popup_Item{label = "UEFA Coefficients",       action_id = 119})
		case 4: // Home Nation (e.g. England)
			for d in 0..<min(8, app.mw.active_divisions) {
				append(&sub_items, Popup_Item{label = app.mw.divisions[d].competition_name, action_id = 200 + d})
			}
			append(&sub_items, Popup_Item{label = "FA Cup",                  action_id = 103})
			append(&sub_items, Popup_Item{label = "League Cup",              action_id = 103})
			append(&sub_items, Popup_Item{label = "Vans Trophy",             action_id = 103})
			append(&sub_items, Popup_Item{label = "Charity Shield",          action_id = 103})
			append(&sub_items, Popup_Item{is_divider = true})
			append(&sub_items, Popup_Item{label = "Awards",                  action_id = 105})
		case 5: // Awards
			append(&sub_items, Popup_Item{label = "World Cup Awards",        action_id = 118})
			append(&sub_items, Popup_Item{label = "League Awards",           action_id = 105})
		}
		sub_h: f32 = 6
		for si in sub_items {sub_h += si.is_divider ? div_h : row_h}
		sub_w: f32 = 216
		sub_x := pop_x + pop_w - 2
		sub_y := pop_y + f32(app.comp_submenu_idx) * row_h
		sub_r = rl.Rectangle{sub_x, sub_y, sub_w, sub_h}
		draw_bevel_rect(sub_r, rl.Color{0, 146, 0, 252}, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})
		sy := sub_y + 3
		sb := 0
		for si in sub_items {
			if si.is_divider {
				ly := i32(sy + div_h * 0.5)
				rl.DrawLine(i32(sub_x + 4), ly, i32(sub_x + sub_w - 4), ly, rl.Color{0, 82, 0, 255})
				rl.DrawLine(i32(sub_x + 4), ly + 1, i32(sub_x + sub_w - 4), ly + 1, rl.Color{88, 212, 88, 255})
				sy += div_h
				continue
			}
			sir := rl.Rectangle{sub_x + 2, sy, sub_w - 4, row_h}
			shov := rl.CheckCollisionPointRec(rl.GetMousePosition(), sir)
			if shov {rl.DrawRectangleRec(sir, rl.Color{255, 255, 0, 255})}
			else if sb % 2 == 1 {rl.DrawRectangleRec(sir, rl.Color{0, 130, 0, 255})}
			ui_text(&app.media, si.label, sir.x + 12, sir.y + 3, 13, rl.BLACK, .Narrow_Bold)
			if shov && rl.IsMouseButtonPressed(.LEFT) {
				clicked_action = si.action_id
			}
			sy += row_h
			sb += 1
		}
	} else if app.sidebar_popup == .Nations_Clubs && app.nc_submenu_idx >= 0 {
		conts := [6]string{"Africa", "Asia", "Europe", "North America", "Oceania", "South America"}
		sub_h := f32(6) * row_h + 6
		sub_w: f32 = 156
		sub_x := pop_x + pop_w - 2
		sub_y := pop_y + f32(app.nc_submenu_idx) * row_h
		sub_r = rl.Rectangle{sub_x, sub_y, sub_w, sub_h}
		draw_bevel_rect(sub_r, rl.Color{0, 146, 0, 252}, rl.Color{96, 232, 96, 255}, rl.Color{0, 56, 0, 255})
		for cn, ci in conts {
			sir := rl.Rectangle{sub_x + 2, sub_y + 3 + f32(ci)*row_h, sub_w - 4, row_h}
			shov := rl.CheckCollisionPointRec(rl.GetMousePosition(), sir)
			if shov {rl.DrawRectangleRec(sir, rl.Color{255, 255, 0, 255})}
			else if ci % 2 == 1 {rl.DrawRectangleRec(sir, rl.Color{0, 130, 0, 255})}
			ui_text(&app.media, cn, sir.x + 12, sir.y + 3, 13, rl.BLACK, .Narrow_Bold)
			if shov && rl.IsMouseButtonPressed(.LEFT) {
				clicked_action = app.nc_submenu_idx * 10 + ci
			}
		}
	}

	if clicked_action >= 0 {
		which := app.sidebar_popup
		app.sidebar_popup = .None
		switch which {
		case .Manager:
			switch clicked_action {
			case 0: // <ShortClub> Squad
				app.selected_div = app.mw.managed_div
				app.selected_team = app.mw.managed_team
				app.squad_reserves_mode = false
				switch_view(app, .Squad)
			case 1: // <ShortClub> Reserves
				app.selected_div = app.mw.managed_div
				app.selected_team = app.mw.managed_team
				app.squad_reserves_mode = true
				switch_view(app, .Squad)
			case 2: // Control Reserve Team -> Please Confirm
				app.confirm_kind = .Control_Reserves
				app.confirm_return_view = app.view
				switch_view(app, .Confirm_Action, false)
			case 3: // Board Confidence (dedicated screen!)
				app.selected_div = app.mw.managed_div
				app.selected_team = app.mw.managed_team
				switch_view(app, .Board_Confidence)
			case 4: // Resign from Club -> Please Confirm
				app.confirm_kind = .Resign_Club
				app.confirm_return_view = app.view
				switch_view(app, .Confirm_Action, false)
			case 5: // News
				switch_view(app, .Inbox)
			case 6: // Player & Staff Search
				app.search_tab = 0
				switch_view(app, .Transfers)
			case 7: // Compare two chosen players
				app.confirm_return_view = app.view
				switch_view(app, .Compare_Players)
			case 8: // Manager Stats (Reputation Ranking!)
				app.mgr_stats_page = 0
				switch_view(app, .Manager_Stats)
			case 9: // Job Information (dedicated screen!)
				switch_view(app, .Job_Information)
			case 10: // Transfers (Monthly Global Transfer Feed!)
				ty, tm, _, _ := date.to_ymd(mw_div.today)
				app.transfers_hist_month = tm
				app.transfers_hist_year = int(ty)
				app.transfers_hist_page = 0
				switch_view(app, .Transfers_History)
			case 11: // History (Manager Career Achievements & 12-stat Manager Stats!)
				switch_view(app, .Manager_History)
			case 12: // Go on Holiday (dedicated screen!)
				app.confirm_return_view = app.view
				switch_view(app, .Go_On_Holiday)
			case 13: // Retire -> Please Confirm
				app.confirm_kind = .Retire_Manager
				app.confirm_return_view = app.view
				switch_view(app, .Confirm_Action, false)
			case 14: // <Nation> Squad
				app.selected_nation_id = app.mw.board.intl_nation_id
				app.nat_squad_tab = 0
				switch_view(app, .National_Squad)
			case 15: // Resign from <Nation> -> Please Confirm
				app.confirm_kind = .Resign_Nation
				app.confirm_return_view = app.view
				switch_view(app, .Confirm_Action, false)
			}
		case .Competitions:
			app.comp_submenu_idx = -1
			switch clicked_action {
			case 100: switch_view(app, .Nations_Clubs)
			case 101: app.job_info_view_mode = 0; switch_view(app, .Job_Information)
			case 102: app.euro_subtab = 0; switch_view(app, .Europe)
			case 103: switch_view(app, .Cup)
			case 104: switch_view(app, .League_Stats)
			case 105: switch_view(app, .Division_Awards)
			case 110..=117:
				app.intl_tourn_kind = clicked_action - 110
				app.intl_subtab = 0
				switch_view(app, .Intl_Tournament)
			case 118:
				app.intl_tourn_kind = 0
				app.intl_subtab = 7
				switch_view(app, .Intl_Tournament)
			case 119:
				app.fifa_rank_page = 0
				switch_view(app, .FIFA_Rankings)
			case:
				d_i := clicked_action - 200
				if d_i >= 0 && d_i < app.mw.active_divisions {
					app.view_div = d_i
					app.league_subtab = 0
					switch_view(app, .Table)
				}
			}
		case .Nations_Clubs:
			app.nc_submenu_idx = -1
			app.nc_tab = clamp(clicked_action / 10, 0, 5)
			app.nc_continent = clamp(clicked_action % 10, 0, 5)
			switch_view(app, .Nations_Clubs)
		case .Find:
			switch clicked_action {
			case 0..=3:
				app.find_tab = clicked_action
				app.find_page = 0
				switch_view(app, .Find_Browser)
			case 4:
				app.global_hist_tab = 0
				switch_view(app, .Global_History)
			}
		case .Options:
			switch clicked_action {
			case 0: if !app.has_live_match {open_save_dialog(&app.save_dialog, .Save, app.save_path)}
			case 1: if !app.has_live_match {open_save_dialog(&app.save_dialog, .Load, app.save_path)}
			case 2: switch_view(app, .Manager_History)
			case 3: app.settings_return_view = app.view; switch_view(app, .Game_Settings)
			case 4: switch_view(app, .Hall_Of_Fame)
			case 5: cycle_skin(&app.media)
			case 6: app.media.sfx_enabled = !app.media.sfx_enabled
			case 7: switch_view(app, .Credits)
			case 8: switch_view(app, .Websites)
			case 9: if !app.has_live_match {switch_view(app, .Main_Menu)}
			case 10: app.confirm_quit = true
			case 12: switch_view(app, .Selected_Leagues)
			}
		case .None:
		}
		return
	}

	// Dismiss popup if clicking outside sidebar, popup, and cascading submenu
	in_sub := sub_r.width > 0 && rl.CheckCollisionPointRec(rl.GetMousePosition(), sub_r)
	if rl.IsMouseButtonPressed(.LEFT) &&
	   !rl.CheckCollisionPointRec(rl.GetMousePosition(), pop_r) &&
	   !in_sub &&
	   rl.GetMousePosition().x > sb_w {
		app.sidebar_popup = .None
		app.comp_submenu_idx = -1
	}
}
