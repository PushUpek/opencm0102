package records

import n "../numeric"
import p "../penalty"

// Raw identity tokens and record fields, not a supplied 005407E0 answer.
// International eligibility uses raw IDs; the conditional USA/date route remains unsupported.
Player_Rating_Input :: struct {
 seed, player_id, coach_id: u32,
 coach_present, owner_present, manager_present: bool,
 mode: u8,
 supplied: i16,
 current, potential, relation9, relation11, relation13: i16,
 age: i8,
 role: u8,
 manager04: i16,
 manager17, manager18: i8,
 player_club, coach_club, player_country, coach_country, player_nation, coach_nation: u32,
 eligibility_present: bool,
 partner_id, staff_limit, coach_secondary: u32,
 player_nation_id, coach_nation_id, coach_secondary_id, player_country_id: u32,
 nation_ids: [10]u32,
 coach_club_rating: i16,
 precision: n.Precision,
}
Player_Rating_Result :: struct {value:i16,relation_calls,manager_calls:int}

player_rating_relation :: proc(i:Player_Rating_Input)->(i16,bool) {
 if !i.coach_present&&!i.owner_present{return i.relation13,true}
 if i.player_club!=0 {
  if i.player_club==i.coach_club{return i.relation11,true}
  if i.coach_club!=0&&i.player_country==i.coach_country{return i.relation11,true}
 }
 if i.player_nation==i.coach_nation{return i.relation9,true}
 if !i.eligibility_present{return 0,false}
 eligible,valid:=player_rating_eligible(i,i.player_nation,i.player_nation_id);if !valid{return 0,false}
 if eligible{return i.relation9,true}
 if i.player_club!=0 {
  eligible,valid=player_rating_eligible(i,i.player_country,i.player_country_id);if !valid{return 0,false}
  if eligible{return i.relation13/2+i.relation9/2,true}
 }
 if transmute(i32)i.partner_id<transmute(i32)(i.staff_limit-16)&&i.coach_club!=0&&i32(i.relation9)+i32(i.coach_club_rating)>13999{return i.relation13/2+i.relation9/2,true}
 return i.relation13,true
}

// Complete non-USA branches of 0053D980 with param3=1.
player_rating_eligible :: proc(i:Player_Rating_Input,target,id:u32)->(bool,bool) {
 if target==0{return false,true}
 if target==i.coach_nation||target==i.coach_secondary{return true,true}
 if i.coach_nation==0{return false,false}
 target_group,partner_group:=false,false
 for j in 0..<5{
  value:=i.nation_ids[j]
  if value==id{target_group=true}
  if value==i.coach_nation_id||(i.coach_secondary!=0&&value==i.coach_secondary_id){partner_group=true}
 }
 if target_group&&partner_group{return true,true}
 if (id==i.nation_ids[5]||id==i.nation_ids[6])&&(i.coach_nation_id==i.nation_ids[5]||i.coach_nation_id==i.nation_ids[6]){return true,true}
 if id==i.nation_ids[7]&&i.coach_nation_id==i.nation_ids[8]{return true,true}
 if id==i.nation_ids[9]{return false,false}
 return false,true
}

// Complete 006E86D0 arithmetic; relation traversal is bounded as above.
player_rating :: proc(i:Player_Rating_Input)->(out:Player_Rating_Result,ok:bool) {
 pc:=i.precision
 if pc!=.Bits_24&&pc!=.Bits_53&&pc!=.Bits_64{return {},false}
 total:=i.seed+i.player_id
 relation:=i.supplied
 if relation<0 {
  valid:bool;relation,valid=player_rating_relation(i);if !valid{return {},false}
  out.relation_calls=1
 }
 base:=i32(relation)/50
 age_adjust:i8
 if i.mode!=2{age_adjust=i.age-i8(i.role==20 ? 26 : 23)}
 has_manager:=i.coach_present&&i.manager_present
 if i.coach_present{total+=i.coach_id}
 signed_total:=transmute(i32)total
 if has_manager&&i.mode==2&&i16(base)>50 {
  score,valid:=p.working_staff_score(i.manager04,i.manager17,p.Precision(pc));if !valid{return {},false}
  out.manager_calls+=1
  if signed_total%200<i32(i16(base))+(i32(score)-10)*10{out.value=i.current;return out,true}
 }
 // F32 store of (signed total %101) * exact binary64(0.01).
 factor_bits,valid:=n.action_risk_store(n.sb_mul(n.sb_int(signed_total%101),n.sb_f64(0x3F847AE147AE147B),pc));if !valid{return {},false}
 factor,_:=n.sb_f32(factor_bits)
 variation:i8=1
 if has_manager {
  multiplier:=20
  if signed_total%10!=0 {
   field:=i.mode==2 ? i.manager17 : i.manager18
   score,good:=p.working_staff_score(i.manager04,field,p.Precision(pc));if !good{return {},false}
   out.manager_calls+=1;multiplier=int(score)
  }
  value:=n.sb_add(n.sb_mul(factor,n.sb_int(i32(multiplier)),pc),n.sb_f64(0x3FE0000000000000),pc)
  variation=i8(n.sb_ftol(value));if variation>20{variation=20}
 }
 if i.mode!=2&&age_adjust>0{base-=i32(age_adjust)*i32(age_adjust)}
 noise:=i16(signed_total%((21-i32(variation))*2)-21+i32(variation))
 weight:=i32(i8(variation/2+10))
 ability:=i.mode==2 ? i.current : i.potential
 value:=(i32(ability)+i32(noise))*weight+(20-weight)*i32(i16(base))
 out.value=i16(value/20)
 return out,true
}
