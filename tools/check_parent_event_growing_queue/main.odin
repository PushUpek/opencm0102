package main
import "core:os"
import "core:fmt"
import "core:mem"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,j:int){fmt.eprintf("growing queue mismatch case=%d offset=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 && len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 magic:=u32le(raw);direct:=magic==0x31544550
 if len(raw)!=12+12800*4518||(!direct && magic!=0x31554550)||u32le(raw[4:])!=12800||u32le(raw[8:])!=4518 {os.exit(2)};checked,calls,posts,allocations:=0,0,0,0
 ring:=make([][223]u8,3200);defer delete(ring)
 for k in 0..<12800 {
  if selected>=0 && selected!=k {continue};checked+=1;b:=raw[12+k*4518:];v:[12]u32;for j in 0..<12 {v[j]=u32le(b[j*4:])}
  input:r.Parent_Distribution_Input;input.broadcast=v[2]!=0;input.target=v[3];input.fail_at=v[4]
  copy(input.active[:],b[48:64]);copy(input.primary[:],b[64:80]);copy(input.secondary[:],b[80:96]);copy(input.message[:],b[96:319])
  state:r.Parent_Growing_Queue_State;state.counter=v[5];state.total=v[8];state.ring=ring;mem.set(raw_data(ring),0xa5,3200*223);i:=u32(k%256)
  for j in 0..<16 {
   pos:=(i*13+u32(j)*7)%100;existing:=u32(j*100)<v[8] && v[9]&(1<<uint(j))==0
   if existing {state.partitions[j]={u32(j*100),u32(j*100)+pos,u32(k*3+j)};previous:=v[5]~0x1234;if v[6]==0 {previous=v[5]+1};if v[6]==1 {previous=u32le(input.message[214:])};r.recovery_put32(ring[j*100+int((pos+99)%100)][214:],previous);r.recovery_put32(ring[j*100+int(pos)][218:],v[7])} else {state.partitions[j]={0xffff_ffff,0xffff_ffff,0}}
  }
  out,ok:=r.parent_event_growing_queue(input,direct,v[10],&state)
  if !ok||v[0]!=u32(k)||v[1]!=u32(k/256) {fail(k,0)}
  for value,j in out.distribution.message {if value!=b[319+j] {fail(k,319+j)}}
  for value,j in out.distribution.staff {off:=542+j*4;if value!=u32le(b[off:]) {fail(k,off)}}
  values:=[5]u32{out.distribution.count,out.distribution.result,state.counter,out.distribution.diagnostics,out.writes};for value,j in values {off:=606+j*4;if value!=u32le(b[off:]) {fail(k,off)}}
  for j in 0..<16 {
   for value,q in state.partitions[j] {off:=626+j*12+q*4;if value!=u32le(b[off:]) {fail(k,off)}}
   slot:[223]u8;hash:u32=0
   if state.partitions[j][0]!=0xffff_ffff {start:=state.partitions[j][0];existing:=u32(j*100)<v[8] && v[9]&(1<<uint(j))==0;dest:=start;if existing {dest=u32(j*100)+(i*13+u32(j)*7)%100};slot=ring[dest];hash=r.parent_queue_block_hash(ring[start:start+100])}
   for value,q in slot {off:=818+j*223+q;if value!=b[off] {fail(k,off)}}
   if hash!=u32le(b[4454+j*4:]) {fail(k,4454+j*4)}
  }
  if out.allocation_count!=u32le(b[4386:]) {fail(k,4386)}
  for value,j in out.allocation_sizes {if value!=u32le(b[4390+j*4:]) {fail(k,4390+j*4)}}
  allocations+=int(out.allocation_count)
  calls+=int(out.distribution.count);posts+=int(out.writes)
 }
 if checked==0 {os.exit(1)};fmt.printf("cases=%d mismatches=0 selected=%d queue_writes=%d allocations=%d\n",checked,calls,posts,allocations)
}
