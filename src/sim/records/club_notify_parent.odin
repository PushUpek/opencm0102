package records

Club_Parent_Node :: struct {club_id,link_record_id:i32}
// 0053B3D0's successful address arithmetic, modulo 32 bits. Nonnull source
// and initialized global base/presence are required by its original caller.
club_parent_address :: proc(base,link_record_id,global_2350,global_235c:u32)->u32 {
 index:=u32((u64(link_record_id)+u64(global_235c)+0x2_0000_0000-u64(global_2350)*2)&0xffff_ffff)
 return u32(u64(base)+u64(index)*581)
}

// Root may have a manager as in club_notify_immediate. Ancestors in this
// bounded graph have no manager. Other ancestor policy paths remain excluded.
club_notify_parent :: proc(root:Club_Notify_Input,nodes:[]Club_Parent_Node)->(notify,ok:bool){
 if len(nodes)<1||len(nodes)>4||nodes[0].club_id!=root.club_id {return false,false}
 threshold:=i32(u32((u64(root.global_count)+0xffff_fff0)&0xffff_ffff))
 if root.manager_present&&root.manager_id>=threshold {
  index:=i32(u32((u64(u32(root.manager_id))+0x1_0000_0010-u64(root.global_count))&0xffff_ffff))
  if index<0||int(index)>=root.allocated_manager_rows {return false,false}
  if root.manager_9ace==0&&root.manager_9a01==0 {return true,true}
 }
 slot:=0;seen:[4]bool
 for _ in 0..<4 {
  if seen[slot] {return false,false};seen[slot]=true
  node:=nodes[slot]
  if !club_record_upper_partition(u32(node.club_id),root.global_2350,root.global_235c) {return false,true}
  raw_index:=u32((u64(u32(node.link_record_id))+u64(root.global_235c)+0x2_0000_0000-u64(root.global_2350)*2)&0xffff_ffff)
  if u64(raw_index)>=u64(len(nodes)) {return false,false}
  slot=int(raw_index)
 }
 return false,false
}
