package records

Notify_Manager_Message :: struct {
 produced:bool,
 manager_token:u32,
 flags:[4]u8,
 message:[222]u8,
}
// 007875E0's actual nested tuple (club,1,1,null,0). Status words are
// bypassed, but ancestor policy helpers still apply after the first hop.
notify_manager_gate :: proc(nodes:[]Club_Notify_Node,managers:[]Club_Notify_Manager,count,lo,hi:u32)->(admit,ok:bool){
 if len(nodes)<1||len(nodes)>4 {return false,false}
 slot:=0;selected:u32;initial:=true;seen:[4]bool
 for _ in 0..<4 {
  if seen[slot] {return false,false};seen[slot]=true
  node:=nodes[slot]
  if selected==0 {selected=node.manager_token}
  if node.manager_token!=0&&node.manager_token==selected {
   if u64(selected)>u64(len(managers)) {return false,false}
   manager:=managers[int(selected)-1]
   cutoff:=i32(u32((u64(count)+0xffff_fff0)&0xffff_ffff))
   if manager.id>=cutoff {
    if initial {return true,true}
    index:=i32(u32((u64(u32(manager.id))+0x1_0000_0010-u64(count))&0xffff_ffff))
    if index<0||int(index)>=len(managers)||index!=i32(selected)-1 {return false,false}
    class_cutoff:=i32(u32((u64(hi)+0x2_0000_0000-u64(lo)*2)&0xffff_ffff))
    if node.club_id>=class_cutoff {
     if !(manager.relation_present&&manager.relation_value<400)&&manager.flag_9a06!=0 {return true,true}
    }else if manager.flag_9a05!=0 {return true,true}
   }
  }
  if !club_record_upper_partition(u32(node.club_id),lo,hi) {return false,true}
  next:=u32((u64(u32(node.link_record_id))+u64(hi)+0x2_0000_0000-u64(lo)*2)&0xffff_ffff)
  if u64(next)>=u64(len(nodes)) {return false,false}
  slot=int(next);initial=false
 }
 return false,false
}
// Policy and resolver consume the same graph. Resolver output is observed by
// the native gate's flag-read call; that read's return value is discarded.
notify_manager_message :: proc(nodes:[]Club_Notify_Node,managers:[]Club_Notify_Manager,flags:[]u8,pairs:[]Club_Alternate_Pair,eligible:[3]u32,count,lo,hi:u32,input:Notify_Message_Input)->(out:Notify_Manager_Message,ok:bool){
 if u8(input.route)!=0||len(flags)!=len(nodes)||len(nodes)>4 {return out,false}
 for flag,j in flags {out.flags[j]=flag}
 admit,gate_ok:=notify_manager_gate(nodes,managers,count,lo,hi)
 if !gate_ok {return out,false}
 if !admit {return out,true}
 resolver_nodes:[4]Club_Resolver_Node
 for node,j in nodes {resolver_nodes[j]={id=u32(node.club_id),nation_id=u32(node.link_record_id),manager_token=node.manager_token,nation_present=true,flag=flags[j]}}
 resolution,resolved:=club_manager_resolve(resolver_nodes[:len(nodes)],pairs,eligible,lo,hi)
 if !resolved||resolution.manager_token==0||u64(resolution.manager_token)>u64(len(managers)) {return out,false}
 out.manager_token=resolution.manager_token;out.flags=resolution.flags
 out.message,ok=notify_message_payload(input)
 if !ok {return out,false}
 out.produced=true
 return out,true
}
