package records
Parent_Growing_Queue_State :: struct {counter,total:u32,partitions:[16][3]u32,ring:[][223]u8,buffer_lost:bool}
Parent_Growing_Queue_Result :: struct {distribution:Parent_Distribution_Result,writes,allocation_count:u32,allocation_sizes:[16]u32,clears_delivery_global:bool,recovered_buffer,access_fault:bool,fault_offset,abandoned_slots:u32}
// Actual3013 path of785D40, including fresh100-slot partitions. The caller
// supplies capacity. The caller supplies the allocator fill byte (defaultA5);
// first-allocation failures are also checked against original mode0 CRT.
// Optional allocation_images supplies one full image per allocation attempt
// within this call (including failed attempts); it overrides allocation_image.
// message_slot aliases one whole223-byte live ring slot. Resizing requires
// an explicit guarantee of one successful address-stable allocation; moving
// or lost buffers are outside this alias contract.
// buffer_lost preserves owner storage but forbids another modeled queue call.
parent_event_growing_queue :: proc(input:Parent_Distribution_Input,direct:bool,direct_staff:u32,state:^Parent_Growing_Queue_State,fail_allocation_at:u32=0,allow_recovery:bool=false,allocation_fill:u8=0xa5,allocation_image:[]u8=nil,allocation_images:[][]u8=nil,message_slot:i32= -1,alias_resize_in_place:bool=false)->(out:Parent_Growing_Queue_Result,ok:bool){
 if state.buffer_lost&&state.total<100 {return out,false}
 if state.buffer_lost&&!allow_recovery {return out,false}
 if len(state.ring)<int(state.total) || state.total%100!=0 || direct_staff>=16 {return out,false}
 message_input:=input
 if message_slot< -1 {return out,false}
 if message_slot>=0 {
  if state.buffer_lost||u32(message_slot)>=state.total {return out,false}
  message_input.message=state.ring[message_slot]
  if recovery_u32(message_input.message[:])!=3013 {return out,false}
 }
 if direct {out.distribution.message=message_input.message;out.distribution.staff[0]=direct_staff;out.distribution.count=1;out.distribution.result=1} else {selection:=message_input;selection.fail_at=0;out.distribution=parent_event_distribution(selection)}
 out.clears_delivery_global=!direct&&!input.broadcast&&input.target==0
 message:=out.distribution.message
 if message_slot>=0 {
  // Resizing could invalidate the native message pointer. This bounded
  // alias path accepts existing partitions, or one explicitly guaranteed
  // in-place successful resize. A moving allocation remains outside contract.
  missing:u32;for staff in out.distribution.staff[:out.distribution.count] {if state.partitions[staff][0]==0xffff_ffff {missing+=1}}
  if missing!=0&&(!alias_resize_in_place||missing!=1||fail_allocation_at!=0||allow_recovery||state.total+100>u32(len(state.ring))) {return out,false}
  state.ring[message_slot]=message
 }
 for j32,attempt_index in out.distribution.staff[:out.distribution.count] {
  j:=int(j32);p:=&state.partitions[j]
  message[4]=0;recovery_put32(message[218:],0)
  if p[0]==0xffff_ffff {
   image:=allocation_image
   if len(allocation_images)!=0 {if int(out.allocation_count)>=len(allocation_images) {return out,false};image=allocation_images[out.allocation_count]}
   if state.total+100>u32(len(state.ring))||(len(image)!=0&&u64(len(image))<u64(state.total+100)*223) {return out,false}
   p[0]=state.total;p[1]=state.total;state.total+=100
   out.allocation_sizes[out.allocation_count]=state.total*223;out.allocation_count+=1
   if fail_allocation_at!=0&&out.allocation_count==fail_allocation_at {
    state.buffer_lost=true;out.clears_delivery_global=true
    out.distribution.count=u32(attempt_index+1)
    for &staff in out.distribution.staff[out.distribution.count:] {staff=0}
    out.distribution.result=0;out.distribution.diagnostics+=4;out.distribution.message=message
    return out,true
   }
   if state.buffer_lost {
    out.recovered_buffer=true;out.abandoned_slots=state.total-200
    for &slot,index in state.ring[:state.total] {for &b,j in slot {b=len(image)==0?allocation_fill:image[index*223+j]}}
    state.buffer_lost=false
   }
   for index in p[0]..<state.total {slot:=&state.ring[index];for &b,j in slot {b=len(image)==0?allocation_fill:image[int(index)*223+j]};recovery_put32(slot[214:],0);recovery_put32(slot[218:],1)}
  }
  if p[1]<p[0] || p[1]>=p[0]+100 {return out,false}
  id:=recovery_u32(message[214:]);if id==0 {state.counter+=1;id=state.counter;recovery_put32(message[214:],id)}
  if message_slot>=0 {state.ring[message_slot]=message}
  previous:=p[1]-1;if p[1]==p[0] {previous=p[0]+99}
  if state.buffer_lost {
   out.access_fault=true;out.fault_offset=previous*223+214;out.distribution.count=u32(attempt_index+1)
   for &staff in out.distribution.staff[out.distribution.count:] {staff=0}
   out.distribution.message=message;return out,true
  }
  if recovery_u32(state.ring[previous][214:])==id {continue}
  if recovery_u32(state.ring[p[1]][218:])==0 {p[2]-=1}
  state.ring[p[1]]=message;p[1]+=1;if p[1]==p[0]+100 {p[1]=p[0]};p[2]+=1;out.writes+=1
 }
 out.distribution.message=message
 return out,true
}
parent_queue_block_hash :: proc(slots:[][223]u8)->u32 {
 h:u32=2166136261
 for slot in slots {for b in slot {h=(h~u32(b))*16777619}}
 return h
}
