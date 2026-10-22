package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4096*614||u32le(raw)!=0x31484552||u32le(raw[4:])!=4096||u32le(raw[8:])!=614 {os.exit(2)}
 for k in 0..<4096 {
  b:=raw[12+k*614:];input:r.Recovery_Expiry_Input;input.id=i32(u32le(b[8:]));input.record_count=i32(u32le(b[12:]));input.injury_count=3;input.flag=u32le(b[20:]);input.club_present=u32le(b[24:])!=0
  copy(input.row[:],b[40:71]);copy(input.injury[:],b[102:150]);history:r.Injury_History;history.length=int(u32le(b[28:]));copy(history.bytes[:],b[198:406])
  // Row offsets own history identity; these caller values are deliberately ignored.
  history.head= -123;history.tail= -456
  out,ok:=r.recovery_expiry_history(input,history)
  if !ok||u32le(b)!=u32(k)||u32(out.archived)!=u32le(b[36:])||out.history.length!=int(u32le(b[32:])) {fmt.eprintf("expiry-history metadata %d\n",k);os.exit(3)}
  for j in 0..<31 {if out.row[j]!=b[71+j] {fmt.eprintf("expiry-history row %d\n",k);os.exit(3)}}
  for j in 0..<48 {if out.injury[j]!=b[150+j] {fmt.eprintf("expiry-history injury %d\n",k);os.exit(3)}}
  for j in 0..<208 {if out.history.bytes[j]!=b[406+j] {fmt.eprintf("expiry-history file %d\n",k);os.exit(3)}}
 }
 input:r.Recovery_Expiry_Input;input.id=0;input.record_count=1;input.injury_count=1;input.injury[0]=1
 for j in 20..<28 {input.row[j]=255}
 history:r.Injury_History
 _,ok:=r.recovery_expiry_history(input,history);if !ok {os.exit(3)}
 input.club_present=true;input.flag=1
 _,ok=r.recovery_expiry_history(input,history);if ok {os.exit(3)}
 input.flag=0;input.id= -1
 _,ok=r.recovery_expiry_history(input,history);if ok {os.exit(3)}
 input.id=0;history.length=208
 _,ok=r.recovery_expiry_history(input,history);if ok {os.exit(3)}
 fmt.println("cases=4096 continuous expiry/history mismatches=0")
}
