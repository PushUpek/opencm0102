package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return r.ldb_word(b)}
fail :: proc(k,field:int){fmt.eprintf("alias case=%d field=%d\n",k,field);os.exit(3)}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+256*838||u32le(raw)!=0x32524151||u32le(raw[4:])!=256||u32le(raw[8:])!=838 {os.exit(2)};defer delete(raw)
 ring:=make([][223]u8,1700);defer delete(ring)
 for k in 0..<256 {if selected>=0&&k!=selected {continue};b:=raw[12+k*838:];counter:=k%8==0?u32(0xffff_ffff):u32(k)*19731973;part:=k/4%16;head:=(k*13+part*7)%100;offsets:=[4]int{head,head!=0?head-1:99,(head+1)%100,99};slot:=part*100+offsets[k%4];mode:=k%3
  expected_in:=[8]u32{u32(k),counter,u32(slot),u32(mode),u32(part),0,0,0};for value,j in expected_in {if value!=u32le(b[j*4:]) {fail(k,j*4)}}
  state:r.Parent_Growing_Queue_State;state.counter=counter;state.total=1600;state.ring=ring
  for &row,j in ring[:1600] {for &v,q in row {at:=u32(j*223+q);v=u8(u32(k)+at*37+(at>>8))}}
  input:r.Parent_Distribution_Input;input.broadcast=mode==1;input.target=mode==2?0:u32(part/2+1)
  for j in 0..<16 {input.active[j]=j==part?1:0;input.primary[j]=u8(j/2+1);pos:=(k*13+j*7)%100;state.partitions[j]={u32(j*100),u32(j*100+pos),u32(k+j)};ids:=[4]u32{counter+1,counter,counter~0x1234,0};r.recovery_put32(ring[j*100+(pos!=0?pos-1:99)][214:],ids[k/8%4]);r.recovery_put32(ring[j*100+pos][218:],u32(k%2))}
  r.recovery_put32(ring[slot][:],3013);r.recovery_put32(ring[slot][214:],k%8<4?0:counter+1)
  for v,j in ring[slot] {if v!=b[32+j] {fail(k,32+j)}}
  state.partitions[part]={0xffff_ffff,0xffff_ffff,0};out,ok:=r.parent_event_growing_queue(input,true,u32(part),&state,message_slot=i32(slot),alias_resize_in_place=true);if !ok||out.access_fault||out.allocation_count!=1 {fail(k,1)}
  for v,j in ring[slot] {if v!=b[255+j]||v!=out.distribution.message[j] {fail(k,255+j)}}
  values:=[10]u32{0,out.distribution.result,state.counter,out.distribution.diagnostics,out.writes,state.total,state.total,u32(state.buffer_lost),0x12345678,out.allocation_count}
  for v,j in values {if v!=u32le(b[478+j*4:]) {fail(k,478+j*4)}}
  for p,j in state.partitions {for v,q in p {if v!=u32le(b[518+j*12+q*4:]) {fail(k,518+j*12+q*4)}};if r.parent_queue_block_hash(ring[p[0]:p[0]+100])!=u32le(b[710+j*4:]) {fail(k,710+j*4)}}
  for _,j in out.distribution.staff {if 0!=u32le(b[774+j*4:]) {fail(k,774+j*4)}}
 }
 // Reject unsupported aliases before mutating the queue or source slot.
 invalid_slots:=[3]i32{-2,100,0}
 for slot in invalid_slots {
  test_state:=r.Parent_Growing_Queue_State{counter=9,total=100,ring=ring[:100]}
  for &partition in test_state.partitions {partition={0xffff_ffff,0xffff_ffff,0}}
  r.recovery_put32(ring[0][:],3013);before:=ring[0];test_input:r.Parent_Distribution_Input;test_input.target=1;test_input.active[0]=1;test_input.primary[0]=1
  _,accepted:=r.parent_event_growing_queue(test_input,false,0,&test_state,message_slot=slot)
  if accepted||test_state.counter!=9||test_state.total!=100||test_state.buffer_lost||ring[0]!=before {fail(256,2)}
 }
 // A claimed in-place address does not admit failing/recovery allocations.
 for failure in 1..<3 {
  r.recovery_put32(ring[0][:],3013)
  test_state:=r.Parent_Growing_Queue_State{counter=9,total=100,ring=ring[:200]}
  for &partition in test_state.partitions {partition={0xffff_ffff,0xffff_ffff,0}}
  before:=ring[0];input:r.Parent_Distribution_Input
  _,accepted:=r.parent_event_growing_queue(input,true,0,&test_state,fail_allocation_at=u32(failure),message_slot=0,alias_resize_in_place=true)
  if accepted||test_state.counter!=9||test_state.total!=100||ring[0]!=before||test_state.partitions[0][0]!=0xffff_ffff {fail(256,3)}
 }
 fmt.println("cases=256 mismatches=0 whole-slot alias across one guaranteed in-place resize")
}
