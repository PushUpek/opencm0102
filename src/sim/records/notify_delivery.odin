package records

Notify_Delivery :: struct {admitted:bool,queue:Notify_Queue_Result}
// Continuous direct-root gate/preparation -> existing route-0 queue.
notify_delivery_existing :: proc(present:bool,gate:Club_Notify_Input,input:Notify_Message_Input,position,unread,counter:u32,previous,destination:[223]u8)->(out:Notify_Delivery,ok:bool){
 out.queue.next=position;out.queue.unread=unread;out.queue.counter=counter;out.queue.slot=destination
 prepared,admit_ok:=notify_gated_message(present,gate,input)
 if !admit_ok {return out,false}
 if !prepared.produced {return out,true}
 message:[223]u8;copy(message[:222],prepared.message[:])
 out.queue,ok=notify_queue_existing(position,unread,counter,message,previous,destination)
 if !ok {return out,false}
 out.admitted=true
 return out,true
}
