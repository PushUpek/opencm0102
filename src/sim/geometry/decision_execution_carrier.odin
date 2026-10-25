package geometry
import r "../random"
import n "../numeric"
// Continuation after real commentary70FBCC -> actual006F0630. The remaining
// caller prefix after70FBD8 continues to the next ball/angle helper CALL.
Decision_Carrier_Angle_Context :: struct {angles:[407]i16,info:[40][2]i8,table:[]i32,precision:r.Precision}
Decision_Execution_Carrier_Result :: struct {called,angle_called:bool,match:[65536]u8,boundary:u32,draws:r.Draw_Trace}
decision_execution_carrier :: proc(previous:^Decision_Execution_Commentary_Result,raw_match:[65536]u8,base:u32,tactics:[2][11]u16,angle_context:^Decision_Carrier_Angle_Context=nil)->(o:Decision_Execution_Carrier_Result,ok:bool){
 o.match=raw_match;if previous==nil||previous.previous==nil{return {},false};s:=previous.previous
 if !previous.called||s.post.boundary!=0x70fbcc{return o,true}
 for j in 0..<40{player,valid:=decision_execution_commentary_player(previous,j);if !valid{return {},false};copy(o.match[0x4796+j*446:0x4796+(j+1)*446],player[:])}
 o.match[0x8d46]=s.post.counters[0];o.match[0x8d47]=s.post.counters[1];o.match[0x8eab]=s.post.match_side
 risk:=&s.previous.previous.previous;selected:=&risk.previous;execution:=&selected.previous.previous
 event_put16(o.match[:],0xf639,u16(s.previous.counter));o.match[0x8eb5]=s.previous.match_flag
 //006C6A30 clears match+8EB2 when the preceding choice is actually called.
 step:=execution.previous.previous.previous.previous.previous.step;if step.followup.choice_called{o.match[0x8eb2]=0}
 action:=execution.previous.previous.previous.previous.action;for side in 0..<2{event_put32(o.match[:],0xf59e+side*4,action.cached[side]==0?0:base+0x4796+(action.cached[side]-1)*446)}
 if s.helpers.direction_called{event_put16(o.match[:],0xf5ba,u16(s.helpers.complete.prefix.balance))}
 for mark in previous.commentary.marks{event_put32(o.match[:],int(mark),1)}
 target,valid:=carrier_index(risk.arguments[2],base);if !valid{return {},false};roles:=tactics;carrier,valid_carrier:=action_assign_carrier({match=o.match,base=base,subject=u8(target),tactics_override=&roles});if !valid_carrier{return {},false}
 o.called=true;o.match=carrier.match
 //0070FBD8..0070FD7E: compute target margin and real next-call arguments.
 target_at:=0x4796+target*446
 margin:=i16(u16(selected.target.selection.winner.score)-u16(s.post.bp)-200)
 margin=clamp(margin,i16(-200),i16(200));event_put16(o.match[:],target_at+0x19c,u16(margin))
 command:=i8(selected.target.selection.winner.command);threshold:i16=100
 if command==19{threshold=400}else if command==33||command==45{threshold=250}
 source_at:=0x4796+int(s.source_index)*446
 x,y:=i8(o.match[source_at+0x102]),i8(o.match[source_at+0x103]);phase:=i8(o.match[0x8ea9])
 s.post.args={};s.post.arg_masks={}
 if margin<threshold&&phase!=4&&phase!= -1{
  o.boundary=0x70fc7b;s.post.context_token=base;s.post.argc=7
  s.post.args={u32(u8(x)),u32(u8(y)),1,u32(o.match[source_at+0x27]==0),0,1,0}
  s.post.arg_masks={255,255,0xffffffff,255,0xffffffff,0xffffffff,0xffffffff}
 }else{
  if phase> -1&&phase<4{o.match[0x8ea9]=0}
  goal:i32
  if o.match[target_at+0x27]==0&&o.match[0x8ea9]!=255{goal=y<9?i32(y)+3:11}else{goal=y>3?i32(y)-3:0}
  o.boundary=0x70fd7e;s.post.context_token=base+u32(target_at);s.post.argc=4
  s.post.args={u32(u8(x)),u32(u8(y)),4,u32(goal),0,0,0};s.post.arg_masks={255,255,0xffffffff,0xffffffff,0,0,0}
  if angle_context!=nil{
   ai:=Action_Carrier_Angle_Input{from={x,y},to={4,i8(goal)},info30=angle_context.info[target][0],info3b=angle_context.info[target][1],angles=angle_context.angles,random=previous.random,precision=angle_context.precision}
   copy(ai.player[:],o.match[target_at:target_at+446]);angle,angle_ok:=action_carrier_angle(ai,angle_context.table);if !angle_ok{return {},false}
   copy(o.match[target_at:target_at+446],angle.player[:]);o.angle_called=true;o.draws=angle.draws;previous.random=angle.random
   o.boundary=0x70fd83;s.post.context_token=0;s.post.argc=0;s.post.args={};s.post.arg_masks={}
   //0070FD83..0070FFB0: performance commentary gate and actual return.
   denominator,numerator:=o.match[target_at+4],o.match[target_at+5]
   bonus,site:=i32(65),u32(0x70feaf)
   if command==21{denominator=o.match[target_at+7];numerator=o.match[target_at+8];bonus=55;site=0x70fddf}
   ratio_bits:u32
   if denominator!=0{
    ratio,ratio_ok:=n.sb_div(n.sb_int(i32(numerator)),n.sb_int(i32(denominator)),angle_context.precision);if !ratio_ok{return {},false}
    ratio_bits,ratio_ok=n.action_risk_store(ratio);if !ratio_ok{return {},false}
   }
   s.post.frame30=ratio_bits
   draw,draw_ok:=r.bounded_traced(&previous.random,angle_context.table,20,angle_context.precision,&o.draws,site);if !draw_ok{return {},false}
   minute:=i8(i32(commentary_word(o.match[:],0x8ed0))/11)
   side:=o.match[target_at+0x27];counter_at:=side!=0?0xf5bd:0xf5f3
   ratio:=n.action_target_reload(ratio_bits)
   message:=i32(minute)>draw+bonus&&o.match[counter_at]==0&&n.sb_compare(ratio,n.sb_f64(0x3fe7333333333333))>0&&commentary_word(o.match[target_at:target_at+446],0x35)>6750&&o.match[target_at+0xfd]==0
   if command==21{message=message&&o.match[target_at+8]>3&&o.match[target_at+9]!=0}else{message=message&&o.match[target_at+6]>1}
   if message{
    o.boundary=0x70ff2c;s.post.argc=7;s.post.context_token=choice_u32_from_slice(o.match[:],0x8f7a)
    s.post.args={command==21?0x21ce:0x21cd,base,u32(o.match[target_at+0x2e]),u32(side),u32(o.match[source_at+0x2e]),u32(o.match[source_at+0x27]),0}
    s.post.arg_masks={0xffffffff,0xffffffff,255,255,255,255,0xffffffff}
   }else{
    o.match[target_at+5]+=1
    role,role_ok:=carrier_role(o.match[:],base,target,&roles);if !role_ok{return {},false}
    amount:u16=200;if role&6==0{amount=400}
    event_put16(o.match[:],target_at+0x35,u16(commentary_word(o.match[target_at:target_at+446],0x35))+amount)
    o.match[source_at+0x2b]+=selected.target.selection.output1
    event_put16(o.match[:],source_at+0x198,16)
    o.boundary=0;s.post.returned=true;s.source198_stored=true;previous.after_call=0
   }
  }
 }
 if o.angle_called{s.random=previous.random;s.post.random=previous.random}
 s.post.boundary=o.boundary;s.post.counters={o.match[0x8d46],o.match[0x8d47]};s.post.match_side=o.match[0x8eab]
 return o,true
}
