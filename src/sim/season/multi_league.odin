package sim_season

import "core:slice"
import date "../../legacy/date"
import db "../../legacy/db"
import day "../day"
import n "../numeric"
import r "../random"

// Multi-League World (English Premier Division + English First Division)
// with end-of-season Promotion & Relegation (3 down / 3 up) and European Champions Cup
// (top 4 English clubs + 12 top European clubs from real CM 01/02 game/Data/).
// Zero GUI/raylib dependencies.

COMP_PREMIER_DIVISION :: i32(7)
COMP_FIRST_DIVISION   :: i32(8)
COMP_SECOND_DIVISION  :: i32(9)
COMP_THIRD_DIVISION   :: i32(10)
MAX_DIVISIONS         :: 16
PROMO_RELEG_COUNT     :: 3

// Top foreign European leagues in game/Data/club_comp.dat:
// 52 = Spanish First Division, 24 = Italian Serie A,
// 16 = German First Division,  11 = French First Division
EURO_FOREIGN_LEAGUES :: [4]i32{52, 24, 16, 11}

Playable_League_Entry :: struct {
	comp_id:    i32,
	name:       string,
	club_count: int,
	reputation: i16,
}

// Discover all playable leagues in game/Data/ (even club count >= 8), sorted by reputation DESC.
list_playable_leagues :: proc(database: ^db.Database, allocator := context.allocator) -> []Playable_League_Entry {
	counts := make(map[i32]int, 512, context.temp_allocator)
	for i in 0..<db.club_count(database) {
		c, ok := db.club_at(database, i)
		if !ok || c.division_id < 0 {continue}
		counts[c.division_id] += 1
	}
	out := make([dynamic]Playable_League_Entry, 0, 200, context.temp_allocator)
	for i in 0..<db.club_comp_count(database) {
		cc, ok := db.club_comp_at(database, i)
		if !ok {continue}
		n := counts[cc.id]
		if n >= 8 && n%2 == 0 {
			append(&out, Playable_League_Entry{
				comp_id    = cc.id,
				name       = cc.name,
				club_count = n,
				reputation = cc.reputation,
			})
		}
	}
	slice.sort_by(out[:], proc(a, b: Playable_League_Entry) -> bool {
		if a.reputation != b.reputation {return a.reputation > b.reputation}
		if a.club_count != b.club_count {return a.club_count > b.club_count}
		return a.comp_id < b.comp_id
	})
	res := make([]Playable_League_Entry, len(out), allocator)
	copy(res, out[:])
	return res
}

Euro_Club :: struct {
	club_id:      i32,
	name:         string,
	reputation:   i16,
	attack:       i32,
	midfield:     i32,
	defense:      i32,
	keeper:       i32,
	is_english:   bool,
	eng_team_idx: int, // index in divisions[0] if English, else -1
}

Euro_Tie :: struct {
	round:      int, // 1=R16, 2=QF, 3=SF, 4=Final
	match_date: date.CM_Date,
	home_idx:   int, // index in euro_cup.clubs
	away_idx:   int,
	home_goals: i16,
	away_goals: i16,
	extra_time: bool,
	penalties:  bool,
	home_pen:   i16,
	away_pen:   i16,
	winner_idx: int,
	played:     bool,
}

Euro_Cup_State :: struct {
	name:           string,
	current_round:  int, // 1..4, 5 = completed
	round_dates:    [4]date.CM_Date,
	clubs:          [dynamic]Euro_Club,
	ties:           [dynamic]Euro_Tie,
	winner_club_id: i32,
	winner_name:    string,
}

Season_Honours :: struct {
	season_num:            int,
	premier_champion_id:   i32,
	premier_champion:      string,
	first_div_champion_id: i32,
	first_div_champion:    string,
	fa_cup_winner:         string,
	euro_cup_winner_id:    i32,
	euro_cup_winner:       string,
	relegated_ids:         [PROMO_RELEG_COUNT]i32,
	relegated_names:       [PROMO_RELEG_COUNT]string,
	promoted_ids:          [PROMO_RELEG_COUNT]i32,
	promoted_names:        [PROMO_RELEG_COUNT]string,
}

Saved_Friendly :: struct {
	match_date: date.CM_Date,
	opponent:   Fixed_Str_64,
	nation_tag: Fixed_Str_64,
	is_home:    bool,
	played:     bool,
	home_goals: i16,
	away_goals: i16,
}

Saved_Player_Meta :: struct {
	staff_id:        i32,
	nickname:        Fixed_Str_64,
	asking_price:    i64,
	squad_status:    i32,
	transfer_listed: bool,
	loan_listed:     bool,
	listed_by_req:   bool,
}

Saved_Loan_Entry :: struct {
	staff_id: i32,
	to_club:  Fixed_Str_64,
	end_date: date.CM_Date,
	active:   bool,
}

Saved_Intl_Duty_Entry :: struct {
	staff_id:    i32,
	nation_name: Fixed_Str_64,
	event_name:  Fixed_Str_64,
	return_date: date.CM_Date,
	active:      bool,
}

Career_Save_Extras :: struct {
	has_extras:          bool,
	mgr_first:           Fixed_Str_64,
	mgr_second:          Fixed_Str_64,
	mgr_nat_idx:         int,
	user_tactic:         Team_Tactic,
	selected_pct_idx:    int,
	tactic_passing:      int,
	tactic_pressing:     bool,
	tactic_offside:      bool,
	tactic_counter:      bool,
	captain_slot:        int,
	training_sched:      int,
	training_intensity:  int,
	day_phase:           Day_Phase,
	last_autosave_month: int,
	custom_xi_ready:     bool,
	custom_xi_starters:  [11]int,
	custom_xi_starter_n: int,
	custom_xi_bench:     [9]int,
	custom_xi_bench_n:   int,
	shortlist:           [dynamic]i32,
	friendlies:          [dynamic]Saved_Friendly,
	// CEX5: complete player metadata, detailed tactics, multi-nation flags, loans & intl duty
	has_cex5:            bool,
	player_meta:         [dynamic]Saved_Player_Meta,
	tactic_men_behind:   bool,
	tactic_roles:        [5]int,
	tactic_player_inst:  [11][14]u8,
	bg_div_flags:        [MAX_DIVISIONS]bool,
	div_nation_idx:      [MAX_DIVISIONS]int,
	div_tier_idx:        [MAX_DIVISIONS]int,
	intl_window_key:     int,
	loans_out:           [dynamic]Saved_Loan_Entry,
	intl_duty:           [dynamic]Saved_Intl_Duty_Entry,
}

Multi_League_World :: struct {
	divisions:          [MAX_DIVISIONS]Season_World, // [0]=Premier(20), [1]=Div1(24), [2]=Div2(24), [3]=Div3(24)
	active_divisions:   int, // 2 (Prem+Div1) or 4 (full 92-club English pyramid)
	foreign_pool:       [dynamic]Euro_Club,
	euro_cup:        Euro_Cup_State,
	euro_rng:        r.State,
	history:         [dynamic]Season_Honours,
	season_num:      int,
	start_year:      u16,        // Opening season year (default 2001 when 0)
	db_fingerprint:  u64,        // 64-bit FNV-1a fingerprint of source database
	db_id:           Fixed_Str_64, // Catalog ID of source database (e.g. "default", "update-2025-26")
	managed_club_id:    i32,
	managed_div:        int, // 0 or 1
	managed_team:       int, // index within divisions[managed_div]
	board:              Board_State,
	inbox:              [dynamic]News_Item,
	career_extras:      Career_Save_Extras,
	owned_save_strings: [dynamic]string, // populated only by CMSV v3 loader for safe zero-leak free
}

world_start_year :: proc "contextless" (mw: ^Multi_League_World) -> u16 {
	if mw == nil || mw.start_year == 0 {return 2001}
	return mw.start_year
}

world_db_id :: proc(mw: ^Multi_League_World) -> string {
	if mw == nil {return "default"}
	s := fstr64(&mw.db_id)
	return len(s) > 0 ? s : "default"
}

set_world_db_meta :: proc(mw: ^Multi_League_World, start_year: u16, db_id: string, fingerprint: u64) {
	if mw == nil {return}
	mw.start_year = start_year > 0 ? start_year : 2001
	mw.db_id = set_fstr64(len(db_id) > 0 ? db_id : "default")
	mw.db_fingerprint = fingerprint
}

euro_round_name :: proc "contextless" (round: int) -> string {
	switch round {
	case 1: return "Round of 16"
	case 2: return "Quarter-Final"
	case 3: return "Semi-Final"
	case 4: return "Champions Final"
	}
	return "Champions Cup"
}

@(private)
load_foreign_euro_clubs :: proc(database: ^db.Database, out: ^[dynamic]Euro_Club) {
	// Collect top 3 clubs by reputation from each of the 4 major European leagues (12 clubs total)
	Candidate :: struct {
		club_id:    i32,
		name:       string,
		reputation: i16,
	}
	selected_ids := make(map[i32]int, 16, context.temp_allocator)
	for comp_id in EURO_FOREIGN_LEAGUES {
		cands := make([dynamic]Candidate, 0, 24, context.temp_allocator)
		for i in 0..<db.club_count(database) {
			c, ok := db.club_at(database, i)
			if !ok || c.division_id != comp_id {continue}
			append(&cands, Candidate{club_id = c.id, name = c.name, reputation = c.reputation})
		}
		slice.sort_by(cands[:], proc(a, b: Candidate) -> bool {
			if a.reputation != b.reputation {return a.reputation > b.reputation}
			return a.club_id < b.club_id
		})
		take := min(3, len(cands))
		for k in 0..<take {
			idx := len(out)
			selected_ids[cands[k].club_id] = idx
			append(out, Euro_Club{
				club_id      = cands[k].club_id,
				name         = cands[k].name,
				reputation   = cands[k].reputation,
				is_english   = false,
				eng_team_idx = -1,
			})
		}
	}

	// Estimate real squad ratings from staff.dat + 70-byte player records for the 12 clubs
	atk_sum := make([]i32, len(out), context.temp_allocator)
	atk_cnt := make([]i32, len(out), context.temp_allocator)
	mid_sum := make([]i32, len(out), context.temp_allocator)
	mid_cnt := make([]i32, len(out), context.temp_allocator)
	def_sum := make([]i32, len(out), context.temp_allocator)
	def_cnt := make([]i32, len(out), context.temp_allocator)
	gk_max  := make([]i32, len(out), context.temp_allocator)

	for i in 0..<db.staff_count(database) {
		st, ok := db.staff_at(database, i)
		if !ok || st.player_data_id < 0 {continue}
		idx, found := selected_ids[st.club_id]
		if !found {continue}
		pl, pl_ok := db.player_at(database, st.player_data_id)
		if !pl_ok || pl.current_ability <= 0 {continue}
		eff := i32(pl.current_ability) + 14
		if pl.gk >= 15 {
			if eff > gk_max[idx] {gk_max[idx] = eff}
		} else if pl.attacker >= 15 {
			atk_sum[idx] += eff
			atk_cnt[idx] += 1
		} else if pl.midfielder >= 15 {
			mid_sum[idx] += eff
			mid_cnt[idx] += 1
		} else {
			def_sum[idx] += eff
			def_cnt[idx] += 1
		}
	}

	for &ec, i in out {
		base := clamp(i32(ec.reputation)/65, 95, 165)
		ec.attack   = atk_cnt[i] > 0 ? clamp(atk_sum[i]/atk_cnt[i] + 15, 90, 185) : base
		ec.midfield = mid_cnt[i] > 0 ? clamp(mid_sum[i]/mid_cnt[i] + 15, 90, 185) : base
		ec.defense  = def_cnt[i] > 0 ? clamp(def_sum[i]/def_cnt[i] + 15, 90, 185) : base
		ec.keeper   = gk_max[i]  > 0 ? clamp(gk_max[i], 90, 185) : base
	}
}

destroy_euro_cup :: proc(ec: ^Euro_Cup_State) {
	delete(ec.clubs)
	delete(ec.ties)
	ec^ = {}
}

init_euro_cup :: proc(
	mw: ^Multi_League_World,
	season_start: date.CM_Date,
	english_team_indices: [4]int,
) -> bool {
	destroy_euro_cup(&mw.euro_cup)
	mw.euro_cup.name = "European Champions Cup"
	mw.euro_cup.current_round = 1
	mw.euro_cup.winner_club_id = -1

	// Schedule 4 knockout rounds across the season (+110, +155, +195, +240 days)
	offsets := [4]i16{110, 155, 195, 240}
	for i in 0..<4 {
		mw.euro_cup.round_dates[i] = date.add_days(season_start, offsets[i])
	}

	prem := &mw.divisions[0]
	used_ids := make(map[i32]bool, 20, context.temp_allocator)
	for tidx in english_team_indices {
		if tidx < 0 || tidx >= len(prem.teams) {return false}
		t := prem.teams[tidx]
		used_ids[t.club_id] = true
		append(&mw.euro_cup.clubs, Euro_Club{
			club_id      = t.club_id,
			name         = t.name,
			reputation   = t.reputation,
			is_english   = true,
			eng_team_idx = tidx,
		})
	}
	for fc in mw.foreign_pool {
		if used_ids[fc.club_id] {continue}
		if len(mw.euro_cup.clubs) >= 16 {break}
		used_ids[fc.club_id] = true
		append(&mw.euro_cup.clubs, fc)
	}
	// If managing in Spain/Italy/Germany/France overlapped with foreign_pool, top up with remaining domestic teams
	for t, tidx in prem.teams {
		if len(mw.euro_cup.clubs) >= 16 {break}
		if used_ids[t.club_id] {continue}
		used_ids[t.club_id] = true
		append(&mw.euro_cup.clubs, Euro_Club{
			club_id      = t.club_id,
			name         = t.name,
			reputation   = t.reputation,
			is_english   = true,
			eng_team_idx = tidx,
		})
	}
	n := len(mw.euro_cup.clubs)
	if n != 16 {return false}

	// Deterministic shuffle for Round of 16 draw
	order := make([]int, n, context.temp_allocator)
	for i in 0..<n {order[i] = i}
	for i := n - 1; i > 0; i -= 1 {
		mw.euro_rng.crt = mw.euro_rng.crt*214013 + 2531011
		j := int((mw.euro_rng.crt >> 16) % u32(i + 1))
		order[i], order[j] = order[j], order[i]
	}

	for i := 0; i+1 < n; i += 2 {
		append(&mw.euro_cup.ties, Euro_Tie{
			round      = 1,
			match_date = mw.euro_cup.round_dates[0],
			home_idx   = order[i],
			away_idx   = order[i+1],
			winner_idx = -1,
		})
	}
	return true
}

@(private)
euro_club_ratings :: proc(mw: ^Multi_League_World, club_idx: int) -> (atk, def: i32) {
	c := mw.euro_cup.clubs[club_idx]
	if c.is_english && c.eng_team_idx >= 0 && c.eng_team_idx < len(mw.divisions[0].teams) {
		xi := select_starting_xi(&mw.divisions[0], c.eng_team_idx)
		atk = max(i32(40), (xi.attack*2 + xi.midfield)/3)
		def = max(i32(40), (xi.defense*2 + xi.keeper)/3)
		return
	}
	atk = max(i32(40), (c.attack*2 + c.midfield)/3)
	def = max(i32(40), (c.defense*2 + c.keeper)/3)
	return
}

@(private)
resolve_euro_tie :: proc(mw: ^Multi_League_World, tie: ^Euro_Tie, table: []i32) -> bool {
	h_atk, h_def := euro_club_ratings(mw, tie.home_idx)
	a_atk, a_def := euro_club_ratings(mw, tie.away_idx)
	// Final is played on neutral ground; earlier rounds have slight home advantage
	if tie.round < 4 {
		h_atk += 10
		h_def += 8
	}

	hg, ag: i16
	for _ in 0..<9 {
		rh, ok1 := r.bounded(&mw.euro_rng, table, 1000, .Bits_53)
		ra, ok2 := r.bounded(&mw.euro_rng, table, 1000, .Bits_53)
		if !ok1 || !ok2 {return false}
		prob_h := clamp(140 + (h_atk - a_def), 45, 285)
		prob_a := clamp(122 + (a_atk - h_def), 40, 265)
		if rh < prob_h {hg += 1}
		if ra < prob_a {ag += 1}
	}

	if hg == ag {
		tie.extra_time = true
		eh, ok1 := r.bounded(&mw.euro_rng, table, 100, .Bits_53)
		ea, ok2 := r.bounded(&mw.euro_rng, table, 100, .Bits_53)
		if !ok1 || !ok2 {return false}
		if eh < 28 {hg += 1}
		if ea < 25 {ag += 1}
	}

	if hg == ag {
		tie.penalties = true
		hp, ap: i16
		for _ in 0..<5 {
			r1, ok1 := r.bounded(&mw.euro_rng, table, 100, .Bits_53)
			r2, ok2 := r.bounded(&mw.euro_rng, table, 100, .Bits_53)
			if !ok1 || !ok2 {return false}
			if r1 < 76 {hp += 1}
			if r2 < 76 {ap += 1}
		}
		for hp == ap {
			r1, ok1 := r.bounded(&mw.euro_rng, table, 100, .Bits_53)
			r2, ok2 := r.bounded(&mw.euro_rng, table, 100, .Bits_53)
			if !ok1 || !ok2 {return false}
			if r1 < 76 {hp += 1}
			if r2 < 76 {ap += 1}
		}
		tie.home_pen = hp
		tie.away_pen = ap
		tie.winner_idx = hp > ap ? tie.home_idx : tie.away_idx
	} else {
		tie.winner_idx = hg > ag ? tie.home_idx : tie.away_idx
	}

	tie.home_goals = hg
	tie.away_goals = ag
	tie.played = true
	return true
}

step_euro_cup_day :: proc(mw: ^Multi_League_World, today: date.CM_Date, table: []i32) -> (ties_played: int, ok: bool) {
	if mw.euro_cup.current_round < 1 || mw.euro_cup.current_round > 4 {return 0, true}
	r_idx := mw.euro_cup.current_round - 1
	if date.compare(today, mw.euro_cup.round_dates[r_idx]) != 0 {return 0, true}

	winners := make([dynamic]int, 0, 8, context.temp_allocator)
	for &tie in mw.euro_cup.ties {
		if tie.round != mw.euro_cup.current_round || tie.played {continue}
		if !resolve_euro_tie(mw, &tie, table) {return ties_played, false}
		append(&winners, tie.winner_idx)
		ties_played += 1
	}

	if mw.euro_cup.current_round == 4 {
		if len(winners) == 1 {
			wc := mw.euro_cup.clubs[winners[0]]
			mw.euro_cup.winner_club_id = wc.club_id
			mw.euro_cup.winner_name = wc.name
			// Prize money bonus if an English club wins the Champions Cup
			if wc.is_english && wc.eng_team_idx >= 0 && wc.eng_team_idx < len(mw.divisions[0].teams) {
				mw.divisions[0].teams[wc.eng_team_idx].balance += 5_000_000
			}
		}
		mw.euro_cup.current_round = 5
	} else {
		next_r := mw.euro_cup.current_round + 1
		next_date := mw.euro_cup.round_dates[next_r-1]
		for i := 0; i+1 < len(winners); i += 2 {
			append(&mw.euro_cup.ties, Euro_Tie{
				round      = next_r,
				match_date = next_date,
				home_idx   = winners[i],
				away_idx   = winners[i+1],
				winner_idx = -1,
			})
		}
		mw.euro_cup.current_round = next_r
	}
	return ties_played, true
}

locate_managed_club :: proc(mw: ^Multi_League_World) {
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	for d in 0..<n_div {mw.divisions[d].protected_team_idx = -1}
	for d in 0..<n_div {
		for t, i in mw.divisions[d].teams {
			if t.club_id == mw.managed_club_id {
				mw.managed_div = d
				mw.managed_team = i
				mw.divisions[d].protected_team_idx = i
				return
			}
		}
	}
	mw.managed_div = 0
	mw.managed_team = 0
	mw.divisions[0].protected_team_idx = 0
}

init_multi_league_world_tiers :: proc(
	database: ^db.Database,
	season_start: date.CM_Date,
	seed: u32,
	managed_club_id: i32,
	num_divisions: int,
) -> (mw: Multi_League_World, ok: bool) {
	comp_ids := [4]i32{
		COMP_PREMIER_DIVISION,
		COMP_FIRST_DIVISION,
		COMP_SECOND_DIVISION,
		COMP_THIRD_DIVISION,
	}
	n_div := clamp(num_divisions, 2, 4)
	mw.active_divisions = n_div

	for d in 0..<n_div {
		w, ok_d := init_league_world(database, comp_ids[d], season_start, seed + u32(d)*10007)
		if !ok_d {
			for k in 0..<d {destroy_world(&mw.divisions[k])}
			return {}, false
		}
		mw.divisions[d] = w
	}

	mw.euro_rng = r.State{crt = seed + 20011, index = 0, bias = 0}
	mw.season_num = 1
	mw.managed_club_id = managed_club_id

	for d in 0..<n_div {
		_ = enable_career_systems(&mw.divisions[d], -1)
	}
	locate_managed_club(&mw)

	// Load 12 top European clubs from Spain/Italy/Germany/France
	load_foreign_euro_clubs(database, &mw.foreign_pool)

	// Initial Champions Cup English qualifiers: top 4 Premier Division clubs by reputation
	prem_order := make([]int, len(mw.divisions[0].teams), context.temp_allocator)
	for i in 0..<len(prem_order) {prem_order[i] = i}
	for i in 0..<len(prem_order) {
		best := i
		for j := i + 1; j < len(prem_order); j += 1 {
			ta := mw.divisions[0].teams[prem_order[j]]
			tb := mw.divisions[0].teams[prem_order[best]]
			if ta.reputation > tb.reputation || (ta.reputation == tb.reputation && ta.club_id < tb.club_id) {
				best = j
			}
		}
		prem_order[i], prem_order[best] = prem_order[best], prem_order[i]
	}
	qual := [4]int{prem_order[0], prem_order[1], prem_order[2], prem_order[3]}
	if !init_euro_cup(&mw, season_start, qual) {
		destroy_multi_league_world(&mw)
		return {}, false
	}
	init_career_depth(&mw)

	return mw, true
}

init_multi_league_world :: proc(
	database: ^db.Database,
	season_start: date.CM_Date,
	seed: u32,
	managed_club_id: i32 = 7023,
) -> (mw: Multi_League_World, ok: bool) {
	return init_multi_league_world_tiers(database, season_start, seed, managed_club_id, 2)
}

// Initialize any 1..4 playable leagues from game/Data/ (e.g. Serie A+B, La Liga+Segunda,
// Polish First Division, Scottish Premier, or any of the 176 playable CM 01/02 leagues).
init_custom_leagues_world :: proc(
	database: ^db.Database,
	comp_ids: []i32,
	season_start: date.CM_Date,
	seed: u32,
	managed_club_id: i32 = -1,
) -> (mw: Multi_League_World, ok: bool) {
	if len(comp_ids) < 1 || len(comp_ids) > MAX_DIVISIONS {return {}, false}
	n_div := len(comp_ids)
	mw.active_divisions = n_div

	for d in 0..<n_div {
		w, ok_d := init_league_world(database, comp_ids[d], season_start, seed + u32(d)*10007)
		if !ok_d {
			for k in 0..<d {destroy_world(&mw.divisions[k])}
			return {}, false
		}
		mw.divisions[d] = w
	}

	mw.euro_rng = r.State{crt = seed + 20011, index = 0, bias = 0}
	mw.season_num = 1
	mw.managed_club_id = managed_club_id >= 0 ? managed_club_id : mw.divisions[0].teams[0].club_id

	for d in 0..<n_div {
		_ = enable_career_systems(&mw.divisions[d], -1)
	}
	locate_managed_club(&mw)
	load_foreign_euro_clubs(database, &mw.foreign_pool)

	prem_order := make([]int, len(mw.divisions[0].teams), context.temp_allocator)
	for i in 0..<len(prem_order) {prem_order[i] = i}
	for i in 0..<len(prem_order) {
		best := i
		for j := i + 1; j < len(prem_order); j += 1 {
			ta := mw.divisions[0].teams[prem_order[j]]
			tb := mw.divisions[0].teams[prem_order[best]]
			if ta.reputation > tb.reputation || (ta.reputation == tb.reputation && ta.club_id < tb.club_id) {
				best = j
			}
		}
		prem_order[i], prem_order[best] = prem_order[best], prem_order[i]
	}
	qual := [4]int{prem_order[0], prem_order[1], prem_order[2], prem_order[3]}
	if !init_euro_cup(&mw, season_start, qual) {
		destroy_multi_league_world(&mw)
		return {}, false
	}
	init_career_depth(&mw)
	return mw, true
}

// Initialize the complete 92-club 4-tier English Football League pyramid
// (Premier Division + First Division + Second Division + Third Division) + Champions Cup.
init_english_pyramid_world :: proc(
	database: ^db.Database,
	season_start: date.CM_Date,
	seed: u32,
	managed_club_id: i32 = 7023,
) -> (mw: Multi_League_World, ok: bool) {
	return init_multi_league_world_tiers(database, season_start, seed, managed_club_id, 4)
}

destroy_multi_league_world :: proc(mw: ^Multi_League_World) {
	destroy_career_depth(mw)
	delete(mw.career_extras.shortlist)
	delete(mw.career_extras.friendlies)
	delete(mw.career_extras.player_meta)
	delete(mw.career_extras.loans_out)
	delete(mw.career_extras.intl_duty)
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	for d in 0..<n_div {
		destroy_world(&mw.divisions[d])
	}
	delete(mw.foreign_pool)
	destroy_euro_cup(&mw.euro_cup)
	delete(mw.history)
	mw^ = {}
}

// Step all active divisions and European Champions Cup forward by 1 calendar day.
step_multi_league_day :: proc(mw: ^Multi_League_World, table: []i32) -> bool {
	today := mw.divisions[0].today
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	for d in 0..<n_div {
		if _, ok := step_day(&mw.divisions[d], table); !ok {return false}
	}
	if _, ok := step_euro_cup_day(mw, today, table); !ok {return false}
	step_career_depth_day(mw, today)
	return true
}

is_multi_league_season_complete :: proc(mw: ^Multi_League_World) -> bool {
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	for d in 0..<n_div {
		if mw.divisions[d].matches_played < len(mw.divisions[d].fixtures) {return false}
	}
	return mw.euro_cup.current_round > 4
}

// Swap bottom 3 of Premier Division with top 3 of First Division, moving full club rosters cleanly.
@(private)
swap_relegated_and_promoted :: proc(
	prem: ^Season_World,
	first: ^Season_World,
	releg_idx: [PROMO_RELEG_COUNT]int,
	promo_idx: [PROMO_RELEG_COUNT]int,
) {
	// Map old team_idx -> swapped team_idx in the other division
	prem_going_down := make(map[int]int, PROMO_RELEG_COUNT, context.temp_allocator)
	first_going_up  := make(map[int]int, PROMO_RELEG_COUNT, context.temp_allocator)

	for k in 0..<PROMO_RELEG_COUNT {
		pi := releg_idx[k]
		fi := promo_idx[k]
		prem_going_down[pi] = fi
		first_going_up[fi]  = pi

		// Swap Team_Info and update team_idx to their new slot
		t_down := prem.teams[pi]
		t_up   := first.teams[fi]
		t_up.team_idx   = pi
		t_down.team_idx = fi
		prem.teams[pi]  = t_up
		first.teams[fi] = t_down

		// Update Table_Row identity fields
		prem.table[pi].club_id  = t_up.club_id
		prem.table[pi].name     = t_up.name
		first.table[fi].club_id = t_down.club_id
		first.table[fi].name    = t_down.name
	}

	// Rebuild players & profiles slices cleanly for both divisions so players follow their clubs
	new_prem_players  := make([dynamic]day.Player_Daily_State, 0, len(prem.players))
	new_prem_profiles := make([dynamic]Player_Profile, 0, len(prem.profiles))
	new_first_players  := make([dynamic]day.Player_Daily_State, 0, len(first.players))
	new_first_profiles := make([dynamic]Player_Profile, 0, len(first.profiles))

	for i in 0..<len(prem.profiles) {
		p  := prem.players[i]
		pr := prem.profiles[i]
		if new_fi, moving := prem_going_down[pr.team_idx]; moving {
			pr.team_idx = new_fi
			append(&new_first_players, p)
			append(&new_first_profiles, pr)
		} else {
			append(&new_prem_players, p)
			append(&new_prem_profiles, pr)
		}
	}

	for i in 0..<len(first.profiles) {
		p  := first.players[i]
		pr := first.profiles[i]
		if new_pi, moving := first_going_up[pr.team_idx]; moving {
			pr.team_idx = new_pi
			append(&new_prem_players, p)
			append(&new_prem_profiles, pr)
		} else {
			append(&new_first_players, p)
			append(&new_first_profiles, pr)
		}
	}

	delete(prem.players)
	delete(prem.profiles)
	delete(first.players)
	delete(first.profiles)
	prem.players   = new_prem_players
	prem.profiles  = new_prem_profiles
	first.players  = new_first_players
	first.profiles = new_first_profiles

	// Refresh active squad counts & wage bills after roster movement
	for &t, tidx in prem.teams {
		t.player_count = count_active_squad(prem, tidx)
		t.weekly_wage_bill = compute_team_wage_bill(prem, tidx)
	}
	for &t, tidx in first.teams {
		t.player_count = count_active_squad(first, tidx)
		t.weekly_wage_bill = compute_team_wage_bill(first, tidx)
	}
	// Clear prior-season transfer logs whose team_idx entries would point to old slots
	clear(&prem.transfers)
	clear(&first.transfers)
}

// End-of-season transition: record honours, apply 3-down/3-up promotion & relegation
// across all active tier boundaries, run off-season development & regens, and draw Champions Cup.
advance_multi_league_season :: proc(
	mw: ^Multi_League_World,
	next_start: date.CM_Date,
	table: []i32,
) -> bool {
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	all_rows: [MAX_DIVISIONS][]Table_Row
	for d in 0..<n_div {
		all_rows[d] = standings(&mw.divisions[d], context.temp_allocator)
		if len(all_rows[d]) < 8 {return false}
	}

	prem := &mw.divisions[0]
	prem_rows := all_rows[0]

	// 1. Record season honours
	hon := Season_Honours{
		season_num            = mw.season_num,
		premier_champion_id   = prem_rows[0].club_id,
		premier_champion      = prem_rows[0].name,
		first_div_champion_id = n_div > 1 ? all_rows[1][0].club_id : prem_rows[0].club_id,
		first_div_champion    = n_div > 1 ? all_rows[1][0].name : "-",
		fa_cup_winner         = prem.cup.winner_team_idx >= 0 ? prem.teams[prem.cup.winner_team_idx].name : "TBD",
		euro_cup_winner_id    = mw.euro_cup.winner_club_id,
		euro_cup_winner       = len(mw.euro_cup.winner_name) > 0 ? mw.euro_cup.winner_name : "TBD",
	}

	releg_idx: [MAX_DIVISIONS-1][PROMO_RELEG_COUNT]int
	promo_idx: [MAX_DIVISIONS-1][PROMO_RELEG_COUNT]int
	for d in 0..<n_div-1 {
		upper := all_rows[d]
		lower := all_rows[d+1]
		for k in 0..<PROMO_RELEG_COUNT {
			r_row := upper[len(upper)-PROMO_RELEG_COUNT+k]
			p_row := lower[k]
			releg_idx[d][k] = r_row.team_idx
			promo_idx[d][k] = p_row.team_idx
			if d == 0 {
				hon.relegated_ids[k]   = r_row.club_id
				hon.relegated_names[k] = r_row.name
				hon.promoted_ids[k]    = p_row.club_id
				hon.promoted_names[k]  = p_row.name
			}
		}
	}
	append(&mw.history, hon)

	qual := [4]int{
		prem_rows[0].team_idx,
		prem_rows[1].team_idx,
		prem_rows[2].team_idx,
		prem_rows[3].team_idx,
	}

	// 1b. Accumulate managed club's completed season record into multi-season Manager Career Stats
	if !mw.board.unemployed && mw.managed_div >= 0 && mw.managed_div < n_div {
		mdiv := &mw.divisions[mw.managed_div]
		if mw.managed_team >= 0 && mw.managed_team < len(mdiv.table) {
			trow := mdiv.table[mw.managed_team]
			mw.board.career_stats.games_played   += int(trow.played)
			mw.board.career_stats.games_won      += int(trow.won)
			mw.board.career_stats.games_drawn    += int(trow.drawn)
			mw.board.career_stats.games_lost     += int(trow.lost)
			mw.board.career_stats.goals_scored   += int(trow.goals_for)
			mw.board.career_stats.goals_conceded += int(trow.goals_against)
			mw.board.career_stats.manager_points += int(trow.won) * 3 + int(trow.drawn)
		}
	}
	mw.board.board_requests_this_season = 0
	mw.board.fa_requests_this_season = 0

	// 2. Apply Promotion & Relegation (3 down / 3 up) across every adjacent tier boundary
	for d in 0..<n_div-1 {
		swap_relegated_and_promoted(&mw.divisions[d], &mw.divisions[d+1], releg_idx[d], promo_idx[d])
	}

	// 3. Follow managed club across divisions
	locate_managed_club(mw)

	// 4. Advance all active divisions (off-season development, retirements, regens, new fixtures, FA Cup)
	for d in 0..<n_div {
		if !start_next_season(&mw.divisions[d], next_start, table) {return false}
	}

	// 5. Draw next season's European Champions Cup
	if !init_euro_cup(mw, next_start, qual) {return false}

	// 6. Update board confidence, trophies & season summary in manager inbox
	step_career_depth_end_of_season(mw, &mw.history[len(mw.history)-1], next_start)

	mw.season_num += 1
	return true
}
