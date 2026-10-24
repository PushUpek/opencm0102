package geometry
import r "../random"

Action_Post_Helpers_Context :: struct {
 direction:Action_Direction_Prefix_Input,
 tactics:[2][11]u16,
 mode,target_increment:u8,
}
Action_Post_Helpers_Result :: struct {
 route:Action_Post_Route_Result,
 direction:Action_Direction_Prefix_Result,
 direction_called,role_called:bool,role:u16,
}

// Continue real early-return direction paths and the role query. Active
// direction contexts needing the unported suffix remain an explicit boundary.
action_post_helpers :: proc(i:Action_Post_Route_Input,c:Action_Post_Helpers_Context,table:[]i32)->(o:Action_Post_Helpers_Result,ok:bool){
 o.route,ok=action_post_route(i,table);if !ok{return {},false}
 p:=&o.route
 if p.boundary!=0x70ee2e&&p.boundary!=0x70f7d4{return o,true}
 if p.boundary==0x70ee2e {
  d:=c.direction;d.command=i.command;d.x=i8(p.players[1][0x102]);d.y=i8(p.players[1][0x103]);d.random=p.random;d.precision=i.precision
  o.direction,ok=action_direction_prefix(d,table);if !ok{return {},false};o.direction_called=true
  p.random=o.direction.random
  for j in 0..<int(o.direction.draws.count){if p.draws.count>=u32(len(p.draws.records)){return {},false};p.draws.records[p.draws.count]=o.direction.draws.records[j];p.draws.count+=1}
  if o.direction.boundary!=0{p.boundary=o.direction.boundary;p.argc=0;p.args={};p.arg_masks={};p.context_token=0;return o,true}
  p.field14_cleared=true;p.boundary=0;p.argc=0;p.args={};p.arg_masks={};p.context_token=0
  // 0070EE3D: optional2168 commentary, before the AL=0 route rejoins.
  if c.mode!=0&&position_box_target(u8(p.players[0][0x27]==0),i8(p.players[1][0x102]),i8(p.players[1][0x103])) {
   message:=action_post_special(i.command)||i.flag1c!=0
   if !message{draw,valid:=r.bounded_traced(&p.random,table,i32(choice_i16(p.players[1],0x31)),i.precision,&p.draws,0x70eea9);if !valid{return {},false};message=draw< -10}
   if message {
    draw,valid:=r.bounded_traced(&p.random,table,3,i.precision,&p.draws,0x70eeb8);if !valid{return {},false}
    if draw!=0{p.boundary=0x70eee4;p.argc=7;p.context_token=i.commentary_context;p.args={0x2168,choice_u32(p.players[0],0x19e),u32(p.players[1][0x2e]),u32(p.players[1][0x27]),0xffffffff,0xffffffff,0};p.arg_masks={0xffffffff,0xffffffff,255,255,0xffffffff,0xffffffff,0xffffffff};return o,true}
   }
  }
  if i.flag1c!=0&&(position_box_target(u8(p.players[0][0x27]==0),i8(p.players[0][0x102]),i8(p.players[0][0x103]))||i.flag2c!=0){p.frame30=1}
  event_put16(p.players[1][:],0x198,u16(i16(i.command)));p.players[1][4]+=1
  if i.tokens[0]==i.tokens[1]{p.players[0]=p.players[1]}
 }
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
  return o,true
 }
 possible:=action_post_special(i.command)||i.flag1c!=0
 if !possible{draw,valid:=r.bounded_traced(&p.random,table,i32(choice_i16(target^,0x31)),i.precision,&p.draws,0x70f82b);if !valid{return {},false};possible=draw< -10}
 if possible&&position_box_target(target[0x27],i8(target[0x102]),i8(target[0x103])) {
  draw,valid:=r.bounded_traced(&p.random,table,2,i.precision,&p.draws,0x70f8ac);if !valid{return {},false}
  if draw==0{p.boundary=0x70f8b8;return o,true}
 }
 p.boundary=0x70f85b
 return o,true
}

//006CB650, table entries audited independently against the PE.
action_post_special :: proc(command:i8)->bool {
 switch command{case 37,42,43,44,45,46,47,48,49,50,96,97: return true}
 return false
}
