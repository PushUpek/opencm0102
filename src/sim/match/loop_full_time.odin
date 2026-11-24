package match

import n "../numeric"
import legacy "../../legacy/match"
import rec "../records"

// Regulation end at 006BDA80..006BDB98. Final match publication follows
// the period helper and remains a separate boundary.
loop_full_time :: proc(s: ^Match_State, table: []i32, period: Period_Result) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	meta := period_meta_ptr(a)
	if meta < 0 || meta + 0x4D >= len(a) {return {}}
	// 006BE120: only the captured non-league route for an ordinary fixture.
 if !loop_full_time_route_supported(s,meta){return {ok=true,boundary=0x006BE120}}
	reserve: [40]u32
	for player in 0..<40 {
		p := PLAYERS + player * STRIDE
		valid: bool
		_, reserve[player], valid = loop_period_player(s, p, player, true)
		if !valid {return {ok = true, boundary = 0x006F5926}}
	}

	if !copy_period_scores(a, 990) {return {}}
	for side in 0..<2 {
		message := loop_full_time_commentary(s, table, meta, side)
		if !message.ok || message.boundary != 0 {return message}
	}
	a[0x8EB2] = u8(period.state)
	a[0x1CA] = 0
	for value, player in reserve {put_u32(a, PLAYERS + player * STRIDE + 0x51, value)}
	source := Match_Random_Source{state = &s.model.random, table = table, precision = s.model.precision}
	if !period_reset(a, period.effects.period_reset, nil, &source) {return {}}
	put_u16(a, 0x8ED4, u16(period.period))
	if !loop_full_time_best_player(s, meta) {return {ok = true, boundary = 0x006D0F80}}
	return loop_full_time_publication(s, table, meta)
}

// 00896290 returns without updating club history when a participant is
// human-controlled. The reached 006D1CC0 record is empty.
@(private)
loop_full_time_publication :: proc(s: ^Match_State, table: []i32, meta: int) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	boundary := Loop_Off_Ball{ok = true, boundary = 0x00896290}
	pub2:=read_u32(a,0xFF324)>=138&&read_u32(a,0xFF368)==0x32425550
	if (read_u32(a,0xFF368)!=0x31425550&&!pub2)||a[meta+0x4B]!=255{return boundary}
	limits := legacy.Source_Limits{
		staff = read_i32(a, 0xFF36C), clubs = read_i32(a, 0xFF370), extra_clubs = read_i32(a, 0xFF374),
	}
	count := int(read_u32(a, 0xFF378))
	if count < 1 || count > 16 {return boundary}
	for side in 0..<2 {
		club, valid := loop_record(a, read_u32(a, meta + 0x1C + 4*side), 0xD3)
		if !valid {return boundary}
		input := legacy.Source_Club{id = read_i32(club, 0)}
		states: [16]legacy.Human_Control_State
		if coach := read_u32(club, 0xCF); coach != 0 {
			record, known := loop_record(a, coach, 4)
			at := 0xFF37C + side*12
			if !known || read_i32(record, 0) != read_i32(a, at) {return boundary}
			input.has_human, input.human_staff_id = true, read_i32(record, 0)
			index := input.human_staff_id - limits.staff + 16
			if index >= 0 {
				if index >= i32(count) {return boundary}
				states[index] = {read_i32(a, at+4), read_i32(a, at+8)}
			}
		}
		controlled, known := legacy.refresh_human_control(input, limits, states[:count])
		if !known {return boundary}
		if controlled {
			league_pub:=read_u32(a,0xFF324)>=139&&read_u32(a,0xFF884)==0x33425550
			if read_u32(a, 0x478E) != read_u32(a, 0xFF394) || (!pub2&&read_u32(a, 0xFF398) != 1) || (a[meta + 0x40] == 0&&!league_pub) {
				return {ok = true, boundary = 0x006D1CC0}
			}
			if pub2{return loop_late_publication(s,table,meta)}
			// 006D1CC0 copies equal fields in the empty record, then visits the roster.
			return {ok = true, boundary = 0x006D26B0}
		}
	}
	return boundary
}

// 006D0F80 selects the staff ID saved as player of the match.
@(private)
loop_full_time_best_player :: proc(s: ^Match_State, meta: int) -> bool {
	a := s.fixture.arena[:]
	slots := 11 + int(a[meta + 0x4D] & 15)
	if slots > 20 {return false}
	best := 0
	best_score, best_rating: i16
	for side in 0..<2 {
		for slot in 0..<slots {
			p := PLAYERS + (side * 20 + slot) * STRIDE
			if i8(a[p + 0x19]) < 0 && a[p + 0x20] == 255 {continue}
			activity := i16(read_u16(a, p + 0x35))
			score := activity + 125 * (2*i16(a[p + 0x0C]) + i16(a[p + 0x10])) +
				50*i16(a[p + 3]) + 35*i16(a[p + 6])
			rating := i16(n.sb_ftol(n.sb_mul(n.sb_int(i32(activity)), n.sb_f64(0x3F50624DD2F1A9FC), s.model.precision)))
			if best == 0 || (score > best_score && rating >= best_rating) {
				best, best_score, best_rating = p, score, rating
			}
		}
	}
	if best != 0 {
		staff, valid := loop_record(a, read_u32(a, best + 0x69), 4)
		if !valid {return false}
		put_u32(a, 0x477A, read_u32(staff, 0))
	}
	return true
}

@(private)
loop_full_time_commentary :: proc(s: ^Match_State, table: []i32, meta, side: int) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	code: u32
	if a[0x8EBB] != 0 {
		// The fixture above has no handicap, so 006CE310 returns the raw score.
		if a[meta + 0x4B] != 255 {return {ok = true, boundary = 0x006BE27A}}
		own, other := i8(a[0xF5BD + 0x36 * side]), i8(a[0xF5BD + 0x36 * (1-side)])
		if own > other {
			code = 0x2120
		} else {
			total, count: i32
			for slot in 0..<20 {
				p := PLAYERS + (side * 20 + slot) * STRIDE
				if slot > 10 && a[p + 0x1F] == 255 {continue}
				total += i32(i8(a[p + 0x1B]))
				count += 1
			}
			pc := s.model.precision
			mean, _ := n.sb_div(n.sb_int(total), n.sb_int(count), pc)
			raw, valid := n.action_risk_store(mean)
			if !valid {return {}}
			mean = n.action_target_reload(raw)
			threshold := n.sb_f64(side == 0 ? 0x401C000000000000 : 0x401AAE147AE147AE)
			if n.sb_compare(mean, threshold) < 0 {
				club, known := loop_record(a, read_u32(a, meta + 0x1C + 4 * side), 0x82)
				rival, rival_known := loop_record(a, read_u32(a, meta + 0x1C + 4 * (1-side)), 0x82)
				if !known || !rival_known {return {}}
				own_strength := n.sb_int(i32(i16(read_u16(club, 0x80))))
				if side == 1 {own_strength = n.sb_mul(own_strength, n.sb_f64(0x3FE999999999999A), pc)}
				factor := n.sb_sub(n.sb_mul(mean, n.sb_f64(0x3FE0000000000000), pc), n.sb_int(2), pc)
				other_strength := n.sb_mul(factor, n.sb_int(i32(i16(read_u16(rival, 0x80)))), pc)
				if n.sb_compare(other_strength, own_strength) < 0 {
					if side == 0 {
						return loop_commentary_apply(s, table, 0, {0x2121, FIXTURE_BASE, 255, 0, 255, 255, 0, 1})
					}
					code = 0x2121
				}
			}
		}
	}
	if code != 0 {
		result := loop_commentary_apply(s, table, 0, {code, FIXTURE_BASE, 255, u32(side), 255, 255, 0, 1})
		if !result.ok || result.boundary != 0 {return result}
	}
	if side == 1 && a[0x1A8] == 0 {
		return loop_commentary_apply(s, table, 0, {0x2001, FIXTURE_BASE, 255, 0, 255, 255, 0, 1})
	}
	return {ok = true}
}

// League routes require the complete same-held-entry terminal graph.
loop_full_time_route_supported :: proc(s:^Match_State,meta:int)->bool{
 a:=s.fixture.arena[:]
 if read_u32(a,0xFF324)<139||read_u32(a,0xFF8C0)!=0x31454C54{return loop_full_time_non_league(s,meta)}
 if meta<0||meta+80>len(a)||read_u16(a,meta+0x30)!=0||read_i32(a,meta)!=read_i32(a,0xFF8D8){return false}
 comp,comp_ok:=loop_record(a,read_u32(a,0xFF8C4),107);if !comp_ok{return false}
 input:=rec.Full_Time_League_Gate_Input{fixture_id=read_i32(a,meta),fixture42=a[meta+0x42]}
 copy(input.competition[:],comp)
 for j in 0..<3{input.special_ids[j]=read_i32(a,0xFF850+4*j)}
 if token:=read_u32(a,0xFF8C8);token!=0{
  league,known:=loop_record(a,token,218);if !known{return false}
  input.league_present=true;copy(input.league[:],league)
 }
 if token:=read_u32(a,0xFF8CC);token!=0{
  club,known:=loop_record(a,token,107);if !known{return false}
  input.first_club_present=true;copy(input.first_club[:],club)
 }
 count:=int(read_u32(a,0xFF8D4));if count>512{return false}
 if token:=read_u32(a,0xFF8D0);token!=0{
  members,known:=loop_record(a,token,count*59);if !known{return false};input.members=members
 }
 for side in 0..<2{
  input.club=read_u32(a,meta+0x1C+4*side)
  result:=rec.full_time_league_gate(input)
  if !result.known{
   if read_u32(a,0xFF324)<141{return false}
   fixture:[80]u8;copy(fixture[:],a[meta:meta+80])
   if !rec.league_first_round_nonqualifying(input.league,input.members,fixture)&&
      !(read_u32(a,0xFF324)>=157&&rec.league_early_round_nonqualifying(input.league,input.members,fixture)){return false}
  }else if result.qualifies{return false}
 }
 return true
}

//004B0700 is false independently of the uncaptured AE23D0 row when the
//three special IDs do not match and the held ADADFC league is not kind2.
//This is a computation from raw116 inputs, not a stored eligibility answer.
loop_full_time_non_league :: proc(s:^Match_State,meta:int)->bool{
 a:=s.fixture.arena[:]
 if meta<0||meta+0x4D>=len(a)||read_u16(a,meta+0x30)!=0{return false}
 if read_u32(a,0xFF350)==0x31524550{
  if read_u32(a,0xFF354)!=read_u32(a,meta)||read_u32(a,0xFF364)!=0{return false}
  for at:=0xFF358;at<0xFF364;at+=4{if read_u32(a,at)==read_u32(a,meta){return false}}
  return true
 }
 if read_u32(a,0xFF324)<138||read_u32(a,0xFF828)!=0x3145474C||read_u32(a,0xFF83C)!=read_u32(a,meta){return false}
 for at:=0xFF850;at<0xFF85C;at+=4{if read_u32(a,at)==read_u32(a,meta){return false}}
 league,known:=loop_record(a,read_u32(a,0xFF85C),181);if !known{return false}
 return league[0x43]!=2||read_u16(league,0x3E)==0||read_u32(league,0xB1)==0
}
