package geometry
import rec "../records"
import n "../numeric"

// Complete006E2F20 domestic policies reached in the preserved G2 matches.
// Explicit coach/owner, minimum threshold, human-list and other policy arms
// are excluded by this entry point, rather than supplying their helper results.
Coach_Domestic_Score_Input :: struct {
 staff_present,info_present,live_present:bool,
 staff:[110]u8,
 attributes:[70]u8,
 live:[446]u8,
 staff_token,club_token:u32,
 club,player_club:[581]u8,
 team:[208]u8,
 coach:[110]u8,manager:[34]u8,
 coach_token:u32,
 coach_present,manager_present:bool,
 season_flags_known:bool,season_flags:[8]u8,
 season_table_known:bool,season_table:[]u8,
 nationality_primary_known:bool,nationality_primary7f:u8,
 nationality_ids_known:bool,nationality_primary_id,special_nationality_id:u32,
 nationality_secondary_present:bool,nationality_secondary7f:u8,
 nation76_known:bool,nation76:u8,
 team_present,club_present,player_club_present:bool,
 nation_present:bool,nation11c:u8,
 seed:u32,staff_limit:i32,
 policy:u32,role,other_role:u16,
 options:u64,slot_options:u8,team_options:u32,
 clock,period:i16,
 database_present:bool,database_row:[79]u8,link_index:i32,link:[80]u8,
 history_count:i32,history_manager:[52]u8,
 first_present,sixth_present:bool,first,sixth:[32]u8,
 recovery:rec.Recovery_Refresh_Input,
 injuries:[]u8,
 precision:n.Precision,
}
Coach_Domestic_Score_Result :: struct {
 value,position,score:i32,
 date_scratch_written,link_cache_written:bool,
 link_cache_index:i32,
 recovery:rec.Recovery_Refresh_Result,
}
coach_domestic_score :: proc(input:Coach_Domestic_Score_Input)->(o:Coach_Domestic_Score_Result,ok:bool){
 i:=input
 o.recovery.row=i.recovery.row;o.recovery.date_scratch=i.recovery.date_scratch
 if !i.staff_present||!i.info_present{o.value= -10000;return o,true}
 if i.policy&0x10000!=0&&i.policy!=0x9A0CB&&i.policy!=0x9A1CB{return o,false}
 base_policy:=i.policy&~u32(0x10000)
 if base_policy!=0x8A0CB&&base_policy!=0x8A1CB&&base_policy!=0xA0CB&&base_policy!=0xA1CB&&base_policy!=0x8C1&&base_policy!=0x8800{return o,false}
 if !i.club_present{return o,false}
 if i.coach_present {
  if !i.team_present||choice_u32_from_slice(i.team[:],0x1B)!=i.coach_token||choice_u32_from_slice(i.club[:],0xCF)!=i.coach_token||choice_u32_from_slice(i.coach[:],0x39)!=i.club_token||choice_u32_from_slice(i.staff[:],0x39)!=i.club_token||transmute(i32)choice_u32_from_slice(i.coach[:],0)>=i.staff_limit-16{return o,false}
 }else if choice_u32_from_slice(i.club[:],0xCF)!=0{return o,false}
 pc:=i.precision
 id:=transmute(i32)choice_u32_from_slice(i.staff[:],0)
 recovery:=i.recovery;recovery.record_present=true;recovery.id=id;recovery.record_count=i.staff_limit
 recovery.info_present=true;recovery.precision=pc
 initial:i16
 //006E2FB1..006E2FF1 skips initial recovery for the formation policies.
 if i.policy&0x800==0||i.policy&0x210000!=0{
 o.recovery,initial,ok=rec.recovery_condition_clubless(recovery,i.injuries,false);if !ok{return o,false}
 recovery.row=o.recovery.row;recovery.date_scratch=o.recovery.date_scratch
 o.date_scratch_written=o.recovery.updated||(id<i.staff_limit&&transmute(i32)rec.recovery_u32(recovery.row[14:])>=0)
 }
 link_present:=false
 if i.database_present&&id<i.staff_limit{
  index:=transmute(i32)choice_u32_from_slice(i.database_row[:],0)
  if index>=0{
   if index!=i.link_index||choice_u32_from_slice(i.link[:],4)!=choice_u32_from_slice(i.club[:],0){return o,false}
   link_present=true
  }
 }
 actual:=rec.player_actual_role(i.attributes)
 o.position,ok=coach_role_fit({attributes=i.attributes,role=i.role,other_role=i.other_role,actual_role=actual,policy=i.policy});if !ok{return o,false}
 rating:=rec.Player_Rating_Input{seed=i.seed,player_id=transmute(u32)id,
  current=i16(coach_raw16(i.attributes[:],5)),potential=i16(coach_raw16(i.attributes[:],7)),
  relation9=i16(coach_raw16(i.attributes[:],9)),relation11=i16(coach_raw16(i.attributes[:],11)),relation13=i16(coach_raw16(i.attributes[:],13)),
  age=i8(i.staff[0x18]),role=i.attributes[0xF],precision=pc}
 if i.coach_present {
  rating.coach_present=true;rating.coach_id=choice_u32_from_slice(i.coach[:],0)
  rating.player_club=choice_u32_from_slice(i.staff[:],0x39);rating.coach_club=choice_u32_from_slice(i.coach[:],0x39)
  rating.manager_present=i.manager_present;rating.manager04=i16(coach_raw16(i.manager[:],4));rating.manager17=i8(i.manager[0x17]);rating.manager18=i8(i.manager[0x18])
 }
 ability,valid:=rec.coach_ability_score({attributes=i.attributes,rating=rating,policy=i.policy,
  live_present=i.live_present,ordinal=i8(i.live[0]),slot=i8(i.live[0x19]),entered_minute=i8(i.live[0x1F]),performance=i16(coach_raw16(i.live[:],0x35)),
  clock=i.clock,period=i.period,link_present=link_present,linked_club_id=choice_u32_from_slice(i.link[:],4),target_club_id=choice_u32_from_slice(i.club[:],0)})
 if !valid{return o,false}
 if i.policy&0x100!=0{o.link_cache_written=true;o.link_cache_index=link_present?i.link_index:-1}
 same_club:=choice_u32_from_slice(i.staff[:],0x39)==i.club_token
 history,good:=rec.coach_history_score({total=ability.total,contributors=ability.contributors,relation=i16(ability.relation),policy=i.policy,
  staff_id=id,staff_limit=i.staff_limit,player_id=transmute(i32)choice_u32_from_slice(i.attributes[:],0),history_limit=i.history_count,
  age=i8(i.staff[0x18]),trait45=i8(i.attributes[0x45]),target_club_present=true,same_club=same_club,
  same_country=i.player_club_present&&choice_u32_from_slice(i.player_club[:],0x53)==choice_u32_from_slice(i.club[:],0x53),
  first_present=i.first_present,sixth_present=i.sixth_present,first=i.first,sixth=i.sixth,
  aggregate_sum=u64(choice_u32_from_slice(i.history_manager[:],0x10))|u64(choice_u32_from_slice(i.history_manager[:],0x14))<<32,
  aggregate_count=u64(choice_u32_from_slice(i.history_manager[:],0x18))|u64(choice_u32_from_slice(i.history_manager[:],0x1C))<<32,precision=pc})
 if !good{return o,false}
 o.score,ok=rec.coach_tactical_score({attributes=i.attributes,score=history.average,policy=i.policy,options=i.options,slot_options=i.slot_options,team_options=i.team_options,precision=pc});if !ok{return o,false}
 condition,condition_ok:=rec.coach_condition_score({policy=i.policy,score=o.score,position=o.position,
  live_present=i.live_present,slot=i8(i.live[0x19]),energy_bits=choice_u32_from_slice(i.live[:],0x4D),reserve_bits=choice_u32_from_slice(i.live[:],0x59),period=i.period,initial_condition=initial,
  recovery_delta=id<i.staff_limit?i16(rec.recovery_u16(recovery.row[12:])):0,staff_id=id,staff_limit=i.staff_limit,options=i.options,team_options=i.team_options,precision=pc})
 if !condition_ok{return o,false};o.score=condition.score
 if condition.terminal{o.value=condition.value;return o,true}
 //006E50B3 also skips the later injury lookup through006E526F.
 if i.policy&0x800==0{
 token:u32;o.recovery,token,ok=rec.recovery_lookup_clubless(recovery,len(i.injuries)/48);if !ok{return o,false}
 if token!=0{
  row:=i.injuries[(int(token)-1)*48:][:48];duration:=i32(i16(rec.recovery_u16(row[0x28:])))
  if duration<=10{o.score-=duration*2}else{o.score-=20+duration}
 }
 }
 if i.team_present{
  if i.policy&0x2000!=0&&choice_u32_from_slice(i.team[:],0x3B)==i.staff_token{o.score+=100}
  offsets:=[3]int{6,10,14}
  if i.policy&0x80000!=0{for offset,j in offsets{if choice_u32_from_slice(i.team[:],offset)==i.staff_token{o.score+=30-i32(j)*10;break}}}
 }
 if i.policy&0x10000!=0&&link_present {
  bonus,known,cache:=coach_season_link_bonus(i,initial);if !known{return o,false};o.score+=bonus
  if cache{o.link_cache_written=true;o.link_cache_index=i.link_index}
 }
 final,final_ok:=rec.coach_final_score({score=o.score,position=o.position,policy=i.policy,staff_id=id,staff_limit=i.staff_limit,
  club_present=true,nation_present=i.nation_present,nation11c=i.nation11c,same_club=same_club,precision=pc})
 if !final_ok{return o,false};o.score=final.score;o.position=final.position;o.value=final.value
 return o,true
}

@(private)
coach_raw16 :: proc(b:[]u8,at:int)->u16{return u16(b[at])|u16(b[at+1])<<8}
