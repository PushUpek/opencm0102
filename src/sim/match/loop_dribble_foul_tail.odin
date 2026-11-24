package match

import n "../numeric"
import r "../random"

// 0070F61C: foul commentary, team energy and the offender's discipline rolls.
loop_dribble_foul_tail :: proc(s:^Match_State, table:[]i32, p,q:int, extra,flag:u8, factor_bits:u32,penalty:bool=false) -> Loop_Off_Ball {
 a := s.fixture.arena[:]
 pc := s.model.precision
 defending_side := a[q+0x27]
 attacking_side := a[p+0x27]
 if defending_side>1 || attacking_side>1 {return {subject=p}}
 followup := (flag>=3 && flag<=6)||penalty
 if extra!=0 {
  result := loop_commentary_apply(s,table,p,{0x20DD,FIXTURE_BASE,u32(a[p+0x2E]),u32(attacking_side),255,255,0,1})
  if !result.ok || result.boundary!=0 {return result}
  if flag==4 || flag==5 {a[q+0x16]=1}
 } else {
  roll, ok := r.bounded(&s.model.random,table,9,pc)
  if !ok {return {subject=p}}
  followup = followup && roll==0
  if roll==0 {
   result := loop_commentary_apply(s,table,p,{0x20DF,FIXTURE_BASE,255,u32(attacking_side==0),255,255,0,1})
   if !result.ok || result.boundary!=0 {return result}
   more, more_ok := r.bounded(&s.model.random,table,3,pc)
   if !more_ok {return {subject=p}}
   if more==0 {
    result=loop_commentary_apply(s,table,p,{0x20E0,FIXTURE_BASE,255,u32(attacking_side==0),255,255,0,1})
    if !result.ok || result.boundary!=0 {return result}
   }
  }
 }
 if followup {
  roll, ok := r.bounded(&s.model.random,table,2,pc)
  if !ok {return {subject=p}}
  if roll==0 {
   result := loop_commentary_apply(s,table,p,{0x20D9,FIXTURE_BASE,255,u32(attacking_side==0),255,255,0,1})
   if !result.ok || result.boundary!=0 {return result}
  }
 }
 return loop_foul_scale_team(s,table,p,q,factor_bits)
}

// 006BB8D0 and the pending single-player caller share team scaling;
// 00716E10 then performs the offender trials.
loop_foul_scale_team :: proc(s:^Match_State,table:[]i32,p,q:int,factor_bits:u32)->Loop_Off_Ball {
 if !loop_team_scale_reserve(s,q,factor_bits){return {subject=p}}
 a:=s.fixture.arena[:];pc:=s.model.precision
 // The last trial uses the raw energy byte. The others divide by trunc(energy²).
 energy, energy_ok := n.sb_f32(read_u32(a,q+0x1A2))
 if !energy_ok {return {subject=p}}
 squared := n.sb_ftol(n.sb_mul(energy,energy,.Bits_64))
 numerators := [5]i32{8000000,4000000,400000,400000,0}
 for numerator,index in numerators {
  bound := 110-i32(i8(n.sb_ftol(energy)))
  if numerator!=0 {
   if squared==0 {return {subject=p}}
   bound=numerator/squared
  }
  roll, ok := r.bounded(&s.model.random,table,bound,pc)
  if !ok {return {subject=p}}
  if roll<1 {
   branches := [5]u32{0x00716E2C,0x00716EA3,0x00716F46,0x00716F85,0x00716FC7}
   return {ok=true,subject=p,boundary=branches[index]}
  }
 }
 return {ok=true,subject=p}
}

// 006BB8D0 only: no offender trials from00716E10. Shared by goals and fouls.
loop_team_scale_reserve :: proc(s:^Match_State,p:int,factor_bits:u32,uniform:bool=false)->bool {
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=a[p+0x27]
 if side>1{return false}
 factor, factor_ok := n.sb_f32(factor_bits)
 if !factor_ok {return false}
 //006BB920/006BB932 store the adjusted factors as binary32 arguments
 // before00716450 multiplies energy. A binary64 temporary changes bench
 // energy by one binary32 ULP in the new full-match root62.
 active_bits,active_ok := n.action_risk_store(n.sb_mul(n.sb_add(factor,n.sb_int(1),pc),n.sb_f64(0x3FE0000000000000),pc))
 inactive_bits,inactive_ok := n.action_risk_store(n.sb_add(n.sb_mul(factor,n.sb_f64(0x3FC5555555555555),pc),n.sb_f64(0x3FEA8F5C28F5C28F),pc))
 if !active_ok||!inactive_ok{return false}
 active,active_valid:=n.sb_f32(active_bits);inactive,inactive_valid:=n.sb_f32(inactive_bits)
 if !active_valid||!inactive_valid{return false}
 first := int(side)*20
 for j in first..<first+20 {
  at := PLAYERS+j*STRIDE
  staff_token := read_u32(a,at+0x69)
  if staff_token==0 {continue}
  staff, staff_ok := loop_record(a,staff_token,0x5E)
  energy, energy_ok := n.sb_f32(read_u32(a,at+0x1A2))
  if !staff_ok || !energy_ok {return false}
  scale := uniform||at==p?factor:i8(a[at+0x19])<0?inactive:active
  adjusted := n.sb_mul(energy,scale,pc)
  minimum := n.sb_int(2*(25-i32(i8(staff[0x5D]))))
  if n.sb_compare(adjusted,minimum)<=0 {adjusted=minimum}
  if n.sb_compare(adjusted,n.sb_int(100))>0 {adjusted=n.sb_int(100)}
  bits, stored := n.action_risk_store(adjusted)
  if !stored {return false}
  put_u32(a,at+0x1A2,bits)
 }
 return true
}
