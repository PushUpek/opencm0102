package records

Player_Update_Event_Input :: struct {
 source_id,club_id:u32,
 name_values:[3]u32,
 prior_flags:u32,
 player3f:u8,
 date:[8]u8,
 date_flag:u8,
 handler_present:bool,
 handler_id,count:i32,
}
// Normal non-null004D9460;7861E0 must have no handler or a stale handler.
// Live/current handlers enter785D40 and are deliberately outside this API.
player_update_event :: proc(input:Player_Update_Event_Input)->(event:[224]u8,ok:bool){
 if input.handler_present && (input.count<16 || input.handler_id<0 || input.handler_id>=input.count-16) {return event,false}
 return player_update_event_payload(input),true
}
// Valid non-null004D9460 construction before receiver selection.
player_update_event_payload :: proc(input:Player_Update_Event_Input)->(event:[224]u8){
 event_store_u32(event[:],0,0xbc0)
 values:=[7]u32{input.club_id,input.source_id,input.name_values[0],input.name_values[1],input.name_values[2],input.prior_flags,u32(i8(input.player3f)>1)}
 slots:=[7]int{0,2,3,4,5,6,7}
 for value,j in values {event_store_u32(event[:],5+4*slots[j],value)}
 for value,j in input.date {event[0xcd+j]=value}
 event[0xd5]=input.date_flag
 return event
}

Player_Update_Record_Miss_Input :: struct {
 player:[80]u8,
 mapping:[80]u8,
 event:Player_Update_Event_Input,
 gate:Player_Record_Gate_Input,
 source59,source5b:u8,
 club_cf_is_source:bool,
}
Player_Update_Record_Miss_Result :: struct {
 player:[80]u8,mapping:[80]u8,event:[224]u8,
 gate:Player_Record_Gate_Result,
 recursive_updates,cleanup_calls:u32,
 cleanup_order:[7]u32,
}
// Continuous8672F8..8674D4 for an eligible player after veto=false/4F guard.
// Uses the real gate model and constructs the event before modifying player fields.
// Recursion re-enters867240 after4E.bit8 was cleared, so each nested update
// performs lookup/cache and exits before veto/gate/event. IDs and mapping stay stable.
player_update_record_miss :: proc(input:Player_Update_Record_Miss_Input)->(out:Player_Update_Record_Miss_Result,ok:bool){
 out.player=input.player;out.mapping=input.mapping
 if input.event.source_id>=8 || event_load_u32(out.player[:],0)!=input.event.source_id || event_load_u32(out.player[:],4)!=input.event.club_id || input.gate.source_id!=input.event.source_id || input.gate.output_present {return out,false}
 if input.club_cf_is_source && (!input.event.handler_present || input.event.handler_id!=i32(input.event.source_id)) {return out,false}
 if input.player[0x4e]&8==0 || input.player[0x49]!=0 || input.player[0x4f]&0xf0==0x70 {return out,false}
 flags:=event_load_u32(out.player[:],0x45)
 if flags!=0 && !input.club_cf_is_source {return out,false}
 out.gate,ok=player_record_gate(input.gate);if !ok || out.gate.found {return out,false}
 out.event,ok=player_update_event(input.event);if !ok {return out,false}
 player_update_record_tail(input,&out)
 return out,true
}
player_update_record_tail :: proc(input:Player_Update_Record_Miss_Input,out:^Player_Update_Record_Miss_Result){
 flags:=event_load_u32(out.player[:],0x45)
 out.player[0x4e]&=0xf7
 out.player[0x44]=input.source59+input.source5b+5
 if out.player[0x3e]>0 {out.player[0x3e]=0}
 if i8(out.player[0x3d])<15 {out.player[0x3d]=15}
 masks:=[7]u32{0x10,1,4,8,0x100,0x80,0x10000}
 for mask in masks {
  if flags&mask==0 {continue}
  flags&=~mask;event_store_u32(out.player[:],0x45,flags)
  out.recursive_updates+=1;out.cleanup_order[out.cleanup_calls]=mask;out.cleanup_calls+=1
  if event_load_u32(out.mapping[:],0x37)==mask {
   event_store_u32(out.mapping[:],0x27,0xffff_ffff);event_store_u32(out.mapping[:],0x37,0xffff_ffff)
  } else if event_load_u32(out.mapping[:],0x4b)==mask {
   event_store_u32(out.mapping[:],0x3b,0xffff_ffff);event_store_u32(out.mapping[:],0x4b,0xffff_ffff)
  }
 }
}
event_load_u32 :: proc(b:[]u8,offset:int)->u32{return u32(b[offset])|u32(b[offset+1])<<8|u32(b[offset+2])<<16|u32(b[offset+3])<<24}
event_store_u32 :: proc(b:[]u8,offset:int,value:u32){for j in 0..<4 {b[offset+j]=u8(value>>u32(j*8))}}
