package sim_save

import vfs "../../platform/vfs"
import date "../../legacy/date"
import season "../season"

// CMSV v3: Full Multi_League_World binary save format (both divisions,
// European Champions Cup, foreign club pool, multi-season honours & promo/releg
// history, and managed club tracking) protected by FNV-1a 64-bit checksum.

MULTI_SAVE_VERSION :: u32(3)

@(private)
w_euro_club :: proc(w: ^Writer, c: season.Euro_Club) {
	w_i32(w, c.club_id)
	w_str(w, c.name)
	w_i16(w, c.reputation)
	w_i32(w, c.attack)
	w_i32(w, c.midfield)
	w_i32(w, c.defense)
	w_i32(w, c.keeper)
	w_bool(w, c.is_english)
	w_i32(w, i32(c.eng_team_idx))
}

@(private)
r_str_owned :: proc(rd: ^Reader, owned: ^[dynamic]string, allocator := context.allocator) -> (string, bool) {
	s, ok := r_str(rd, allocator)
	if !ok {return "", false}
	append(owned, s)
	return s, true
}

@(private)
r_euro_club :: proc(rd: ^Reader, owned: ^[dynamic]string, allocator := context.allocator) -> (c: season.Euro_Club, ok: bool) {
	if c.club_id, ok = r_i32(rd); !ok {return {}, false}
	if c.name, ok = r_str_owned(rd, owned, allocator); !ok {return {}, false}
	if c.reputation, ok = r_i16(rd); !ok {return {}, false}
	if c.attack, ok = r_i32(rd); !ok {return {}, false}
	if c.midfield, ok = r_i32(rd); !ok {return {}, false}
	if c.defense, ok = r_i32(rd); !ok {return {}, false}
	if c.keeper, ok = r_i32(rd); !ok {return {}, false}
	if c.is_english, ok = r_bool(rd); !ok {return {}, false}
	idx: i32
	if idx, ok = r_i32(rd); !ok {return {}, false}
	c.eng_team_idx = int(idx)
	return c, true
}

serialize_multi_league :: proc(mw: ^season.Multi_League_World, allocator := context.allocator) -> []u8 {
	body := Writer{buf = make([dynamic]u8, 0, 160_000, context.temp_allocator)}

	w_i32(&body, i32(mw.season_num))
	w_i32(&body, mw.managed_club_id)
	w_i32(&body, i32(mw.managed_div))
	w_i32(&body, i32(mw.managed_team))

	// Embed all active divisions using CMSV v2 serializer
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	w_i32(&body, i32(n_div))
	for d in 0..<n_div {
		div_bytes := serialize(&mw.divisions[d], context.temp_allocator)
		w_u32(&body, u32(len(div_bytes)))
		append(&body.buf, ..div_bytes)
	}

	// European RNG
	w_u32(&body, mw.euro_rng.crt)
	w_i32(&body, i32(mw.euro_rng.index))
	w_u32(&body, mw.euro_rng.bias)

	// Foreign European club pool
	w_u32(&body, u32(len(mw.foreign_pool)))
	for fc in mw.foreign_pool {w_euro_club(&body, fc)}

	// European Champions Cup state
	ec := &mw.euro_cup
	w_str(&body, ec.name)
	w_i32(&body, i32(ec.current_round))
	for d in ec.round_dates {w_date(&body, d)}
	w_u32(&body, u32(len(ec.clubs)))
	for c in ec.clubs {w_euro_club(&body, c)}
	w_u32(&body, u32(len(ec.ties)))
	for t in ec.ties {
		w_i32(&body, i32(t.round))
		w_date(&body, t.match_date)
		w_i32(&body, i32(t.home_idx))
		w_i32(&body, i32(t.away_idx))
		w_i16(&body, t.home_goals)
		w_i16(&body, t.away_goals)
		w_bool(&body, t.extra_time)
		w_bool(&body, t.penalties)
		w_i16(&body, t.home_pen)
		w_i16(&body, t.away_pen)
		w_i32(&body, i32(t.winner_idx))
		w_bool(&body, t.played)
	}
	w_i32(&body, ec.winner_club_id)
	w_str(&body, ec.winner_name)

	// Multi-season honours & promotion/relegation history
	w_u32(&body, u32(len(mw.history)))
	for h in mw.history {
		w_i32(&body, i32(h.season_num))
		w_i32(&body, h.premier_champion_id)
		w_str(&body, h.premier_champion)
		w_i32(&body, h.first_div_champion_id)
		w_str(&body, h.first_div_champion)
		w_str(&body, h.fa_cup_winner)
		w_i32(&body, h.euro_cup_winner_id)
		w_str(&body, h.euro_cup_winner)
		for k in 0..<season.PROMO_RELEG_COUNT {
			w_i32(&body, h.relegated_ids[k])
			w_str(&body, h.relegated_names[k])
		}
		for k in 0..<season.PROMO_RELEG_COUNT {
			w_i32(&body, h.promoted_ids[k])
			w_str(&body, h.promoted_names[k])
		}
	}

	// Board state & manager inbox
	w_i32(&body, mw.board.confidence)
	w_u8(&body, u8(mw.board.expectation))
	w_i32(&body, i32(mw.board.warnings))
	w_i32(&body, i32(mw.board.seasons_managed))
	w_i32(&body, i32(mw.board.trophies_won))
	w_i32(&body, mw.board.job_offer_club_id)
	w_i32(&body, i32(mw.board.job_offer_div))
	w_i32(&body, i32(mw.board.job_offer_team))
	w_str(&body, mw.board.job_offer_club_name)

	w_u32(&body, u32(len(mw.inbox)))
	for item in mw.inbox {
		w_date(&body, item.item_date)
		w_u8(&body, u8(item.kind))
		w_bool(&body, item.read)
		w_str(&body, item.title)
		w_str(&body, item.body)
	}

	// Extended Manager Career Depth block (backwards-compatible tail in CMSV v3)
	w_bool(&body, mw.board.control_reserves)
	w_bool(&body, mw.board.unemployed)
	w_bool(&body, mw.board.retired)
	w_i32(&body, i32(mw.board.board_requests_this_season))
	w_i32(&body, i32(mw.board.fa_requests_this_season))
	w_str(&body, mw.board.manager_nickname)
	cs := mw.board.career_stats
	w_i32(&body, i32(cs.leagues_won))
	w_i32(&body, i32(cs.cups_won))
	w_i32(&body, i32(cs.awards_won))
	w_i32(&body, i32(cs.manager_points))
	w_i32(&body, i32(cs.games_played))
	w_i32(&body, i32(cs.games_won))
	w_i32(&body, i32(cs.games_drawn))
	w_i32(&body, i32(cs.games_lost))
	w_i32(&body, i32(cs.goals_scored))
	w_i32(&body, i32(cs.goals_conceded))
	w_i32(&body, i32(cs.players_bought))
	w_i32(&body, i32(cs.players_sold))
	w_u32(&body, u32(len(mw.board.achievements)))
	for ach in mw.board.achievements {
		w_date(&body, ach.ach_date)
		w_u8(&body, u8(ach.kind))
		w_str(&body, ach.club_name)
		w_str(&body, ach.text)
	}
	w_u32(&body, u32(len(mw.board.notes)))
	for nt in mw.board.notes {
		w_date(&body, nt.note_date)
		w_str(&body, nt.text)
	}
	w_i32(&body, mw.board.intl_nation_id)
	w_str(&body, mw.board.intl_nation_name)
	w_i32(&body, i32(mw.board.reserves.played))
	w_i32(&body, i32(mw.board.reserves.won))
	w_i32(&body, i32(mw.board.reserves.drawn))
	w_i32(&body, i32(mw.board.reserves.lost))
	w_i32(&body, i32(mw.board.reserves.goals_for))
	w_i32(&body, i32(mw.board.reserves.goals_against))
	w_i32(&body, i32(mw.board.reserves.points))
	w_i32(&body, i32(mw.board.stadium_capacity_bonus))

	// Extended Career Extras & Reserves block ("CEX4", backwards-compatible tail in CMSV v3)
	w_u32(&body, 0x34584543) // "CEX4"
	for d in 0..<n_div {
		profs := mw.divisions[d].profiles
		w_u32(&body, u32(len(profs)))
		for pr in profs {
			w_bool(&body, pr.in_reserves)
		}
	}
	ex := &mw.career_extras
	w_bool(&body, ex.has_extras)
	if ex.has_extras {
		w_str(&body, season.fstr64(&ex.mgr_first))
		w_str(&body, season.fstr64(&ex.mgr_second))
		w_i32(&body, i32(ex.mgr_nat_idx))
		w_u8(&body, u8(ex.user_tactic.formation))
		w_u8(&body, u8(ex.user_tactic.mentality))
		w_u8(&body, u8(ex.user_tactic.tackling))
		w_i32(&body, i32(ex.selected_pct_idx))
		w_i32(&body, i32(ex.tactic_passing))
		w_bool(&body, ex.tactic_pressing)
		w_bool(&body, ex.tactic_offside)
		w_bool(&body, ex.tactic_counter)
		w_i32(&body, i32(ex.captain_slot))
		w_i32(&body, i32(ex.training_sched))
		w_i32(&body, i32(ex.training_intensity))
		w_u8(&body, u8(ex.day_phase))
		w_i32(&body, i32(ex.last_autosave_month))
		w_bool(&body, ex.custom_xi_ready)
		w_i32(&body, i32(ex.custom_xi_starter_n))
		for s in 0..<11 {w_i32(&body, i32(ex.custom_xi_starters[s]))}
		w_i32(&body, i32(ex.custom_xi_bench_n))
		for b in 0..<9 {w_i32(&body, i32(ex.custom_xi_bench[b]))}
		w_u32(&body, u32(len(ex.shortlist)))
		for sid in ex.shortlist {w_i32(&body, sid)}
		w_u32(&body, u32(len(ex.friendlies)))
		for &fr in ex.friendlies {
			w_date(&body, fr.match_date)
			w_str(&body, season.fstr64(&fr.opponent))
			w_str(&body, season.fstr64(&fr.nation_tag))
			w_bool(&body, fr.is_home)
			w_bool(&body, fr.played)
			w_i16(&body, fr.home_goals)
			w_i16(&body, fr.away_goals)
		}
	}

	// Extended Career Extras v5 ("CEX5", backwards-compatible tail in CMSV v3):
	// player custom metadata, detailed tactics, multi-nation division flags, exact loans & intl duty.
	if ex.has_cex5 {
		w_u32(&body, 0x35584543) // "CEX5"
		// 1. Player custom metadata
		w_u32(&body, u32(len(ex.player_meta)))
		for &pm in ex.player_meta {
			w_i32(&body, pm.staff_id)
			w_str(&body, season.fstr64(&pm.nickname))
			w_u64(&body, u64(pm.asking_price))
			w_i32(&body, pm.squad_status)
			w_bool(&body, pm.transfer_listed)
			w_bool(&body, pm.loan_listed)
			w_bool(&body, pm.listed_by_req)
		}
		// 2. Detailed tactical instructions
		w_bool(&body, ex.tactic_men_behind)
		for ri in 0..<5 {w_i32(&body, i32(ex.tactic_roles[ri]))}
		for s in 0..<11 {
			for k in 0..<14 {w_u8(&body, ex.tactic_player_inst[s][k])}
		}
		// 3. Multi-nation division metadata
		w_u32(&body, u32(n_div))
		for d in 0..<n_div {
			w_bool(&body, ex.bg_div_flags[d])
			w_i32(&body, i32(ex.div_nation_idx[d]))
			w_i32(&body, i32(ex.div_tier_idx[d]))
		}
		// 4. Exact loans_out & international duty state
		w_i32(&body, i32(ex.intl_window_key))
		w_u32(&body, u32(len(ex.loans_out)))
		for &ln in ex.loans_out {
			w_i32(&body, ln.staff_id)
			w_str(&body, season.fstr64(&ln.to_club))
			w_date(&body, ln.end_date)
			w_bool(&body, ln.active)
		}
		w_u32(&body, u32(len(ex.intl_duty)))
		for &id in ex.intl_duty {
			w_i32(&body, id.staff_id)
			w_str(&body, season.fstr64(&id.nation_name))
			w_str(&body, season.fstr64(&id.event_name))
			w_date(&body, id.return_date)
			w_bool(&body, id.active)
		}
	}

	// Database & Start Year metadata block ("CDB6", backwards-compatible tail in CMSV v3)
	if mw.start_year > 0 || mw.db_fingerprint != 0 || mw.db_id.len > 0 {
		w_u32(&body, 0x36424443) // "CDB6"
		w_u16(&body, season.world_start_year(mw))
		w_u64(&body, mw.db_fingerprint)
		w_str(&body, season.world_db_id(mw))
	}

	checksum := fnv1a64(body.buf[:])
	out := Writer{buf = make([dynamic]u8, 0, HEADER_SIZE+len(body.buf), allocator)}
	for b in SAVE_MAGIC {w_u8(&out, b)}
	w_u32(&out, MULTI_SAVE_VERSION)
	w_u32(&out, 0)
	w_u32(&out, u32(len(body.buf)))
	w_u64(&out, checksum)
	append(&out.buf, ..body.buf[:])
	return out.buf[:]
}

deserialize_multi_league :: proc(
	data: []u8,
	allocator := context.allocator,
) -> (mw: season.Multi_League_World, err: Save_Error) {
	if len(data) < HEADER_SIZE {return {}, .Invalid_Header}
	if data[0] != SAVE_MAGIC[0] || data[1] != SAVE_MAGIC[1] || data[2] != SAVE_MAGIC[2] || data[3] != SAVE_MAGIC[3] {
		return {}, .Invalid_Header
	}
	hdr := Reader{data = data[:HEADER_SIZE], pos = 4}
	ver, _ := r_u32(&hdr)
	if ver != MULTI_SAVE_VERSION {return {}, .Unsupported_Version}
	_, _ = r_u32(&hdr) // flags
	body_len, _ := r_u32(&hdr)
	expected_sum, _ := r_u64(&hdr)
	if HEADER_SIZE+int(body_len) != len(data) {return {}, .Truncated}
	body := data[HEADER_SIZE:]
	if fnv1a64(body) != expected_sum {return {}, .Checksum_Mismatch}

	rd := Reader{data = body, pos = 0}
	read_int := proc(rd: ^Reader) -> (int, bool) {
		v, ok := r_i32(rd)
		return int(v), ok
	}

	mw.owned_save_strings = make([dynamic]string, 0, 64, allocator)
	ok: bool
	if mw.season_num, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.managed_club_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.managed_div, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.managed_team, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}

	if mw.active_divisions, ok = read_int(&rd); !ok || mw.active_divisions < 1 || mw.active_divisions > season.MAX_DIVISIONS {
		destroy_loaded_multi_league_world(&mw, allocator)
		return {}, .Truncated
	}
	for d in 0..<mw.active_divisions {
		blob_len: u32
		if blob_len, ok = r_u32(&rd); !ok || rd.pos+int(blob_len) > len(rd.data) {
			destroy_loaded_multi_league_world(&mw, allocator)
			return {}, .Truncated
		}
		div_w, div_err := deserialize(rd.data[rd.pos : rd.pos+int(blob_len)], allocator)
		if div_err != .None {
			destroy_loaded_multi_league_world(&mw, allocator)
			return {}, div_err
		}
		mw.divisions[d] = div_w
		rd.pos += int(blob_len)
	}

	if mw.euro_rng.crt, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.euro_rng.index, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.euro_rng.bias, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}

	n_fp: u32
	if n_fp, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	mw.foreign_pool = make([dynamic]season.Euro_Club, 0, int(n_fp), allocator)
	for _ in 0..<int(n_fp) {
		fc: season.Euro_Club
		if fc, ok = r_euro_club(&rd, &mw.owned_save_strings, allocator); !ok {
			destroy_loaded_multi_league_world(&mw, allocator)
			return {}, .Truncated
		}
		append(&mw.foreign_pool, fc)
	}

	ec := &mw.euro_cup
	if ec.name, ok = r_str_owned(&rd, &mw.owned_save_strings, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if ec.current_round, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	for i in 0..<4 {
		if ec.round_dates[i], ok = r_date(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	}
	n_ec: u32
	if n_ec, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	ec.clubs = make([dynamic]season.Euro_Club, 0, int(n_ec), allocator)
	for _ in 0..<int(n_ec) {
		c: season.Euro_Club
		if c, ok = r_euro_club(&rd, &mw.owned_save_strings, allocator); !ok {
			destroy_loaded_multi_league_world(&mw, allocator)
			return {}, .Truncated
		}
		append(&ec.clubs, c)
	}
	n_et: u32
	if n_et, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	ec.ties = make([dynamic]season.Euro_Tie, 0, int(n_et), allocator)
	for _ in 0..<int(n_et) {
		t: season.Euro_Tie
		if t.round, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.match_date, ok = r_date(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.home_idx, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.away_idx, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.home_goals, ok = r_i16(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.away_goals, ok = r_i16(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.extra_time, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.penalties, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.home_pen, ok = r_i16(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.away_pen, ok = r_i16(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.winner_idx, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if t.played, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		append(&ec.ties, t)
	}
	if ec.winner_club_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if ec.winner_name, ok = r_str_owned(&rd, &mw.owned_save_strings, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}

	n_hist: u32
	if n_hist, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	mw.history = make([dynamic]season.Season_Honours, 0, int(n_hist), allocator)
	for _ in 0..<int(n_hist) {
		h: season.Season_Honours
		if h.season_num, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if h.premier_champion_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if h.premier_champion, ok = r_str_owned(&rd, &mw.owned_save_strings, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if h.first_div_champion_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if h.first_div_champion, ok = r_str_owned(&rd, &mw.owned_save_strings, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if h.fa_cup_winner, ok = r_str_owned(&rd, &mw.owned_save_strings, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if h.euro_cup_winner_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if h.euro_cup_winner, ok = r_str_owned(&rd, &mw.owned_save_strings, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		for k in 0..<season.PROMO_RELEG_COUNT {
			if h.relegated_ids[k], ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if h.relegated_names[k], ok = r_str_owned(&rd, &mw.owned_save_strings, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		}
		for k in 0..<season.PROMO_RELEG_COUNT {
			if h.promoted_ids[k], ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if h.promoted_names[k], ok = r_str_owned(&rd, &mw.owned_save_strings, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		}
		append(&mw.history, h)
	}

	// Board state & manager inbox (strings owned directly by destroy_career_depth)
	if mw.board.confidence, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	exp_u8: u8
	if exp_u8, ok = r_u8(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	mw.board.expectation = season.Board_Expectation(exp_u8)
	if mw.board.warnings, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.board.seasons_managed, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.board.trophies_won, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.board.job_offer_club_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.board.job_offer_div, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.board.job_offer_team, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	if mw.board.job_offer_club_name, ok = r_str(&rd, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}

	n_inbox: u32
	if n_inbox, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
	mw.inbox = make([dynamic]season.News_Item, 0, int(n_inbox), allocator)
	for _ in 0..<int(n_inbox) {
		item: season.News_Item
		if item.item_date, ok = r_date(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		k_u8: u8
		if k_u8, ok = r_u8(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		item.kind = season.News_Kind(k_u8)
		if item.read, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if item.title, ok = r_str(&rd, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if item.body, ok = r_str(&rd, allocator); !ok {delete(item.title, allocator); destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		append(&mw.inbox, item)
	}

	// Optional extended Manager Career Depth block (backwards-compatible with older CMSV v3 saves)
	if rd.pos < len(rd.data) {
		if mw.board.control_reserves, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.unemployed, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.retired, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.board_requests_this_season, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.fa_requests_this_season, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.manager_nickname, ok = r_str(&rd, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.leagues_won, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.cups_won, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.awards_won, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.manager_points, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.games_played, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.games_won, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.games_drawn, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.games_lost, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.goals_scored, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.goals_conceded, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.players_bought, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		if mw.board.career_stats.players_sold, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}

		n_ach: u32
		if n_ach, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		mw.board.achievements = make([dynamic]season.Manager_Achievement, 0, int(n_ach), allocator)
		for _ in 0..<int(n_ach) {
			ach: season.Manager_Achievement
			if ach.ach_date, ok = r_date(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			ak: u8
			if ak, ok = r_u8(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			ach.kind = season.Manager_Achievement_Kind(ak)
			if ach.club_name, ok = r_str(&rd, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if ach.text, ok = r_str(&rd, allocator); !ok {delete(ach.club_name, allocator); destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			append(&mw.board.achievements, ach)
		}

		n_notes: u32
		if n_notes, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
		mw.board.notes = make([dynamic]season.Manager_Note, 0, int(n_notes), allocator)
		for _ in 0..<int(n_notes) {
			nt: season.Manager_Note
			if nt.note_date, ok = r_date(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if nt.text, ok = r_str(&rd, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			append(&mw.board.notes, nt)
		}
		if rd.pos < len(rd.data) {
			if mw.board.intl_nation_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if mw.board.intl_nation_name, ok = r_str(&rd, allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if mw.board.reserves.played, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if mw.board.reserves.won, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if mw.board.reserves.drawn, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if mw.board.reserves.lost, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if mw.board.reserves.goals_for, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if mw.board.reserves.goals_against, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if mw.board.reserves.points, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if rd.pos < len(rd.data) {
				if mw.board.stadium_capacity_bonus, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
				if rd.pos < len(rd.data) {
					tag: u32
					if tag, ok = r_u32(&rd); !ok || tag != 0x34584543 {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
					for d in 0..<mw.active_divisions {
						n_res: u32
						if n_res, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						for pi in 0..<int(n_res) {
							in_r: bool
							if in_r, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							if pi < len(mw.divisions[d].profiles) {
								mw.divisions[d].profiles[pi].in_reserves = in_r
							}
						}
					}
					ex := &mw.career_extras
					if ex.has_extras, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
					if ex.has_extras {
						s_first, s_second: string
						if s_first, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if s_second, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						ex.mgr_first = season.set_fstr64(s_first)
						ex.mgr_second = season.set_fstr64(s_second)
						if ex.mgr_nat_idx, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						f_u8, m_u8, t_u8, dp_u8: u8
						if f_u8, ok = r_u8(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if m_u8, ok = r_u8(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if t_u8, ok = r_u8(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						ex.user_tactic = season.Team_Tactic{
							formation = season.Formation_Kind(f_u8),
							mentality = season.Mentality_Kind(m_u8),
							tackling  = season.Tackling_Kind(t_u8),
						}
						if ex.selected_pct_idx, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.tactic_passing, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.tactic_pressing, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.tactic_offside, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.tactic_counter, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.captain_slot, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.training_sched, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.training_intensity, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if dp_u8, ok = r_u8(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						ex.day_phase = season.Day_Phase(dp_u8)
						if ex.last_autosave_month, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.custom_xi_ready, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						if ex.custom_xi_starter_n, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						for s in 0..<11 {
							if ex.custom_xi_starters[s], ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						}
						if ex.custom_xi_bench_n, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						for b in 0..<9 {
							if ex.custom_xi_bench[b], ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						}
						n_sl: u32
						if n_sl, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						ex.shortlist = make([dynamic]i32, 0, int(n_sl), allocator)
						for _ in 0..<int(n_sl) {
							sid: i32
							if sid, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							append(&ex.shortlist, sid)
						}
						n_fr: u32
						if n_fr, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
						ex.friendlies = make([dynamic]season.Saved_Friendly, 0, int(n_fr), allocator)
						for _ in 0..<int(n_fr) {
							fr: season.Saved_Friendly
							if fr.match_date, ok = r_date(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							opp_s, tag_s: string
							if opp_s, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							if tag_s, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							fr.opponent = season.set_fstr64(opp_s)
							fr.nation_tag = season.set_fstr64(tag_s)
							if fr.is_home, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							if fr.played, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							if fr.home_goals, ok = r_i16(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							if fr.away_goals, ok = r_i16(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							append(&ex.friendlies, fr)
						}
					}

					// Optional CEX5 tail block (player_meta, detailed tactics, bg_div_flags, loans & intl duty)
					if rd.pos + 4 <= len(rd.data) {
						tag5: u32
						if tag5, ok = r_u32(&rd); ok && tag5 == 0x35584543 {
							ex.has_cex5 = true
							// 1. Player custom metadata
							n_pm: u32
							if n_pm, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							ex.player_meta = make([dynamic]season.Saved_Player_Meta, 0, int(n_pm), allocator)
							for _ in 0..<int(n_pm) {
								pm: season.Saved_Player_Meta
								if pm.staff_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								nk_s: string
								if nk_s, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								pm.nickname = season.set_fstr64(nk_s)
								ap_u64: u64
								if ap_u64, ok = r_u64(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								pm.asking_price = i64(ap_u64)
								if pm.squad_status, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								if pm.transfer_listed, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								if pm.loan_listed, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								if pm.listed_by_req, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								append(&ex.player_meta, pm)
							}
							// 2. Detailed tactical instructions
							if ex.tactic_men_behind, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							for ri in 0..<5 {
								if ex.tactic_roles[ri], ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							}
							for s in 0..<11 {
								for k in 0..<14 {
									if ex.tactic_player_inst[s][k], ok = r_u8(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								}
							}
							// 3. Multi-nation division metadata
							n_dm: u32
							if n_dm, ok = r_u32(&rd); !ok || int(n_dm) > season.MAX_DIVISIONS {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							for d in 0..<int(n_dm) {
								if ex.bg_div_flags[d], ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								if ex.div_nation_idx[d], ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								if ex.div_tier_idx[d], ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							}
							// 4. Exact loans_out & international duty state
							if ex.intl_window_key, ok = read_int(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							n_ln: u32
							if n_ln, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							ex.loans_out = make([dynamic]season.Saved_Loan_Entry, 0, int(n_ln), allocator)
							for _ in 0..<int(n_ln) {
								ln: season.Saved_Loan_Entry
								if ln.staff_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								tc_s: string
								if tc_s, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								ln.to_club = season.set_fstr64(tc_s)
								if ln.end_date, ok = r_date(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								if ln.active, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								append(&ex.loans_out, ln)
							}
							n_id: u32
							if n_id, ok = r_u32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
							ex.intl_duty = make([dynamic]season.Saved_Intl_Duty_Entry, 0, int(n_id), allocator)
							for _ in 0..<int(n_id) {
								id: season.Saved_Intl_Duty_Entry
								if id.staff_id, ok = r_i32(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								nn_s, ev_s: string
								if nn_s, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								if ev_s, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								id.nation_name = season.set_fstr64(nn_s)
								id.event_name = season.set_fstr64(ev_s)
								if id.return_date, ok = r_date(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								if id.active, ok = r_bool(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
								append(&ex.intl_duty, id)
							}
						}
					}
				}
			}
		} else {
			mw.board.intl_nation_id = -1
		}
	} else {
		mw.board.intl_nation_id = -1
	}

	// Optional Database & Start Year metadata block ("CDB6")
	if rd.pos + 4 <= len(rd.data) {
		peek_tag, _ := r_u32(&rd)
		if peek_tag == 0x36424443 { // "CDB6"
			sy: u16
			fp: u64
			did: string
			if sy, ok = r_u16(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if fp, ok = r_u64(&rd); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			if did, ok = r_str(&rd, context.temp_allocator); !ok {destroy_loaded_multi_league_world(&mw, allocator); return {}, .Truncated}
			season.set_world_db_meta(&mw, sy, did, fp)
		} else {
			rd.pos -= 4
		}
	}

	if rd.pos != len(rd.data) {
		destroy_loaded_multi_league_world(&mw, allocator)
		return {}, .Truncated
	}
	return mw, .None
}

// Safely free all strings and dynamic buffers owned by a CMSV v3 loaded Multi_League_World.
destroy_loaded_multi_league_world :: proc(mw: ^season.Multi_League_World, allocator := context.allocator) {
	season.destroy_career_depth(mw)
	delete(mw.career_extras.shortlist)
	delete(mw.career_extras.friendlies)
	delete(mw.career_extras.player_meta)
	delete(mw.career_extras.loans_out)
	delete(mw.career_extras.intl_duty)
	for s in mw.owned_save_strings {delete(s, allocator)}
	delete(mw.owned_save_strings)
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	for d in 0..<n_div {
		destroy_loaded_world(&mw.divisions[d], allocator)
	}
	delete(mw.foreign_pool)
	season.destroy_euro_cup(&mw.euro_cup)
	delete(mw.history)
	mw^ = {}
}

save_multi_league_to_file :: proc(path: string, mw: ^season.Multi_League_World) -> Save_Error {
	bytes := serialize_multi_league(mw)
	defer delete(bytes)
	if !vfs.write_entire_file(path, bytes) {return .IO_Error}
	return .None
}

load_multi_league_from_file :: proc(path: string, allocator := context.allocator) -> (season.Multi_League_World, Save_Error) {
	data, ok := vfs.read_entire_file(path, context.temp_allocator)
	if !ok {return {}, .IO_Error}
	return deserialize_multi_league(data, allocator)
}
