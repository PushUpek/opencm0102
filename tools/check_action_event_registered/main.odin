package main
import "core:os"
import "core:fmt"
import "core:mem"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
import rec "../../src/sim/records"
import h "../event_registry_check"
u32le :: h.u32le
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("registered-event mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+12288*1804||u32le(raw)!=0x31524541||u32le(raw[4:])!=12288||u32le(raw[8:])!=1804 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 rng_events,registrations,allocations,releases:=0,0,0,0
 for k in 0..<12288 {
  b:=raw[12+k*1804:];if u32le(b)!=u32(k) {fail(k,"id")}
  input:g.Action_Event_Input;input.precision=r.Precision(u32le(b[4:]));input.code=u32le(b[8:]);input.severity=u32le(b[12:]);input.source_token=u32le(b[16:]);input.other_token=u32le(b[20:]);input.info2d=i8(i32(u32le(b[24:])));input.counter=i16(i32(u32le(b[28:])));input.match_flag=u8(u32le(b[36:]));input.other31=i16(i32(u32le(b[44:])));input.random=state(b[52:]);copy(input.player[:],b[88:534])
  t:=h.Tracking{backing=context.allocator};a:=mem.Allocator{procedure=h.track,data=&t};owner,nodes:=h.seed(&t,a,b[1164:1422]);before:=h.snapshot(&t,owner,&nodes);for v,i in before {if v!=b[1164+i] {fail(k,"seed")}}
  t.phase=true
  out,ok:=g.action_event_registered(input,table[:],&owner,i32(u32le(b[1140:])),a);if !ok {fail(k,"domain")}
  for v,i in out.player {if v!=b[534+i] {fmt.eprintf("player offset=%x\n",i);fail(k,"player")}}
  if out.counter!=i16(i32(u32le(b[32:])))||out.match_flag!=u8(u32le(b[40:]))||out.other31!=i16(i32(u32le(b[48:]))) {fail(k,"counter/flags/alias")}
  if out.random!=state(b[64:])||u32(out.entered)!=u32le(b[76:])||out.setter_calls!=u32le(b[80:])||out.draws.count!=u32le(b[84:]) {fail(k,"event state/counts")}
  for j in 0..<int(out.draws.count) {
   d:=out.draws.records[j];p:=b[980+j*40:]
   if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"ordered RNG")}
  }
  if u32(out.registration_called)!=u32le(b[1144:])||out.registry_steps!=u32le(b[1148:]) {fail(k,"registration counts")}
  after:=h.snapshot(&t,owner,&nodes);for v,i in after {if v!=b[1422+i] {fmt.eprintf("registry offset=%d\n",i);fail(k,"registry")}}
  count:=0
  for entry in t.entries[:t.n] {if entry.is_new {
   if count>=3 {fail(k,"allocation overflow")};p:=b[1680+count*12:];logical,actual:=6,6;site:u32=0x68cfd6
   if entry.token==1 {logical=14;actual=size_of(rec.Event_Registry);site=0x62be25}else if entry.token>=100&&entry.token<200 {logical=14;actual=size_of(rec.Owned_List_Node);site=0x68d137;if u32le(b[1168:])==0 {site=0x68d0f1}}
   if site!=u32le(p)||entry.token!=u32le(p[8:])||u32(logical)!=u32le(p[4:])||entry.size!=actual||u32le(b[1716+count*4:])!=16 {fail(k,"allocation kind/order")};count+=1
  }}
  if u32(count)!=u32le(b[1152:])||u32(count)!=u32le(b[1156:]) {fail(k,"allocation count")}
  if err:=rec.delete_event_registry(&owner,a);err!=nil||owner!=nil {fail(k,"cleanup")}
  if t.free_count!=t.n||u32(t.free_count)!=u32le(b[1160:]) {fail(k,"free count")}
  for v,i in t.frees {if v!=u32le(b[1728+i*4:]) {fail(k,"free order")}}
  for entry in t.entries[:t.n] {if !entry.freed {fail(k,"leak")}}
  rng_events+=int(out.draws.count);registrations+=int(out.registration_called);allocations+=count;releases+=t.free_count
 }
 fmt.printf("cases=12288 registrations=%d allocations=%d frees=%d RNG=%d mismatches=0\n",registrations,allocations,releases,rng_events)
}
