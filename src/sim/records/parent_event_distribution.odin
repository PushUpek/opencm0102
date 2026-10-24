package records
Parent_Distribution_Input :: struct {
 broadcast:bool,target:u32,fail_at:u32,
 active,primary,secondary:[16]u8,
 message:[223]u8,
}
Parent_Distribution_Result :: struct {message:[223]u8,staff:[16]u32,count,result,diagnostics:u32}
parent_distribution_matches :: proc(input:Parent_Distribution_Input,index:int)->bool {
 if input.active[index]!=1 {return false}
 if input.broadcast {return true}
 return (input.primary[index]!=0 && u32(input.primary[index])==input.target) || (input.secondary[index]!=0 && u32(input.secondary[index])==input.target)
}
// Original786780/7863F0 selection. Fail_at is a controlled785D40 return
// boundary for routing-only tests, not an implemented native queue failure.
parent_event_distribution :: proc(input:Parent_Distribution_Input)->(out:Parent_Distribution_Result){
 out.message=input.message
 if !input.broadcast && input.target==0 {out.diagnostics=4;return}
 out.message[222]=2;if input.broadcast {out.message[222]=4}
 for j in 0..<16 {
  if !parent_distribution_matches(input,j) {continue}
  out.staff[out.count]=u32(j);out.count+=1
  if input.fail_at!=0 && out.count==input.fail_at {return}
 }
 if input.broadcast {out.result=1}
 return
}
Parent_Distribution_Queue_Input :: struct {
 distribution:Parent_Distribution_Input,counter:u32,
 positions,unread:[16]u32,previous,destination:[16][223]u8,
}
Parent_Distribution_Queue_Result :: struct {
 distribution:Parent_Distribution_Result,counter:u32,
 positions,unread:[16]u32,slots:[16][223]u8,post_calls:u32,
}
// Actual3013 classification is0 (784EB0 comparesBC5 at7852F6).
// Existing16 partitions of100 slots, real5FD210 human flags9A01==0.
parent_event_distribution_queue :: proc(input:Parent_Distribution_Queue_Input)->(out:Parent_Distribution_Queue_Result,ok:bool){
 out.counter=input.counter;out.positions=input.positions;out.unread=input.unread;out.slots=input.destination
 selection:=input.distribution;selection.fail_at=0
 out.distribution=parent_event_distribution(selection)
 message:=out.distribution.message
 for k in 0..<int(out.distribution.count) {
  j:=int(out.distribution.staff[k]);if input.positions[j]>=100 {return out,false}
  message[4]=0;recovery_put32(message[218:],0)
  id:=recovery_u32(message[214:]);if id==0 {out.counter+=1;id=out.counter;recovery_put32(message[214:],id)}
  previous:=input.previous[j];destination:=input.destination[j]
  if recovery_u32(previous[214:])==id {continue}
  if recovery_u32(destination[218:])==0 {out.unread[j]-=1}
  out.slots[j]=message;out.positions[j]=(input.positions[j]+1)%100;out.unread[j]+=1;out.post_calls+=1
 }
 out.distribution.message=message
 return out,true
}
