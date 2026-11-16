package match

import g "../geometry"
import n "../numeric"
import r "../random"

Loop_Off_Ball :: struct {ok: bool, boundary: u32, subject: int, accepted: bool, terminal: bool}

@(private)
loop_scan_reactions :: proc(s: ^Match_State, table: []i32, p: int) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	count := int(i8(a[p+0x101]));if count < 0 || count > 3 {return {subject=p}}
	for j in 0..<count {
		candidate, valid := link_pointer(a,p+0x1AE+j*4,STRIDE);if !valid {return {subject=p}}
		if !candidate_gate(a,candidate,i8(a[p+0x102]),i8(a[p+0x103])) {continue}
		draw, draw_ok := r.bounded(&s.model.random,table,900,s.model.precision);if !draw_ok {return {subject=p}}
		product := i32(i8(a[p+0x107]))*i32(i8(a[p+0x104]))
		if product <= draw+50 {
            if s.loop_checkpoint==OFF_BALL_SELECTED {return {ok=true,boundary=OFF_BALL_SELECTED,subject=candidate}}
            selected:=loop_selected(s,table,candidate);if !selected.ok || selected.boundary!=0 {return selected}
        }
	}
	return {ok=true,subject=p}
}

// Execute the real 007103E0 prefix. A nested selection request stops BEFORE
// its call and before any later state/condition/energy writes in the caller.
loop_off_ball :: proc(s: ^Match_State, table: []i32, p: int) -> Loop_Off_Ball {
	a := s.fixture.arena[:];pc := s.model.precision
	r.Debug_Player = (p-PLAYERS)/STRIDE
	carrier := read_u32(a,0xF582) == FIXTURE_BASE+u32(p)
	role := role_query(a,0,p)
	side := a[p+0x27];if side > 1 {return {subject=p}}
	mode := 0
	if !carrier && role&1 == 0 {
		weight, weight_ok := n.sb_f32(read_u32(a,p+0x4D));if !weight_ok {return {subject=p}}
		first, first_ok := r.bounded(&s.model.random,table,65,pc)
		second, second_ok := r.bounded(&s.model.random,table,10,pc)
		if !first_ok || !second_ok {return {subject=p}}
		value := n.sb_add(n.sb_mul(weight,n.sb_f64(0x3F80000000000000),pc),n.sb_int(second),pc)
		if n.sb_compare(value,n.sb_int(first)) < 0 {mode=1}
	}
	match_side := i8(a[0x8EAE])
	last_same := false
	if read_u32(a,0xF57A) != 0 {
		last, valid := link_pointer(a,0xF57A,STRIDE);if !valid {return {subject=p}}
		last_same = a[last+0x27] == side
	}
	filter := g.commentary_gate_006cb960(side == 0 ? 1 : 0,i8(a[0x8EA7]),i8(a[0x8EA8]))
	gate := match_side == i8(side==0) || (match_side != i8(side) && !last_same && (!filter || i8(a[0x8EA9]) == -1))
	if mode == 0 && !carrier && role&1 == 0 && gate {
		draw, valid := r.bounded(&s.model.random,table,20,pc);if !valid {return {subject=p}}
		if draw == 0 && a[p+0x10D] == 0 {mode=2}
	}
	if mode == 0 && !carrier && role&1 == 0 && a[0x1AB+int(side)] == 5 {
		distance, valid := g.pitch_distance(i8(a[p+0x102]),i8(a[p+0x103]),4,side == 0 ? 11 : 0);if !valid {return {subject=p}}
		draw, draw_ok := r.bounded(&s.model.random,table,12,pc);if !draw_ok {return {subject=p}}
		if distance < f32(draw) {
			draw, draw_ok = r.bounded(&s.model.random,table,10,pc);if !draw_ok {return {subject=p}}
			if i32(i8(a[p+0x10D])) < draw {mode=3}
		}
	}
	if mode == 0 && !carrier && a[p+0x2B] != 0 {mode=4}
	if mode != 0 {
		scan := loop_scan_reactions(s,table,p);if !scan.ok || scan.boundary != 0 {return scan}
		if mode == 2 {put_u16(a,p+0x35,u16(i32(i16(read_u16(a,p+0x35)))-15))}
		put_u16(a,p+0x198,0x67)
		if mode == 2 || mode == 3 {
			if a[p+0x2B] == 0 {a[p+0x2B]=1}
			draw, valid := r.bounded(&s.model.random,table,5,pc);if !valid {return {subject=p}}
			energy, valid_energy := n.sb_f32(read_u32(a,p+0x4D));if !valid_energy {return {subject=p}}
			stored, store_ok := n.action_risk_store(n.sb_add(n.sb_int(draw+5),energy,pc));if !store_ok {return {subject=p}}
			put_u32(a,p+0x4D,stored)
		}
		return {ok=true,subject=p}
	}
	if !carrier {
		boundary := u32(OFF_BALL_SELECTED)
		if match_side != i8(side==0) && (match_side == i8(side) || last_same || (filter && i8(a[0x8EA9]) != -1)) {boundary=OFF_BALL_POSITION}
		if boundary==OFF_BALL_SELECTED && s.loop_checkpoint!=OFF_BALL_SELECTED {return loop_selected(s,table,p)}
        return {ok=true,boundary=boundary,subject=p}
	}
	scan := loop_scan_reactions(s,table,p);if !scan.ok || scan.boundary != 0 {return scan}
	if s.loop_checkpoint==OFF_BALL_DISPATCH {return {ok=true,boundary=OFF_BALL_DISPATCH,subject=p}}
 result:=loop_dispatch(s,table,p,0)
 // Actual00710659 after the carrier dispatcher returns.
 if result.ok&&result.boundary==0{
  a[0x1A7]=0
  // 00710666..007106CF: a carrier who lost the ball can immediately
  // re-enter007103E8. This is still the same scheduled player.
  if read_u32(a,0xFF324)>=113&&read_u32(a,0xF582)!=FIXTURE_BASE+u32(p)&&
     read_u16(a,p+0x198)!=0x6D&&a[p+0x2B]==0&&a[0x8EB2]==0&&a[p+0x107]!=0{
   weight,valid:=n.sb_f32(read_u32(a,p+0x7D));if !valid{return {subject=p}}
   first,first_ok:=r.bounded(&s.model.random,table,n.sb_ftol(weight),pc);if !first_ok{return {subject=p}}
   second,second_ok:=r.bounded(&s.model.random,table,5,pc);if !second_ok{return {subject=p}}
   if first>second{return loop_off_ball(s,table,p)}
  }
 }
 return result
}

// First control branch of 006F09F0. Do not cross the real action-entry call.
loop_direction_prefix :: proc(s: ^Match_State, table: []i32, p: int, x,y: i8, action: i16) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	a[p+0x2B] = u8(i32(i8(a[p+0x2B]))+1)
	if i8(a[p+0x102]) == x && i8(a[p+0x103]) == y && action != 15 && action != 0x100 {
		return loop_scan_reactions(s,table,p)
	}
	if read_u32(a,0xF582) != FIXTURE_BASE+u32(p) {return {ok=true,boundary=0x006CFE10,subject=p}}
	return {ok=true,boundary=0x006F0B11,subject=p}
}
