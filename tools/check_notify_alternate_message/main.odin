package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+1312*466||u32le(raw)!=0x3441544e||u32le(raw[4:])!=1312||u32le(raw[8:] )!=466 {os.exit(2)}
 for k in 0..<1312 {
  b:=raw[12+k*466:];input:r.Notify_Message_Input;input.first=u32le(b[4:]);input.kind=u32le(b[8:]);input.route=u32le(b[12:]);input.extra=u32le(b[16:]);input.source_id=u32le(b[20:])
  for j in 0..<3 {input.names[j]=u32le(b[24+j*4:])}
  input.source_word10=u16(u32le(b[36:]));input.source_word12=u16(u32le(b[40:]));input.global_flag=u8(u32le(b[44:]));copy(input.current[:],b[48:56])
  nodes:[4]r.Club_Notify_Node;flags:[4]u8
  for j in 0..<4 {nodes[j]={i32(u32le(b[96+j*12:])),i32(u32le(b[100+j*12:])),u32le(b[104+j*12:])};flags[j]=b[236+j]}
  managers:[2]r.Club_Notify_Manager
  for j in 0..<2 {m:=b[144+j*28:];managers[j]={i32(u32le(m)),u32le(m[4:]),u32le(m[8:]),u8(u32le(m[12:])),u8(u32le(m[16:])),u32le(m[20:])!=0,i32(u32le(m[24:]))}}
  pairs:[82]r.Club_Alternate_Pair
  for j in 0..<82 {pairs[j]={u32(0x100000+j),u32(0x200000+j)}}
  selected:=int(u32le(b[208:]));profile:=int(u32le(b[212:]));if selected!=k/16||profile!=k%16 {os.exit(3)}
  pairs[selected]={u32le(b[216:]),u32le(b[220:])}
  if profile==8&&selected>0 {pairs[selected-1]={24,3}}
  if profile==13 {pairs[(selected+1)%82]={25,0xffff_ffff}}
  eligible:[3]u32;for j in 0..<3 {eligible[j]=u32le(b[224+j*4:])}
  out,ok:=r.notify_manager_message(nodes[:],managers[:],flags[:],pairs[:],eligible,32,8,32,input)
  if !ok||u32le(b)!=u32(k)||u32(out.produced)!=u32le(b[68:]) {fmt.eprintf("gated message metadata %d\n",k);os.exit(3)}
  if out.manager_token!=u32le(b[200:])||u32(out.produced)!=u32le(b[204:]) {fmt.eprintf("manager read %d\n",k);os.exit(3)}
  for j in 0..<4 {if out.flags[j]!=b[240+j] {os.exit(3)}}
  for j in 0..<222 {
   expected:=u8(0xa5);if out.produced {expected=out.message[j]}
   if expected!=b[244+j] {fmt.eprintf("gated message %d byte %d\n",k,j);os.exit(3)}
  }
 }
 fmt.println("cases=1312 alternate gate/resolver/message mismatches=0")
}
