package main
import "core:os"
import "core:fmt"
import "core:mem"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
import rec "../../src/sim/records"
import h "../event_registry_check"
u32le :: h.u32le
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("action-risk-loop mismatch case=%d %s\n",k,s);os.exit(3)}
check_draw :: proc(k:int,d:r.Draw_Record,p:[]u8){if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"ordered global RNG")}}
recovery :: proc(p,current,scratch:[]u8)->rec.Recovery_Refresh_Input {
 out:rec.Recovery_Refresh_Input
 out.record_present=true;out.record_count=8;out.info34=i8(i32(u32le(p[8:])));out.id=i32(u32le(p[12:]));out.info_present=u32le(p[16:])!=0;out.index_limit=i32(u32le(p[20:]));out.club24=u32le(p[24:])!=0;out.club39=u32le(p[28:])!=0
 copy(out.row[:],p[32:63]);copy(out.current[:],current[:8]);copy(out.date_scratch[:],scratch[:8]);return out
}
check_locals :: proc(k:int,severity,kind:[2]i8,factors:[2]u32,b:[]u8){
 for side in 0..<2 {
  if i32(severity[side])!=i32(u32le(b[side*4:]))||i32(kind[side])!=i32(u32le(b[8+side*4:]))||factors[side]!=u32le(b[16+side*4:]) {fmt.eprintf("side=%d expected factor=%08x actual=%08x\n",side,u32le(b[16+side*4:]),factors[side]);fail(k,"locals/risk")}
 }
}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=3344+24576*4712||u32le(raw)!=0x314c5241||u32le(raw[4:])!=24576||u32le(raw[8:])!=4712||u32le(raw[12:])!=3328 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 total,events,entered,allocations,frees,doubles,both_visited,risk_total:=0,0,0,0,0,0,0,0
 for k in 0..<24576 {
  rb:=raw[3344+k*4712:3344+k*4712+896];b:=raw[3344+k*4712+896:3344+(k+1)*4712]
  if u32le(b)!=u32(k)||u32le(rb)!=u32(k)||u32le(b[4:])!=u32le(rb[4:]) {fail(k,"id/precision")}
  p0,p1:=rb[12:106],rb[106:200]
  injury_rows:[9][48]u8;for &v,i in injury_rows {v[0]=rb[248+i]}
  ri:g.Action_Pair_Risk_Input;ri.link=g.Action_Risk_Link(u32le(rb[8:]));ri.first={random=state(rb[200:]),precision=n.Precision(u32le(rb[4:])),field4d=u32le(p0),info2d=i8(i32(u32le(p0[4:]))),recovery=recovery(p0,rb[224:],rb[232:]),injury_rows=injury_rows[:],injury_classes=raw[16:3344]}
  ri.second_field4d=u32le(p1);ri.second_info2d=i8(i32(u32le(p1[4:])));ri.second_recovery=recovery(p1,rb[224:],rb[232:])
  input:g.Action_Loop_Events_Input;input.precision=r.Precision(u32le(b[4:]));input.designated=u32le(b[48:]);input.match_mode=u8(u32le(b[52:]));input.counter=i16(i32(u32le(b[72:])));input.match_flag=u8(u32le(b[80:]));input.random={}
  for side in 0..<2 {input.commands[side]=i16(u16(u32le(b[8+side*4:])));input.tokens[side]=u32le(b[40+side*4:]);input.info2d[side]=i8(u8(u32le(b[56+side*4:])));input.record_ids[side]=i32(u32le(b[64+side*4:]));copy(input.players[side][:],b[112+side*446:112+(side+1)*446])}
  expected_tokens:=[2]u32{0x20001000,0}
  if ri.link!=.Absent {expected_tokens[1]=ri.link==.Same_Player?0x20001000:0x20001200}
  if input.tokens!=expected_tokens {fail(k,"raw player identities")}
  expected_ids:=[2]i32{ri.first.recovery.id,ri.second_recovery.id};expected_info:=[2]i8{ri.first.info2d,ri.second_info2d}
  if ri.link==.Same_Player||ri.link==.Shared_Metadata {expected_ids[1]=expected_ids[0]};if ri.link==.Same_Player {expected_info[1]=expected_info[0]}
  for side in 0..<2 {if input.tokens[side]!=0&&(input.record_ids[side]!=expected_ids[side]||input.info2d[side]!=expected_info[side]) {fail(k,"raw metadata/info bindings")}}
  t:=h.Tracking{backing=context.allocator};a:=mem.Allocator{procedure=h.track,data=&t};owner,nodes:=h.seed(&t,a,b[3176:3434]);seed:=h.snapshot(&t,owner,&nodes);for v,i in seed {if v!=b[3176+i] {fail(k,"seed")}};t.phase=true
  base:=g.Action_Low_Event_Input{risk=ri,players=input.players,tokens=input.tokens,counter=input.counter,match_flag=input.match_flag}
  combined,ok:=g.action_risk_loop({base=base,commands=input.commands,designated=input.designated,match_mode=input.match_mode},table[:],&owner,a);if !ok {fail(k,"domain")};out:=combined.loop;risk:=combined.risk
  if risk.random!=state(b[88:])||risk.random!=state(rb[212:])||risk.first.random!=state(rb[281:]) {fail(k,"continuous risk/loop handoff")}
  input.random=risk.random;input.factors=risk.factor_bits;input.kind=risk.injury_kind;input.severity=risk.severity
  for side in 0..<2 {if input.factors[side]!=u32le(b[16+side*4:])||i32(input.kind[side])!=i32(u32le(b[24+side*4:]))||i32(input.severity[side])!=i32(u32le(b[32+side*4:])) {fail(k,"post-risk locals")}}
  check_locals(k,risk.first.severity,risk.first.injury_kind,risk.first.factor_bits,rb[257:]);check_locals(k,risk.severity,risk.injury_kind,risk.factor_bits,rb[332:])
  for v,i in risk.first.recovery.row {if v!=rb[301+i]||v!=p0[63+i] {fail(k,"first recovery row")}}
  for v,i in risk.second_recovery.row {if v!=p1[63+i] {fail(k,"second recovery row")}}
  for v,i in risk.first.recovery.date_scratch {if v!=rb[293+i] {fail(k,"first date scratch")}}
  for v,i in risk.second_recovery.date_scratch {if v!=rb[240+i] {fail(k,"final date scratch")}}
  tokens:=[2]u32{risk.first.lookup_token,risk.second_lookup_token};hints:=[2]u32{u32(risk.first.hint),u32(risk.second_hint)};lookups:=[2]u32{risk.first.lookup_calls,risk.second_lookup_calls};classes:=[2]u32{risk.first.class_calls,risk.second_class_calls};hc:=[2]u32{risk.first.hint_calls,risk.second_hint_calls};copies:=[2]u32{u32(risk.first.recovery.updated),u32(risk.second_recovery.updated)};elapsed:=[2]i32{risk.first.recovery.elapsed,risk.second_recovery.elapsed}
  for side in 0..<2 {if tokens[side]!=u32le(rb[356+side*4:])||hints[side]!=u32le(rb[364+side*4:])||lookups[side]!=u32le(rb[372+side*4:])||classes[side]!=u32le(rb[380+side*4:])||hc[side]!=u32le(rb[388+side*4:])||copies[side]!=u32le(rb[396+side*4:])||elapsed[side]!=i32(u32le(rb[404+side*4:])) {fail(k,"risk helpers")}}
  rc:=risk.first.prefix.draw_count+u32(risk.first.injury_draw_called)+u32(risk.second_injury_draw_called);if rc!=u32le(rb[412:]) {fail(k,"risk draw count")}
  j:=0;for j<int(risk.first.prefix.draw_count) {check_draw(k,risk.first.prefix.draws[j],rb[416+j*40:]);j+=1}
  if risk.first.injury_draw_called {check_draw(k,risk.first.injury_draw,rb[416+j*40:]);j+=1};if risk.second_injury_draw_called {check_draw(k,risk.second_injury_draw,rb[416+j*40:]);j+=1}
  for v in rb[416+j*40:896] {if v!=0 {fail(k,"unused risk trace")}}
  risk_total+=int(rc)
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
 fmt.printf("risk_RNG=%d total_RNG=%d\n",risk_total,risk_total+total)
 fmt.printf("cases=24576 events=%d admitted=%d allocations=%d frees=%d RNG=%d both_visited=%d double_calls=%d mismatches=0\n",events,entered,allocations,frees,total,both_visited,doubles)
}
