package records
import n "../numeric"

// 006E3DCF..006E4321: integrate real history into the accumulated ability
// score. A coach triggering the joining-date decay remains unsupported.
Coach_History_Score_Input :: struct {
 total:i32,
 contributors:i8,
 relation:i16,
 policy:u32,
 staff_id,staff_limit,player_id,history_limit:i32,
 age,trait45:i8,
 target_club_present,same_club,same_country,joining_decay:bool,
 first_present,sixth_present:bool,
 first,sixth:[32]u8,
 aggregate_sum,aggregate_count:u64,
 precision:n.Precision,
}
Coach_History_Score_Result :: struct {total,average:i32}

coach_history_score :: proc(i:Coach_History_Score_Input)->(out:Coach_History_Score_Result,ok:bool) {
 pc:=i.precision
 if pc!=.Bits_24&&pc!=.Bits_53&&pc!=.Bits_64||i.contributors<0||i.contributors>16{return {},false}
 out.total=i.total;count:=i32(i.contributors)
 if i.policy&2!=0&&i.staff_id<i.staff_limit{
  if i.joining_decay{return {},false}
  fallback:u32=0x40D9999A
  ability:=i32(i.relation)
  if count!=0&&out.total/count>150{ability=out.total/count}
  if ability>150{
   half,_:=n.sb_f32(0x3D4CCCCD);base,_:=n.sb_f32(0x40D9999A)
   value:=n.sb_add(n.sb_mul(n.sb_int(ability-150),half,pc),base,pc)
   cap:=n.sb_f64(0x401D333333333333)
   if n.sb_compare(value,cap)>0{value=cap}
   valid:bool;fallback,valid=n.action_risk_store(value);if !valid{return {},false}
  }
  value,valid:=coach_score_history_query(i,6,18,fallback);if !valid{return {},false}
  score_bits,stored:=n.action_risk_store(value);if !stored{return {},false}
  score,good:=n.sb_f32(score_bits);if !good{return {},false}
  if i.age>33{
   if i.aggregate_count>>52&0x7FF==0x7FF||i.aggregate_sum>>52&0x7FF==0x7FF{return {},false}
   mean:=n.sb_f64(0x401B333333333333)
   if i.aggregate_count&0x7FFFFFFFFFFFFFFF!=0{
    if i.aggregate_count>>63!=0||i.aggregate_sum>>63!=0{return {},false}
    mean,good=n.sb_div(n.sb_f64(i.aggregate_sum),n.sb_f64(i.aggregate_count),pc);if !good{return {},false}
   }
   cap:=n.sb_add(mean,n.sb_f64(0x3FC0000000000000),pc)
   if n.sb_compare(score,cap)>0{
    score_bits,good=n.action_risk_store(cap);if !good{return {},false};score,good=n.sb_f32(score_bits);if !good{return {},false}
   }
  }
  contribution:=n.Shot_Binary{}
  if n.sb_compare(score,n.sb_int(8))>0{
   contribution=n.sb_sub(n.sb_mul(score,n.sb_int(25),pc),n.sb_int(170),pc)
  }else if n.sb_compare(score,n.sb_f64(0x401B333333333333))>0{
   contribution=n.sb_sub(n.sb_mul(score,n.sb_f64(0x4029000000000000),pc),n.sb_int(85),pc)
  }else if n.sb_compare(score,n.sb_int(0))>0{
   contribution=n.sb_sub(n.sb_mul(score,n.sb_int(25),pc),n.sb_int(170),pc)
  }
  out.total+=i32(i8(n.sb_ftol(n.sb_mul(contribution,n.sb_int(count),pc))))
  if i.target_club_present&&(i.same_club||i.same_country){
   fallback,good=n.action_risk_store(n.sb_mul(score,n.sb_f64(0x3FECCCCCCCCCCCCD),pc));if !good{return {},false}
   base,base_ok:=n.sb_f32(fallback);if !base_ok{return {},false}
   history,history_ok:=coach_score_history_query(i,1,18,fallback);if !history_ok{return {},false}
   if n.sb_compare(history,n.sb_f64(0x401B333333333333))>0{
    contribution=n.sb_sub(n.sb_mul(history,n.sb_f64(0x4019000000000000),pc),n.sb_int(43),pc)
    out.total+=i32(i8(n.sb_ftol(n.sb_mul(contribution,n.sb_int(count),pc))))
   }else if n.sb_compare(history,base)<0{
    contribution,good=n.sb_div(n.sb_mul(history,n.sb_int(85),pc),base,pc);if !good{return {},false}
    contribution=n.sb_sub(contribution,n.sb_int(85),pc)
    out.total+=i32(i8(n.sb_ftol(n.sb_mul(contribution,n.sb_int(count),pc))))
   }
   history,history_ok=coach_score_history_query(i,6,20,0x3FACCCCD);if !history_ok{return {},false}
   contribution=n.sb_sub(n.sb_mul(history,n.sb_int(40),pc),n.sb_int(60),pc)
   out.total+=n.sb_ftol(n.sb_mul(contribution,n.sb_int(count),pc))
  }
 }
 if count!=0{
  out.average=out.total/count
  if out.average>150{out.average=n.sb_ftol(n.sb_add(n.sb_mul(n.sb_int(out.average-150),n.sb_f64(0x3FF8000000000000),pc),n.sb_int(150),pc))}
 }
 if i.policy&8!=0&&i.staff_id<i.staff_limit{
  out.average+=n.sb_ftol(n.sb_mul(n.sb_int(i32(i.trait45)-10),n.sb_f64(0x3FE999999999999A),pc))
 }
 return out,true
}

@(private)
coach_score_history_query :: proc(i:Coach_History_Score_Input,kind,field:u8,fallback:u32)->(n.Shot_Binary,bool) {
 return player_history({player_id=i.player_id,player_count=i.history_limit,kind=kind,field=field,
                        row_present=kind==1?i.first_present:i.sixth_present,row=kind==1?i.first:i.sixth,
                        fallback_bits=fallback,precision=i.precision})
}
