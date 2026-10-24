package records

Recovery_Expiry_Creation :: struct {expiry:Recovery_Expiry_History_Result,creation:Notify_Queue_Creation,admitted:bool}
// Successful bounded file-list expiry, direct-root policy and new queue partition.
// Successful allocation domain: old_total0 or100. Archive uses the original injury; notification precedes invalidation.
recovery_expiry_delivery_create :: proc(input:Recovery_Expiry_Input,history:Injury_History,gate:Club_Notify_Input,source:Notify_Message_Input,old_total,counter:u32)->(out:Recovery_Expiry_Creation,ok:bool){
 out.expiry.row=input.row;out.expiry.injury=input.injury;out.expiry.history=history
 out.creation.start=0xffff_ffff;out.creation.total=old_total;out.creation.queue.next=0xffff_ffff;out.creation.queue.counter=counter
 for &b in out.creation.queue.slot {b=0xa5}

 if input.id>=input.record_count {return out,true}
 if input.id<0 {return out,false}
 index:=i32(recovery_u32(out.expiry.row[14:]));if index== -1 {return out,true}
 if index<0||int(index)>=input.injury_count {return out,false}
 if out.expiry.injury[0]!=0x51 {
  h:=history;h.head=i32(recovery_u32(out.expiry.row[20:]));h.tail=i32(recovery_u32(out.expiry.row[24:]))
  h,ok=injury_history_add(h,out.expiry.injury);if !ok {return out,false}
  out.expiry.history=h;out.expiry.archived=true
  recovery_put32(out.expiry.row[20:],u32(h.head));recovery_put32(out.expiry.row[24:],u32(h.tail))
 }
 if input.flag!=0&&input.club_present {
  admit,policy_ok:=club_notify_immediate(gate);if !policy_ok {return out,false}
  if admit {
   message:=source;message.source_id=u32(input.id);message.first=1;message.kind=u32(out.expiry.injury[0]);message.route=0;message.extra=0
   prepared,gate_ok:=notify_gated_message(true,gate,message);if !gate_ok {return out,false}
   if prepared.produced {
    payload:[223]u8;copy(payload[:222],prepared.message[:])
    out.creation,ok=notify_queue_create(old_total,counter,payload);if !ok {return out,false}
    out.admitted=true
   }
  }
 }
 out.expiry.injury[0]=0xff;recovery_put32(out.expiry.row[14:],0xffff_ffff)
 return out,true
}
