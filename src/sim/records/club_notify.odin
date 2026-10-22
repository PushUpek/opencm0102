package records

Club_Notify_Input :: struct {
 club_id,manager_id:i32,
 manager_present:bool,
 global_count,global_2350,global_235c:u32,
 allocated_manager_rows:int,
 manager_9ace,manager_9a01:u32,
}
// Whole 00600A50 for actual expiry arguments (club,0,1,null,0), bounded
// to immediate decisions. Parent-club traversal and diagnostics reject.
club_notify_immediate :: proc(input:Club_Notify_Input)->(notify,ok:bool){
 threshold:=i32(u32((u64(input.global_count)+0xffff_fff0)&0xffff_ffff))
 if input.manager_present&&input.manager_id>=threshold {
  index:=i32(u32((u64(u32(input.manager_id))+0x1_0000_0010-u64(input.global_count))&0xffff_ffff))
  if index<0||int(index)>=input.allocated_manager_rows {return false,false}
  if input.manager_9ace==0&&input.manager_9a01==0 {return true,true}
 }
 if club_record_upper_partition(u32(input.club_id),input.global_2350,input.global_235c) {return false,false}
 return false,true
}
