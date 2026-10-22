package records

Club_Notify_Node :: struct {club_id,link_record_id:i32,manager_token:u32}
Club_Notify_Manager :: struct {
 id:i32,
 flags_9ace,flags_9a01:u32,
 flag_9a05,flag_9a06:u8,
 relation_present:bool,
 relation_value:i32,
}
// Actual expiry arguments, bounded allocated graph. Tokens encode pointer
// identity: the selected manager persists across parent-club traversal.
club_notify_manager_chain :: proc(nodes:[]Club_Notify_Node,managers:[]Club_Notify_Manager,count,lo,hi:u32)->(notify,ok:bool){
 if len(nodes)<1||len(nodes)>4 {return false,false}
 slot:=0;selected:u32;initial_flag:=true;seen:[4]bool
 for _ in 0..<4 {
  if seen[slot] {return false,false};seen[slot]=true
  node:=nodes[slot]
  if selected==0 {selected=node.manager_token}
  if node.manager_token!=0&&node.manager_token==selected {
   if u64(selected)>u64(len(managers)) {return false,false}
   manager:=managers[int(selected)-1]
   cutoff:=i32(u32((u64(count)+0xffff_fff0)&0xffff_ffff))
   if manager.id>=cutoff {
    index:=i32(u32((u64(u32(manager.id))+0x1_0000_0010-u64(count))&0xffff_ffff))
    if index<0||int(index)>=len(managers) {return false,false}
    // This value model binds each token to the corresponding raw table row.
    if index!=i32(selected)-1 {return false,false}
    if manager.flags_9ace==0&&manager.flags_9a01==0 {
     if initial_flag {return true,true}
     class_cutoff:=i32(u32((u64(hi)+0x2_0000_0000-u64(lo)*2)&0xffff_ffff))
     if node.club_id>=class_cutoff {
      if !(manager.relation_present&&manager.relation_value<400)&&manager.flag_9a06!=0 {return true,true}
     }else if manager.flag_9a05!=0 {return true,true}
    }
   }
  }
  if !club_record_upper_partition(u32(node.club_id),lo,hi) {return false,true}
  next:=u32((u64(u32(node.link_record_id))+u64(hi)+0x2_0000_0000-u64(lo)*2)&0xffff_ffff)
  if u64(next)>=u64(len(nodes)) {return false,false}
  slot=int(next);initial_flag=false
 }
 return false,false
}
