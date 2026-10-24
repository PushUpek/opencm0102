package records

Recovery_Expiry_Routed :: struct {expiry:Recovery_Expiry_History_Result,creation:Notify_Queue_Creation,prepared:Notify_Manager_Message}
// Successful bounded expiry with parent policy and alternate recipient resolution.
// Successful allocation domain: old_total0 or100. Archive uses the original injury; notification precedes invalidation.
recovery_expiry_routed :: proc(input:Recovery_Expiry_Input,history:Injury_History,nodes:[]Club_Notify_Node,managers:[]Club_Notify_Manager,flags:[]u8,pairs:[]Club_Alternate_Pair,eligible:[3]u32,source:Notify_Message_Input,old_total,counter:u32)->(out:Recovery_Expiry_Routed,ok:bool){
 if len(nodes)<1||len(nodes)>4||len(flags)!=len(nodes) {return out,false}
 for flag,j in flags {out.prepared.flags[j]=flag}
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
  admit,policy_ok:=club_notify_manager_chain(nodes,managers,32,8,32);if !policy_ok {return out,false}
  if admit {
   message:=source;message.source_id=u32(input.id);message.first=1;message.kind=u32(out.expiry.injury[0]);message.route=0;message.extra=0
   out.prepared,ok=notify_manager_message(nodes,managers,flags,pairs,eligible,32,8,32,message)
   if !ok {return out,false}
   if out.prepared.produced&&nodes[0].manager_token!=0 {
    token:=nodes[0].manager_token;if u64(token)>u64(len(managers)) {return out,false}
    if managers[int(token)-1].id>=16 {
     payload:[223]u8;copy(payload[:222],out.prepared.message[:])
     out.creation,ok=notify_queue_create(old_total,counter,payload);if !ok {return out,false}
    }
   }
  }
 }
 out.expiry.injury[0]=0xff;recovery_put32(out.expiry.row[14:],0xffff_ffff)
 return out,true
}
