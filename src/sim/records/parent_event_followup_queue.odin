package records
Parent_Followup_Queue_Result :: struct {
 followup:Parent_Event_Followup_Result,final_message:[223]u8,
 deliveries:[2]Parent_Distribution_Result,writes:[2]u32,
 allocation_count:u32,allocation_sizes:[16]u32,
 calls_completed,blocked_call:u32,clears_delivery_global:bool,
}
// Continuous419AD0 -> distributors -> queue. A lost buffer permits only a
// later route with no enqueue (including a NULL-target diagnostic). A route
// selecting any recipient after loss is outside this executable contract.
parent_event_followup_queue :: proc(input:Parent_Event_Followup_Input,active,primary,secondary:[16]u8,state:^Parent_Growing_Queue_State,fail_allocation_at:u32=0)->(out:Parent_Followup_Queue_Result,ok:bool){
 out.followup=parent_event_followup(input)
 message:[223]u8;copy(message[:222],out.followup.message[:])
 for call,k in out.followup.calls[:out.followup.count] {
  selection:=Parent_Distribution_Input{call.kind==1,call.target,0,active,primary,secondary,message}
  delivered:Parent_Growing_Queue_Result
  if state.buffer_lost {
   delivered.distribution=parent_event_distribution(selection)
   delivered.clears_delivery_global=!selection.broadcast&&selection.target==0
   if delivered.distribution.count!=0 {out.blocked_call=u32(k+1);out.final_message=message;return out,false}
  } else {
   remaining_failure:u32;if fail_allocation_at>out.allocation_count {remaining_failure=fail_allocation_at-out.allocation_count}
   delivery_ok:bool;delivered,delivery_ok=parent_event_growing_queue(selection,false,0,state,remaining_failure)
   if !delivery_ok {return out,false}
  }
  out.deliveries[k]=delivered.distribution;out.writes[k]=delivered.writes;out.clears_delivery_global=out.clears_delivery_global||delivered.clears_delivery_global
  for size in delivered.allocation_sizes[:delivered.allocation_count] {if out.allocation_count>=16 {return out,false};out.allocation_sizes[out.allocation_count]=size;out.allocation_count+=1}
  message=delivered.distribution.message;out.calls_completed+=1
 }
 out.final_message=message
 return out,true
}
