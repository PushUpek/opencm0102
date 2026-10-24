package records

Notify_Queue_Creation :: struct {queue:Notify_Queue_Result,start,total,allocated_bytes,block_hash:u32}
// One new partition, with 0 or 100 prior slots. Allocator semantics are supplied
// by the caller; bytes newly allocated by the native oracle are fixed to A5.
notify_queue_create :: proc(old_total,counter:u32,input:[223]u8)->(out:Notify_Queue_Creation,ok:bool){
 if old_total!=0&&old_total!=100 {return out,false}
 slots:[100][223]u8
 for &slot in slots {for &b in slot {b=0xa5};recovery_put32(slot[214:],0);recovery_put32(slot[218:],1)}
 out.queue,ok=notify_queue_existing(0,0,counter,input,slots[99],slots[0])
 if !ok {return out,false}
 slots[0]=out.queue.slot
 out.start=old_total;out.total=old_total+100;out.allocated_bytes=out.total*223
 out.queue.next+=old_total
 h:u32=2166136261
 for slot in slots {for b in slot {h=u32(u64(h~u32(b))*16777619)}}
 out.block_hash=h
 return out,true
}
