package main
import "core:os"
import "core:fmt"
import "core:mem"
import h "../event_registry_check"
import g "../../src/sim/geometry"
import rec "../../src/sim/records"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("action-single-event mismatch case=%d %s\n",k,s);os.exit(3)}
recovery :: proc(p,current,scratch:[]u8)->rec.Recovery_Refresh_Input {
 out:rec.Recovery_Refresh_Input
 out.record_present=true;out.record_count=8;out.info34=i8(i32(u32le(p[8:])));out.id=i32(u32le(p[12:]));out.info_present=u32le(p[16:])!=0;out.index_limit=i32(u32le(p[20:]));out.club24=u32le(p[24:])!=0;out.club39=u32le(p[28:])!=0
 copy(out.row[:],p[32:63]);copy(out.current[:],current[:8]);copy(out.date_scratch[:],scratch[:8]);return out
}
check_draw :: proc(k:int,d:r.Draw_Record,p:[]u8){
 if d.site!=u32le(p)||d.depth!=u32le(p[4:])||d.bound!=i32(u32le(p[8:]))||d.result!=i32(u32le(p[12:]))||d.before!=state(p[16:])||d.after!=state(p[28:]) {fail(k,"ordered RNG")}
}
check_locals :: proc(k:int,severity,kind:[2]i8,factors:[2]u32,b:[]u8){
 for side in 0..<2 {
  if i32(severity[side])!=i32(u32le(b[side*4:]))||i32(kind[side])!=i32(u32le(b[8+side*4:]))||factors[side]!=u32le(b[16+side*4:]) {fmt.eprintf("side=%d expected factor=%08x actual=%08x\n",side,u32le(b[16+side*4:]),factors[side]);fail(k,"locals/risk")}
 }
}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 base::16+3328;row_size::3668
 if len(raw)!=base+24576*row_size||u32le(raw)!=0x31455341||u32le(raw[4:])!=24576||u32le(raw[8:])!=row_size||u32le(raw[12:])!=3328 {os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=51000*4 {os.exit(2)};defer delete(tb)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tb[i*4:]))}
 total,updates0,updates1,cross_branch_witnesses:=0,0,0,0;event_total,full_returns,entered:=0,0,0
 registrations,allocations,frees,merge_effect_witnesses:=0,0,0,0
 for k in 0..<24576 {
  b:=raw[base+k*row_size:];if u32le(b)!=u32(k)||u32le(b[8:])>3 {fail(k,"id/link")}
  p0,p1:=b[12:106],b[106:200]
  injury_rows:[9][48]u8;for &v,i in injury_rows {v[0]=b[248+i]}
  input:g.Action_Pair_Risk_Input;input.link=g.Action_Risk_Link(u32le(b[8:]));input.first={random=state(b[200:]),precision=n.Precision(u32le(b[4:])),field4d=u32le(p0),info2d=i8(i32(u32le(p0[4:]))),recovery=recovery(p0,b[224:],b[232:]),injury_rows=injury_rows[:],injury_classes=raw[16:base]}
  input.second_field4d=u32le(p1);input.second_info2d=i8(i32(u32le(p1[4:])));input.second_recovery=recovery(p1,b[224:],b[232:])
  ex:=b[896:2912]
  low_input:g.Action_Low_Event_Input;low_input.risk=input;low_input.tokens[0]=0x20001000
  if input.link!=.Absent {low_input.tokens[1]=input.link==.Same_Player?0x20001000:0x20001200}
  copy(low_input.players[0][:],ex[232:678]);copy(low_input.players[1][:],ex[678:1124]);low_input.counter=i16(i32(u32le(ex[28:])));low_input.match_flag=u8(u32le(ex[36:]))
  sx:=b[2912:3668]
  t:=h.Tracking{backing=context.allocator};a:=mem.Allocator{procedure=h.track,data=&t};owner,nodes:=h.seed(&t,a,sx[116:374]);before:=h.snapshot(&t,owner,&nodes)
  for v,i in before {if v!=sx[116+i] {fail(k,"registry seed")}}
  t.phase=true
  if k==0 {
   _,accepted:=g.action_single_event(low_input,0,table[:],&owner,a);if accepted {fail(k,"zero flag accepted")}
   _,accepted=g.action_single_event(low_input,1,table[:],nil,a);if accepted {fail(k,"nil registry owner accepted")}
  }
  combined,ok:=g.action_single_event(low_input,u8(u32le(sx)),table[:],&owner,a);if !ok {fail(k,"domain")};low:=combined.base;selection:=combined.selection;out:=low.risk
  if selection.threshold!=i32(u32le(sx[4:]))||selection.trace.count!=u32le(sx[8:])||selection.selected!=low.event_called {fail(k,"continuous selection")}
  for j in 0..<int(selection.trace.count) {check_draw(k,selection.trace.records[j],sx[12+j*40:])}
  for v in sx[12+int(selection.trace.count)*40:92] {if v!=0 {fail(k,"unused selection trace")}}
  if selection.trace.records[0].before!=out.random {fail(k,"risk to selector state")}
  if low.event_called&&low.event.draws.count>0&&low.event.draws.records[0].before!=selection.random {fail(k,"selector to event state")}
  if u32(low.event.registration_called)!=u32le(sx[92:])||low.event.registry_steps!=u32le(sx[96:])||low.event.setter_calls!=u32le(sx[112:]) {fail(k,"registration/setter counts")}
  after:=h.snapshot(&t,owner,&nodes);for v,i in after {if v!=sx[374+i] {fmt.eprintf("registry offset=%d\n",i);fail(k,"registry result")}}
  allocation_count:=0
  for entry in t.entries[:t.n] {if entry.is_new {
   if allocation_count>=3 {fail(k,"allocation overflow")};p:=sx[632+allocation_count*12:];logical,actual:=6,6;site:u32=0x68cfd6
   if entry.token==1 {logical=14;actual=size_of(rec.Event_Registry);site=0x62be25}else if entry.token>=100&&entry.token<200 {logical=14;actual=size_of(rec.Owned_List_Node);site=0x68d137;if u32le(sx[120:])==0 {site=0x68d0f1}}
   if site!=u32le(p)||entry.token!=u32le(p[8:])||u32(logical)!=u32le(p[4:])||entry.size!=actual||u32le(sx[668+allocation_count*4:])!=16 {fail(k,"allocation kind/order")};allocation_count+=1
  }}
  if u32(allocation_count)!=u32le(sx[100:])||u32(allocation_count)!=u32le(sx[104:]) {fail(k,"allocation count")}
  // Every byte of unused journals must be zero, including after a merge.
  for v in sx[632+allocation_count*12:668] {if v!=0 {fail(k,"unused allocation journal")}}
  for v in sx[668+allocation_count*4:680] {if v!=0 {fail(k,"unused heap journal")}}
  registrations+=int(low.event.registration_called);allocations+=allocation_count
  if low.event.registration_called&&allocation_count==0 {
   without:=g.Action_Event_Input{player=low_input.players[0],source_token=low_input.tokens[0],info2d=input.first.info2d,counter=low_input.counter,match_flag=low_input.match_flag,code=0xffffffff,severity=u32(u8(selection.severity)),precision=input.first.precision,random=selection.random}
   unmerged,valid:=g.action_event(without,table[:]);if !valid {fail(k,"unmerged witness domain")}
   if unmerged.player!=low.event.player||unmerged.random!=low.event.random {merge_effect_witnesses+=1}
  }
  if err:=rec.delete_event_registry(&owner,a);err!=nil||owner!=nil {fail(k,"cleanup")}
  if t.free_count!=t.n||u32(t.free_count)!=u32le(sx[108:]) {fail(k,"free count")}
  for v,i in t.frees {if v!=u32le(sx[680+i*4:]) {fail(k,"free order")}}
  for entry in t.entries[:t.n] {if !entry.freed {fail(k,"leak")}}
  frees+=t.free_count
  if u32(low.full_return)!=u32le(ex)||u32(low.event_called)!=u32le(ex[4:])||u32(low.event.entered)!=u32le(ex[8:]) {fail(k,"return/event admission")}
  if low.continuation!=0||low.counter!=i16(i32(u32le(ex[32:])))||u32(low.match_flag)!=u32le(ex[40:]) {fail(k,"continuation/counter/flag")}
  if low.random!=state(ex[56:])||out.random!=state(ex[44:]) {fail(k,"continuous risk/event RNG")}
  if low.event_called {
   if u32le(ex[12:])!=u32(u8(selection.code))||i8(u8(u32le(ex[16:])))!=selection.severity||u32le(ex[20:])!=low_input.tokens[0]||u32le(ex[24:])!=0 {fail(k,"actual event arguments")}
  }else{for byte in ex[12:28] {if byte!=0 {fail(k,"absent event arguments")}}}
  for side in 0..<2 {for byte,i in low.players[side] {if byte!=ex[1124+side*446+i] {fmt.eprintf("player=%d offset=%x\n",side,i);fail(k,"full player writes/alias")}}}
  if low.event.draws.count!=u32le(ex[68:]) {fail(k,"event draw count")}
  for j in 0..<int(low.event.draws.count) {check_draw(k,low.event.draws.records[j],ex[72+j*40:])}
  for byte in ex[72+int(low.event.draws.count)*40:232] {if byte!=0 {fail(k,"unused event trace")}}
  event_total+=int(low.event.draws.count)+int(selection.trace.count);full_returns+=int(low.full_return);entered+=int(low.event.entered)
  if out.random!=state(b[212:])||out.first.random!=state(b[281:]) {fail(k,"final/seam RNG")}
  check_locals(k,out.first.severity,out.first.injury_kind,out.first.factor_bits,b[257:]);check_locals(k,out.severity,out.injury_kind,out.factor_bits,b[332:])
  for v,i in out.first.recovery.row {if v!=b[301+i]||v!=p0[63+i] {fail(k,"first row seam/final")}}
  for v,i in out.second_recovery.row {if v!=p1[63+i] {fail(k,"second/shared row")}}
  for v,i in out.first.recovery.date_scratch {if v!=b[293+i] {fail(k,"first scratch")}}
  for v,i in out.second_recovery.date_scratch {if v!=b[240+i] {fail(k,"final shared scratch")}}
  tokens:=[2]u32{out.first.lookup_token,out.second_lookup_token};hints:=[2]u32{u32(out.first.hint),u32(out.second_hint)};lookups:=[2]u32{out.first.lookup_calls,out.second_lookup_calls};classes:=[2]u32{out.first.class_calls,out.second_class_calls};hint_calls:=[2]u32{out.first.hint_calls,out.second_hint_calls};copies:=[2]u32{u32(out.first.recovery.updated),u32(out.second_recovery.updated)};elapsed:=[2]i32{out.first.recovery.elapsed,out.second_recovery.elapsed}
  for side in 0..<2 {
   if tokens[side]!=u32le(b[356+side*4:])||hints[side]!=u32le(b[364+side*4:])||lookups[side]!=u32le(b[372+side*4:])||classes[side]!=u32le(b[380+side*4:])||hint_calls[side]!=u32le(b[388+side*4:])||copies[side]!=u32le(b[396+side*4:])||elapsed[side]!=i32(u32le(b[404+side*4:])) {fail(k,"helper/token/hint/update metadata")}
  }
  count:=out.first.prefix.draw_count+u32(out.first.injury_draw_called)+u32(out.second_injury_draw_called);if count!=u32le(b[412:]) {fail(k,"draw count")}
  j:=0;for j<int(out.first.prefix.draw_count) {check_draw(k,out.first.prefix.draws[j],b[416+j*40:]);j+=1}
  if out.first.injury_draw_called {check_draw(k,out.first.injury_draw,b[416+j*40:]);j+=1}
  if out.second_injury_draw_called {check_draw(k,out.second_injury_draw,b[416+j*40:]);j+=1}
  for byte in b[416+j*40:896] {if byte!=0 {fail(k,"unused trace")}}
  if input.link==.Distinct||input.link==.Shared_Metadata {
   naive,valid:=n.action_first_injury_risk(input.second_field4d,input.second_info2d,out.second_lookup_token!=0,out.second_hint,input.first.precision)
   if valid&&naive!=out.factor_bits[1] {cross_branch_witnesses+=1}
  }
  if input.link==.Same_Player {
   bad:=input;bad.second_field4d=0x7fc12345;bad.second_info2d= -128;bad.second_recovery.record_present=false
   same,accepted:=g.action_pair_risk(bad,table[:]);if !accepted||same.random!=out.random||same.factor_bits!=out.factor_bits||same.severity!=out.severity||same.second_recovery.row!=out.second_recovery.row {fail(k,"same-player identity ignored")}
  }
  if input.link==.Distinct&&out.second_recovery.updated {
   bad:=input;bad.second_recovery.club39=true;_,accepted:=g.action_pair_risk(bad,table[:]);if accepted {fail(k,"second cold club accepted")}
  }
  total+=int(count);updates0+=int(copies[0]);updates1+=int(copies[1])
 }
 if merge_effect_witnesses==0 {fail(0,"no registration-before-effects witnesses")}
 if cross_branch_witnesses==0 {fail(0,"no cross-player branch witnesses")}
 fmt.printf("registrations=%d allocations=%d frees=%d merge_effect_witnesses=%d\n",registrations,allocations,frees,merge_effect_witnesses)
 fmt.printf("cases=24576 full_returns=%d event_entries=%d risk_RNG=%d event_RNG=%d total_RNG=%d cross_branch_witnesses=%d mismatches=0\n",full_returns,entered,total,event_total,total+event_total,cross_branch_witnesses)
}
