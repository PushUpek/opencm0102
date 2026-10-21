package geometry
import n "../numeric"
import r "../random"

Decision_Action_Input :: struct {choice:Choice_Caller_Input,cached:[2]u32,weather,pitch:i8,frame:[768]u8,bl:u8}
Decision_Action_Result :: struct {players:[40][446]u8,cached:[2]u32,frame:[768]u8,bl:u8,random:r.State,shot_called:bool,shot:Shot_Score_Result,draws:[8]r.Draw_Record,draw_count:int,before_shot_count:int}
d_action_draw :: proc(out:^Decision_Action_Result,input:^Decision_Action_Input,table:[]i32,bound:i32,site:u32)->(i32,bool) {
 trace:r.Draw_Trace;value,valid:=r.bounded_traced(&out.random,table,bound,input.choice.precision,&trace,site);if !valid || out.draw_count+int(trace.count)>len(out.draws) {return 0,false}
 for j in 0..<int(trace.count) {out.draws[out.draw_count]=trace.records[j];out.draw_count+=1};return value,true
}
// The four direct dispatcher RNG calls surround the complete independent shot
// helper. Their trace is split at shot_called: the first 1 or 2 events precede
// the shot, and the final two follow it (all nested events remain ordered).
decision_action_score :: proc(configuration:Decision_Action_Input,table:[]i32)->(out:Decision_Action_Result,ok:bool) {
 input:=configuration;config:=input.choice;if config.subject>=40 || !r.valid(config.random,table,config.precision) {return {},false}
 source:=config.players[config.subject].data;side:=source[0x27];if side>1 {return {},false}
 for &p,j in out.players {p=config.players[j].data};out.cached=input.cached;out.frame=input.frame;out.bl=input.bl;out.random=config.random
 p:=config.precision;distance,distance_ok:=n.sb_f32(d_get32(input.frame,0x18));if !distance_ok {return {},false}
 corridor:=i32(i8(input.frame[0x27]));state:=config.state
 if state==4 {
  x:=i8(source[0x102]);y:=i8(source[0x103]);post:=(y==0 || y==11) && abs(i32(x)-4)==1
  if n.sb_compare(distance,n.sb_int(1))>=0 && !post {d_put32(&out.frame,0x10,transmute(u32)i32(-5000));return out,true}
  field,valid:=n.sb_f32(choice_u32(source,0xa9));if !valid {return {},false}
  value:=n.sb_add(n.sb_mul(field,n.sb_int(75),p),n.sb_int(2500),p);value=n.sb_sub(value,n.sb_int(corridor*400),p)
  d_put32(&out.frame,0x28,transmute(u32)(corridor*400));d_put32(&out.frame,0x10,transmute(u32)n.sb_ftol(value));return out,true
 }
 if n.sb_compare(distance,n.sb_f64(0x3ff8000000000000))<=0 {
  field,valid:=n.sb_f32(choice_u32(source,0x99));if !valid {return {},false}
  value:=n.sb_add(n.sb_mul(field,n.sb_int(100),p),n.sb_int(3000),p);value=n.sb_sub(value,n.sb_int(corridor*400),p)
  word:=i32(choice_i16(source,0x29));value=n.sb_add(value,n.sb_mul(n.sb_int(word),n.sb_f64(0x3ff3333333333333),p),p)
  d_put32(&out.frame,0x28,transmute(u32)word);d_put32(&out.frame,0x10,transmute(u32)n.sb_ftol(value));return out,true
 }
 out.bl=source[0x109];first,first_ok:=d_action_draw(&out,&input,table,3,0x711527);if !first_ok {return {},false}
 threshold:=i32(i8(out.bl))/7+first+3;d_put32(&out.frame,0x28,transmute(u32)threshold)
 allowed:=n.sb_compare(n.sb_int(threshold),distance)>0
 if allowed && input.frame[0x2bc]==4 {draw,draw_ok:=d_action_draw(&out,&input,table,50,0x711574);if !draw_ok {return {},false};allowed=i32(i8(out.bl))>draw}
 if !allowed {d_put32(&out.frame,0x10,transmute(u32)i32(-500));return out,true}
 angle,angle_ok:=choice_target_angle(&config,i8(source[0x102]),i8(source[0x103]),4,side==0?i8(11):i8(0));if !angle_ok {return {},false}
 out.before_shot_count=out.draw_count
 shot,shot_ok:=shot_score({selection={players=out.players,tactics=config.tactics,cached=input.cached,subject=config.subject,action=input.frame[0x88],message=d_get16(input.frame,0x64),match_state=state,target_angle=angle,random=out.random,precision=p},weather=input.weather,pitch=input.pitch},table);if !shot_ok {return {},false}
 out.shot_called=true;out.shot=shot;out.random=shot.selection.random;out.players=shot.selection.keeper.players;out.cached=shot.selection.keeper.cached
 out.frame[0x88]=shot.selection.action;d_put16(&out.frame,0x64,shot.selection.message)
 out.bl=source[0x106];four:=i32(i8(out.bl))*4;d_put32(&out.frame,0x28,transmute(u32)four)
 bound:=n.sb_ftol(n.sb_sub(n.sb_mul(distance,n.sb_int(75),p),n.sb_int(four),p))
 penalty,penalty_ok:=d_action_draw(&out,&input,table,bound,0x7115c2);if !penalty_ok {return {},false}
 // The outstanding PUSH shifts these ESP-relative operands by four bytes:
 // [ESP+1C] aliases entry frame+18; [ESP+2C] aliases entry frame+28.
 other,other_ok:=n.sb_f32(d_get32(input.frame,0x18));if !other_ok {return {},false}
 second:=n.sb_ftol(n.sb_sub(n.sb_int(four),n.sb_mul(other,n.sb_int(75),p),p))
 second_bound:=transmute(i32)(0-transmute(u32)penalty-transmute(u32)second)
 extra,extra_ok:=d_action_draw(&out,&input,table,second_bound,0x7115f5);if !extra_ok {return {},false}
 d_put32(&out.frame,0x28,transmute(u32)penalty);d_put32(&out.frame,0xa4,transmute(u32)(extra+i32(shot.score)));out.frame[0x37]=1
 score:=i32(shot.score)
 if score>0 {
  divisor:=max(1,i32(i8(source[0x109])))
  value:=n.sb_mul(n.sb_int(transmute(i32)(transmute(u32)score*transmute(u32)score)),n.sb_f64(0x3fd5555555555555),p)
  distance_square:=n.sb_mul(distance,distance,p);cost:=n.sb_mul(distance_square,n.sb_int(4000),p);cost_ok:bool;cost,cost_ok=n.sb_div(cost,n.sb_int(divisor),p);if !cost_ok {return {},false}
  value=n.sb_sub(value,cost,p);value=n.sb_sub(value,n.sb_int(corridor*700),p)
  d_put32(&out.frame,0x28,transmute(u32)(corridor*700));d_put32(&out.frame,0x10,transmute(u32)n.sb_ftol(value))
 }else{
  factor:=(i32(i8(source[0x106]))+i32(i8(source[0x10b])))*4+2
  d_put32(&out.frame,0x10,transmute(u32)factor*transmute(u32)score)
 }
 return out,true
}
Decision_Action_Step_Input :: struct {previous:Decision_Choice_Step_Input,cached:[2]u32,weather,pitch:i8}
Decision_Action_Step_Result :: struct {previous:Decision_Choice_Tactic_Result,action:Decision_Action_Result}
decision_action_step :: proc(input:Decision_Action_Step_Input,table:[]i32)->(out:Decision_Action_Step_Result,ok:bool) {
 previous,valid:=decision_choice_tactic_step(input.previous,table);if !valid {return {},false}
 config:=input.previous.choice;word:=previous.step.followup.player_29;config.players[config.subject].data[0x29]=u8(word);config.players[config.subject].data[0x2a]=u8(word>>8);config.random=previous.gate.random
 action,action_ok:=decision_action_score({choice=config,cached=input.cached,weather=input.weather,pitch=input.pitch,frame=previous.gate.frame,bl=previous.gate.bl},table);if !action_ok {return {},false}
 return {previous,action},true
}
