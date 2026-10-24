package main
import "core:os"
import "core:fmt"
import "core:mem"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,off:int){fmt.eprintf("late queue case=%d offset=%d\n",k,off);os.exit(3)}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+10880*4678 {os.exit(2)}
 if u32le(raw)!=0x314c4851||u32le(raw[4:])!=10880||u32le(raw[8:])!=4678 {os.exit(2)}
 capacities:=[5]u32{0,100,200,800,1600}
 ring:=make([][223]u8,3200);defer delete(ring);checked,writes,allocations,losses:=0,0,0,0
 for k in 0..<10880 {
  if selected>=0&&selected!=k {continue};checked+=1;b:=raw[12+k*4678:];v:[12]u32;for j in 0..<12 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k)||v[1]!=u32(k/5440)||v[2]!=u32(k/8/40%17+1)||v[3]!=capacities[k/8/8%5]||v[4]!=u32(k/8%8)||v[11]!=u32(k%8) {fail(k,0)}
  input:r.Parent_Distribution_Input;input.broadcast=v[1]!=0;input.target=1;for j in 0..<16 {input.active[j]=1;input.primary[j]=1};copy(input.message[:],b[48:271])
  state:r.Parent_Growing_Queue_State;state.counter=v[5];state.total=v[3];state.ring=ring;mem.set(raw_data(ring),0xa5,len(ring)*223)
  for j in 0..<16 {
   pos:=(v[11]*13+u32(j)*7)%100;existing:=v[10]&(1<<uint(j))!=0
   if existing {
    state.partitions[j]={u32(j*100),u32(j*100)+pos,v[9]+u32(j)};previous:=v[7]==0?v[5]+1:v[7]==1?v[6]:v[5]~0x1234
    r.recovery_put32(ring[j*100+int((pos+99)%100)][214:],previous);r.recovery_put32(ring[j*100+int(pos)][218:],v[8])
   } else {state.partitions[j]={0xffff_ffff,0xffff_ffff,0}}
  }
  out,ok:=r.parent_event_growing_queue(input,false,0,&state,v[2]);if !ok {fail(k,1)}
  allocated:=state.total;if state.buffer_lost {allocated-=100;losses+=1}
  values:=[10]u32{out.distribution.count,out.distribution.result,state.counter,out.distribution.diagnostics,out.writes,state.total,allocated,u32(state.buffer_lost),out.clears_delivery_global?0:0x12345678,out.allocation_count}
  for value,j in values {off:=494+j*4;if value!=u32le(b[off:]) {fail(k,off)}}
  for byte,j in out.distribution.message {if byte!=b[271+j] {fail(k,271+j)}}
  for staff,j in out.distribution.staff {if staff!=u32le(b[534+j*4:]) {fail(k,534+j*4)}}
  for p,j in state.partitions {
   for word,q in p {if word!=u32le(b[598+j*12+q*4:]) {fail(k,598+j*12+q*4)}}
   slot:[223]u8;hash:u32
   if p[0]!=0xffff_ffff&&p[0]+100<=allocated {existing:=v[10]&(1<<uint(j))!=0;pos:=existing?(v[11]*13+u32(j)*7)%100:0;slot=ring[p[0]+pos];hash=r.parent_queue_block_hash(ring[p[0]:p[0]+100])}
   for byte,q in slot {if byte!=b[790+j*223+q] {fail(k,790+j*223+q)}}
   if hash!=u32le(b[4358+j*4:]) {fail(k,4358+j*4)}
  }
  for j in 0..<16 {
   expected:[4]u32
   if u32(j)<out.allocation_count {size:=out.allocation_sizes[j];expected={v[3]==0&&j==0?1:2,size,(size+15)&0xffff_fff0,state.buffer_lost&&u32(j+1)==out.allocation_count?0:1}}
   for value,q in expected {if value!=u32le(b[4422+j*16+q*4:]) {fail(k,4422+j*16+q*4)}}
  }
  if state.buffer_lost {_,again:=r.parent_event_growing_queue(input,false,0,&state);if again {fail(k,2)}}
  writes+=int(out.writes);allocations+=int(out.allocation_count)
 }
 if checked==0 {os.exit(1)};fmt.printf("cases=%d writes=%d allocations=%d losses=%d mismatches=0\n",checked,writes,allocations,losses)
}
