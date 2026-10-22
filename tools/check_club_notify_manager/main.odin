package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+8192*112||u32le(raw)!=0x314d4243||u32le(raw[4:])!=8192||u32le(raw[8:])!=112 {os.exit(2)}
 for k in 0..<8192 {
  b:=raw[12+k*112:];nodes:[3]r.Club_Notify_Node;managers:[2]r.Club_Notify_Manager
  for j in 0..<3 {at:=20+j*12;nodes[j]={i32(u32le(b[at:])),i32(u32le(b[at+4:])),u32le(b[at+8:])}}
  for j in 0..<2 {at:=56+j*28;managers[j]={i32(u32le(b[at:])),u32le(b[at+4:]),u32le(b[at+8:]),u8(u32le(b[at+12:])),u8(u32le(b[at+16:])),u32le(b[at+20:])!=0,i32(u32le(b[at+24:]))}}
  notify,ok:=r.club_notify_manager_chain(nodes[:],managers[:],32,8,32)
  if !ok||u32le(b)!=u32(k)||u32(notify)!=u32le(b[16:]) {fmt.eprintf("manager chain mismatch %d\n",k);os.exit(3)}
 }
 nodes:=[1]r.Club_Notify_Node{{24,-16,0}};managers:[1]r.Club_Notify_Manager
 _,ok:=r.club_notify_manager_chain(nodes[:],managers[:],32,8,32);if ok {os.exit(3)}
 nodes[0].manager_token=1;managers[0].id=17
 _,ok=r.club_notify_manager_chain(nodes[:],managers[:],32,8,32);if ok {os.exit(3)}
 fmt.println("cases=8192 manager-chain policy mismatches=0")
}
