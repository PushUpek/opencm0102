package sim_season

import vfs "../../platform/vfs"
import "core:strconv"
import "core:strings"
import date "../../legacy/date"
import db "../../legacy/db"
import day "../day"

// Headless loader for original CM 01/02 game/Data/player_setup.cfg
// (184 initial injuries, 56 loans, and misconduct bans). Zero raylib imports.

Loan_Status :: struct {
	to_club:  Fixed_Str_64,
	end_date: date.CM_Date,
	active:   bool,
}

Player_Setup_State :: struct {
	injury_desc:  map[i32]Fixed_Str_64,
	loans_out:    map[i32]Loan_Status,
	intl_retired: map[i32]bool,
}

destroy_player_setup_state :: proc(ps: ^Player_Setup_State) {
	delete(ps.injury_desc)
	delete(ps.loans_out)
	delete(ps.intl_retired)
	ps^ = {}
}

is_player_intl_retired :: proc(ps: ^Player_Setup_State, staff_id: i32) -> bool {
	return ps.intl_retired[staff_id]
}

is_player_on_loan_out :: proc(ps: ^Player_Setup_State, staff_id: i32) -> (Loan_Status, bool) {
	if ls, ok := ps.loans_out[staff_id]; ok && ls.active {
		return ls, true
	}
	return {}, false
}

player_injury_label :: proc(ps: ^Player_Setup_State, staff_id: i32) -> string {
	if lbl, ok := &ps.injury_desc[staff_id]; ok && lbl.len > 0 {
		return fstr64(lbl)
	}
	return "injured"
}

step_player_setup_loans :: proc(ps: ^Player_Setup_State, today: date.CM_Date) {
	for sid, &ls in ps.loans_out {
		if ls.active && date.compare(today, ls.end_date) >= 0 {
			ls.active = false
		}
		_ = sid
	}
}

@(private)
injury_code_info :: proc(code: string) -> (days: i16, label: string) {
	switch code {
	case "GROIN_STRAIN":         return 18, "groin strain"
	case "SPRAINED_ANKLE":       return 24, "sprained ankle"
	case "BROKEN_FOOT":          return 72, "broken foot"
	case "TORN_HAMSTRING":       return 38, "torn hamstring"
	case "PULLED_HAMSTRING":     return 16, "pulled hamstring"
	case "STRAINED_ANKLE_LIG":   return 28, "strained ankle ligaments"
	case "TORN_ANKLE_LIG":       return 64, "torn ankle ligaments"
	case "STRAINED_KNEE_LIG":    return 32, "strained knee ligaments"
	case "TORN_KNEE_LIG":        return 140, "torn knee ligaments"
	case "DAMAGED_CRUCIATE_LIG": return 210, "damaged cruciate ligaments"
	case "DAMAGED_KNEE_CART":    return 90, "damaged knee cartilage"
	case "TORN_CALF_MUSCLE":     return 42, "torn calf muscle"
	case "HIP_INJURY":           return 35, "hip injury"
	case "BROKEN_LEG":           return 180, "broken leg"
	case "BROKEN_CHEEKBONE":     return 28, "broken cheekbone"
	case "FRACTURED_SKULL":      return 120, "fractured skull"
	case "BRUISED_SHIN":         return 10, "bruised shin"
	case "BACK_STRAIN":          return 21, "back strain"
	case "ACHILLES_TENDON":      return 120, "achilles tendon"
	case "BROKEN_ARM":           return 45, "broken arm"
	case "BROKEN_COLLARBONE":    return 56, "broken collarbone"
	case "BROKEN_TOE":           return 24, "broken toe"
	case "BROKEN_WRIST":         return 35, "broken wrist"
	case "CONCUSSION":           return 10, "concussion"
	case "DEAD_LEG":             return 7,  "dead leg"
	case "DISLOCATED_SHOULDER":  return 48, "dislocated shoulder"
	case "GASSED_LEG":           return 12, "gashed leg"
	case "KNEE_TENDONITIS":      return 30, "knee tendonitis"
	case "THIGH_STRAIN":         return 18, "thigh strain"
	case "TWISTED_KNEE":         return 21, "twisted knee"
	case "TWISTED_ANKLE":        return 18, "twisted ankle"
	case "VIRAL_INFECTION":      return 14, "viral infection"
	}
	// Format unknown code: replace '_' with ' ' and lowercase
	b: strings.Builder
	strings.builder_init(&b, context.temp_allocator)
	for i in 0..<len(code) {
		ch := code[i]
		if ch == '_' {
			strings.write_byte(&b, ' ')
		} else if ch >= 'A' && ch <= 'Z' {
			strings.write_byte(&b, ch + 32)
		} else {
			strings.write_byte(&b, ch)
		}
	}
	return 24, strings.to_string(b)
}

@(private)
parse_quoted_fields :: proc(line: string, out_q: []string, out_tail: ^string) -> int {
	n := 0
	i := 0
	for i < len(line) && n < len(out_q) {
		for i < len(line) && line[i] != '"' {i += 1}
		if i >= len(line) {break}
		i += 1
		start := i
		for i < len(line) && line[i] != '"' {i += 1}
		if i >= len(line) {break}
		out_q[n] = line[start:i]
		n += 1
		i += 1
	}
	if i < len(line) {
		out_tail^ = strings.trim_space(line[i:])
	} else {
		out_tail^ = ""
	}
	return n
}

// Apply original CM 01/02 starting injuries and loans from game/Data/player_setup.cfg
// to an initialized Multi_League_World. Safe no-op if cfg file is missing.
apply_player_setup_cfg :: proc(
	mw: ^Multi_League_World,
	database: ^db.Database,
	ps: ^Player_Setup_State,
	cfg_path: string = "game/Data/player_setup.cfg",
	apply_injuries: bool = true,
) -> (inj_cnt, loan_cnt: int) {
	destroy_player_setup_state(ps)
	ps.injury_desc  = make(map[i32]Fixed_Str_64, 256)
	ps.loans_out    = make(map[i32]Loan_Status, 128)
	ps.intl_retired = make(map[i32]bool, 64)

	raw, read_ok := vfs.read_entire_file(cfg_path, context.temp_allocator)
	if !read_ok || len(raw) == 0 {return 0, 0}

	// Build staff_id -> (first_lower, second_lower, common_lower) from database
	Staff_Names :: struct {f, s, c: string}
	snames := make(map[i32]Staff_Names, 4096, context.temp_allocator)
	for i in 0..<db.staff_count(database) {
		st, ok := db.staff_at(database, i)
		if !ok || st.player_data_id < 0 {continue}
		fn, _ := db.first_name(database, st.first_name_id)
		sn, _ := db.second_name(database, st.second_name_id)
		cn, _ := db.common_name(database, st.common_name_id)
		snames[st.id] = Staff_Names{
			f = strings.to_lower(fn, context.temp_allocator),
			s = strings.to_lower(sn, context.temp_allocator),
			c = strings.to_lower(cn, context.temp_allocator),
		}
	}

	// Index active players by (club_name_lower, last_lower) for O(1) lookup
	Player_Ref :: struct {div_i, g: int, staff_id: i32, first_l, second_l, common_l: string}
	by_club := make(map[string][dynamic]Player_Ref, 256, context.temp_allocator)
	n_div := mw.active_divisions > 0 ? mw.active_divisions : 2
	for d in 0..<n_div {
		dw := &mw.divisions[d]
		for pr, g in dw.profiles {
			if pr.retired || pr.team_idx < 0 || pr.team_idx >= len(dw.teams) {continue}
			cname_l := strings.to_lower(dw.teams[pr.team_idx].name, context.temp_allocator)
			sn := snames[pr.staff_id]
			if !(cname_l in by_club) {
				by_club[cname_l] = make([dynamic]Player_Ref, 0, 32, context.temp_allocator)
			}
			list := &by_club[cname_l]
			append(list, Player_Ref{
				div_i = d, g = g, staff_id = pr.staff_id,
				first_l = sn.f, second_l = sn.s, common_l = sn.c,
			})
		}
	}

	find_ref :: proc(by_club: ^map[string][dynamic]Player_Ref, club_q, first_q, common_q, last_q: string) -> (Player_Ref, bool) {
		cl := strings.to_lower(club_q, context.temp_allocator)
		list, ok := by_club[cl]
		if !ok {return {}, false}
		fl := strings.to_lower(first_q, context.temp_allocator)
		ll := strings.to_lower(last_q, context.temp_allocator)
		cml := strings.to_lower(common_q, context.temp_allocator)
		for ref in list {
			if len(cml) > 0 && ref.common_l == cml {return ref, true}
			if ref.second_l == ll && (len(fl) == 0 || ref.first_l == fl) {return ref, true}
		}
		return {}, false
	}

	text := string(raw)
	for line in strings.split_lines_iterator(&text) {
		trimmed := strings.trim_space(line)
		if len(trimmed) == 0 || trimmed[0] == '#' || trimmed[0] != '"' {continue}

		fields: [8]string
		tail: string
		nf := parse_quoted_fields(trimmed, fields[:], &tail)
		if nf < 5 {continue}
		kind := fields[0]

		if kind == "INJURY" && nf >= 6 {
			code := fields[5]
			// Skip future/permanent triggers that are not Day-1 active injuries
			if strings.has_prefix(code, "FUTURE_") {continue}
			ref, ok := find_ref(&by_club, fields[4], fields[1], fields[2], fields[3])
			if !ok {continue}
			dw := &mw.divisions[ref.div_i]
			days, lbl := injury_code_info(code)
			ps.injury_desc[ref.staff_id] = set_fstr64(lbl)
			if !apply_injuries {continue}
			if dw.players[ref.g].injury_idx >= 0 {continue}
			new_idx := i32(len(dw.injuries))
			append(&dw.injuries, day.Injury_Entry{
				staff_id        = ref.staff_id,
				started         = dw.today,
				lower_days      = days,
				upper_days      = days + max(i16(3), days/5),
				remaining_lower = days,
				remaining_upper = days + max(i16(3), days/5),
				active          = true,
			})
			dw.players[ref.g].injury_idx = new_idx
			dw.players[ref.g].condition = min(dw.players[ref.g].condition, i16(4800))
			inj_cnt += 1
		} else if kind == "LOAN" && nf >= 6 {
			ref, ok := find_ref(&by_club, fields[4], fields[1], fields[2], fields[3])
			if !ok {continue}
			to_club := fields[5]
			// Parse tail: d1 m1 y1 d2 m2 y2
			base_y := world_start_year(mw)
			end_d, _ := date.from_ymd(base_y + 1, 5, 31)
			nums := strings.fields(tail, context.temp_allocator)
			if len(nums) >= 6 {
				d2, okd := strconv.parse_int(nums[3])
				m2, okm := strconv.parse_int(nums[4])
				y2, oky := strconv.parse_int(nums[5])
				if okd && okm && oky && y2 >= int(base_y) && y2 <= int(base_y) + 5 && m2 >= 1 && m2 <= 12 && d2 >= 1 && d2 <= 31 {
					if parsed_d, ok_dt := date.from_ymd(u16(y2), m2, d2); ok_dt {
						end_d = parsed_d
					}
				}
			}
			ps.loans_out[ref.staff_id] = Loan_Status{
				to_club  = set_fstr64(to_club),
				end_date = end_d,
				active   = true,
			}
			loan_cnt += 1
		} else if kind == "INT_RETIREMENT" && nf >= 5 {
			ref, ok := find_ref(&by_club, fields[4], fields[1], fields[2], fields[3])
			if ok {
				ps.intl_retired[ref.staff_id] = true
			}
		}
	}

	return inj_cnt, loan_cnt
}
