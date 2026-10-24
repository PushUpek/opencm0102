package main
import "core:os"
import "core:fmt"
import "core:mem"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,off:int){fmt.eprintf("after loss case=%d offset=%d\n",k,off);os.exit(3)}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+640*9404 {os.exit(2)};if u32le(raw)!=0x31414c51||u32le(raw[4:])!=640||u32le(raw[8:])!=9404 {os.exit(2)}
 ring:=make([][223]u8,3200);defer delete(ring)
 for k in 0..<640 {if selected>=0&&k!=selected {continue};
  b:=raw[12+k*9404:];v:[6]u32;for j in 0..<6 {v[j]=u32le(b[j*4:])};if v[0]!=u32(k)||v[1]!=u32(k/320) {fail(k,0)}
  state:r.Parent_Growing_Queue_State;state.total=v[2];state.counter=v[4];state.ring=ring;mem.set(raw_data(ring),0xa5,len(ring)*223);for j in 0..<16 {state.partitions[j]={0xffff_ffff,0xffff_ffff,0}}
  if v[1]!=0 {state.partitions[8]={0,1,0};r.recovery_put32(ring[0][214:],0)}
  input:r.Parent_Distribution_Input;input.target=1;for j in 0..<16 {input.active[j]=1;input.primary[j]=j<8?1:2};copy(input.message[:],b[24+48:24+271]);leaked_slots,leaked_hash:u32
  for step in 0..<2 {
   bb:=b[24+step*4678:];input.target=u32(step+1)
   out,ok:=r.parent_event_growing_queue(input,false,0,&state,step==0?v[3]:0,step==1);if !ok {fail(k,1)}
   allocated:u32
   if step==0 {allocated=state.total-100;leaked_slots=allocated;leaked_hash=r.parent_queue_block_hash(ring[:allocated])} else if out.recovered_buffer {allocated=state.total}
   values:=[10]u32{out.distribution.count,out.distribution.result,state.counter,out.distribution.diagnostics,out.writes,state.total,allocated,u32(state.buffer_lost),out.clears_delivery_global?0:0x12345678,out.allocation_count}
   for value,j in values {if value!=u32le(bb[494+j*4:]) {fail(k,24+step*4678+494+j*4)}}
   for byte,j in out.distribution.message {if byte!=bb[271+j] {fail(k,24+step*4678+271+j)}}
   for staff,j in out.distribution.staff {if staff!=u32le(bb[534+j*4:]) {fail(k,24+step*4678+534+j*4)}}
   for p,j in state.partitions {
    for word,q in p {if word!=u32le(bb[598+j*12+q*4:]) {fail(k,24+step*4678+598+j*12+q*4)}}
    slot:[223]u8;hash:u32
    if p[0]!=0xffff_ffff&&p[0]+100<=allocated {pos:=v[1]!=0&&j==8?1:0;slot=ring[p[0]+u32(pos)];hash=r.parent_queue_block_hash(ring[p[0]:p[0]+100])}
    for byte,q in slot {if byte!=bb[790+j*223+q] {fail(k,24+step*4678+790+j*223+q)}}
    if hash!=u32le(bb[4358+j*4:]) {fail(k,24+step*4678+4358+j*4)}
   }
   for j in 0..<16 {
    expected:[4]u32
    if u32(j)<out.allocation_count {size:=out.allocation_sizes[j];expected={step==1&&j==0||step==0&&v[2]==0&&j==0?1:2,size,(size+15)&0xffff_fff0,step==0&&u32(j+1)==out.allocation_count?0:1}}
    for value,q in expected {if value!=u32le(bb[4422+j*16+q*4:]) {fail(k,24+step*4678+4422+j*16+q*4)}}
   }
   if step==1 {
    if out.access_fault!=(v[1]!=0)||out.recovered_buffer!=(v[1]==0) {fail(k,2)}
    if out.access_fault {if out.fault_offset!=u32le(b[9388:])||u32le(b[9380:])!=0xc0000005||u32le(b[9384:])!=0x785f43 {fail(k,9380)}} else if out.abandoned_slots!=leaked_slots {fail(k,9392)}
   }
   input.message=out.distribution.message
  }
  if u32le(b[9400:])!=u32(v[1]==0)+u32(leaked_slots!=0) {fail(k,9400)}
  if v[1]==0 {for j in 0..<3 {if u32le(b[9380+j*4:])!=0 {fail(k,9380+j*4)}}}
  if leaked_slots!=u32le(b[9392:])||leaked_hash!=u32le(b[9396:]) {fail(k,9392)}
 }
 fmt.println("cases=640 recovery=320 faults=320 mismatches=0")
}
