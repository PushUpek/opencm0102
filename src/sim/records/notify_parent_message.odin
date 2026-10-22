package records

// Route-0 policy (club,1,1,null,0). Ancestors in this bounded graph have
// no manager; an eligible root manager succeeds before parent traversal.
notify_parent_message :: proc(present:bool,root:Club_Notify_Input,nodes:[]Club_Parent_Node,input:Notify_Message_Input)->(out:Notify_Gated_Message,ok:bool){
 if u8(input.route)!=0 {return out,false}
 if !present {return out,true}
 if len(nodes)<1||len(nodes)>4||nodes[0].club_id!=root.club_id {return out,false}
 cutoff:=i32(u32((u64(root.global_count)+0xffff_fff0)&0xffff_ffff))
 if root.manager_present&&root.manager_id>=cutoff {
  out.message,ok=notify_message_payload(input)
  if !ok {return out,false}
  out.produced=true
  return out,true
 }
 slot:=0;seen:[4]bool
 for _ in 0..<4 {
  if seen[slot] {return out,false};seen[slot]=true
  node:=nodes[slot]
  if !club_record_upper_partition(u32(node.club_id),root.global_2350,root.global_235c) {return out,true}
  next:=u32((u64(u32(node.link_record_id))+u64(root.global_235c)+0x2_0000_0000-u64(root.global_2350)*2)&0xffff_ffff)
  if u64(next)>=u64(len(nodes)) {return out,false}
  slot=int(next)
 }
 return out,false
}
