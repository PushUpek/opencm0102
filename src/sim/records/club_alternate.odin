package records

Club_Alternate_Pair :: struct {left,right:u32}
Club_Alternate_Result :: struct {found:bool,offset:u32,flag:u8,direction:u32}
// 00540A50 successful/non-diagnostic domain. Returns raw address offset only;
// caller must validate allocation before dereferencing. Nation IDs are inputs
// from the initialized three globals, not assumed fixed game database IDs.
club_alternate :: proc(id:u32,nation_present:bool,nation_id:u32,eligible:[3]u32,required:u32,flag:u8,direction:u32,pairs:[]Club_Alternate_Pair)->(out:Club_Alternate_Result){
 out.flag=flag;out.direction=direction
 if !nation_present||required!=0&&flag==0 {return}
 if nation_id!=eligible[0]&&nation_id!=eligible[1]&&nation_id!=eligible[2] {return}
 for pair in pairs {
  if id==pair.left {
   out.direction=1
   if pair.right==0xffff_ffff {out.flag=0;return}
   out.found=true;out.offset=u32(u64(pair.right)*581);return
  }
 }
 for pair in pairs {
  if id==pair.right {
   out.direction=0
   if i32(pair.left)<0 {out.flag=0;return}
   out.found=true;out.offset=u32(u64(pair.left)*581);return
  }
 }
 return
}

// 0053CA90 composed with the actual alternate lookup (required=1, no direction
// output). A needed parent fallback is explicitly unsupported here.
club_alternate_resolve :: proc(id:u32,nation_present:bool,nation_id:u32,eligible:[3]u32,initial_flag:u8,pairs:[]Club_Alternate_Pair,root_manager:u32,target_managers:[]u32,lo,hi:u32)->(token:u32,flag:u8,ok:bool){
 flag=initial_flag
 if root_manager!=0 {return root_manager,flag,true}
 out:=club_alternate(id,nation_present,nation_id,eligible,1,flag,0,pairs);flag=out.flag
 if out.found {
  if out.offset%581!=0||u64(out.offset/581)>=u64(len(target_managers)) {return 0,flag,false}
  token=target_managers[int(out.offset/581)]
  if token!=0 {return token,flag,true}
 }
 if club_record_upper_partition(id,lo,hi) {return 0,flag,false}
 return 0,flag,true
}
