package sim_save

import vfs "../../platform/vfs"
import date "../../legacy/date"
import day "../day"
import n "../numeric"
import r "../random"
import season "../season"

// Versioned binary save format for a single division (CMSV v2):
//   Header (24 bytes):
//     +0x00: magic     [4]u8 = "CMSV"
//     +0x04: version   u32   = 2
//     +0x08: flags     u32   = 0
//     +0x0C: body_len  u32
//     +0x10: checksum  u64   = FNV-1a 64-bit over body bytes
//   Body:
//     competition_id, competition_name, dates, rng, precision, counters,
//     teams, table rows, fixtures, players, profiles, injuries, cup.

SAVE_MAGIC   :: [4]u8{'C', 'M', 'S', 'V'}
SAVE_VERSION :: u32(2)
HEADER_SIZE  :: 24

Save_Error :: enum {
	None,
	Invalid_Header,
	Unsupported_Version,
	Truncated,
	Checksum_Mismatch,
	IO_Error,
}

@(private)
fnv1a64 :: proc "contextless" (data: []u8) -> u64 {
	h: u64 = 0xcbf29ce484222325
	for b in data {
		h ~= u64(b)
		h *= 0x100000001b3
	}
	return h
}

@(private)
Writer :: struct {
	buf: [dynamic]u8,
}

@(private)
w_u8 :: proc(w: ^Writer, v: u8) {append(&w.buf, v)}
@(private)
w_i8 :: proc(w: ^Writer, v: i8) {append(&w.buf, u8(v))}
@(private)
w_u16 :: proc(w: ^Writer, v: u16) {
	append(&w.buf, u8(v), u8(v >> 8))
}
@(private)
w_i16 :: proc(w: ^Writer, v: i16) {w_u16(w, u16(v))}
@(private)
w_u32 :: proc(w: ^Writer, v: u32) {
	append(&w.buf, u8(v), u8(v >> 8), u8(v >> 16), u8(v >> 24))
}
@(private)
w_i32 :: proc(w: ^Writer, v: i32) {w_u32(w, u32(v))}
@(private)
w_u64 :: proc(w: ^Writer, v: u64) {
	w_u32(w, u32(v))
	w_u32(w, u32(v >> 32))
}
@(private)
w_bool :: proc(w: ^Writer, v: bool) {w_u8(w, v ? 1 : 0)}
@(private)
w_date :: proc(w: ^Writer, d: date.CM_Date) {
	w_i16(w, d.day)
	w_u16(w, d.year)
	w_i32(w, d.leap)
}
@(private)
w_str :: proc(w: ^Writer, s: string) {
	w_u32(w, u32(len(s)))
	for i in 0..<len(s) {append(&w.buf, s[i])}
}

@(private)
Reader :: struct {
	data: []u8,
	pos:  int,
}

@(private)
r_u8 :: proc(rd: ^Reader) -> (u8, bool) {
	if rd.pos+1 > len(rd.data) {return 0, false}
	v := rd.data[rd.pos]
	rd.pos += 1
	return v, true
}
@(private)
r_i8 :: proc(rd: ^Reader) -> (i8, bool) {
	v, ok := r_u8(rd)
	return i8(v), ok
}
@(private)
r_u16 :: proc(rd: ^Reader) -> (u16, bool) {
	if rd.pos+2 > len(rd.data) {return 0, false}
	b := rd.data[rd.pos:]
	rd.pos += 2
	return u16(b[0]) | u16(b[1])<<8, true
}
@(private)
r_i16 :: proc(rd: ^Reader) -> (i16, bool) {
	v, ok := r_u16(rd)
	return i16(v), ok
}
@(private)
r_u32 :: proc(rd: ^Reader) -> (u32, bool) {
	if rd.pos+4 > len(rd.data) {return 0, false}
	b := rd.data[rd.pos:]
	rd.pos += 4
	return u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24, true
}
@(private)
r_i32 :: proc(rd: ^Reader) -> (i32, bool) {
	v, ok := r_u32(rd)
	return i32(v), ok
}
@(private)
r_u64 :: proc(rd: ^Reader) -> (u64, bool) {
	lo, ok1 := r_u32(rd)
	hi, ok2 := r_u32(rd)
	return u64(lo) | u64(hi)<<32, ok1 && ok2
}
@(private)
r_bool :: proc(rd: ^Reader) -> (bool, bool) {
	v, ok := r_u8(rd)
	return v != 0, ok
}
@(private)
r_date :: proc(rd: ^Reader) -> (date.CM_Date, bool) {
	d, ok1 := r_i16(rd)
	y, ok2 := r_u16(rd)
	l, ok3 := r_i32(rd)
	return date.CM_Date{day = d, year = y, leap = l}, ok1 && ok2 && ok3
}
@(private)
r_str :: proc(rd: ^Reader, allocator := context.allocator) -> (string, bool) {
	n_u32, ok := r_u32(rd)
	if !ok {return "", false}
	n := int(n_u32)
	if n < 0 || rd.pos+n > len(rd.data) {return "", false}
	out := make([]u8, n, allocator)
	copy(out, rd.data[rd.pos : rd.pos+n])
	rd.pos += n
	return string(out), true
}

serialize :: proc(w: ^season.Season_World, allocator := context.allocator) -> []u8 {
	body := Writer{buf = make([dynamic]u8, 0, 65536, context.temp_allocator)}

	w_i32(&body, w.competition_id)
	w_str(&body, w.competition_name)
	w_date(&body, w.season_start)
	w_date(&body, w.today)
	w_u32(&body, w.rng.crt)
	w_i32(&body, i32(w.rng.index))
	w_u32(&body, w.rng.bias)
	w_u8(&body, u8(w.precision))

	w_i32(&body, i32(w.days_simulated))
	w_i32(&body, i32(w.matches_played))
	w_i32(&body, i32(w.total_goals))
	w_i32(&body, i32(w.home_wins))
	w_i32(&body, i32(w.draws))
	w_i32(&body, i32(w.away_wins))
	w_i32(&body, i32(w.match_injuries))
	w_i32(&body, i32(w.training_injuries))
	w_i32(&body, i32(w.yellow_cards))

	// Teams
	w_u32(&body, u32(len(w.teams)))
	for t in w.teams {
		w_i32(&body, i32(t.team_idx))
		w_i32(&body, t.club_id)
		w_str(&body, t.name)
		w_i16(&body, t.reputation)
		w_i32(&body, i32(t.player_start))
		w_i32(&body, i32(t.player_count))
		w_u64(&body, u64(t.balance))
		w_u64(&body, u64(t.transfer_budget))
		w_u64(&body, u64(t.weekly_wage_bill))
	}

	// Table rows
	w_u32(&body, u32(len(w.table)))
	for row in w.table {
		w_i32(&body, i32(row.team_idx))
		w_i32(&body, row.club_id)
		w_str(&body, row.name)
		w_i16(&body, row.played)
		w_i16(&body, row.won)
		w_i16(&body, row.drawn)
		w_i16(&body, row.lost)
		w_i16(&body, row.goals_for)
		w_i16(&body, row.goals_against)
		w_i16(&body, row.points)
		w_i16(&body, row.home_won)
		w_i16(&body, row.away_won)
		w_i16(&body, row.position)
	}

	// Fixtures
	w_u32(&body, u32(len(w.fixtures)))
	for f in w.fixtures {
		w_i32(&body, i32(f.round))
		w_date(&body, f.match_date)
		w_i32(&body, i32(f.home_idx))
		w_i32(&body, i32(f.away_idx))
		w_i16(&body, f.home_goals)
		w_i16(&body, f.away_goals)
		w_bool(&body, f.played)
	}

	// Players
	w_u32(&body, u32(len(w.players)))
	for p in w.players {
		w_i32(&body, p.staff_id)
		w_i32(&body, p.club_id)
		w_i16(&body, p.condition)
		w_i16(&body, p.jadedness)
		w_i8(&body, p.morale)
		w_i8(&body, p.natural_fitness)
		w_i8(&body, p.stamina)
		w_i8(&body, p.injury_proneness)
		w_i32(&body, p.injury_idx)
		w_date(&body, p.last_update)
	}

	// Profiles
	w_u32(&body, u32(len(w.profiles)))
	for pr in w.profiles {
		w_i32(&body, pr.staff_id)
		w_i32(&body, i32(pr.team_idx))
		w_i16(&body, pr.dob.day)
		w_u16(&body, pr.dob.year)
		w_i16(&body, pr.current_ability)
		w_i16(&body, pr.potential)
		w_u8(&body, pr.gk)
		w_u8(&body, pr.defender)
		w_u8(&body, pr.midfielder)
		w_u8(&body, pr.attacker)
		w_i16(&body, pr.appearances)
		w_i16(&body, pr.goals)
		w_i16(&body, pr.yellow_cards)
		w_u64(&body, u64(pr.weekly_wage))
		w_i8(&body, pr.contract_years_left)
		w_bool(&body, pr.retired)
		w_bool(&body, pr.is_regen)
	}

	// Injuries
	w_u32(&body, u32(len(w.injuries)))
	for inj in w.injuries {
		w_i32(&body, inj.staff_id)
		w_date(&body, inj.started)
		w_i16(&body, inj.lower_days)
		w_i16(&body, inj.upper_days)
		w_i16(&body, inj.remaining_lower)
		w_i16(&body, inj.remaining_upper)
		w_bool(&body, inj.active)
	}

	// Career state (v2): flags, transfers, FA Cup, cup winners
	w_bool(&body, w.career_enabled)
	w_i32(&body, i32(w.protected_team_idx))
	w_i32(&body, w.next_regen_staff_id)

	w_u32(&body, u32(len(w.transfers)))
	for tr in w.transfers {
		w_date(&body, tr.transfer_date)
		w_i32(&body, tr.staff_id)
		w_i32(&body, i32(tr.from_team_idx))
		w_i32(&body, i32(tr.to_team_idx))
		w_u64(&body, u64(tr.fee))
	}

	w_str(&body, w.cup.name)
	w_i32(&body, i32(w.cup.current_round))
	for d in w.cup.round_dates {w_date(&body, d)}
	w_u32(&body, u32(len(w.cup.byes_for_r2)))
	for b in w.cup.byes_for_r2 {w_i32(&body, i32(b))}
	w_u32(&body, u32(len(w.cup.ties)))
	for tie in w.cup.ties {
		w_i32(&body, i32(tie.round))
		w_date(&body, tie.match_date)
		w_i32(&body, i32(tie.home_idx))
		w_i32(&body, i32(tie.away_idx))
		w_i16(&body, tie.home_goals)
		w_i16(&body, tie.away_goals)
		w_bool(&body, tie.extra_time)
		w_bool(&body, tie.penalties)
		w_i16(&body, tie.home_pen)
		w_i16(&body, tie.away_pen)
		w_i32(&body, i32(tie.winner_idx))
		w_bool(&body, tie.played)
	}
	w_i32(&body, i32(w.cup.winner_team_idx))

	w_u32(&body, u32(len(w.cup_winners)))
	for cw in w.cup_winners {w_i32(&body, i32(cw))}

	checksum := fnv1a64(body.buf[:])
	out := Writer{buf = make([dynamic]u8, 0, HEADER_SIZE+len(body.buf), allocator)}
	for b in SAVE_MAGIC {w_u8(&out, b)}
	w_u32(&out, SAVE_VERSION)
	w_u32(&out, 0)
	w_u32(&out, u32(len(body.buf)))
	w_u64(&out, checksum)
	append(&out.buf, ..body.buf[:])
	return out.buf[:]
}

deserialize :: proc(
	data: []u8,
	allocator := context.allocator,
) -> (w: season.Season_World, err: Save_Error) {
	if len(data) < HEADER_SIZE {return {}, .Invalid_Header}
	if data[0] != SAVE_MAGIC[0] || data[1] != SAVE_MAGIC[1] || data[2] != SAVE_MAGIC[2] || data[3] != SAVE_MAGIC[3] {
		return {}, .Invalid_Header
	}
	hdr := Reader{data = data[:HEADER_SIZE], pos = 4}
	ver, _ := r_u32(&hdr)
	if ver != SAVE_VERSION {return {}, .Unsupported_Version}
	_, _ = r_u32(&hdr) // flags
	body_len, _ := r_u32(&hdr)
	expected_sum, _ := r_u64(&hdr)
	if HEADER_SIZE+int(body_len) != len(data) {return {}, .Truncated}
	body := data[HEADER_SIZE:]
	if fnv1a64(body) != expected_sum {return {}, .Checksum_Mismatch}

	rd := Reader{data = body, pos = 0}
	w.owned_save_strings = make([dynamic]string, 0, 48, allocator)
	ok: bool
	if w.competition_id, ok = r_i32(&rd); !ok {destroy_loaded_world(&w, allocator); return {}, .Truncated}
	if w.competition_name, ok = r_str_owned(&rd, &w.owned_save_strings, allocator); !ok {destroy_loaded_world(&w, allocator); return {}, .Truncated}
	if w.season_start, ok = r_date(&rd); !ok {return {}, .Truncated}
	if w.today, ok = r_date(&rd); !ok {return {}, .Truncated}
	if w.rng.crt, ok = r_u32(&rd); !ok {return {}, .Truncated}
	idx_i32: i32
	if idx_i32, ok = r_i32(&rd); !ok {return {}, .Truncated}
	w.rng.index = int(idx_i32)
	if w.rng.bias, ok = r_u32(&rd); !ok {return {}, .Truncated}
	prec_u8: u8
	if prec_u8, ok = r_u8(&rd); !ok {return {}, .Truncated}
	w.precision = n.Precision(prec_u8)

	read_int := proc(rd: ^Reader) -> (int, bool) {
		v, ok := r_i32(rd)
		return int(v), ok
	}
	if w.days_simulated, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.matches_played, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.total_goals, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.home_wins, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.draws, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.away_wins, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.match_injuries, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.training_injuries, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.yellow_cards, ok = read_int(&rd); !ok {return {}, .Truncated}

	// Teams
	n_teams: u32
	if n_teams, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.teams = make([dynamic]season.Team_Info, 0, int(n_teams), allocator)
	for _ in 0..<int(n_teams) {
		t: season.Team_Info
		if t.team_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if t.club_id, ok = r_i32(&rd); !ok {return {}, .Truncated}
		if t.name, ok = r_str_owned(&rd, &w.owned_save_strings, allocator); !ok {return {}, .Truncated}
		if t.reputation, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if t.player_start, ok = read_int(&rd); !ok {return {}, .Truncated}
		if t.player_count, ok = read_int(&rd); !ok {return {}, .Truncated}
		b_u64, tb_u64, wb_u64: u64
		if b_u64, ok = r_u64(&rd); !ok {return {}, .Truncated}
		if tb_u64, ok = r_u64(&rd); !ok {return {}, .Truncated}
		if wb_u64, ok = r_u64(&rd); !ok {return {}, .Truncated}
		t.balance = i64(b_u64)
		t.transfer_budget = i64(tb_u64)
		t.weekly_wage_bill = i64(wb_u64)
		append(&w.teams, t)
	}

	// Table
	n_rows: u32
	if n_rows, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.table = make([dynamic]season.Table_Row, 0, int(n_rows), allocator)
	for _ in 0..<int(n_rows) {
		row: season.Table_Row
		if row.team_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if row.club_id, ok = r_i32(&rd); !ok {return {}, .Truncated}
		if row.name, ok = r_str_owned(&rd, &w.owned_save_strings, allocator); !ok {return {}, .Truncated}
		if row.played, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.won, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.drawn, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.lost, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.goals_for, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.goals_against, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.points, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.home_won, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.away_won, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if row.position, ok = r_i16(&rd); !ok {return {}, .Truncated}
		append(&w.table, row)
	}

	// Fixtures
	n_fix: u32
	if n_fix, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.fixtures = make([]season.Fixture, int(n_fix), allocator)
	for i in 0..<int(n_fix) {
		f: season.Fixture
		if f.round, ok = read_int(&rd); !ok {return {}, .Truncated}
		if f.match_date, ok = r_date(&rd); !ok {return {}, .Truncated}
		if f.home_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if f.away_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if f.home_goals, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if f.away_goals, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if f.played, ok = r_bool(&rd); !ok {return {}, .Truncated}
		w.fixtures[i] = f
	}

	// Players
	n_pl: u32
	if n_pl, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.players = make([dynamic]day.Player_Daily_State, 0, int(n_pl), allocator)
	for _ in 0..<int(n_pl) {
		p: day.Player_Daily_State
		if p.staff_id, ok = r_i32(&rd); !ok {return {}, .Truncated}
		if p.club_id, ok = r_i32(&rd); !ok {return {}, .Truncated}
		if p.condition, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if p.jadedness, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if p.morale, ok = r_i8(&rd); !ok {return {}, .Truncated}
		if p.natural_fitness, ok = r_i8(&rd); !ok {return {}, .Truncated}
		if p.stamina, ok = r_i8(&rd); !ok {return {}, .Truncated}
		if p.injury_proneness, ok = r_i8(&rd); !ok {return {}, .Truncated}
		if p.injury_idx, ok = r_i32(&rd); !ok {return {}, .Truncated}
		if p.last_update, ok = r_date(&rd); !ok {return {}, .Truncated}
		append(&w.players, p)
	}

	// Profiles
	n_pr: u32
	if n_pr, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.profiles = make([dynamic]season.Player_Profile, 0, int(n_pr), allocator)
	for _ in 0..<int(n_pr) {
		pr: season.Player_Profile
		if pr.staff_id, ok = r_i32(&rd); !ok {return {}, .Truncated}
		if pr.team_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if pr.dob.day, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if pr.dob.year, ok = r_u16(&rd); !ok {return {}, .Truncated}
		if pr.current_ability, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if pr.potential, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if pr.gk, ok = r_u8(&rd); !ok {return {}, .Truncated}
		if pr.defender, ok = r_u8(&rd); !ok {return {}, .Truncated}
		if pr.midfielder, ok = r_u8(&rd); !ok {return {}, .Truncated}
		if pr.attacker, ok = r_u8(&rd); !ok {return {}, .Truncated}
		if pr.appearances, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if pr.goals, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if pr.yellow_cards, ok = r_i16(&rd); !ok {return {}, .Truncated}
		wg_u64: u64
		if wg_u64, ok = r_u64(&rd); !ok {return {}, .Truncated}
		pr.weekly_wage = i64(wg_u64)
		if pr.contract_years_left, ok = r_i8(&rd); !ok {return {}, .Truncated}
		if pr.retired, ok = r_bool(&rd); !ok {return {}, .Truncated}
		if pr.is_regen, ok = r_bool(&rd); !ok {return {}, .Truncated}
		append(&w.profiles, pr)
	}

	// Injuries
	n_inj: u32
	if n_inj, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.injuries = make([dynamic]day.Injury_Entry, 0, int(n_inj), allocator)
	for _ in 0..<int(n_inj) {
		inj: day.Injury_Entry
		if inj.staff_id, ok = r_i32(&rd); !ok {return {}, .Truncated}
		if inj.started, ok = r_date(&rd); !ok {return {}, .Truncated}
		if inj.lower_days, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if inj.upper_days, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if inj.remaining_lower, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if inj.remaining_upper, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if inj.active, ok = r_bool(&rd); !ok {return {}, .Truncated}
		append(&w.injuries, inj)
	}

	// Career state (v2)
	if w.career_enabled, ok = r_bool(&rd); !ok {return {}, .Truncated}
	if w.protected_team_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
	if w.next_regen_staff_id, ok = r_i32(&rd); !ok {return {}, .Truncated}

	n_tr: u32
	if n_tr, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.transfers = make([dynamic]season.Transfer_Record, 0, int(n_tr), allocator)
	for _ in 0..<int(n_tr) {
		tr: season.Transfer_Record
		if tr.transfer_date, ok = r_date(&rd); !ok {return {}, .Truncated}
		if tr.staff_id, ok = r_i32(&rd); !ok {return {}, .Truncated}
		if tr.from_team_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if tr.to_team_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		fee_u64: u64
		if fee_u64, ok = r_u64(&rd); !ok {return {}, .Truncated}
		tr.fee = i64(fee_u64)
		append(&w.transfers, tr)
	}

	if w.cup.name, ok = r_str_owned(&rd, &w.owned_save_strings, allocator); !ok {return {}, .Truncated}
	if w.cup.current_round, ok = read_int(&rd); !ok {return {}, .Truncated}
	for i in 0..<5 {
		if w.cup.round_dates[i], ok = r_date(&rd); !ok {return {}, .Truncated}
	}
	n_byes: u32
	if n_byes, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.cup.byes_for_r2 = make([dynamic]int, 0, int(n_byes), allocator)
	for _ in 0..<int(n_byes) {
		v: int
		if v, ok = read_int(&rd); !ok {return {}, .Truncated}
		append(&w.cup.byes_for_r2, v)
	}
	n_ties: u32
	if n_ties, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.cup.ties = make([dynamic]season.Cup_Tie, 0, int(n_ties), allocator)
	for _ in 0..<int(n_ties) {
		tie: season.Cup_Tie
		if tie.round, ok = read_int(&rd); !ok {return {}, .Truncated}
		if tie.match_date, ok = r_date(&rd); !ok {return {}, .Truncated}
		if tie.home_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if tie.away_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if tie.home_goals, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if tie.away_goals, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if tie.extra_time, ok = r_bool(&rd); !ok {return {}, .Truncated}
		if tie.penalties, ok = r_bool(&rd); !ok {return {}, .Truncated}
		if tie.home_pen, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if tie.away_pen, ok = r_i16(&rd); !ok {return {}, .Truncated}
		if tie.winner_idx, ok = read_int(&rd); !ok {return {}, .Truncated}
		if tie.played, ok = r_bool(&rd); !ok {return {}, .Truncated}
		append(&w.cup.ties, tie)
	}
	if w.cup.winner_team_idx, ok = read_int(&rd); !ok {return {}, .Truncated}

	n_cw: u32
	if n_cw, ok = r_u32(&rd); !ok {return {}, .Truncated}
	w.cup_winners = make([dynamic]int, 0, int(n_cw), allocator)
	for _ in 0..<int(n_cw) {
		v: int
		if v, ok = read_int(&rd); !ok {return {}, .Truncated}
		append(&w.cup_winners, v)
	}

	if rd.pos != len(rd.data) {return {}, .Truncated}
	return w, .None
}

// Free strings owned by a deserialized Season_World plus the world arrays.
destroy_loaded_world :: proc(w: ^season.Season_World, allocator := context.allocator) {
	for s in w.owned_save_strings {delete(s, allocator)}
	delete(w.owned_save_strings)
	season.destroy_world(w)
}

save_to_file :: proc(path: string, w: ^season.Season_World) -> Save_Error {
	bytes := serialize(w)
	defer delete(bytes)
	if !vfs.write_entire_file(path, bytes) {return .IO_Error}
	return .None
}

load_from_file :: proc(path: string, allocator := context.allocator) -> (season.Season_World, Save_Error) {
	data, ok := vfs.read_entire_file(path, context.temp_allocator)
	if !ok {return {}, .IO_Error}
	return deserialize(data, allocator)
}
