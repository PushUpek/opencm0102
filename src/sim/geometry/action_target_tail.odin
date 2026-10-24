package geometry
import n "../numeric"
import r "../random"
Action_Target_Tail_Input :: struct {
 classify:Action_Target_Classify_Input,
 final:Action_Target_Final_Input,
 current:Action_Target_Winner,candidate_token:u32,
}
Action_Target_Tail_Result :: struct {
 classify:Action_Target_Classify_Result,
 final:Action_Target_Final_Result,
 winner:Action_Target_Winner,changed,eligible,final_called:bool,
 score:i16,random:r.State,draws:r.Draw_Trace,
}
// Classification, real final helper semantics, subsequent score draws and
// eligibility, then signed16 strict reduction. Iterator remains the caller.
action_target_tail :: proc(i:Action_Target_Tail_Input,table:[]i32)->(out:Action_Target_Tail_Result,ok:bool){
 out.winner=i.current
 out.classify,ok=action_target_classify(i.classify,table);if !ok{return out,false}
 out.random=out.classify.random;out.score=i16(u16(out.classify.score));if out.classify.skipped{return out,true}
 f:=i.final;f.candidate=i.classify.candidate;f.command=out.classify.command;f.random=out.random;f.precision=i.classify.precision
 out.final,ok=action_target_final(f,table);if !ok{return out,false};out.final_called=true;out.random=out.final.random
 score,score_ok:=r.bounded_traced(&out.random,table,i32(out.final.score),f.precision,&out.draws,0x6c97ad);if !score_ok{return out,false}
 p:=i.classify.candidate
 if i.classify.context_action==17&&out.final.command!=41 {
  raw,raw_ok:=n.sb_f32(choice_u32(p,0x71));if !raw_ok{return out,false}
  bound:=n.sb_ftol(n.sb_mul(n.sb_int(i32(i8(p[0x104]))),raw,n.Precision(f.precision)))
  bonus,bonus_ok:=r.bounded_traced(&out.random,table,bound,f.precision,&out.draws,0x6c97e1);if !bonus_ok{return out,false};score+=bonus
 }else if i.classify.context_action==18&&out.final.command!=41 {value:=i32(i8(p[0x104]));score+=value*value}
 out.score=i16(u16(score))
 if out.score<=0 {
  x,y:=i8(p[0x102]),i8(p[0x103]);box:=x>=2&&x<=6&&((p[0x27]==1&&y>=10&&y<=11)||(p[0x27]!=1&&y>=0&&y<=1))
  if !box {
   if p[0x106]!=0{return out,true}
   roll,roll_ok:=r.bounded_traced(&out.random,table,100,f.precision,&out.draws,0x6c982d);if !roll_ok{return out,false}
   if i32(i8(p[0x10d]))<=roll{return out,true}
  }
 }
 out.eligible=true
 out.winner,out.changed,ok=action_target_winner(i.current,i.candidate_token,score,out.final.command)
 return out,ok
}
