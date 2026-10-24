package records

//004D9460→7861E0→785D40 for a current receiver, existing100-slot partition,
// actual classification-zeroBC0 and disabled formatting (word0/managerflag0).
player_event_queue_existing :: proc(input:Player_Update_Event_Input,position,unread,counter:u32,previous,destination:[223]u8)->(out:Notify_Queue_Result,ok:bool){
 if !input.handler_present || input.count<16 || input.handler_id<input.count-16 || input.handler_id>=input.count {return out,false}
 event:=player_update_event_payload(input);message:[223]u8
 for j in 0..<223 {message[j]=event[j]}
 return notify_queue_record_existing(position,unread,counter,message,previous,destination)
}
// Eligibility is the same bounded post-veto/4F contract as record-miss API;
// source itself is the clubCF receiver, permitting nonzero flags at real veto.
player_update_record_active :: proc(input:Player_Update_Record_Miss_Input,position,unread,counter:u32,previous,destination:[223]u8)->(out:Player_Update_Record_Miss_Result,queue:Notify_Queue_Result,ok:bool){
 out.player=input.player;out.mapping=input.mapping
 if !input.club_cf_is_source || input.event.source_id>=8 || input.event.handler_id!=i32(input.event.source_id) || event_load_u32(out.player[:],0)!=input.event.source_id || event_load_u32(out.player[:],4)!=input.event.club_id || input.gate.source_id!=input.event.source_id || input.gate.output_present {return out,queue,false}
 if input.player[0x4e]&8==0 || input.player[0x49]!=0 || input.player[0x4f]&0xf0==0x70 {return out,queue,false}
 out.gate,ok=player_record_gate(input.gate);if !ok || out.gate.found {return out,queue,false}
 queue,ok=player_event_queue_existing(input.event,position,unread,counter,previous,destination);if !ok {return out,queue,false}
 for j in 0..<223 {out.event[j]=queue.message[j]}
 player_update_record_tail(input,&out)
 return out,queue,true
}
