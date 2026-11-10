package records

// 006E3623..006E3C0E. The current coach path has no explicit coach/owner
// and no joining-date decay. Fields come from raw records, not helper answers.
Coach_Ability_Score_Input :: struct {
 attributes:[70]u8,
 rating:Player_Rating_Input,
 policy:u32,
 live_present:bool,
 ordinal:i8,
 slot,entered_minute:i8,
 performance,clock,period:i16,
 human_owner,joining_decay:bool,
 link_present:bool,
 linked_club_id,target_club_id:u32,
}
Coach_Ability_Score_Result :: struct {total,relation:i32,contributors:i8,current:i16}

coach_ability_score :: proc(i:Coach_Ability_Score_Input)->(out:Coach_Ability_Score_Result,ok:bool) {
 out.current= -1
 if i.policy&0x14!=0||i.joining_decay||i.rating.coach_present||i.rating.owner_present{return {},false}
 relation,good:=player_rating_relation(i.rating);if !good{return {},false}
 out.relation=i32(relation)
 if i.policy&0x40!=0{out.total=i32(i.rating.relation11)/50;out.contributors=1}
 if i.policy&0x20!=0{out.total+=i32(i.rating.relation13)/50;out.contributors+=1}
 if i.policy&1!=0&&i.live_present&&player_actual_role(i.attributes)&1==0{
  penalty:i32
  if i.period==495{
   if i.ordinal<11{penalty= -2000}
  }else if i.human_owner{return {},false}
  if i.slot== -1{
   penalty+=min(3000,(60-i32(i.clock)/11)*150)
   if i8(i.attributes[0xF])>1{penalty+=3500}else{penalty=max(penalty,-2000)}
  }else if i.slot>=0{
   elapsed:=i8(i32(i.clock)/11-i32(i.entered_minute))
   if elapsed<60{penalty+=(i32(elapsed)-60)*40}
  }
  out.total+=(i32(i.performance)-penalty)/50;out.contributors+=1
 }
 rating:=i.rating
 if i.policy&0x80!=0{
  if out.contributors!=0{out.relation=out.total*50/i32(out.contributors)}
  rating.mode=2;rating.supplied=i16(out.relation)
  result,valid:=player_rating(rating);if !valid{return {},false}
  out.current=result.value;out.total+=i32(out.current);out.contributors+=1
 }
 if i.policy&0x100!=0{
  if out.contributors!=0{
   if i.link_present&&i.linked_club_id==i.target_club_id{
    quotient:=out.total*25/i32(out.contributors)
    // Original IMUL AX leaves the high16 bits of quotient in EAX.
    mixed:=transmute(u32)quotient&0xFFFF0000|u32(u16(i32(i.rating.potential)*25))
    out.relation=transmute(i32)(transmute(u32)quotient+mixed)
   }else{out.relation=out.total*50/i32(out.contributors)}
  }
  rating.mode=1;rating.supplied=i16(out.relation)
  result,valid:=player_rating(rating);if !valid{return {},false}
  value:=result.value
  if out.current>=0&&value<out.current{value=out.current}
  if i8(i.attributes[0x1B])<6{value-=10}else if i8(i.attributes[0x1B])<10{value-=5}
  if i8(i.attributes[0x36])<6{value-=15}else if i8(i.attributes[0x36])<10{value-=10}
  out.total+=i32(value);out.contributors+=1
 }
 return out,true
}
