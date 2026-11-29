package sim_season

import "core:fmt"
import date "../../legacy/date"

// Headless CM 01/02 Match Day & Pre-Match flow models (zero raylib/GUI imports).
// Supports AM/PM/EVE day phases, Match_Context (weather, pitch, referee, rules, attendance),
// Squad_Validation (Please Confirm), per-player live match stats, concurrent Latest Scores,
// and persistent Match_Report_Summary for Last Match / Fixtures / Results.

Day_Phase :: enum {
	AM,
	PM,
	EVE,
}

day_phase_name :: proc "contextless" (p: Day_Phase) -> string {
	switch p {
	case .AM:  return "AM"
	case .PM:  return "PM"
	case .EVE: return "EVE"
	}
	return "AM"
}

Match_Kind :: enum {
	League,
	Friendly,
	Domestic_Cup,
	Euro_Cup,
}

Fixed_Str_64 :: struct {
	buf: [64]u8,
	len: int,
}

Fixed_Str_128 :: struct {
	buf: [128]u8,
	len: int,
}

set_fstr64 :: proc(s: string) -> (out: Fixed_Str_64) {
	n := min(len(s), len(out.buf))
	copy(out.buf[:n], s[:n])
	out.len = n
	return out
}

set_fstr128 :: proc(s: string) -> (out: Fixed_Str_128) {
	n := min(len(s), len(out.buf))
	copy(out.buf[:n], s[:n])
	out.len = n
	return out
}

fstr64 :: proc "contextless" (f: ^Fixed_Str_64) -> string {
	return string(f.buf[:f.len])
}

fstr128 :: proc "contextless" (f: ^Fixed_Str_128) -> string {
	return string(f.buf[:f.len])
}

Match_Context :: struct {
	kind:             Match_Kind,
	comp_buf:         Fixed_Str_64,
	home_buf:         Fixed_Str_64,
	away_buf:         Fixed_Str_64,
	venue_buf:        Fixed_Str_128,
	weather_buf:      Fixed_Str_64,
	pitch_buf:        Fixed_Str_64,
	referee_buf:      Fixed_Str_64,
	rules1_buf:       Fixed_Str_64,
	rules2_buf:       Fixed_Str_64,
	home_club_id:     i32,
	away_club_id:     i32,
	max_subs_named:   int,
	max_subs_used:    int,
	attendance:       int,
	stadium_capacity: int,
}

ctx_comp    :: proc "contextless" (c: ^Match_Context) -> string {return fstr64(&c.comp_buf)}
ctx_home    :: proc "contextless" (c: ^Match_Context) -> string {return fstr64(&c.home_buf)}
ctx_away    :: proc "contextless" (c: ^Match_Context) -> string {return fstr64(&c.away_buf)}
ctx_venue   :: proc "contextless" (c: ^Match_Context) -> string {return fstr128(&c.venue_buf)}
ctx_weather :: proc "contextless" (c: ^Match_Context) -> string {return fstr64(&c.weather_buf)}
ctx_pitch   :: proc "contextless" (c: ^Match_Context) -> string {return fstr64(&c.pitch_buf)}
ctx_referee :: proc "contextless" (c: ^Match_Context) -> string {return fstr64(&c.referee_buf)}
ctx_rules1  :: proc "contextless" (c: ^Match_Context) -> string {return fstr64(&c.rules1_buf)}
ctx_rules2  :: proc "contextless" (c: ^Match_Context) -> string {return fstr64(&c.rules2_buf)}

Player_Match_Stats :: struct {
	passes_att:     int,
	passes_cmp:     int,
	passes_key:     int,
	tackles_att:    int,
	tackles_won:    int,
	tackles_key:    int,
	headers_att:    int,
	headers_won:    int,
	headers_key:    int,
	assists:        int,
	shots:          int,
	shots_on:       int,
	goals:          int,
	rating:         int, // 4..10
	yellow_count:   int,
	sent_off:       bool,
	sent_off_min:   int,
	injured_out:    bool,
	subbed_off:     bool,
	subbed_off_min: int,
}

Concurrent_Match_Live :: struct {
	fixture_idx:  int,
	home_name:    string,
	away_name:    string,
	home_tag:     string,
	away_tag:     string,
	home_goals:   i16,
	away_goals:   i16,
	final_h:      i16,
	final_a:      i16,
	goal_mins_h:  [6]int,
	goal_mins_a:  [6]int,
	scorer_h:     [6]string,
	scorer_a:     [6]string,
	scorer_h_n:   int,
	scorer_a_n:   int,
	is_user:      bool,
}

Squad_Validation :: struct {
	can_proceed:       bool,
	auto_captain_slot: int,
	warnings:          [8]Fixed_Str_128,
	warning_n:         int,
	errors:            [4]Fixed_Str_128,
	error_n:           int,
}

validation_warning :: proc "contextless" (v: ^Squad_Validation, idx: int) -> string {
	if idx < 0 || idx >= v.warning_n {return ""}
	return fstr128(&v.warnings[idx])
}

validation_error :: proc "contextless" (v: ^Squad_Validation, idx: int) -> string {
	if idx < 0 || idx >= v.error_n {return ""}
	return fstr128(&v.errors[idx])
}

Match_Report_Summary :: struct {
	valid:            bool,
	match_date:       date.CM_Date,
	kind:             Match_Kind,
	competition_name: string,
	venue_name:       string,
	referee_name:     string,
	weather_desc:     string,
	attendance:       int,
	home_name:        string,
	away_name:        string,
	home_club_id:     i32,
	away_club_id:     i32,
	home_goals:       i16,
	away_goals:       i16,
	ht_home_goals:    i16,
	ht_away_goals:    i16,
	shots:            [2]int,
	shots_on:         [2]int,
	corners:          [2]int,
	free_kicks:       [2]int,
	throw_ins:        [2]int,
	fouls:            [2]int,
	offsides:         [2]int,
	yellows:          [2]int,
	reds:             [2]int,
	pass_pct:         [2]int,
	tackle_pct:       [2]int,
	header_pct:       [2]int,
	zone_ticks:       [3]int,
	zone_poss:        [3][2]int,
	possession_ticks: [2]int,
	home_lineup_n:    int,
	away_lineup_n:    int,
	home_staff_ids:   [20]i32,
	away_staff_ids:   [20]i32,
	home_ratings:     [20]int,
	away_ratings:     [20]int,
	home_pstats:      [11]Player_Match_Stats,
	away_pstats:      [11]Player_Match_Stats,
	events:           [dynamic]Match_Event,
}

destroy_match_report_summary :: proc(s: ^Match_Report_Summary) {
	delete(s.events)
	s^ = {}
}

build_match_context :: proc(
	kind: Match_Kind,
	comp_name: string,
	home_name, away_name: string,
	home_club_id, away_club_id: i32,
	venue_name: string,
	stadium_capacity: int,
	match_date: date.CM_Date,
	referee_override: string = "",
) -> Match_Context {
	referees := [12]string{
		"D. Orr", "G. Poll", "U. Rennie", "M. Riley",
		"P. Durkin", "A. D'Urso", "S. Bennett", "J. Winter",
		"G. Barber", "D. Elleray", "M. Dean", "P. Collina",
	}
	weathers_summer := [5]string{"Fine, 22°C", "Gusty, 24°C", "Dry, 20°C", "Breezy, 19°C", "Warm, 25°C"}
	weathers_winter := [5]string{"Drizzle, 9°C", "Overcast, 7°C", "Gusty, 6°C", "Wet, 5°C", "Dry, 10°C"}
	weathers_mild   := [5]string{"Dry, 15°C", "Fine, 17°C", "Overcast, 13°C", "Gusty, 14°C", "Light Rain, 12°C"}
	pitches := [5]string{"Normal", "Normal", "Dry", "Wet", "Normal"}

	_, month, day_num, _ := date.to_ymd(match_date)
	h := u32(home_club_id)*2654435761 + u32(away_club_id)*40503 + u32(month)*31 + u32(day_num)*17
	ref := len(referee_override) > 0 ? referee_override : referees[h % u32(len(referees))]
	w_str := weathers_mild[(h >> 4) % 5]
	if month >= 6 && month <= 8 {
		w_str = weathers_summer[(h >> 4) % 5]
	} else if month == 11 || month == 12 || month <= 2 {
		w_str = weathers_winter[(h >> 4) % 5]
	}
	pitch := pitches[(h >> 8) % 5]
	if month == 12 || month <= 2 {
		if (h >> 8) % 3 == 0 {pitch = "Heavy"}
	}

	cap := max(6000, stadium_capacity)
	fill_pct := 84 + int((h >> 12) % 15)
	if kind == .Friendly {
		fill_pct = 42 + int((h >> 12) % 30)
	} else if kind == .Domestic_Cup || kind == .Euro_Cup {
		fill_pct = 90 + int((h >> 12) % 10)
	}
	att := cap * fill_pct / 100

	max_named := kind == .Friendly ? 9 : 5
	max_used  := kind == .Friendly ? 9 : 3
	rules2 := kind == .Friendly ? "9 subs named, maximum 9 used" : "5 subs named, maximum 3 used"
	v_str := len(venue_name) > 0 ? venue_name : fmt.tprintf("%s Stadium", home_name)

	return Match_Context{
		kind             = kind,
		comp_buf         = set_fstr64(comp_name),
		home_buf         = set_fstr64(home_name),
		away_buf         = set_fstr64(away_name),
		venue_buf        = set_fstr128(v_str),
		weather_buf      = set_fstr64(w_str),
		pitch_buf        = set_fstr64(pitch),
		referee_buf      = set_fstr64(ref),
		rules1_buf       = set_fstr64("No player restrictions"),
		rules2_buf       = set_fstr64(rules2),
		home_club_id     = home_club_id,
		away_club_id     = away_club_id,
		max_subs_named   = max_named,
		max_subs_used    = max_used,
		attendance       = att,
		stadium_capacity = cap,
	}
}

// Validate squad before proceeding to Match Day (CM 01/02 "Please Confirm" screen).
validate_matchday_squad :: proc(
	w: ^Season_World,
	team_idx: int,
	sq: ^Live_Squad,
	captain_slot: int,
	max_subs_named: int,
	player_name_fn: proc(user_data: rawptr, staff_id: i32) -> string,
	user_data: rawptr,
	intl_state: ^International_State = nil,
) -> (v: Squad_Validation) {
	v.can_proceed = true
	v.auto_captain_slot = captain_slot

	if sq.starter_n < 11 {
		v.can_proceed = false
		v.errors[v.error_n] = set_fstr128(fmt.tprintf("You have only selected %d of 11 starting players.", sq.starter_n))
		v.error_n += 1
	}

	// Check for injured or international-duty players in Starting XI
	for s in 0..<sq.starter_n {
		g := sq.starters[s]
		if g < 0 || g >= len(w.players) {continue}
		if w.players[g].injury_idx >= 0 {
			v.can_proceed = false
			if v.error_n < len(v.errors) {
				nm := player_name_fn != nil ? player_name_fn(user_data, w.profiles[g].staff_id) : "A player"
				v.errors[v.error_n] = set_fstr128(fmt.tprintf("%s is injured and cannot start the match.", nm))
				v.error_n += 1
			}
		} else if intl_state != nil {
			if _, on_int := is_player_on_intl_duty(intl_state, w.profiles[g].staff_id); on_int {
				v.can_proceed = false
				if v.error_n < len(v.errors) {
					nm := player_name_fn != nil ? player_name_fn(user_data, w.profiles[g].staff_id) : "A player"
					v.errors[v.error_n] = set_fstr128(fmt.tprintf("%s is away on international duty and cannot play.", nm))
					v.error_n += 1
				}
			}
		}
	}

	// Check for injured players on the bench
	for b in 0..<sq.bench_n {
		g := sq.bench[b]
		if g < 0 || g >= len(w.players) {continue}
		if w.players[g].injury_idx >= 0 {
			if v.warning_n < len(v.warnings) {
				nm := player_name_fn != nil ? player_name_fn(user_data, w.profiles[g].staff_id) : "A substitute"
				v.warnings[v.warning_n] = set_fstr128(fmt.tprintf("Substitute %s is injured.", nm))
				v.warning_n += 1
			}
		}
	}

	// Check captain selection
	if captain_slot < 0 || captain_slot >= sq.starter_n {
		best_slot := 0
		best_ca := i16(-1)
		for s in 0..<sq.starter_n {
			g := sq.starters[s]
			if g >= 0 && g < len(w.profiles) && w.profiles[g].current_ability > best_ca {
				best_ca = w.profiles[g].current_ability
				best_slot = s
			}
		}
		v.auto_captain_slot = best_slot
		if sq.starter_n > 0 && v.warning_n < len(v.warnings) {
			nm := player_name_fn != nil ? player_name_fn(user_data, w.profiles[sq.starters[best_slot]].staff_id) : "Your captain"
			v.warnings[v.warning_n] = set_fstr128(fmt.tprintf("You have not selected a captain. %s will be selected as captain.", nm))
			v.warning_n += 1
		}
	}

	// Check if fewer substitutes than allowed
	if sq.bench_n < max_subs_named && v.warning_n < len(v.warnings) {
		v.warnings[v.warning_n] = set_fstr128(fmt.tprintf("You have only selected %d substitutes from a possible %d.", sq.bench_n, max_subs_named))
		v.warning_n += 1
	}

	// Check tired starters (< 78% condition)
	tired_cnt := 0
	for s in 0..<sq.starter_n {
		g := sq.starters[s]
		if g >= 0 && g < len(w.players) && w.players[g].condition < 7800 {
			tired_cnt += 1
		}
	}
	if tired_cnt > 0 && v.warning_n < len(v.warnings) {
		v.warnings[v.warning_n] = set_fstr128(fmt.tprintf("%d player(s) in your starting XI are tired (<78%% condition).", tired_cnt))
		v.warning_n += 1
	}

	_ = team_idx
	return v
}
