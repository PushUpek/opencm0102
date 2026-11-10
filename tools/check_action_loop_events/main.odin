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
fail :: proc(k:int,s:string){fmt.eprintf("action-loop-events mismatch case=%d %s\n",k,s);os.exit(3)}
check_draw :: proc(k:int,d:r.Draw_Record,p:[]u8){if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"ordered global RNG")}}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=16+12288*3816||u32le(raw)!=0x31454c41||u32le(raw[4:])!=12288||u32le(raw[8:])!=3816||u32le(raw[12:])>1 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 total,events,entered,allocations,frees,doubles,both_visited:=0,0,0,0,0,0,0
 engine_cases:=0
 for k in 0..<12288 {
  b:=raw[16+k*3816:];if u32le(b)!=u32(k) {fail(k,"id")}
  input:g.Action_Loop_Events_Input;input.precision=r.Precision(u32le(b[4:]));input.designated=u32le(b[48:]);input.match_mode=u8(u32le(b[52:]));input.counter=i16(i32(u32le(b[72:])));input.match_flag=u8(u32le(b[80:]));input.random=state(b[88:])
  for side in 0..<2 {input.commands[side]=i16(u16(u32le(b[8+side*4:])));input.factors[side]=u32le(b[16+side*4:]);input.kind[side]=i8(u8(u32le(b[24+side*4:])));input.severity[side]=i8(u8(u32le(b[32+side*4:])));input.tokens[side]=u32le(b[40+side*4:]);input.info2d[side]=i8(u8(u32le(b[56+side*4:])));input.record_ids[side]=i32(u32le(b[64+side*4:]));copy(input.players[side][:],b[112+side*446:112+(side+1)*446])}
  engine_cases+=int(check_engine_events(k,input,b,table[:]))
  t:=h.Tracking{backing=context.allocator};a:=mem.Allocator{procedure=h.track,data=&t};owner,nodes:=h.seed(&t,a,b[3176:3434]);seed:=h.snapshot(&t,owner,&nodes);for v,i in seed {if v!=b[3176+i] {fail(k,"seed")}};t.phase=true
  out,ok:=g.action_loop_events(input,table[:],&owner,a);if !ok {fail(k,"domain")}
  if out.counter!=i16(i32(u32le(b[76:])))||out.match_flag!=u8(u32le(b[84:]))||out.random!=state(b[100:])||out.count!=u32le(b[1896:]) {fail(k,"final state/count")}
  for side in 0..<2 {for v,i in out.players[side] {if v!=b[1004+side*446+i] {fmt.eprintf("side=%d offset=%x\n",side,i);fail(k,"player effects/alias")}}}
  entry_count,setter_count,registration_count,steps:=0,0,0,0
  expected_early:=false
  for j in 0..<int(out.count) {
   step:=out.events[j];v:=step.selected;p:=b[1932+j*302:]
   if v.site!=u32le(p)||u32(u8(v.code))!=u32le(p[4:])||i32(v.severity)!=i32(u32le(p[8:]))||v.source!=u32le(p[12:])||v.other!=u32le(p[16:]) {fail(k,"ordered actual events")}
   if v.site!=0x6d04c5&&v.site!=0x6d055f {expected_early=true}
   before:=out.selections[step.side].random;if j>0&&out.events[j-1].side==step.side {before=out.events[j-1].event.random}
   if before!=state(p[20:])||step.event.random!=state(p[32:]) {fail(k,"event RNG handoff")}
   entry_count+=int(step.event.entered);setter_count+=int(step.event.setter_calls);registration_count+=int(step.event.registration_called);steps+=int(step.event.registry_steps)
  }
  if out.early_return!=expected_early {fail(k,"early return vs actual call site")}
  for v in b[1932+int(out.count)*302:2536] {if v!=0 {fail(k,"unused events")}}
  if u32(entry_count)!=u32le(b[1900:])||u32(setter_count)!=u32le(b[1904:])||u32(registration_count)!=u32le(b[1908:])||u32(steps)!=u32le(b[1912:]) {fail(k,"helper counts")}
  draw_count:=0
  for side in 0..<2 {if out.visited[side] {
   s:=out.selections[side];for j in 0..<int(s.trace.count) {check_draw(k,s.trace.records[j],b[2536+draw_count*40:]);draw_count+=1}
   for step in out.events[:out.count] {if int(step.side)==side {for j in 0..<int(step.event.draws.count) {check_draw(k,step.event.draws.records[j],b[2536+draw_count*40:]);draw_count+=1}}}
  }}
  if u32(draw_count)!=u32le(b[1928:]) {fail(k,"draw count")};for v in b[2536+draw_count*40:3176] {if v!=0 {fail(k,"unused draws")}}
  // Independently replay the port's computed outgoing events to verify each
  // native registry checkpoint; no captured helper answer is used as input.
  t2:=h.Tracking{backing=context.allocator};a2:=mem.Allocator{procedure=h.track,data=&t2};owner2,nodes2:=h.seed(&t2,a2,b[3176:3434]);t2.phase=true
  replay_players:=input.players;replay_counter:=input.counter;replay_flag:=input.match_flag
  for j in 0..<int(out.count) {
   step:=out.events[j];side:=int(step.side);other:=1-side;selected:=step.selected
   before:=out.selections[side].random;if j>0&&out.events[j-1].side==step.side {before=out.events[j-1].event.random}
   ei:=g.Action_Event_Input{player=replay_players[side],source_token=selected.source,other_token=selected.other,info2d=input.info2d[side],counter=replay_counter,match_flag=replay_flag,code=u32(u8(selected.code)),severity=u32(u8(selected.severity)),precision=input.precision,random=before}
   if selected.other!=0 {ei.other31=i16(u16(replay_players[other][0x31])|u16(replay_players[other][0x32])<<8)}
   actual,valid:=g.action_event_registered(ei,table[:],&owner2,input.record_ids[side],a2);if !valid||actual!=step.event {fail(k,"event replay")}
   snap:=h.snapshot(&t2,owner2,&nodes2);for v,i in snap {if v!=b[1932+j*302+44+i] {fail(k,"per-event registry checkpoint")}}
   replay_players[side]=actual.player
   if input.tokens[0]==input.tokens[1] {replay_players[other]=actual.player}else if selected.other!=0 {replay_players[other][0x31]=u8(u16(actual.other31));replay_players[other][0x32]=u8(u16(actual.other31)>>8)}
   replay_counter=actual.counter;replay_flag=actual.match_flag
  }
  if err:=rec.delete_event_registry(&owner2,a2);err!=nil {fail(k,"checkpoint replay cleanup")}
  after:=h.snapshot(&t,owner,&nodes);for v,i in after {if v!=b[3434+i] {fmt.eprintf("registry offset=%d\n",i);fail(k,"final registry")}}
  count:=0;for entry in t.entries[:t.n] {if entry.is_new {
   p:=b[3692+count*12:];site:u32=0x68cfd6;logical,actual:=6,6
   if entry.token>=100&&entry.token<200 {site=0x68d137;logical=14;actual=size_of(rec.Owned_List_Node)}
   if count>=3||site!=u32le(p)||u32(logical)!=u32le(p[4:])||entry.token!=u32le(p[8:])||entry.size!=actual||u32le(b[3728+count*4:])!=16 {fail(k,"allocation kind/order")};count+=1
  }}
  if u32(count)!=u32le(b[1916:])||u32(count)!=u32le(b[1920:]) {fail(k,"allocation counts")}
  for v in b[3692+count*12:3728] {if v!=0 {fail(k,"unused new journal")}};for v in b[3728+count*4:3740] {if v!=0 {fail(k,"unused heap journal")}}
  if err:=rec.delete_event_registry(&owner,a);err!=nil||owner!=nil {fail(k,"cleanup")};if t.free_count!=t.n||u32(t.free_count)!=u32le(b[1924:]) {fail(k,"free count")}
  for v,i in t.frees {if v!=u32le(b[3740+i*4:]) {fail(k,"free order")}};for entry in t.entries[:t.n] {if !entry.freed {fail(k,"leak")}}
  total+=draw_count;events+=int(out.count);entered+=entry_count;allocations+=count;frees+=t.free_count;both_visited+=int(out.visited[0]&&out.visited[1]);if out.count==2&&out.events[0].selected.site==0x6d04c5 {doubles+=1}
 }
 fmt.printf("cases=12288 events=%d admitted=%d allocations=%d frees=%d RNG=%d both_visited=%d double_calls=%d mismatches=0\n",events,entered,allocations,frees,total,both_visited,doubles)
 if engine_state!=nil{free(engine_state)}
 if engine_cases!=2208||engine_events==0||(u32le(raw[12:])==0&&engine_events!=1992){fail(0,"engine adapter coverage")}
 fmt.printf("engine_cases=%d engine_events=%d mismatches=0\n",engine_cases,engine_events)
}
