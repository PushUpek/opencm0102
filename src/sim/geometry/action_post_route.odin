package geometry
import r "../random"
import n "../numeric"

Action_Post_Route_Input :: struct {
 players:[2][446]u8,tokens:[2]u32,
 winner_score:i16,command:i8,bp:u32,
 flag1c,flag2c,argument:u8,
 counters:[2]u8,match_side:u8,phase:i8,
 commentary_context:u32,staff5d:i8,
 random:r.State,precision:n.Precision,
}
Action_Post_Route_Result :: struct {
 players:[2][446]u8,random:r.State,draws:r.Draw_Trace,
 counters:[2]u8,match_side:u8,
 boundary:u32,args:[7]u32,arg_masks:[7]u32,argc:u32,context_token:u32,
 returned,field14_cleared,energy_changed,tail_called:bool,
 frame30,bp:u32,
}

// Original caller after006CFE10. Unknown direction/role/commentary helpers
// are outgoing boundaries, never supplied with synthetic answers.
action_post_route :: proc(i:Action_Post_Route_Input,table:[]i32)->(o:Action_Post_Route_Result,ok:bool){
 if i.tokens[0]==0||i.players[0][0x27]>1||!r.valid(i.random,table,i.precision){return {},false}
 if i.tokens[1]!=0&&i.tokens[1]==i.tokens[0]&&i.players[0]!=i.players[1]{return {},false}
 o.players=i.players;o.random=i.random;o.counters=i.counters;o.match_side=i.match_side;o.bp=i.bp
 source:=&o.players[0];match:=choice_u32(source^,0x19e);if match==0{return {},false}
 if i.tokens[1]!=0 {
  routed:=false
  if i.winner_score<i16(u16(i.bp)) {
   draw,valid:=r.bounded_traced(&o.random,table,5,i.precision,&o.draws,0x70edb7);if !valid{return {},false}
   routed=draw!=0
  }
  if !routed {
   o.boundary=0x70ee2e;o.argc=7;o.context_token=match
   o.args={i.tokens[1],i.tokens[0],u32(u8(i.command)),0xffffffff,0x28,0x24,0x1c}
   o.arg_masks={0xffffffff,0xffffffff,255,0xffffffff,0xffffffff,0xffffffff,0xffffffff}
   return o,true
  }
  o.field14_cleared=true
  if i.flag1c!=0&&(position_box_target(u8(source[0x27]==0),i8(source[0x102]),i8(source[0x103]))||i.flag2c!=0){o.frame30=1}
  event_put16(o.players[1][:],0x198,u16(i16(i.command)));o.players[1][4]+=1
  if i.tokens[0]==i.tokens[1]{o.players[0]=o.players[1]}
  o.boundary=0x70f7d4;o.argc=1;o.context_token=match;o.args[0]=i.tokens[1];o.arg_masks[0]=0xffffffff
  return o,true
 }
 if !position_box_target(u8(source[0x27]==0),i8(source[0x102]),i8(source[0x103])) {
  draw,valid:=r.bounded_traced(&o.random,table,i32(choice_i16(source^,0x31)),i.precision,&o.draws,0x71003e);if !valid{return {},false}
  if draw< -10 {
   if choice_u32(source^,0x69)==0{return {},false}
   raw,energy_ok:=n.action_post_energy(choice_u32(source^,0x1a2),i.staff5d,i.precision);if !energy_ok{return {},false}
   event_put32(source[:],0x1a2,raw);o.energy_changed=true;o.boundary=0x7100ce;o.argc=7;o.context_token=i.commentary_context
   o.args={0x211d,match,0xffffffff,u32(source[0x27]==0),0xffffffff,0xffffffff,0}
   o.arg_masks={0xffffffff,0xffffffff,0xffffffff,255,0xffffffff,0xffffffff,0xffffffff}
   return o,true
  }
 }
 o.tail_called=true;o.match_side=source[0x27]
 side:=int(source[0x27]);o.counters[side]+=1
 if i8(o.counters[1-side])>0{o.counters[1-side]-=10}
 o.bp=i.bp-u32(u16(i.winner_score))
 next:=i16(u16(choice_i16(source^,0x19c))+u16(o.bp));next=clamp(next,i16(-200),i16(200));event_put16(source[:],0x19c,u16(next))
 if i.phase== -1||choice_i16(source^,0x198)==16{o.returned=true;return o,true}
 if i.argument==0{o.boundary=0x71019a;return o,true}
 o.boundary=0x71024e;o.argc=7;o.context_token=i.commentary_context
 o.args={0x2133,match,u32(source[0x2e]),u32(source[0x27]),0xffffffff,0xffffffff,0}
 o.arg_masks={0xffffffff,0xffffffff,255,255,0xffffffff,0xffffffff,0xffffffff}
 return o,true
}
