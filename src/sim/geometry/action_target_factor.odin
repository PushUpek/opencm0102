package geometry
import n "../numeric"
import r "../random"
Action_Target_Factor_Input :: struct {source,candidate:[446]u8,source_token:u32,x,y,phase:i8,flags,team_flags:u32,tactic:u16,match_byte:u8,random:r.State,precision:r.Precision}
Action_Target_Factor_Result :: struct {factor,distance:u32,random:r.State,draws:r.Draw_Trace,flags_calls:u32,first,second:i32}
// First eligible candidate006C8964..006C8B3C. Source present; tactical flags
// and the selected role table word are raw input memory, not captured scores.
action_target_factor :: proc(i:Action_Target_Factor_Input,table:[]i32)->(out:Action_Target_Factor_Result,ok:bool){
 if i.source_token==0||i.source[0x27]>1||i.candidate[0x27]>1||i8(i.candidate[0x19])<0||i8(i.candidate[0x2b])>=2||!r.valid(i.random,table,i.precision) {return out,false}
 out.random=i.random
 distance,valid:=pitch_distance(i.x,i.y,4,i.source[0x27]==0?i8(11):i8(0));if !valid {return out,false}
 out.distance,ok=n.action_target_distance(transmute(u32)distance,i.precision);if !ok {return out,false}
 if i.phase!=4 {out.flags_calls=1;if i.flags&0x200==0 {out.flags_calls+=1;if i.flags&0x800==0 {out.flags_calls+=1}}}
 if i.phase<4 {
  bound:=30-i32(i8(i.candidate[0x106]))
  out.first,ok=r.bounded_traced(&out.random,table,bound,i.precision,&out.draws,0x6c8a66);if !ok {return out,false}
  out.second,ok=r.bounded_traced(&out.random,table,bound,i.precision,&out.draws,0x6c8a7c);if !ok {return out,false}
 }
 tactic:=i8(i.candidate[0x19])>10?u16(0):i.tactic
 out.factor,ok=n.action_target_factor_value({distance=out.distance,flags=i.flags,team_flags=i.team_flags,field75=choice_u32(i.candidate,0x75),field4d=choice_u32(i.candidate,0x4d),phase=i.phase,attribute24=i8(i.candidate[0x24]),attribute106=i8(i.candidate[0x106]),source_word=i16(u16(i.source[0x19c])|u16(i.source[0x19d])<<8),first=out.first,second=out.second,tactic=tactic,match_byte=i.match_byte,related_first=choice_u32(i.candidate,0x1a6)==i.source_token,related_second=choice_u32(i.candidate,0x1aa)==i.source_token,precision=i.precision})
 return out,ok
}
