package records
import rng "../random"
Parent_Event_Grown_Result :: struct {
 complete:Parent_Event_Complete_Result,final_message:[223]u8,
 deliveries:[2]Parent_Distribution_Result,writes,allocations:[2]u32,
 allocation_count:u32,allocation_sizes:[16]u32,clears_delivery_global:bool,
 recovered_buffers:u32,access_fault:bool,fault_offset,fault_call:u32,
}
// Full parent through up to two distributors, preserving dynamically grown
// queue partitions, shared message and counter across both calls.
// allow_recovery opts into the validated second-route domain. An existing
// party reports an access fault only for a zero-based read below64KiB; higher
// addresses depend on process mappings and are rejected, not assumed to fault.
parent_event_grown :: proc(input:Parent_Event_Delivered_Input,random:^rng.State,table:[]i32,state:^Parent_Growing_Queue_State,fail_allocation_at:u32=0,allow_recovery:bool=false)->(out:Parent_Event_Grown_Result,ok:bool){
 out.complete,ok=parent_event_complete(input.complete,random,table)
 if !ok || out.complete.followup.count==0 {return out,ok}
 message:[223]u8;copy(message[:222],out.complete.followup.message[:])
 for call,k in out.complete.followup.calls[:out.complete.followup.count] {
  selection:=Parent_Distribution_Input{call.kind==1,call.target,0,input.active,input.primary,input.secondary,message}
  remaining:u32;if fail_allocation_at>out.allocation_count {remaining=fail_allocation_at-out.allocation_count}
  delivered,delivery_ok:=parent_event_growing_queue(selection,false,0,state,remaining,allow_recovery);if !delivery_ok {return out,false}
  out.clears_delivery_global=out.clears_delivery_global||delivered.clears_delivery_global
  out.deliveries[k]=delivered.distribution;out.writes[k]=delivered.writes;out.allocations[k]=delivered.allocation_count
  for size in delivered.allocation_sizes[:delivered.allocation_count] {if out.allocation_count>=16 {return out,false};out.allocation_sizes[out.allocation_count]=size;out.allocation_count+=1}
  out.recovered_buffers+=u32(delivered.recovered_buffer)
  message=delivered.distribution.message
  if delivered.access_fault {if delivered.fault_offset>=65536 {return out,false};out.access_fault=true;out.fault_offset=delivered.fault_offset;out.fault_call=u32(k+1);out.final_message=message;return out,true}
 }
 out.final_message=message
 return out,true
}
