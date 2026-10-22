package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4096*294||u32le(raw)!=0x314d544e||u32le(raw[4:])!=4096||u32le(raw[8:])!=294 {os.exit(2)}
 for k in 0..<4096 {
  b:=raw[12+k*294:];input:r.Notify_Message_Input;input.first=u32le(b[4:]);input.kind=u32le(b[8:]);input.route=u32le(b[12:]);input.extra=u32le(b[16:]);input.source_id=u32le(b[20:])
  for j in 0..<3 {input.names[j]=u32le(b[24+j*4:])}
  input.source_word10=u16(u32le(b[36:]));input.source_word12=u16(u32le(b[40:]));input.global_flag=u8(u32le(b[44:]));copy(input.current[:],b[48:56])
  message,ok:=r.notify_message_prepare(input)
  if !ok||u32le(b)!=u32(k)||u32le(b[68:])!=1 {fmt.eprintf("notify message metadata %d\n",k);os.exit(3)}
  for j in 0..<222 {if message[j]!=b[72+j] {fmt.eprintf("notify message %d byte %d\n",k,j);os.exit(3)}}
 }
 input:r.Notify_Message_Input;input.route=1;input.kind=77
 _,ok:=r.notify_message_prepare(input);if ok {os.exit(3)}
 input.kind=0;input.route=256
 _,ok=r.notify_message_prepare(input);if ok {os.exit(3)}
 fmt.println("cases=4096 message/handoff mismatches=0")
}
