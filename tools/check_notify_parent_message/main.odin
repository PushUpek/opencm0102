package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4096*350||u32le(raw)!=0x3250544e||u32le(raw[4:])!=4096||u32le(raw[8:] )!=350 {os.exit(2)}
 for k in 0..<4096 {
  b:=raw[12+k*350:];input:r.Notify_Message_Input;input.first=u32le(b[4:]);input.kind=u32le(b[8:]);input.route=u32le(b[12:]);input.extra=u32le(b[16:]);input.source_id=u32le(b[20:])
  for j in 0..<3 {input.names[j]=u32le(b[24+j*4:])}
  input.source_word10=u16(u32le(b[36:]));input.source_word12=u16(u32le(b[40:]));input.global_flag=u8(u32le(b[44:]));copy(input.current[:],b[48:56])
  gate:r.Club_Notify_Input;gate.club_id=i32(u32le(b[72:]));gate.manager_present=u32le(b[76:])!=0;gate.manager_id=i32(u32le(b[80:]));gate.manager_9ace=u32le(b[84:]);gate.manager_9a01=u32le(b[88:]);gate.global_count=u32le(b[92:]);gate.global_2350=8;gate.global_235c=32;gate.allocated_manager_rows=1
  nodes:[4]r.Club_Parent_Node
  for j in 0..<4 {nodes[j]={i32(u32le(b[96+j*8:])),i32(u32le(b[100+j*8:]))}}
  out,ok:=r.notify_parent_message(u32le(b[56:])!=0,gate,nodes[:],input)
  if !ok||u32le(b)!=u32(k)||u32(out.produced)!=u32le(b[68:]) {fmt.eprintf("gated message metadata %d\n",k);os.exit(3)}
  for j in 0..<222 {
   expected:=u8(0xa5);if out.produced {expected=out.message[j]}
   if expected!=b[128+j] {fmt.eprintf("gated message %d byte %d\n",k,j);os.exit(3)}
  }
 }
 fmt.println("cases=4096 parent gate/message mismatches=0")
}
