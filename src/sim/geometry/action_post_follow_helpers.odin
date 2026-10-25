package geometry
import r "../random"
Action_Post_Follow_Result :: struct {
 previous:Action_Post_Direction_Result,match:[65536]u8,
 boundary:u32,carrier_called,apply_called,phase_called:bool,
 flag:u8,float_bits:u32,random:r.State,draws:[dynamic]r.Draw_Record,
}
// Compute the predecessor; raw_match is the initial world, never a helper answer.
// Carrier/apply stop at their next original instructions; phase rejoins the
// common role/tail path and can reach an actual return or another explicit CALL.
action_post_follow_helpers :: proc(i:Action_Post_Route_Input,c:Action_Post_Direction_Context,raw_match:[65536]u8,base:u32,table:[]i32)->(o:Action_Post_Follow_Result,ok:bool){
 roles:=c.tactics
 o.previous,ok=action_post_direction(i,c,table);if !ok{return {},false};p:=&o.previous.route;o.match=raw_match;o.random=p.random;o.boundary=p.boundary
 split:=int(o.previous.before_direction_count);if !o.previous.direction_called{split=int(p.draws.count)}
 for j in 0..<split{append(&o.draws,p.draws.records[j])};if o.previous.direction_called{append(&o.draws,..o.previous.complete.draws.records[:o.previous.complete.draws.count])};for j in split..<int(p.draws.count){append(&o.draws,p.draws.records[j])}
 for side in 0..<2{if i.tokens[side]!=0{index,valid:=carrier_index(i.tokens[side],base);if !valid{delete(o.draws);return {},false};copy(o.match[0x4796+index*446:0x4796+(index+1)*446],p.players[side][:])}}
 o.match[0x8d46]=p.counters[0];o.match[0x8d47]=p.counters[1];o.match[0x8eab]=p.match_side
 if o.previous.direction_called{event_put16(o.match[:],0xf5ba,u16(o.previous.complete.prefix.balance));if c.direction.match_present{copy(o.match[0x475a:0x476a],o.previous.complete.prefix.phase[:])}}
 switch p.boundary{
 case 0x70fbd3:
  subject,valid:=carrier_index(i.tokens[1],base);if !valid{delete(o.draws);return {},false}
  carrier,carrier_ok:=action_assign_carrier({match=o.match,base=base,subject=u8(subject),tactics_override=&roles});if !carrier_ok{delete(o.draws);return {},false};o.match=carrier.match;o.carrier_called=true;o.boundary=0x70fbd8
 case 0x70ef71:
  args:=o.previous.outgoing_args;a:=Action_Direction_Apply_Input{tokens={i.tokens[1],i.tokens[0]},players={p.players[1],p.players[0]},flag=o.previous.complete.value,score=i8(args[4]),kind=u8(args[3]),special=u8(args[5]),extra=u8(args[7]),match_present=choice_u32_from_slice(o.match[:],0xf5b2)!=0,match_mode=o.match[0x8eb3],clock=commentary_word(o.match[:],0x8ed0),counters={o.match[0xf5c9],o.match[0xf5ff]},random=o.random,precision=i.precision}
  applied,valid:=action_direction_apply(a,table);if !valid{delete(o.draws);return {},false};o.flag=applied.flag;o.float_bits=applied.float_bits;o.random=applied.random;append(&o.draws,..applied.draws.records[:applied.draws.count]);o.match[0xf5c9]=applied.counters[0];o.match[0xf5ff]=applied.counters[1]
  for side in 0..<2{index,valid:=carrier_index(a.tokens[side],base);if !valid{delete(o.draws);return {},false};copy(o.match[0x4796+index*446:0x4796+(index+1)*446],applied.players[side][:])};o.apply_called=true;o.boundary=0x70ef76
 case 0x70ef39:
  phase_input:=Action_Begin_Phase_Input{arguments=o.previous.outgoing_args};copy(phase_input.phase[:],o.match[0x475a:0x476a]);phase:=action_begin_phase(phase_input);copy(o.match[0x475a:0x476a],phase[:]);o.phase_called=true
  old_draws:=p.draws.count;resumed,valid:=action_post_phase_resume(i,c,o.previous,table);if !valid{delete(o.draws);return {},false};o.previous=resumed;p=&o.previous.route;o.random=p.random;o.boundary=p.boundary;for j in int(old_draws)..<int(p.draws.count){append(&o.draws,p.draws.records[j])}
  for side in 0..<2{index,valid:=carrier_index(i.tokens[side],base);if !valid{delete(o.draws);return {},false};copy(o.match[0x4796+index*446:0x4796+(index+1)*446],p.players[side][:])};o.match[0x8d46]=p.counters[0];o.match[0x8d47]=p.counters[1];o.match[0x8eab]=p.match_side
  if o.boundary==0x70fbd3{subject,valid:=carrier_index(i.tokens[1],base);if !valid{delete(o.draws);return {},false};carrier,carrier_ok:=action_assign_carrier({match=o.match,base=base,subject=u8(subject),tactics_override=&roles});if !carrier_ok{delete(o.draws);return {},false};o.match=carrier.match;o.carrier_called=true;o.boundary=0x70fbd8}
 }
 return o,true
}
