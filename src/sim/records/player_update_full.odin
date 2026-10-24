package records

Player_Update_Full_Input :: struct {
 player,resolved_player:[80]u8,mapping:[80]u8,
 count,mapped_index:i32,
 source61_present:bool,
 club_ids:[4]u32,club_cf_is_source,club_d3_is_source:bool,
 source57,source59,source5a,source5b,source5d:u8,aux_word:u16,
 gate:Player_Record_Gate_Input,event:Player_Update_Event_Input,post:Player_Event_Post_Input,
 position,unread,counter:u32,previous,destination:[223]u8,initial_text:u8,
 method:bool,mask:u32,
}
Player_Update_Full_Result :: struct {
 player,mapping:[80]u8,event:[224]u8,
 queue:Notify_Queue_Result,post:Player_Event_Post_Result,
 cache_token,lookup_calls,veto_calls,gate_calls,event_calls,recursive_updates,cleanup_calls:u32,
 veto,gate_found:bool,gate_flags:u8,gate_cursor:u32,cleanup_order:[8]u32,
}
// Complete867240 guard prefix + validated gate/event/ring/post/tail domains.
// Lookup identity0=null,1..8 are canonical player-table rows. Method8674E0
// removes its mask before update and ALWAYS runs549D60 afterwards.
player_update_full :: proc(input:Player_Update_Full_Input)->(out:Player_Update_Full_Result,ok:bool){
 out.player=input.player;out.mapping=input.mapping;out.queue.slot=input.destination
 out.queue.next=input.position;out.queue.unread=input.unread;out.queue.counter=input.counter
 out.post.text_head=input.initial_text;out.gate_flags=input.gate.flags;out.gate_cursor=input.gate.cursor
 id:=event_load_u32(out.player[:],0)
 if id>=8 || input.mapped_index>=8 || input.mapped_index!=i32(event_load_u32(out.mapping[:],0)) {return out,false}
 resolved_record:=input.resolved_player
 prior:=input.event.prior_flags
 if input.method {prior=event_load_u32(out.player[:],0x45);event_store_u32(out.player[:],0x45,prior&~input.mask)}
 out.lookup_calls=1
 resolved:=i32(id)<input.count && input.mapped_index>=0
 if resolved {out.cache_token=u32(input.mapped_index)+1}
 eligible:=resolved
 if eligible {eligible=input.resolved_player[0x35]&0x3f!=5}
 if eligible {eligible=input.source61_present}
 if eligible {index:=event_load_u32(resolved_record[:],4);if index>=4 {return out,false};eligible=event_load_u32(out.player[:],4)==input.club_ids[index]}
 if eligible {eligible=out.player[0x4e]&8!=0}
 if eligible {eligible=out.player[0x49]==0}
 if eligible {
  vi:Player_Update_Veto_Input
  vi.source_id=id;vi.source57=input.source57;vi.source59=input.source59;vi.source5a=input.source5a;vi.source5b=input.source5b;vi.source5d=input.source5d
  vi.morale=out.player[0x44];vi.player4e=out.player[0x4e];vi.player40=event_load_u32(out.player[:],0x40);vi.flags=event_load_u32(out.player[:],0x45)
  vi.aux_present=input.source61_present;vi.aux_word=input.aux_word;vi.club_cf_is_source=input.club_cf_is_source;vi.club_d3_is_source=input.club_d3_is_source
  veto:Player_Update_Veto_Result;veto,ok=player_update_veto(vi);if !ok {return out,false}
  out.veto_calls=1;out.veto=veto.veto;eligible=!veto.veto
 }
 if eligible {eligible=out.player[0x4f]&0xf0!=0x70}
 if eligible {
  gate_input:=input.gate;gate_input.source_id=id;gate_input.output_present=false
  gate:Player_Record_Gate_Result;gate,ok=player_record_gate(gate_input);if !ok {return out,false}
  out.gate_calls=1;out.gate_found=gate.found;out.gate_flags=gate.flags;out.gate_cursor=gate.cursor;eligible=!gate.found
 }
 if eligible {
  event:=input.event;event.source_id=id;event.club_id=event_load_u32(out.player[:],4);event.player3f=out.player[0x3f];event.prior_flags=prior
  if event.handler_present && event.handler_id>=event.count-16 {
   out.queue,out.post,ok=player_event_queue_post_existing(event,input.post,input.position,input.unread,input.counter,input.previous,input.destination,input.initial_text)
   if !ok {return out,false};for j in 0..<223 {out.event[j]=out.queue.message[j]}
  } else {out.event,ok=player_update_event(event);if !ok {return out,false}}
  out.event_calls=1
  tail_input:Player_Update_Record_Miss_Input;tail_input.player=out.player;tail_input.mapping=out.mapping;tail_input.source59=input.source59;tail_input.source5b=input.source5b
  tail:Player_Update_Record_Miss_Result;tail.player=out.player;tail.mapping=out.mapping
  player_update_record_tail(tail_input,&tail)
  out.player=tail.player;out.mapping=tail.mapping;out.recursive_updates=tail.recursive_updates;out.lookup_calls+=tail.recursive_updates;out.cleanup_calls=tail.cleanup_calls
  for j in 0..<int(tail.cleanup_calls) {out.cleanup_order[j]=tail.cleanup_order[j]}
 }
 if input.method {
  out.cleanup_order[out.cleanup_calls]=input.mask;out.cleanup_calls+=1
  if event_load_u32(out.mapping[:],0x37)==input.mask {event_store_u32(out.mapping[:],0x27,0xffff_ffff);event_store_u32(out.mapping[:],0x37,0xffff_ffff)
  } else if event_load_u32(out.mapping[:],0x4b)==input.mask {event_store_u32(out.mapping[:],0x3b,0xffff_ffff);event_store_u32(out.mapping[:],0x4b,0xffff_ffff)}
 }
 return out,true
}
