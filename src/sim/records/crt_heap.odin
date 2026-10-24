package records
// CRT mode0 request/ownership contract. OS allocation outcomes and the user
// new-handler are explicit inputs; this model does not allocate game memory.
CRT_Heap_Event :: struct {kind,size,result:u32}
CRT_Heap_Result :: struct {success,old_live,preserved,count:u32,events:[16]CRT_Heap_Event}
crt_heap_contract :: proc(entry,size,old_size,budget,handler:u32)->(out:CRT_Heap_Result,ok:bool){
 if entry>3||handler>4 {return out,false}
 append_event :: proc(out:^CRT_Heap_Result,kind,size,result:u32){out.events[out.count]={kind,size,result};out.count+=1}
 if entry==3&&size==0 {append_event(&out,3,0,1);return out,true}
 if entry!=3&&size>0xffff_ffe0 {return out,true}
 attempts,callbacks:u32
 normalized:=size
 if size<=0xffff_ffe0 {normalized=(max(size,1)+15)&0xffff_fff0}
 retry:=entry==1||(handler>=1&&handler<=3)
 for {
  if size<=0xffff_ffe0 {
   attempts+=1
   success:=normalized<=1000000&&budget!=0xffff_ffff&&attempts>budget
   append_event(&out,entry==3?2:1,normalized,u32(success))
   if success {out.success=1;break}
  }
  if !retry||handler<2 {break}
  callbacks+=1
  result:u32
  if handler==3&&callbacks<=2 {result=1}
  if handler==4&&callbacks<=4 {result=0xffff_fff9}
  append_event(&out,4,entry==3?normalized:size,result)
  if result==0 {break}
 }
 if entry==3 {out.old_live=1-out.success;out.preserved=out.success!=0?min(size,old_size):old_size}
 return out,true
}
// Initialized mode2/3 pools, successful OS calls, one malloc/realloc/free.
// Class1 is a virtual small-block pool; class2 is the Windows heap.
CRT_Small_Result :: struct {initial_class,final_class,success,preserved,reservations,threshold,freed:u32}
crt_small_contract :: proc(mode,old_size,new_size:u32)->(out:CRT_Small_Result,ok:bool){
 if mode!=2&&mode!=3 {return out,false};out.threshold=mode==2?480:1016
 small:=old_size<=out.threshold;out.initial_class=small?1:2
 fits:=mode==2?((max(new_size,1)+15)&0xffff_fff0)<out.threshold:new_size<=out.threshold
 out.final_class=small&&fits?1:2
 if new_size==0 {out.final_class=0} else {out.success=1;out.preserved=min(old_size,new_size)}
 out.reservations=mode==2||small?1:0;out.freed=1
 return out,true
}
// Fresh initialization: injected OS failure1=HeapAlloc,2=reserve,3=commit.
CRT_Pool_Init :: struct {success,heap_calls,reserves,commits,releases:u32}
crt_pool_init_contract :: proc(mode,failure:u32)->(o:CRT_Pool_Init,ok:bool){
 if (mode!=2&&mode!=3)||failure>3 {return o,false}
 if mode==3 {o.heap_calls=1;o.success=u32(failure!=1)} else {
  o.reserves=1
  if failure!=2 {o.commits=1;if failure==3 {o.releases=1} else {o.success=1}}
 };return o,true
}
