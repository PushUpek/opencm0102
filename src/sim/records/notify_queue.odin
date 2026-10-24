package records

Notify_Queue_Result :: struct {next,unread,counter:u32,message,slot:[223]u8,copied:bool}
// Route 0, present club with direct manager ID16/count32. Existing 100-slot
// partition, message2001 (classification byte0), manager flag0: no formatting.
notify_queue_existing :: proc(position,unread,counter:u32,message,previous,destination:[223]u8)->(out:Notify_Queue_Result,ok:bool){
 local_message:=message
 if recovery_u32(local_message[:])!=2001 {return out,false}
 return notify_queue_record_existing(position,unread,counter,message,previous,destination)
}
// Existing ring semantics shared by validated classification-zero2001 and3008.
notify_queue_record_existing :: proc(position,unread,counter:u32,message,previous,destination:[223]u8)->(out:Notify_Queue_Result,ok:bool){
 local_message:=message;local_previous:=previous;local_destination:=destination
 id_type:=recovery_u32(local_message[:])
 if position>=100 || (id_type!=2001 && id_type!=3008 && id_type!=3013) {return out,false}
 out.next=position;out.unread=unread;out.counter=counter;out.message=message;out.slot=destination
 out.message[222]=0;out.message[4]=0;recovery_put32(out.message[218:],0)
 id:=recovery_u32(out.message[214:])
 if id==0 {out.counter=u32(u64(counter)+1);id=out.counter;recovery_put32(out.message[214:],id)}
 if recovery_u32(local_previous[214:])==id {return out,true}
 if recovery_u32(local_destination[218:])==0 {out.unread=u32(u64(out.unread)+0xffff_ffff)}
 out.slot=out.message;out.next=(position+1)%100;out.unread=u32(u64(out.unread)+1);out.copied=true
 return out,true
}
