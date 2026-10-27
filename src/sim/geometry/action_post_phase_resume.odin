package geometry
import r "../random"
// Resume at0070F7B8 after actual006BB9A0, preserving the calculated state.
action_post_phase_resume :: proc(input:Action_Post_Route_Input,context_input:Action_Post_Direction_Context,previous:Action_Post_Direction_Result,table:[]i32)->(o:Action_Post_Direction_Result,ok:bool){
 i:=input;c:=context_input;o=previous;p:=&o.route;ok=true
 // The nine arguments at 0070EF39 belong to the phase call just executed.
 // Retain computed state, but only a later pending call may expose arguments.
 o.outgoing_argc=0;o.outgoing_args={};o.outgoing_masks={}
 event_put16(p.players[1][:],0x198,u16(i16(i.command)));p.players[1][4]+=1;if i.tokens[0]==i.tokens[1]{p.players[0]=p.players[1]}
 // 006C38C0: read low16 from the active slot; invalid signed slots return0.
 target:=&p.players[1];side:=target[0x27];slot:=i8(target[0x19]);if side>1{return {},false}
 if slot>=0&&slot<11{o.role=c.tactics[side][slot]};o.role_called=true
 decrement:u16=70;if o.role&0x30!=0&&o.role&0x880!=0{decrement=59}
 event_put16(target[:],0x35,u16(choice_i16(target^,0x35))-decrement)
 if i.tokens[0]==i.tokens[1]{p.players[0]=p.players[1]}
 p.boundary=0;p.argc=0;p.args={};p.arg_masks={};p.context_token=0
 if i16(u16(p.bp))>i.winner_score {
  tail_input:=i;tail_input.players=p.players;tail_input.tokens[1]=0;tail_input.random=p.random
  tail,valid:=action_post_route(tail_input,table);if !valid{return {},false}
  if i.tokens[0]!=i.tokens[1]{tail.players[1]=p.players[1]}else{tail.players[1]=tail.players[0]}
  if tail.tail_called{tail.players[1][0x2b]+=c.target_increment;if i.tokens[0]==i.tokens[1]{tail.players[0]=tail.players[1]}}
  tail.field14_cleared=p.field14_cleared;tail.frame30=p.frame30
  trace:=p.draws
  for j in 0..<int(tail.draws.count){if trace.count>=u32(len(trace.records)){return {},false};trace.records[trace.count]=tail.draws.records[j];trace.count+=1};tail.draws=trace;p^=tail
  ok=post_direction_follow(&o,&i,&c,table);return o,ok
 }
 possible:=action_post_special(i.command)||i.flag1c!=0
 if !possible{draw,valid:=r.bounded_traced(&p.random,table,i32(choice_i16(target^,0x31)),i.precision,&p.draws,0x70f82b);if !valid{return {},false};possible=draw< -10}
 if possible&&position_box_target(target[0x27],i8(target[0x102]),i8(target[0x103])) {
  draw,valid:=r.bounded_traced(&p.random,table,2,i.precision,&p.draws,0x70f8ac);if !valid{return {},false}
  if draw==0{p.boundary=0x70f8b8;ok=post_direction_follow(&o,&i,&c,table);return o,ok}
 }
 p.boundary=0x70f85b
 ok=post_direction_follow(&o,&i,&c,table);return o,ok
}

