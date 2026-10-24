package records
import rng "../random"
// Active81 with route4, one active upper manager for count32 (none for16),
// existing100-slot queue shared by nestedBC0 and final2001 notifications.
notify_reaction_81_delivered :: proc(input:Notify_Active_Input,frame:Player_Update_Full_Input,state:^rng.State,table:[]i32,ring:[][223]u8)->(out:Notify_Active_Result,updates:Notify_Reaction_Updates,outer_slot:[223]u8,outer_writes:u32,ok:bool){
 if input.message.route!=4||len(ring)<100||(frame.count!=16&&frame.count!=32) {return}
 out,updates,ok=notify_reaction_81_full(input,frame,state,table);if !ok {return}
 if updates.position!=frame.position {ring[frame.position]=updates.slot}
 qs:Parent_Growing_Queue_State;qs.counter=updates.counter;qs.total=100;qs.ring=ring;for j in 0..<16 {qs.partitions[j]={0xffff_ffff,0xffff_ffff,0}};qs.partitions[0]={0,updates.position,updates.unread}
 selection:Parent_Distribution_Input;selection.broadcast=true;selection.active[0]=u8(frame.count==32);copy(selection.message[:222],out.message[:]);position:=updates.position
 delivery,delivery_ok:=parent_event_growing_queue(selection,false,0,&qs);if !delivery_ok {ok=false;return}
 outer_writes=delivery.writes;if outer_writes!=0 {outer_slot=ring[position]}
 updates.position=qs.partitions[0][1];updates.unread=qs.partitions[0][2];updates.counter=qs.counter;updates.slot=ring[frame.position]
 return
}
