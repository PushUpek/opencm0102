package sim_season

import "core:fmt"
import "core:strings"
import date "../../legacy/date"
import db "../../legacy/db"

// Headless International Duty & Call-up Simulation (zero raylib/GUI imports).
// Models CM 01/02 international windows (including July CONMEBOL / Copa America
// and FIFA World Cup Qualifier / Friendly windows), respects INT_RETIREMENT from
// player_setup.cfg, marks called-up players with Int status, and posts Inbox news.

Intl_Duty_Status :: struct {
	nation_name: Fixed_Str_64,
	event_name:  Fixed_Str_64,
	return_date: date.CM_Date,
	active:      bool,
}

Intl_Window_Spec :: struct {
	id:               int,
	start_month:      int,
	start_day:        int,
	end_month:        int,
	end_day:          int,
	continent_filter: i32, // -1 = all continents, 5 = South America (CONMEBOL), 2 = Europe, etc.
	min_ca:           i16,
	event_name:       string,
}

INTL_WINDOWS :: [7]Intl_Window_Spec{
	{1,  7, 14,  7, 30,  5, 140, "Copa America / CONMEBOL"},
	{2,  9,  1,  9,  7, -1, 148, "World Cup Qualifiers"},
	{3, 10,  5, 10, 11, -1, 148, "World Cup Qualifiers"},
	{4, 11,  9, 11, 15, -1, 150, "International Friendly"},
	{5,  2, 12,  2, 16, -1, 150, "International Friendly"},
	{6,  3, 26,  3, 30, -1, 150, "International Friendly"},
	{7,  5, 24,  6,  4, -1, 148, "International Tournament"},
}

International_State :: struct {
	duty:              map[i32]Intl_Duty_Status,
	staff_nation_id:   map[i32]i32,
	nation_names:      map[i32]Fixed_Str_64,
	nation_cont:       map[i32]i32,
	active_window_key: int,
}

init_international_state :: proc(is: ^International_State, database: ^db.Database) {
	destroy_international_state(is)
	is.duty            = make(map[i32]Intl_Duty_Status, 256)
	is.staff_nation_id = make(map[i32]i32, 4096)
	is.nation_names    = make(map[i32]Fixed_Str_64, 256)
	is.nation_cont     = make(map[i32]i32, 256)
	is.active_window_key = -1

	for i in 0..<db.nation_count(database) {
		n, ok := db.nation_at(database, i)
		if !ok {continue}
		is.nation_names[n.id] = set_fstr64(n.name)
		is.nation_cont[n.id]  = n.continent_id
	}
	for i in 0..<db.staff_count(database) {
		st, ok := db.staff_at(database, i)
		if !ok || st.player_data_id < 0 {continue}
		is.staff_nation_id[st.id] = st.nation_id
	}
}

destroy_international_state :: proc(is: ^International_State) {
	delete(is.duty)
	delete(is.staff_nation_id)
	delete(is.nation_names)
	delete(is.nation_cont)
	is^ = {}
}

is_player_on_intl_duty :: proc(is: ^International_State, staff_id: i32) -> (Intl_Duty_Status, bool) {
	if st, ok := is.duty[staff_id]; ok && st.active {
		return st, true
	}
	return {}, false
}

// Advance international duty state for `today`:
//   - Returns players whose return_date <= today (with realistic match fatigue)
//   - Activates call-ups when entering a new international window & posts Inbox news
step_international_duty :: proc(
	mw: ^Multi_League_World,
	is: ^International_State,
	ps: ^Player_Setup_State,
	today: date.CM_Date,
	player_name_fn: proc(user_data: rawptr, staff_id: i32) -> string,
	user_data: rawptr,
	post_news: bool = true,
) -> (called_up_managed: int, returned_managed: int) {
	// 1. Process returning players
	ret_names: strings.Builder
	strings.builder_init(&ret_names, context.temp_allocator)
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2

	for sid, &st in is.duty {
		if !st.active {continue}
		if date.compare(today, st.return_date) >= 0 {
			st.active = false
			// Apply realistic post-international condition drop
			for d in 0..<n_div {
				dw := &mw.divisions[d]
				for pr, g in dw.profiles {
					if pr.staff_id == sid {
						dw.players[g].condition = max(i16(6800), dw.players[g].condition - 750)
						if d == mw.managed_div && pr.team_idx == mw.managed_team {
							if returned_managed > 0 {strings.write_string(&ret_names, ", ")}
							nm := player_name_fn != nil ? player_name_fn(user_data, sid) : "Player"
							strings.write_string(&ret_names, nm)
							returned_managed += 1
						}
						break
					}
				}
			}
		}
	}
	if returned_managed > 0 && post_news {
		append(&mw.inbox, News_Item{
			item_date = today,
			kind      = .Welcome,
			read      = false,
			title     = strings.clone("Players return from international duty"),
			body      = fmt.aprintf("The following player(s) have returned from international duty and are available for selection: %s.", strings.to_string(ret_names)),
		})
	}

	// 2. Check if today is inside an international window
	yr, mo, dom, _ := date.to_ymd(today)
	for win in INTL_WINDOWS {
		s_date, ok1 := date.from_ymd(yr, win.start_month, win.start_day)
		e_yr := win.end_month < win.start_month ? yr + 1 : yr
		e_date, ok2 := date.from_ymd(e_yr, win.end_month, win.end_day)
		if !ok1 || !ok2 {continue}
		if date.compare(today, s_date) < 0 || date.compare(today, e_date) >= 0 {continue}

		w_key := int(yr)*100 + win.id
		if is.active_window_key == w_key {continue}
		is.active_window_key = w_key

		// Trigger call-ups across active divisions!
		call_names: strings.Builder
		strings.builder_init(&call_names, context.temp_allocator)
		for d in 0..<n_div {
			dw := &mw.divisions[d]
			for pr, g in dw.profiles {
				if pr.retired {continue}
				if dw.players[g].injury_idx >= 0 {continue}
				if ps != nil && is_player_intl_retired(ps, pr.staff_id) {continue}
				if pr.current_ability < win.min_ca {continue}
				nid, has_n := is.staff_nation_id[pr.staff_id]
				if !has_n {continue}
				cont, has_c := is.nation_cont[nid]
				if !has_c {continue}
				if win.continent_filter >= 0 && cont != win.continent_filter {continue}

				nn := is.nation_names[nid]
				is.duty[pr.staff_id] = Intl_Duty_Status{
					nation_name = nn,
					event_name  = set_fstr64(win.event_name),
					return_date = e_date,
					active      = true,
				}
				if d == mw.managed_div && pr.team_idx == mw.managed_team {
					if called_up_managed > 0 {strings.write_string(&call_names, ", ")}
					nm := player_name_fn != nil ? player_name_fn(user_data, pr.staff_id) : "Player"
					strings.write_string(&call_names, fmt.tprintf("%s (%s)", nm, fstr64(&nn)))
					called_up_managed += 1
				}
			}
		}
		if called_up_managed > 0 && post_news {
			append(&mw.inbox, News_Item{
				item_date = today,
				kind      = .Cup_Update,
				read      = false,
				title     = fmt.aprintf("International call-ups (%s)", win.event_name),
				body      = fmt.aprintf("The following player(s) have been called up for %s and are unavailable for club selection until %d/%d/%d: %s.",
					win.event_name, win.end_day, win.end_month, int(e_yr), strings.to_string(call_names)),
			})
		}
		break
	}
	_ = mo
	_ = dom
	return called_up_managed, returned_managed
}
