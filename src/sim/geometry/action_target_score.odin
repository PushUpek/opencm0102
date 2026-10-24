package geometry
import n "../numeric"
import r "../random"

Action_Target_Score_Input :: struct {
 candidate,source:[446]u8,
 source_present,source_matches:bool,
 flag:u8,command:i8,relation:i16,
 random:r.State,precision:r.Precision,
}
Action_Target_Score_Result :: struct {
 factor,score:i32,command:i8,
 factor_calls,zone_calls,relation_calls:u32,
 random:r.State,draws:r.Draw_Trace,
}
// Complete006C955D..006C9613. Relation is the raw result of005407E0;
// resolving arbitrary staff relationships is outside this block's contract.
action_target_score :: proc(i:Action_Target_Score_Input,table:[]i32)->(out:Action_Target_Score_Result,ok:bool){
 out.command=i.command;out.random=i.random
 if !r.valid(i.random,table,i.precision) {return out,false}
 out.factor,ok=n.action_player_factor(choice_u32(i.candidate,0x1a2),i8(i.candidate[0xff]),i.source_present,i.source_matches,n.Precision(i.precision));if !ok {return out,false};out.factor_calls=1
 out.score,ok=r.bounded_traced(&out.random,table,i32(i8(u8(out.factor))),i.precision,&out.draws,0x6c9569);if !ok {return out,false}
 if !i.source_present {return out,true};out.zone_calls=1
 side:=i.source[0x27];y:=i8(i.source[0x103]);if (side==1&&y<3)||(side==0&&y>8)||i.flag!=0||i.candidate[0x24]!=0 {return out,true}
 value,valid:=n.sb_f32(choice_u32(i.candidate,0x75));if !valid {return out,false};bound:=n.sb_ftol(value)
 first,first_ok:=r.bounded_traced(&out.random,table,bound,i.precision,&out.draws,0x6c95a6);if !first_ok {return out,false}
 second,second_ok:=r.bounded_traced(&out.random,table,12,i.precision,&out.draws,0x6c95af);if !second_ok {return out,false};if first<=second {return out,true}
 roll,roll_ok:=r.bounded_traced(&out.random,table,1000,i.precision,&out.draws,0x6c95c0);if !roll_ok {return out,false}
 condition:=i32(i16(u16(i.source[0x35])|u16(i.source[0x36])<<8))>roll+7500
 if !condition {
  out.relation_calls=1
  comparison,comparison_ok:=r.bounded_traced(&out.random,table,10000,i.precision,&out.draws,0x6c95ec);if !comparison_ok {return out,false};condition=i32(i.relation)>comparison
 }
 if condition {
  bonus,bonus_ok:=r.bounded_traced(&out.random,table,10,i.precision,&out.draws,0x6c95fa);if !bonus_ok {return out,false};out.score+=bonus
  if i.candidate[0x106]!=0 {out.command= -1}
 }
 return out,true
}
