package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=672+1312*124||u32le(raw)!=0x31524d43||u32le(raw[4:])!=1312||u32le(raw[8:])!=124||u32le(raw[12:])!=82 {os.exit(2)}
 baseline:[82]r.Club_Alternate_Pair
 for j in 0..<82 {baseline[j]={u32le(raw[16+j*8:]),u32le(raw[20+j*8:])}}
 for k in 0..<1312 {
  b:=raw[672+k*124:];pairs:=baseline;selected:=int(u32le(b[4:]));profile:=u32le(b[8:]);if selected>=82 {os.exit(3)}
  pairs[selected]={u32le(b[12:]),u32le(b[16:])}
  if profile==14&&selected>0 {pairs[selected-1]={24,1}}
  eligible:=[3]u32{u32le(b[20:]),u32le(b[24:]),u32le(b[28:])}
  nodes:[4]r.Club_Resolver_Node
  for j in 0..<4 {at:=32+j*20;nodes[j]={u32le(b[at:]),u32le(b[at+4:]),u32le(b[at+8:]),u32le(b[at+12:])!=0,u8(u32le(b[at+16:]))}}
  out,ok:=r.club_manager_resolve(nodes[:],pairs[:],eligible,0,0)
  if !ok||u32le(b)!=u32(k)||out.manager_token!=u32le(b[112:]) {fmt.eprintf("manager resolver %d\n",k);os.exit(3)}
  for j in 0..<4 {if out.flags[j]!=b[116+j] {fmt.eprintf("resolver flag %d node %d\n",k,j);os.exit(3)}}
  if u32le(b[120:])!=1 {os.exit(3)}
 }
 nodes:=[1]r.Club_Resolver_Node{{0,0,0,true,1}};pairs:[0]r.Club_Alternate_Pair
 _,ok:=r.club_manager_resolve(nodes[:],pairs[:],{1,2,3},0,0);if ok {os.exit(3)}
 fmt.println("cases=1312 continuous manager-resolver/flags mismatches=0")
}
