package records

Player_Event_Post_Input :: struct {
 manager_flag:u32,global_word:u16,
 secondary_kind:u8, //0 absent,1 aliases source club,2 distinct valid club
 secondary_club_id:u32,policy_threshold:i32, // Original globalAE235C−2*globalAE2350, nonoverflowing.
}
Player_Event_Post_Result :: struct {
 calls,render_calls,policy_calls:u32,text_head:u8,
 club_tokens:[2]u32,policy_values:[2]u32,renderer_results:[2]u32,
}
// ActualBC0 renderer782B70 returns0: clears scratch[0], callback stays null,
// and784100 returns before template/callback-specific processing.
player_event_post_bc0 :: proc(source_id,club_id:u32,copied:bool,input:Player_Event_Post_Input,initial_text:u8)->(out:Player_Event_Post_Result,ok:bool){
 out.text_head=initial_text
 if source_id>=8 || club_id>=4 || input.secondary_kind>2 || (input.secondary_kind==2 && input.secondary_club_id>=4) {return out,false}
 if copied && (input.manager_flag!=0 || input.global_word!=0) {
  out.calls=1;if input.secondary_kind!=0 {out.calls+=1}
  out.render_calls=out.calls;out.policy_calls=out.calls;out.text_head=0
  for j in 0..<int(out.calls) {
   out.club_tokens[j]=1
   if j==1 && input.secondary_kind==2 {out.club_tokens[j]=2}
   policy_club:=club_id;if j==1 && input.secondary_kind==2 {policy_club=input.secondary_club_id}
   out.policy_values[j]=u32(i32(policy_club)>=input.policy_threshold)
  }
 }
 return out,true
}
player_event_queue_post_existing :: proc(event:Player_Update_Event_Input,post:Player_Event_Post_Input,position,unread,counter:u32,previous,destination:[223]u8,initial_text:u8)->(queue:Notify_Queue_Result,after:Player_Event_Post_Result,ok:bool){
 queue,ok=player_event_queue_existing(event,position,unread,counter,previous,destination);if !ok {return queue,after,false}
 after,ok=player_event_post_bc0(event.source_id,event.club_id,queue.copied,post,initial_text)
 return queue,after,ok
}
// Queue insertion and optional postprocessing precede86731E's player tail.
player_update_record_active_post :: proc(input:Player_Update_Record_Miss_Input,post:Player_Event_Post_Input,position,unread,counter:u32,previous,destination:[223]u8,initial_text:u8)->(out:Player_Update_Record_Miss_Result,queue:Notify_Queue_Result,after:Player_Event_Post_Result,ok:bool){
 out.player=input.player;out.mapping=input.mapping
 if !input.club_cf_is_source || input.event.source_id>=8 || input.event.handler_id!=i32(input.event.source_id) || event_load_u32(out.player[:],0)!=input.event.source_id || event_load_u32(out.player[:],4)!=input.event.club_id || input.gate.source_id!=input.event.source_id || input.gate.output_present {return out,queue,after,false}
 if input.player[0x4e]&8==0 || input.player[0x49]!=0 || input.player[0x4f]&0xf0==0x70 {return out,queue,after,false}
 out.gate,ok=player_record_gate(input.gate);if !ok || out.gate.found {return out,queue,after,false}
 queue,after,ok=player_event_queue_post_existing(input.event,post,position,unread,counter,previous,destination,initial_text);if !ok {return out,queue,after,false}
 for j in 0..<223 {out.event[j]=queue.message[j]}
 player_update_record_tail(input,&out)
 return out,queue,after,true
}
