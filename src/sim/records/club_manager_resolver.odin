package records

Club_Resolver_Node :: struct {
 id,nation_id,manager_token:u32,
 nation_present:bool,
 flag:u8,
}
Club_Manager_Resolution :: struct {manager_token:u32,flags:[4]u8}
// Whole 0053CA90 over a bounded allocated graph, actual mutating alternate
// lookup followed by original parent mapping. Null diagnostics/cycles reject.
club_manager_resolve :: proc(nodes:[]Club_Resolver_Node,pairs:[]Club_Alternate_Pair,eligible:[3]u32,lo,hi:u32)->(out:Club_Manager_Resolution,ok:bool){
 if len(nodes)<1||len(nodes)>4 {return out,false}
 for node,j in nodes {out.flags[j]=node.flag}
 slot:=0;seen:[4]bool
 for _ in 0..<4 {
  if seen[slot] {return out,false};seen[slot]=true
  node:=nodes[slot]
  if node.manager_token!=0 {out.manager_token=node.manager_token;return out,true}
  alternate:=club_alternate(node.id,node.nation_present,node.nation_id,eligible,1,out.flags[slot],0,pairs);out.flags[slot]=alternate.flag
  if alternate.found {
   if alternate.offset%581!=0||u64(alternate.offset/581)>=u64(len(nodes)) {return out,false}
   candidate:=nodes[int(alternate.offset/581)].manager_token
   if candidate!=0 {out.manager_token=candidate;return out,true}
  }
  if !club_record_upper_partition(node.id,lo,hi) {return out,true}
  if !node.nation_present {return out,false}
  parent:=u32((u64(node.nation_id)+u64(hi)+0x2_0000_0000-u64(lo)*2)&0xffff_ffff)
  if u64(parent)>=u64(len(nodes)) {return out,false}
  slot=int(parent)
 }
 return out,false
}
