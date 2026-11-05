package geometry
import r "../random"
import n "../numeric"

Action_Post_Direction_Context :: struct {
 stop_before_direction:bool,
 direction:Action_Direction_Prefix_Input,
 tactics:[2][11]u16,
 mode,target_increment:u8,full:Action_Direction_Complete_Input,frame28:u8,roster_base:u32,roster:[40][446]u8,
}
Action_Post_Direction_Result :: struct {
 route:Action_Post_Route_Result,
 direction:Action_Direction_Prefix_Result,
 direction_called,role_called:bool,role:u16,complete:Action_Direction_Complete_Result,before_direction_count:u32,
 outgoing_argc:u32,outgoing_args,outgoing_masks:[9]u32,
}

@(private)
post_direction_message :: proc(o:^Action_Post_Direction_Result,i:^Action_Post_Route_Input,code,site:u32,two_players:bool){
 p:=&o.route;p.boundary=site;p.argc=7;p.context_token=i.commentary_context
 source:=p.players[0];target:=p.players[1]
 p.args={code,choice_u32(source,0x19e),u32(source[0x2e]),u32(source[0x27]),0xffffffff,0xffffffff,0}
 p.arg_masks={0xffffffff,0xffffffff,255,255,0xffffffff,0xffffffff,0xffffffff}
 if two_players{p.args[2]=u32(target[0x2e]);p.args[3]=u32(target[0x27]);p.args[4]=u32(source[0x2e]);p.args[5]=u32(source[0x27]);p.arg_masks[4]=255;p.arg_masks[5]=255}
}

// Decode both original command tables and the complete argument-zero query.
// Messages stop before006D6F70; helpers after the switches are not guessed.
@(private)
post_direction_follow :: proc(o:^Action_Post_Direction_Result,i:^Action_Post_Route_Input,c:^Action_Post_Direction_Context,table:[]i32)->bool {
 p:=&o.route;site:=p.boundary;command:=i.command
 if site==0x71019a {
  if i.tokens[1]!=0 {
   post_direction_message(o,i,0x216d,0x71024e,false)
   p.args[4]=u32(p.players[1][0x2e]);p.args[5]=u32(p.players[0][0x27]==0);p.arg_masks[4]=255;p.arg_masks[5]=255
   return true
  }
  source:=p.players[0];side:=source[0x27];slot:=i8(source[0x19]);role:u16
  if slot>=0&&slot<11{role=c.tactics[side][slot]}
  simple:=role&1!=0||side==1&&i8(source[0x103])<3||side==0&&i8(source[0x103])>8
  if !simple {
   roster:=c.roster
   // Apply the already computed player writes before querying the roster.
   offset:=i.tokens[0]-c.roster_base
   if c.roster_base!=0&&i.tokens[0]>=c.roster_base&&offset%446==0&&offset/446<40{roster[offset/446]=source}else{return false}
   candidates:[20]Distance_Candidate
   for &candidate,j in candidates{player:=roster[int(side)*20+j];candidate.slot=i8(player[0x19]);candidate.x=i8(player[0x102]);candidate.y=i8(player[0x103]);candidate.busy=player[0x2b];if choice_u32(player,0x19e)!=0&&candidate.slot>=0&&candidate.slot<11{candidate.tactical_word=c.tactics[side][candidate.slot]}}
   count,ok:=weighted_nearby_count(candidates,i8(source[0x102]),i8(source[0x103]),1);if !ok{return false};simple=count!=0
  }
  post_direction_message(o,i,simple?0x1f40:0x21de,0x71024e,false)
  return true
 }
 if site==0x70f8b8 {
  code:u32=0x1fe9
  switch command{case 1:code=0x1ff1;case 12:code=0x1ff4;case 19,33:code=0x1fee;case 21:code=0x1ff0;case 34:code=0x1ff2;case 41:code=0x1fef;case 42:code=0x1feb;case 43:code=0x1fec;case 44:code=0x1fed;case 45:code=0x1fea;case 46:code=0x1ff3}
  post_direction_message(o,i,code,0x70fa6f,true)
  return true
 }
 if site==0x70f85b {
  if command==1{p.boundary=0x70f882;p.argc=1;p.context_token=i.tokens[1];p.args={};p.arg_masks={};p.args[0]=u32(u16(i.winner_score))-p.bp;p.arg_masks[0]=0xffffffff;return true}
  code:u32
  switch command{case 19,33,45:code=0x1f62;case 34,44:code=0x2150;case 41:code=0x1f61;case 42,43:code=0x1f64
  case 21,46:
   source,ok:=n.sb_f32(choice_u32(p.players[0],0xad));if !ok{return false};target,valid:=n.sb_f32(choice_u32(p.players[1],0xad));if !valid{return false}
   draw,draw_ok:=r.bounded_traced(&p.random,table,6,i.precision,&p.draws,0x70fb78);if !draw_ok{return false}
   target=n.sb_add(n.sb_add(n.sb_int(draw),target,i.precision),n.sb_int(3),i.precision)
   code=n.sb_compare(target,source)<0?0x2164:0x1f5d
  }
  if code!=0{post_direction_message(o,i,code,0x70fbcc,true)}else{p.boundary=0x70fbd3;p.argc=0;p.args={};p.arg_masks={};p.context_token=i.tokens[1]}
 }
 return true
}

// Complete direction helper plus known caller routing. Unported subsequent
// calls remain explicit outgoing boundaries with actual prepared arguments.
action_post_direction :: proc(config:Action_Post_Route_Input,context_input:Action_Post_Direction_Context,table:[]i32)->(o:Action_Post_Direction_Result,ok:bool){
 i:=config;c:=context_input
 o.route,ok=action_post_route(i,table);if !ok{return {},false}
 p:=&o.route
 if p.boundary!=0x70ee2e&&p.boundary!=0x70f7d4{ok=post_direction_follow(&o,&i,&c,table);return o,ok}
 if p.boundary==0x70ee2e&&c.stop_before_direction{return o,true}
 if p.boundary==0x70ee2e {
  d:=c.direction;d.command=i.command;d.x=i8(p.players[1][0x102]);d.y=i8(p.players[1][0x103]);d.random=p.random;d.precision=i.precision
  full:=c.full;full.prefix=d;full.players={p.players[1],p.players[0]};full.tokens={i.tokens[1],i.tokens[0]};full.outputs={c.frame28,0,i.flag1c};full.argument4= -1;full.tactics=c.tactics
  o.before_direction_count=p.draws.count
  o.complete,ok=action_direction_complete(full,table);if !ok{return {},false};o.direction_called=true;o.direction=o.complete.prefix
  p.players={o.complete.players[1],o.complete.players[0]};p.random=o.complete.random;i.flag1c=o.complete.outputs[2]
  p.field14_cleared=o.complete.value==0;p.boundary=0;p.argc=0;p.args={};p.arg_masks={};p.context_token=0
  // 0070EE3D: optional2168 commentary, before the AL=0 route rejoins.
  if c.mode!=0&&position_box_target(u8(p.players[0][0x27]==0),i8(p.players[1][0x102]),i8(p.players[1][0x103])) {
   message:=action_post_special(i.command)||i.flag1c!=0
   if !message{draw,valid:=r.bounded_traced(&p.random,table,i32(choice_i16(p.players[1],0x31)),i.precision,&p.draws,0x70eea9);if !valid{return {},false};message=draw< -10}
   if message {
    draw,valid:=r.bounded_traced(&p.random,table,3,i.precision,&p.draws,0x70eeb8);if !valid{return {},false}
    if draw!=0{p.boundary=0x70eee4;p.argc=7;p.context_token=i.commentary_context;p.args={0x2168,choice_u32(p.players[0],0x19e),u32(p.players[1][0x2e]),u32(p.players[1][0x27]),0xffffffff,0xffffffff,0};p.arg_masks={0xffffffff,0xffffffff,255,255,0xffffffff,0xffffffff,0xffffffff};return o,true}
   }
  }
  if o.complete.value!=0 {
   draw,valid:=r.bounded_traced(&p.random,table,30,i.precision,&p.draws,0x70eef7);if !valid{return {},false}
   match:=choice_u32(p.players[0],0x19e);p.context_token=match
   x,y:=u32(p.players[0][0x102]),u32(p.players[0][0x103])
   a,b,flag:=u32(o.complete.outputs[0]),u32(o.complete.outputs[1]),u32(o.complete.outputs[2])
   if draw==0&&i.flag2c==0 {
    p.boundary=0x70ef39;o.outgoing_argc=9;o.outgoing_args={u32(u16(i16(i.command))),i.tokens[1],i.tokens[0],0,u32(o.complete.value),x,y,a,b};o.outgoing_masks={65535,0xffffffff,0xffffffff,0xffffffff,255,255,255,255,255}
   }else{
    p.boundary=0x70ef71;o.outgoing_argc=8;o.outgoing_args={i.tokens[1],i.tokens[0],0x14,a,b,u32(i.flag2c),0x34,flag,0};o.outgoing_masks={0xffffffff,0xffffffff,0xffffffff,255,255,255,0xffffffff,255,0}
   }
   return o,true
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

