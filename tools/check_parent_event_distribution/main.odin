package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,j:int){fmt.eprintf("distribution mismatch case=%d offset=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 && len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 magic:=u32le(raw);queue:=magic==0x31514550
 if len(raw)!=12+12800*4370||(!queue && magic!=0x31504550)||u32le(raw[4:])!=12800||u32le(raw[8:])!=4370 {os.exit(2)};checked,calls,posts:=0,0,0
 for k in 0..<12800 {
  if selected>=0 && selected!=k {continue};checked+=1;b:=raw[12+k*4370:];v:[8]u32;for j in 0..<8 {v[j]=u32le(b[j*4:])}
  input:r.Parent_Distribution_Input;input.broadcast=v[2]!=0;input.target=v[3];input.fail_at=v[4]
  copy(input.active[:],b[32:48]);copy(input.primary[:],b[48:64]);copy(input.secondary[:],b[64:80]);copy(input.message[:],b[80:303])
  qi:r.Parent_Distribution_Queue_Input;qi.distribution=input;qi.counter=v[5];i:=u32(k%256)
  for j in 0..<16 {qi.positions[j]=(i*13+u32(j)*7)%100;qi.unread[j]=u32(k*3+j);for q in 0..<223 {qi.previous[j][q]=0xa5;qi.destination[j][q]=0xa5};previous:=v[5]~0x1234;if v[6]==0 {previous=v[5]+1};if v[6]==1 {previous=u32le(input.message[214:])};r.recovery_put32(qi.previous[j][214:],previous);r.recovery_put32(qi.destination[j][218:],v[7])}
  out:r.Parent_Distribution_Queue_Result;ok:=true
  if queue {out,ok=r.parent_event_distribution_queue(qi)} else {out.distribution=r.parent_event_distribution(input);out.counter=qi.counter;out.positions=qi.positions;out.unread=qi.unread;out.slots=qi.destination}
  if !ok||v[0]!=u32(k)||v[1]!=u32(k/256) {fail(k,0)}
  for value,j in out.distribution.message {if value!=b[303+j] {fail(k,303+j)}}
  for value,j in out.distribution.staff {off:=526+j*4;if value!=u32le(b[off:]) {fail(k,off)}}
  values:=[5]u32{out.distribution.count,out.distribution.result,out.counter,out.distribution.diagnostics,out.post_calls};for value,j in values {off:=590+j*4;if value!=u32le(b[off:]) {fail(k,off)}}
  for j in 0..<16 {values:=[3]u32{u32(j*100),u32(j*100)+out.positions[j],out.unread[j]};for value,q in values {off:=610+j*12+q*4;if value!=u32le(b[off:]) {fail(k,off)}};for value,q in out.slots[j] {off:=802+j*223+q;if value!=b[off] {fail(k,off)}}}
  calls+=int(out.distribution.count);posts+=int(out.post_calls)
 }
 if checked==0 {os.exit(1)};fmt.printf("cases=%d mismatches=0 selected=%d queue_writes=%d\n",checked,calls,posts)
}
