package main
import "core:os"
import "core:fmt"
import "core:mem"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,off:int){fmt.eprintf("parent queue case=%d offset=%d\n",k,off);os.exit(3)}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4080*5036 {os.exit(2)}
 if u32le(raw)!=0x31465051||u32le(raw[4:])!=4080||u32le(raw[8:])!=5036 {os.exit(2)}
 capacities:=[5]u32{0,100,200,800,1600}
 ring:=make([][223]u8,3200);defer delete(ring);checked,writes,allocations,losses:=0,0,0,0
 for k in 0..<4080 {
  if selected>=0&&selected!=k {continue};checked+=1;b:=raw[12+k*5036:];v:[12]u32;for j in 0..<12 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k)||v[2]!=u32(k/240+1)||v[3]!=capacities[k/48%5]||v[4]!=u32(k/8%6)||v[11]!=u32(k%8) {fail(k,0)}
  u:[20]u32;for j in 0..<20 {u[j]=u32le(b[4678+j*4:])}
  input:r.Parent_Event_Followup_Input
  input.source_present=u[2]!=0;input.club_present=u[3]!=0;input.aux_present=u[4]!=0;input.argument_club_present=u[5]!=0
  input.source_id=u[6];for j in 0..<3 {input.names[j]=u[7+j]};input.argument_club_id=u[10];input.club_id=u[11];input.route=u[12];input.extra=u[13]
  input.club_nation=u[14];input.source_nation=u[15];input.club_nation_id=0x1234_0000+u[0]+u[14]-1;input.aux_word=i16(u[16]);r.recovery_put32(input.current[:],u[17]);r.recovery_put32(input.current[4:],u[18]);input.global_flag=u8(u[19])
  active,primary,secondary:[16]u8;for j in 0..<16 {active[j]=1;primary[j]=v[4]==5?2:1}
  state:r.Parent_Growing_Queue_State;state.counter=v[5];state.total=v[3];state.ring=ring;mem.set(raw_data(ring),0xa5,len(ring)*223)
  for j in 0..<16 {
   pos:=(v[11]*13+u32(j)*7)%100;existing:=v[10]&(1<<uint(j))!=0
   if existing {
    state.partitions[j]={u32(j*100),u32(j*100)+pos,v[9]+u32(j)};previous:=v[7]==0?v[5]+1:v[7]==1?v[6]:v[5]~0x1234
    r.recovery_put32(ring[j*100+int((pos+99)%100)][214:],previous);r.recovery_put32(ring[j*100+int(pos)][218:],v[8])
   } else {state.partitions[j]={0xffff_ffff,0xffff_ffff,0}}
  }
  out,ok:=r.parent_event_followup_queue(input,active,primary,secondary,&state,v[2]);if !ok||out.blocked_call!=0 {fail(k,1)}
  allocated:=state.total;if state.buffer_lost {allocated-=100;losses+=1}
  selected_count,diagnostics,total_writes:u32
  selected_staff:[16]u32
  for delivery,j in out.deliveries[:out.calls_completed] {
   for q in 0..<delivery.count {selected_staff[selected_count]=delivery.staff[q];selected_count+=1}
   diagnostics+=delivery.diagnostics;total_writes+=out.writes[j]
   call:=out.followup.calls[j];values:=[6]u32{call.site,call.kind,call.target,delivery.result,delivery.count,out.writes[j]}
   for word,q in values {if word!=u32le(b[4980+j*24+q*4:]) {fail(k,4980+j*24+q*4)}}
  }
  for j in int(out.calls_completed)..<2 {for q in 0..<6 {if u32le(b[4980+j*24+q*4:])!=0 {fail(k,4980+j*24+q*4)}}}
  if out.calls_completed!=u32le(b[5028:])||u32le(b[5032:])!=1 {fail(k,5028)}
  for byte,j in out.followup.message {if byte!=b[4758+j]||byte!=b[48+j] {fail(k,4758+j)}}
  values:=[10]u32{selected_count,out.deliveries[out.calls_completed-1].result,state.counter,diagnostics,total_writes,state.total,allocated,u32(state.buffer_lost),out.clears_delivery_global?0:0x12345678,out.allocation_count}
  for value,j in values {off:=494+j*4;if value!=u32le(b[off:]) {fail(k,off)}}
  for byte,j in out.final_message {if byte!=b[271+j] {fail(k,271+j)}}
  for staff,j in selected_staff {if staff!=u32le(b[534+j*4:]) {fail(k,534+j*4)}}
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
  writes+=int(total_writes);allocations+=int(out.allocation_count)

 }
 if checked==0 {os.exit(1)};fmt.printf("cases=%d writes=%d allocations=%d losses=%d mismatches=0\n",checked,writes,allocations,losses)
}
