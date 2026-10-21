package main
import "core:os"
import "core:fmt"
import "core:mem"
import r "../../src/sim/records"
import h "../event_registry_check"
Tracking :: h.Tracking
track :: h.track
u32le :: h.u32le
fail :: h.fail
seed :: h.seed
snapshot :: h.snapshot
main :: proc(){
 if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+16384*680||u32le(raw)!=0x31524745||u32le(raw[4:])!=16384||u32le(raw[8:])!=680 {os.exit(2)}
 allocations,releases,steps:=0,0,0
 for k in 0..<16384 {
  b:=raw[12+k*680:];if u32le(b)!=u32(k) {fail(k,"id")}
  t:=Tracking{backing=context.allocator};a:=mem.Allocator{procedure=track,data=&t}
  owner,nodes:=seed(&t,a,b[40:298]);before:=snapshot(&t,owner,&nodes)
  for v,i in before {if v!=b[40+i] {fail(k,"seed")}}
  t.phase=true;code,sev:=i8(u8(u32le(b[4:]))),i8(u8(u32le(b[8:])))
  result,err:=r.register_event(&owner,i32(u32le(b[20:])),&code,&sev,a);if err!=nil {fail(k,"allocator")}
  after:=snapshot(&t,owner,&nodes)
  for v,i in after {if v!=b[298+i] {fmt.eprintf("snapshot offset=%d\n",i);fail(k,"state")}}
  if u32(u8(code))!=u32le(b[12:])||u32(u8(sev))!=u32le(b[16:])||result.iterator_calls!=u32le(b[24:]) {fail(k,"arguments/iterator")}
  if result.appended!=(u32le(b[40+20:])!=u32le(b[298+20:])) {fail(k,"append")}
  new_count:=0
  for entry in t.entries[:t.n] {if entry.is_new {
   if new_count>=3 {fail(k,"new overflow")};p:=b[556+new_count*12:]
   wanted:=6;host_size:=6;site:u32=0x68cfd6
   if entry.token==1 {wanted=14;host_size=size_of(r.Event_Registry);site=0x62be25}else if entry.token>=100&&entry.token<200 {wanted=14;host_size=size_of(r.Owned_List_Node);site=0x68d137;if u32le(b[44:])==0 {site=0x68d0f1}}
   if site!=u32le(p)||entry.token!=u32le(p[8:])||u32(wanted)!=u32le(p[4:])||entry.size!=host_size||u32le(b[592+new_count*4:])!=16 {fail(k,"allocation kind/order/size")}
   new_count+=1
  }}
  if u32(new_count)!=u32le(b[28:])||u32(new_count)!=u32le(b[32:]) {fail(k,"allocation count")}
  if err:=r.delete_event_registry(&owner,a);err!=nil||owner!=nil {fail(k,"cleanup")}
  if t.free_count!=t.n||u32(t.free_count)!=u32le(b[36:]) {fail(k,"free count")}
  for v,i in t.frees {if v!=u32le(b[604+i*4:]) {fail(k,"actual free order")}}
  for entry in t.entries[:t.n] {if !entry.freed {fail(k,"leak")}}
  allocations+=new_count;releases+=t.free_count;steps+=int(result.iterator_calls)
 }
 fmt.printf("cases=16384 allocations=%d frees=%d iterator_calls=%d mismatches=0\n",allocations,releases,steps)
}
