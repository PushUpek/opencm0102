package records
import rng "../random"
Parent_Delivery_State :: struct {counter:u32,positions,unread:[16]u32,ring:[][223]u8}
Parent_Event_Delivered_Input :: struct {complete:Parent_Event_Complete_Input,active,primary,secondary:[16]u8}
Parent_Event_Delivered_Result :: struct {
 complete:Parent_Event_Complete_Result,final_message:[223]u8,
 deliveries:[2]Parent_Distribution_Result,writes:[2]u32,
}
// Continuous419840/419AD0 ->786780/7863F0 ->785D40. Two calls share
// the mutated223-byte message, counter, positions and previous records.
// Existing16x100 queues and actual zero human flags; formatter remains outside.
parent_event_delivered :: proc(input:Parent_Event_Delivered_Input,random:^rng.State,table:[]i32,state:^Parent_Delivery_State)->(out:Parent_Event_Delivered_Result,ok:bool){
 if len(state.ring)!=1600 {return out,false}
 out.complete,ok=parent_event_complete(input.complete,random,table)
 if !ok || out.complete.followup.count==0 {return out,ok}
 message:[223]u8;copy(message[:222],out.complete.followup.message[:])
 for call,k in out.complete.followup.calls[:out.complete.followup.count] {
  qi:Parent_Distribution_Queue_Input
  qi.distribution={call.kind==1,call.target,0,input.active,input.primary,input.secondary,message}
  qi.counter=state.counter;qi.positions=state.positions;qi.unread=state.unread
  for j in 0..<16 {
   pos:=state.positions[j];if pos>=100 {return out,false}
   previous:=(pos+99)%100;qi.previous[j]=state.ring[j*100+int(previous)];qi.destination[j]=state.ring[j*100+int(pos)]
  }
  delivered,delivery_ok:=parent_event_distribution_queue(qi);if !delivery_ok {return out,false}
  for j in 0..<16 {state.ring[j*100+int(state.positions[j])]=delivered.slots[j]}
  state.counter=delivered.counter;state.positions=delivered.positions;state.unread=delivered.unread
  message=delivered.distribution.message;out.deliveries[k]=delivered.distribution;out.writes[k]=delivered.post_calls
 }
 out.final_message=message
 return out,true
}
