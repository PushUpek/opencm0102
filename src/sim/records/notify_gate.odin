package records

// 005FD210 with a present manager record. Out-of-range rows return zero;
// the gate ignores this result. Null-manager user fallback is not modeled.
notify_manager_flag :: proc(manager_id:i32,count:u32,rows:int,flag:u32)->u32 {
 index:=i32(u32((u64(u32(manager_id))+0x1_0000_0010-u64(count))&0xffff_ffff))
 if index<0||int(index)>=rows {return 0}
 return flag
}
// 007875E0 for direct-root resolution, including null-club early exit.
// Its nested policy uses (club,1,1,null,0), not the expiry tuple's flag=0.
notify_gate_direct :: proc(club_present:bool,input:Club_Notify_Input)->(admit,ok:bool){
 if !club_present {return false,true}
 cutoff:=i32(u32((u64(input.global_count)+0xffff_fff0)&0xffff_ffff))
 if input.manager_present&&input.manager_id>=cutoff {
  // Policy bypasses the manager-status tests. The subsequent flag read's
  // value (including zero/out-of-range) is discarded by original 007875E0.
  return true,true
 }
 if club_record_upper_partition(u32(input.club_id),input.global_2350,input.global_235c) {return false,false}
 return false,true
}
