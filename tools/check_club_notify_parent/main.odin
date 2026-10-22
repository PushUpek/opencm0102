package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4096*96||u32le(raw)!=0x31504243||u32le(raw[4:])!=4096||u32le(raw[8:])!=96 {os.exit(2)}
 for k in 0..<4096 {
  b:=raw[12+k*96:];root:r.Club_Notify_Input;root.club_id=i32(u32le(b[4:]));root.manager_present=u32le(b[8:])!=0;root.manager_id=i32(u32le(b[12:]));root.manager_9ace=u32le(b[16:]);root.manager_9a01=u32le(b[20:]);root.global_count=u32le(b[24:]);root.global_2350=u32le(b[28:]);root.global_235c=u32le(b[32:]);root.allocated_manager_rows=1
  nodes:[4]r.Club_Parent_Node
  for j in 0..<4 {
   nodes[j]={i32(u32le(b[48+j*8:])),i32(u32le(b[52+j*8:]))}
   address:=r.club_parent_address(0,u32(nodes[j].link_record_id),root.global_2350,root.global_235c)
   if address%581!=0||address/581+1!=u32le(b[80+j*4:]) {fmt.eprintf("parent address %d\n",k);os.exit(3)}
  }
  notify,ok:=r.club_notify_parent(root,nodes[:])
  if !ok||u32le(b)!=u32(k)||u32(notify)!=u32le(b[44:]) {fmt.eprintf("parent policy %d\n",k);os.exit(3)}
 }
 root:r.Club_Notify_Input;root.global_count=32;root.global_2350=8;root.global_235c=32;root.club_id=24
 nodes:=[1]r.Club_Parent_Node{{24,-16}}
 _,ok:=r.club_notify_parent(root,nodes[:]);if ok {os.exit(3)}
 nodes[0].link_record_id=0
 _,ok=r.club_notify_parent(root,nodes[:]);if ok {os.exit(3)}
 fmt.println("cases=4096 parent-chain policy/address mismatches=0")
}
