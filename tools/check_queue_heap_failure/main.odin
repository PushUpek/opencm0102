package main
import "core:os"
import "core:fmt"
import "core:mem"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)}
 selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+1920*710||u32le(raw)!=0x31464851||u32le(raw[4:])!=1920||u32le(raw[8:])!=710 {os.exit(2)}
 ring:=make([][223]u8,3200);defer delete(ring)
 for k in 0..<1920 {
  if selected>=0&&selected!=k {continue}
  b:=raw[12+k*710:];v:[18]u32;for j in 0..<18 {v[j]=u32le(b[j*4:])}
  input:r.Parent_Distribution_Input;input.broadcast=v[1]==1;input.target=1;copy(input.message[:],b[72:295])
  for j in 0..<16 {input.active[j]=u8(u32(j)>=v[2]);input.primary[j]=1}
  state:r.Parent_Growing_Queue_State;state.counter=v[4];state.total=v[3];state.ring=ring;mem.set(raw_data(ring),0xa5,len(ring)*223)
  for j in 0..<16 {state.partitions[j]={0xffff_ffff,0xffff_ffff,v[6]+u32(j)}}
  out,ok:=r.parent_event_growing_queue(input,v[1]==0,v[2],&state,1)
  values:=[10]u32{out.distribution.result,state.total,state.counter,u32(state.buffer_lost),out.clears_delivery_global?0:v[7],out.distribution.diagnostics,v[3]!=0?2:1,(max(state.total*223,1)+15)&0xffff_fff0,u32(v[3]!=0),r.parent_queue_block_hash(ring[:v[3]])}
  if !ok||v[0]!=u32(k)||!state.buffer_lost||out.writes!=0||out.allocation_count!=1||out.allocation_sizes[0]!=state.total*223||out.distribution.count!=1||out.distribution.staff[0]!=v[2] {fmt.eprintf("failure contract case=%d\n",k);os.exit(3)}
  for value,j in values {if value!=v[8+j] {fmt.eprintf("queue failure case=%d field=%d got=%x expected=%x\n",k,j,value,v[8+j]);os.exit(3)}}
  for byte,j in out.distribution.message {if byte!=b[295+j] {fmt.eprintf("message case=%d byte=%d\n",k,j);os.exit(3)}}
  for p,j in state.partitions {for word,q in p {if word!=u32le(b[518+j*12+q*4:]) {fmt.eprintf("partition case=%d staff=%d field=%d\n",k,j,q);os.exit(3)}}}
  // Buffer loss is terminal to this API. A retry must not dereference storage.
  _,again:=r.parent_event_growing_queue(input,v[1]==0,v[2],&state)
  if again {os.exit(3)}
 }
 if selected>=0&&selected>=1920 {os.exit(1)}
 fmt.println("cases=1920 terminal_reentry_checks=1920 mismatches=0")
}
