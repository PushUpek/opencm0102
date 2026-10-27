package main
import "core:os"
import "core:fmt"
import "core:mem"
import "base:runtime"
import rec "../../src/sim/records"
import h "../../tools/event_registry_check"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
Cleanup_Tracking :: struct {
 backing:mem.Allocator,
 pointers:[64]rawptr,
 tokens:[64]u32,
 released:[64]bool,
 journal:[64]u32,
 count,events:int,
}
cleanup_release :: proc(data:rawptr,mode:mem.Allocator_Mode,size,alignment:int,old:rawptr,old_size:int,loc:runtime.Source_Code_Location)->([]byte,mem.Allocator_Error){
 t:=cast(^Cleanup_Tracking)data
 if mode!=.Free {return nil,.Mode_Not_Implemented}
 for p,i in t.pointers[:t.count] {if p==old {
  if t.released[i] || t.events>=64 {return nil,.Invalid_Pointer}
  t.released[i]=true;t.journal[t.events]=t.tokens[i];t.events+=1
  return t.backing.procedure(t.backing.data,mode,size,alignment,old,old_size,loc)
 }}
 return nil,.Invalid_Pointer
}
cleanup_register :: proc(t:^Cleanup_Tracking,p:rawptr,token:u32){if p==nil {os.exit(2)};t.pointers[t.count]=p;t.tokens[t.count]=token;t.count+=1}

carrier_player :: proc(s:^g.Decision_Execution_Carrier_Result,j:int)->(p:[446]u8,ok:bool){copy(p[:],s.match[0x4796+j*446:0x4796+(j+1)*446]);return p,true}
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64{return u64(u32le(b))|u64(u32le(b[4:]))<<32}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,what:string){fmt.eprintf("decision-execution-commentary mismatch case=%d %s\n",k,what);os.exit(3)}
arena_offset :: proc(input:[]u8,pointer:u32,size,k:int)->int{if pointer<0x20000000 || u64(pointer)-0x20000000+u64(size)>u64(len(input)) {fail(k,"fixture pointer")};return int(pointer-0x20000000)}
put32 :: proc(b:[]u8,at:int,v:u32){for j in 0..<4 {b[at+j]=u8(v>>uint(j*8))}}
main :: proc(){
 if len(os.args)!=4 || os.args[3]!="execute" {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<16 || u32le(raw)!=0x43524344 || u32le(raw[4:])!=422 || u32le(raw[8:])!=768 || u32le(raw[12:])!=44 {fmt.eprintln("bad header",raw[:16]);os.exit(2)};defer delete(raw)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(tb)!=204000 {os.exit(2)};defer delete(tb);table:[51000]i32;for &v,j in table {v=i32(u32le(tb[j*4:]))}
 pos:=3344;prefix_calls,draw_count,missing_rejections:=0,0,0
 for k in 0..<422 {
  row:=raw[pos:pos+32];pos+=32;if u32le(row)!=u32(k) || u32le(row[12:])!=1048576 {fmt.eprintln("bad row",k,pos,row[:16]);os.exit(2)}
  input:=raw[pos:pos+1048576];pos+=1048576;before:=raw[pos:pos+768];pos+=768;result:=raw[pos:pos+56];pos+=56;after:=raw[pos:pos+768];pos+=768;payload:=raw[pos:pos+892];pos+=892;world_after:=raw[pos:pos+17848];pos+=17848;lm:=raw[pos:pos+32];pos+=32;em:=raw[pos:pos+86806];pos+=86806
  dc:=int(u32le(result[28:]));draws:=raw[pos:pos+dc*44];pos+=dc*44
  precision:=n.Precision(u32le(row[8:]));header:[96]u8;put32(header[:],4,u32(precision));put32(header[:],16,0xffffffff);copy(header[28:40],row[20:32]);subject:=arena_offset(input,u32le(input[0xf582:]),446,k)
  put32(header[:],8,u32(input[subject+0x102]));put32(header[:],12,u32(input[subject+0x103]));put32(header[:],20,u32(before[0x8c])|u32(before[0x54])<<8|u32(before[0x94])<<16|u32(before[0x98])<<24)
  world:Full_Fixture
  // PC comes from the original case rather than the compact selected row index.
  full_fixture(&world,input,header[:],int(u32le(row[4:]))*3+(precision==.Bits_24?0:precision==.Bits_53?1:2),precision)
  meta:=arena_offset(input,u32le(input[0x4792:]),0x50,k);record:=arena_offset(input,u32le(input[subject+0x69:]),110,k)
  decision:g.Decision_Input;copy(decision.frame[:],before);decision.cached=i32(u32le(row[16:]))-1
  decision.score={side=input[subject+0x27],home=input[0xf5bd],away=input[0xf5f3],previous_home=input[meta+0x4b],previous_away=input[meta+0x4c],fixture_type=i16(u16(input[meta+0x30])|u16(input[meta+0x31])<<8),flags=u16(input[meta+0x38])|u16(input[meta+0x39])<<8,period=i16(u16(input[0x8ed4])|u16(input[0x8ed5])<<8)}
  for side in 0..<2 {copy(decision.pressure.roles[side][:],input[0x9796+side*0x18e3:0x9816+side*0x18e3])}
  caches:[2]u32;for side in 0..<2 {p:=u32le(input[0xf59e+side*4:]);if p!=0 {caches[side]=(p-0x20004796)/446+1}}
  blocks:[17][2]u32;calendar_blocks:[][2]u32
  if len(world.model.external[0].availability)!=0 {calendar:=arena_offset(input,u32le(input[0x18000:]),17*0xa6ef,k);for &v,j in blocks {v={u32le(input[calendar+j*0xa6ef+0x9ace:]),u32le(input[calendar+j*0xa6ef+0x9a01:])}};calendar_blocks=blocks[:]}
  config:g.Decision_Execution_Prefix_Input
  config.previous={previous={previous={previous={previous={decision=decision,choice=world.model,roster_base=0x20004796},cached=caches,weather=i8(input[0x4756]),pitch=i8(input[1])},match_bytes={input[0x1ab],input[0x1ac]},record5b=i8(input[record+0x5b])}},clock=i16(u16(input[0x8ed0])|u16(input[0x8ed1])<<8),record5c=i8(input[record+0x5c]),fixture_type=input[meta+0x3a],fixture_byte=input[meta+0x40],calendar_blocks=calendar_blocks}
  config.current_source_token=u32(world.model.subject)+1;config.counters={input[0x8d46],input[0x8d47]}
  for j in 0..<40 {p:=u32le(input[0x4796+j*446+0x69:]);if p!=0 {at:=arena_offset(input,p,110,k);config.record5d[j]=i8(input[at+0x5d]);config.record5d_present[j]=true}}
  factor_config:g.Decision_Execution_Factor_Context;cs:=int(input[subject+0x27]==0);factor_config.candidate_index=u8(cs*20);factor_config.flags=u32le(input[0xaa6d+cs*0x18e3:]);factor_config.team_flags=u32le(input[0x9766+cs*0x18e3:]);rt:=arena_offset(input,u32le(input[0x8ebc+cs*4:]),2,k);factor_config.tactic=u16(input[rt])|u16(input[rt+1])<<8;factor_config.match_byte=input[0x1ab+cs];
  sr:=arena_offset(input,u32le(input[0x8ebc+int(input[subject+0x27])*4:]),22,k);slot:=int(i8(input[subject+0x19]));source_role:u16;if slot>=0&&slot<=10 {source_role=u16(input[sr+slot*2])|u16(input[sr+slot*2+1])<<8};cw:g.Action_Target_Common_Context;cw.angles=world.model.angles;for side in 0..<2 {at:=arena_offset(input,u32le(input[0x8ebc+side*4:]),22,k);for j in 0..<11 {cw.roles[side][j]=u16(input[at+j*2])|u16(input[at+j*2+1])<<8}};for j in 0..<108 {for side in 0..<2 {cw.bucket_counts[j][side]=i8(input[0x215e+j*90+0x58+side])}}
  extra:g.Decision_Execution_Flags_Context;extra.keeper_index= -1;kp:=u32le(input[0xf58e+cs*4:]);if kp!=0 {extra.keeper_present=true;if kp>=0x20004796&&kp<0x20004796+40*446&&(kp-0x20004796)%446==0 {extra.keeper_index=i32((kp-0x20004796)/446)}else{at:=arena_offset(input,kp,446,k);extra.keeper_y=i8(input[at+0x103])}}
  cell:g.Action_Target_Cell_Context;cell.world=cw;cell.keeper=extra;cell.flags=factor_config.flags;cell.team_flags=factor_config.team_flags;cell.match_byte=factor_config.match_byte;cell.match_intensity=i8(input[0x8eaa]);cell.match_angle=i16(u16(input[0x8ed8])|u16(input[0x8ed9])<<8);cell.carrier_token=u32le(input[0xf582:]);
  cell.x=i8(input[0x8ea7]);cell.y=i8(input[0x8ea8]);grid:g.Action_Target_Select_Context
  for x in 0..<108 {for side in 0..<2 {base:=0x215e+x*90;count:=i8(input[base+0x58+side]);grid.counts[x][side]=count;if count>11{fail(k,"count")};for j in 0..<max(0,int(count)){token:=u32le(input[base+(side*11+j)*4:]);if token==0{grid.members[x][side][j]= -1}else{if token<0x20004796||(token-0x20004796)%446!=0||(token-0x20004796)/446>=40{fail(k,"cell pointer")};grid.members[x][side][j]=i8((token-0x20004796)/446)}}}}
  for j in 0..<40 {token:=u32le(input[0x4796+j*446+0x69:]);if token!=0 {cell.staff5c[j]=i8(input[arena_offset(input,token,110,k)+0x5c])}}
  risk_context:g.Decision_Execution_Risk_Context;injury_rows:[9][48]u8;for &v,j in injury_rows{copy(v[:],input[0x1d000+j*48:0x1d000+(j+1)*48])};risk_context.injuries=injury_rows[:];risk_context.classes=raw[16:3344]
  for j in 0..<40 {pa:=0x4796+j*446;ra:=arena_offset(input,u32le(input[pa+0x69:]),110,k);ia:=arena_offset(input,u32le(input[pa+0x6d:]),64,k);rid:=i32(u32le(input[ra:]));if rid<0||rid>=40{fail(k,"recovery row id")};rr:=&risk_context.recovery[j];rr.record_present=true;rr.id=rid;rr.record_count=i32(u32le(input[0x1c020:]));rr.index_limit=i32(u32le(input[0x1c008:]));rr.club24=u32le(input[ra+0x24:])!=0;rr.club39=u32le(input[ra+0x39:])!=0;rp:=u32le(input[ra+0x61:]);rr.info_present=rp!=0;if rp!=0 {ri:=arena_offset(input,rp,64,k);rr.info34=i8(input[ri+0x34])};copy(rr.row[:],input[0x1c100+int(rid)*31:0x1c100+(int(rid)+1)*31]);copy(rr.current[:],input[0x1c010:0x1c018]);copy(rr.date_scratch[:],input[0x1c018:0x1c020]);risk_context.info2d[j]=i8(input[ia+0x2d]);rr.precision=precision}
  dictionary:=new(g.Commentary_Dictionary);weights:[3]i16={1,2,3};for j in 0..<677{dictionary.definitions[j]={kind=0,history=0,count=3,bound=6};dictionary.weights[j]=weights[:]}
  comment_context:=g.Commentary_Run_Input{dictionary=dictionary,x=i8(input[0x8ea7]),y=i8(input[0x8ea8]),match_side=input[0x8eab],weather=u32le(input[0x4756:]),pitch=input[1],timed_minute=i16(u16(input[0x8d4c])|u16(input[0x8d4d])<<8),timed_side=input[0x8d4e],queue={match_mode=input[0x8eb3],minute_clock=input[0]!=0,clock=i16(u16(input[0x8ed0])|u16(input[0x8ed1])<<8),period=i16(u16(input[0x8ed4])|u16(input[0x8ed5])<<8)}}
  copy(comment_context.queue.queue[:],input[0x25000:0x27d6c]);fixture:=u32le(input[0x4792:]);if fixture!=0{fa:=arena_offset(input,fixture,0x1c,k);sub:=u32le(input[fa+0x18:]);comment_context.queue.fixture_filter=sub==0;if sub!=0{sa:=arena_offset(input,sub,0x4d,k);comment_context.queue.fixture_filter=input[sa+0x4c]==0}}
  grid.cell=cell;t:=h.Tracking{backing=context.allocator};alloc:=mem.Allocator{procedure=h.track,data=&t};owner,nodes:=h.seed(&t,alloc,input[0x1e000:0x1e000+258]);t.phase=true;comment_stage,valid:=g.decision_execution_commentary(config,i8(input[0x8ea9]),grid,risk_context,i16(u16(input[0xf639])|u16(input[0xf63a])<<8),input[0x8eb5],{match_side=input[0x8eab],commentary_context=u32le(input[0x8f7a:])},{direction={match_present=u32le(input[0xf5b2:])!=0,balance=i16(u16(input[0xf5ba])|u16(input[0xf5bb])<<8),clock=i16(u16(input[0x8ed0])|u16(input[0x8ed1])<<8),ball_y=i8(input[0x8ea8])},tactics=cw.roles,mode=input[0x8ebb]},comment_context,table[:],&owner,alloc);carrier_input:[65536]u8;copy(carrier_input[:],input[:65536]);follow_stage,follow_ok:=g.decision_execution_follow(&comment_stage,config,carrier_input,i8(input[0x8ea9]),{match_side=input[0x8eab],commentary_context=u32le(input[0x8f7a:])},{direction={match_present=u32le(input[0xf5b2:])!=0,balance=i16(u16(input[0xf5ba])|u16(input[0xf5bb])<<8),clock=i16(u16(input[0x8ed0])|u16(input[0x8ed1])<<8),ball_y=i8(input[0x8ea8])},tactics=cw.roles,mode=input[0x8ebb]},comment_context,table[:]);if !follow_ok{fail(k,"follow domain")};if follow_stage.called{carrier_input=follow_stage.follow.match};angle_context:=g.Decision_Carrier_Angle_Context{angles=cw.angles,table=table[:],precision=precision};for j in 0..<40{ia:=arena_offset(input,u32le(input[0x4796+j*446+0x6d:]),64,k);angle_context.info[j]={i8(input[ia+0x30]),i8(input[ia+0x3b])}};carrier_stage,carrier_ok:=g.decision_execution_carrier(&comment_stage,carrier_input,0x20000000,cw.roles,&angle_context);if !carrier_ok{fail(k,"carrier domain")};post_stage:=comment_stage.previous;registered:=&post_stage.previous;low:=&registered.previous;composed:=&low.previous;selected:=&composed.previous;if !valid{fail(k,"cell domain")};selection:=&selected.target.selection;execution:=&selected.previous.previous;stage:=selected.previous.action
  if selection.winner.player!=u32le(em[192:])||i32(selection.winner.score)!=i32(u32le(em[196:]))||u32(selection.winner.command)!=u32le(em[200:])||u32(selection.output1)!=u32le(em[204:])||u32(selection.output2)!=u32le(em[208:]) {fmt.eprintln("selection",k,selection.winner,selection.output1,selection.output2,"native",em[192:220]);fail(k,"cell winner")}
  effect_raw:u32;if selection.effect_called {idx:=int((selection.winner.player-0x20004796)/446);effect_raw=u32le(selection.players[idx][0x4d:])};if effect_raw!=u32le(em[216:]){fail(k,"effect")}
  tail_draws:=selection.draws;tail_count:=selection.draw_count;if selected.selection_called{stage.random=selection.random}
  if u32(composed.called)!=u32le(em[220:]){fail(k,"severity call")}
  if composed.called {for j in 0..<5 {if composed.arguments[j]!=u32le(em[224+j*4:]){fmt.eprintln(k,composed.arguments,em[224:244]);fail(k,"actual caller arguments")}};if composed.match_token!=u32le(em[244:])||u32le(em[248:])!=24{fail(k,"match/RET20 stack")};for j in 0..<2 {if i32(composed.risk.first.prefix.severity[j])!=i32(u32le(em[252+j*4:]))||i32(composed.risk.first.prefix.injury_kind[j])!=i32(u32le(em[260+j*4:]))||composed.risk.first.prefix.factor_bits[j]!=u32le(em[268+j*4:]){fail(k,"severity locals")}};for j in 0..<int(composed.risk.first.prefix.draw_count){tail_draws[tail_count]=composed.risk.first.prefix.draws[j];tail_count+=1};if composed.risk.first.injury_draw_called{tail_draws[tail_count]=composed.risk.first.injury_draw;tail_count+=1};if composed.risk.second_injury_draw_called{tail_draws[tail_count]=composed.risk.second_injury_draw;tail_count+=1};stage.random=composed.risk.random;for j in 0..<int(low.event.draws.count){tail_draws[tail_count]=low.event.draws.records[j];tail_count+=1};stage.random=low.random;for side in 0..<2 {for j in 0..<int(registered.loop.selections[side].trace.count){tail_draws[tail_count]=registered.loop.selections[side].trace.records[j];tail_count+=1};for step in registered.loop.events[:registered.loop.count] {if int(step.side)==side {for j in 0..<int(step.event.draws.count){tail_draws[tail_count]=step.event.draws.records[j];tail_count+=1}}}};stage.random=registered.random;split:=post_stage.helpers.direction_called?int(post_stage.helpers.before_direction_count):int(post_stage.post.draws.count)
 if follow_stage.called{for d in follow_stage.follow.draws{tail_draws[tail_count]=d;tail_count+=1}}else{for j in 0..<split{tail_draws[tail_count]=post_stage.post.draws.records[j];tail_count+=1}
 if post_stage.helpers.direction_called{for j in 0..<int(post_stage.helpers.complete.draws.count){tail_draws[tail_count]=post_stage.helpers.complete.draws.records[j];tail_count+=1}}
 for j in split..<int(post_stage.post.draws.count){tail_draws[tail_count]=post_stage.post.draws.records[j];tail_count+=1}};stage.random=post_stage.random
 if comment_stage.called{for d in comment_stage.commentary.draws{tail_draws[tail_count]=d;tail_count+=1};stage.random=comment_stage.random}
 for j in 0..<int(carrier_stage.draws.count){tail_draws[tail_count]=carrier_stage.draws.records[j];tail_count+=1}
 }
  expected_rows:[1240]u8;copy(expected_rows[:],input[0x1c100:0x1c100+1240]);scratch:[8]u8;copy(scratch[:],input[0x1c018:0x1c020])
  if composed.called {f:=&composed.risk.first;if u32le(em[276:])!=1||u32le(em[1564:])!=1||f.random!=state(em[304:]){fail(k,"risk seams/state")};for j in 0..<2{if i32(f.severity[j])!=i32(u32le(em[280+j*4:]))||i32(f.injury_kind[j])!=i32(u32le(em[288+j*4:]))||f.factor_bits[j]!=u32le(em[296+j*4:])||i32(composed.risk.severity[j])!=i32(u32le(em[1568+j*4:]))||i32(composed.risk.injury_kind[j])!=i32(u32le(em[1576+j*4:]))||composed.risk.factor_bits[j]!=u32le(em[1584+j*4:]){fmt.eprintln(k,f.factor_bits,composed.risk.factor_bits);fail(k,"risk factors/kinds/severity")}};rid:=int(risk_context.recovery[composed.first_index].id);copy(expected_rows[rid*31:(rid+1)*31],f.recovery.row[:]);for v,j in expected_rows{if v!=em[324+j]{fail(k,"first rows")}};for v,j in f.recovery.date_scratch{if v!=em[316+j]{fail(k,"first scratch")}};scratch=f.recovery.date_scratch
   if composed.second_index>=0{sid:=int(risk_context.recovery[composed.second_index].id);copy(expected_rows[sid*31:(sid+1)*31],composed.risk.second_recovery.row[:]);scratch=composed.risk.second_recovery.date_scratch}
  }else if u32le(em[276:])!=0||u32le(em[1564:])!=0{fail(k,"unexpected risk body")}
  for v,j in expected_rows{if v!=em[1600+j]{fail(k,"final rows")}};for v,j in scratch{if v!=em[1592+j]{fail(k,"final scratch")}}


  if u32(low.event_called)!=u32le(em[2844:])||u32(low.event.entered)!=u32le(em[2848:]){fail(k,"low call/admission/counter/flag")}
  if composed.called {if composed.risk.random!=state(em[2876:])||u32(!low.full_return)!=u32le(em[2840:])||low.continuation!=(low.full_return?u32(0):u32(0x6d0107)){fail(k,"low path/risk seam")}}
  else if low.event_called||low.full_return||u32le(em[2840:])!=0{fail(k,"unexpected low path")}
  if low.event_called {expected_args:=[4]u32{0xffffffff,0,composed.arguments[0],0};for v,j in expected_args{if v!=u32le(em[2852+j*4:]){fail(k,"low actual arguments")}}}
  for side in 0..<2 {
   at:=2888+side*24
   if u32(registered.loop.visited[side])!=u32le(em[at:]){fail(k,"normal visited")}
   if registered.loop.visited[side] {
    corr:=registered.loop.corrections[side]
    for j in 0..<2 {if corr.factors[j]!=u32le(em[at+4+j*4:])||i32(corr.severity[j])!=i32(u32le(em[at+12+j*4:])){fail(k,"normal correction")}}
    if registered.loop.selections[side].threshold!=i32(u32le(em[at+20:])){fail(k,"normal threshold")}
   }
  }
  if u32(registered.loop_called&&!registered.loop.early_return)!=u32le(em[2960:])||(registered.loop.count!=0)!=(u32le(em[2936:])!=0){fail(k,"normal return/events")}
  if registered.loop.count!=0 {
   first:=registered.loop.events[0];ev:=first.selected
   if ev.site!=u32le(em[2936:])||i32(ev.code)!=i32(u32le(em[2940:]))||ev.severity!=i8(u8(u32le(em[2944:])))||ev.source!=u32le(em[2948:])||ev.other!=u32le(em[2952:])||u32(first.side)!=u32le(em[2956:]){fail(k,"normal first outgoing event")}
  }
  rx:=em[2964:];if registered.loop.count!=u32le(rx){fail(k,"registered event count")}
  entered,setters,registrations,steps:=0,0,0,0
  for j in 0..<int(registered.loop.count) {
   step:=registered.loop.events[j];ev:=step.selected;p:=rx[32+j*302:]
   before:=registered.loop.selections[step.side].random
   if j>0&&registered.loop.events[j-1].side==step.side{before=registered.loop.events[j-1].event.random}
   if ev.site!=u32le(p)||u32(u8(ev.code))!=u32le(p[4:])||i32(ev.severity)!=i32(u32le(p[8:]))||ev.source!=u32le(p[12:])||ev.other!=u32le(p[16:])||before!=state(p[20:])||step.event.random!=state(p[32:]){fail(k,"registered ordered events/RNG")}
   entered+=int(step.event.entered);setters+=int(step.event.setter_calls);registrations+=int(step.event.registration_called);steps+=int(step.event.registry_steps)
  }
  if u32(entered)!=u32le(rx[4:])||u32(setters)!=u32le(rx[8:])||u32(registrations)!=u32le(rx[12:])||u32(steps)!=u32le(rx[16:]){fail(k,"registered helper counts")}
  // Replay computed events against a second owner to check every registry
  // checkpoint independently, without using any captured helper result.
  t2:=h.Tracking{backing=context.allocator};a2:=mem.Allocator{procedure=h.track,data=&t2};owner2,nodes2:=h.seed(&t2,a2,input[0x1e000:0x1e000+258]);t2.phase=true
  risk:=&registered.previous.previous
  rp:[2][446]u8;rp[0]=risk.previous.target.selection.players[risk.first_index];if risk.second_index>=0{rp[1]=risk.previous.target.selection.players[risk.second_index]}
  rc:=low.counter;rf:=low.match_flag
  for j in 0..<int(registered.loop.count) {
   step:=registered.loop.events[j];side:=int(step.side);other:=1-side;ev:=step.selected
   before:=registered.loop.selections[side].random;if j>0&&registered.loop.events[j-1].side==step.side{before=registered.loop.events[j-1].event.random}
   idx:=int(risk.first_index);if side==1{idx=int(risk.second_index)}
   ei:=g.Action_Event_Input{player=rp[side],source_token=ev.source,other_token=ev.other,info2d=risk_context.info2d[idx],counter=rc,match_flag=rf,code=u32(u8(ev.code)),severity=u32(u8(ev.severity)),precision=precision,random=before}
   if ev.other!=0{ei.other31=i16(u16(rp[other][0x31])|u16(rp[other][0x32])<<8)}
   actual,event_ok:=g.action_event_registered(ei,table[:],&owner2,risk_context.recovery[idx].id,a2);if !event_ok||actual!=step.event{fail(k,"registered checkpoint replay")}
   checkpoint:=h.snapshot(&t2,owner2,&nodes2);for v,x in checkpoint{if v!=rx[32+j*302+44+x]{fail(k,"per-event registry checkpoint")}}
   rp[side]=actual.player
   if risk.arguments[0]==risk.arguments[2]{rp[other]=actual.player}else if ev.other!=0{rp[other][0x31]=u8(u16(actual.other31));rp[other][0x32]=u8(u16(actual.other31)>>8)}
   rc=actual.counter;rf=actual.match_flag
  }
  if err:=rec.delete_event_registry(&owner2,a2);err!=nil{fail(k,"checkpoint replay cleanup")}
  snap:=h.snapshot(&t,owner,&nodes);for v,j in snap{if v!=rx[636+j]{fail(k,"registered final snapshot")}}
  count:=0;for entry in t.entries[:t.n]{if entry.is_new {
   p:=rx[894+count*12:];site:u32=0x68cfd6;logical,actual:=6,6
   if entry.token>=100&&entry.token<200{site=0x68d137;logical=14;actual=size_of(rec.Owned_List_Node)}
   if count>=3||site!=u32le(p)||u32(logical)!=u32le(p[4:])||entry.token!=u32le(p[8:])||entry.size!=actual||u32le(rx[930+count*4:])!=16{fail(k,"registered allocations")};count+=1
  }}
  if u32(count)!=u32le(rx[20:])||u32(count)!=u32le(rx[24:]){fail(k,"registered allocation counts")}
  if err:=rec.delete_event_registry(&owner,alloc);err!=nil||owner!=nil{fail(k,"registered cleanup")}
  if t.free_count!=t.n||u32(t.free_count)!=u32le(rx[28:]){fail(k,"registered free counts")};for v,j in t.frees{if v!=u32le(rx[942+j*4:]){fail(k,"registered free order")}}
  if registered.counter!=i16(i32(u32le(em[2868:])))||u32(registered.match_flag)!=u32le(em[2872:]){fail(k,"registered final counter/flag")}
  px:=em[3982:]
  if u32(post_stage.called)!=u32le(px)||post_stage.post.boundary!=u32le(px[4:])||u32(post_stage.source198_stored)!=u32le(px[8:])||u32(post_stage.source198_stored)!=u32le(px[12:]){fail(k,"post boundary/store/return")}
  if post_stage.called {
   post:=&post_stage.post
   if u32(post.match_side)!=u32le(px[16:])||(u32(post.counters[0])|u32(post.counters[1])<<8)!=u32le(px[20:])||post.frame30!=u32le(px[28:])||(post_stage.helpers.outgoing_argc>7?0:post.argc)!=u32le(px[32:])||post.bp!=u32le(px[68:]){fail(k,"post counters/frame/BP")}
   if post.field14_cleared&&u32le(px[24:])!=0{fail(k,"post cleared field14")}
   if post.argc!=0&&post.context_token!=u32le(px[36:]){fail(k,"post context")}
   for j in 0..<int(post_stage.helpers.outgoing_argc>7?0:post.argc){if post.args[j]&post.arg_masks[j]!=u32le(px[40+j*4:])&post.arg_masks[j]{fail(k,"post actual arguments")}}
  }
  if post_stage.source198_stored&&u32le(px[72:])!=8{fail(k,"actual caller RET4")}
  dx:=em[4090:];helpers:=&post_stage.helpers
  if post_stage.called {
   argc:=helpers.outgoing_argc!=0?helpers.outgoing_argc:post_stage.post.argc
   if argc!=u32le(dx){fail(k,"outgoing argc")}
   for j in 0..<int(helpers.outgoing_argc){if helpers.outgoing_args[j]&helpers.outgoing_masks[j]!=u32le(dx[4+j*4:])&helpers.outgoing_masks[j]{fail(k,"outgoing extra arguments")}}
  }
  hx:=em[4058:]
  expected_roles:u32;if helpers.role_called{expected_roles=helpers.role&0x30!=0?2:1}
  if u32(helpers.direction_called)!=u32le(hx)||expected_roles!=u32le(hx[4:])||(helpers.role_called&&u32(helpers.role)!=u32le(hx[8:])){fail(k,"helper execution/role word")}
  if helpers.direction_called {
   d:=&helpers.complete
   if u32(d.value)!=u32le(hx[12:])||u32le(hx[16:])&255!=u32(d.outputs[1])||u32le(hx[20:])!=u32le(input[0xf5b2:])||u32le(hx[24:])!=u32(u16(i16(u16(input[0xf5ba])|u16(input[0xf5bb])<<8)))||i32(u32le(hx[28:]))!=i32(d.prefix.balance){fail(k,"direction complete output")}
   if d.value!=0&&u32le(dx[44:])&255!=u32(d.outputs[0])||u32le(dx[48:])!=u32(d.outputs[2]){fmt.eprintln("locals",d.outputs,u32le(dx[44:]),u32le(dx[48:]));fail(k,"direction caller locals")}
  }
  late:=execution.previous.late;distance:=execution.previous.previous.distance;margin:=execution.previous.previous.previous.margin;action:=execution.previous.previous.previous.previous.action;tactic:=execution.previous.previous.previous.previous.previous.gate;choice:=execution.previous.previous.previous.previous.previous.step;out:=choice.followup;pressure:=choice.decision;prefix:=execution.action
  mask:=execution.previous.ebx_known_mask
  if late.exit_address!=u32le(lm) || late.stack_delta!=i32(u32le(lm[4:])) || late.pushed_argument!=u32le(lm[8:]) || u32(late.fixture_called)!=u32le(lm[12:]) || u32(late.context_called)!=u32le(lm[16:]) || mask!=u32le(lm[24:]) || late.ebx&mask!=u32le(lm[20:])&mask || u32le(lm[28:])!=1 {fail(k,"late boundary")}
  random:=late.random;if execution.action_called {random=stage.random;prefix_calls+=1}
  if u32(execution.action_called)!=u32le(em) || (u32(execution.counters[0])|u32(execution.counters[1])<<8)!=u32le(em[36:]) || u32le(em[44:])!=1 {fail(k,"prefix call/counters")}
  if execution.action_called {
   if u32(prefix.continuation)!=u32le(em[4:]) || prefix.stack_delta!=i32(u32le(em[8:])) || u32le(em[12:])!=late.pushed_argument || prefix.bl!=u8(late.pushed_argument) || u32(prefix.continuation&&prefix.bl!=0)!=u32le(em[32:]) {fail(k,"prefix boundary/helper")}
   if prefix.continuation {if em[48+0x2c]!=selection.flag {fail(k,"target output")};if (u32le(em[40:])&mask)!=(late.ebx&mask) || (execution.action_ebx&execution.action_ebx_known_mask)!=(u32le(em[16:])&execution.action_ebx_known_mask) || stage.ebp!=u32le(em[20:]) || u32le(em[24:])!=selection.winner.player || u32le(em[28:])!=0x20004796+u32(world.model.subject)*446 {fail(k,"prefix registers")};for known,j in prefix.frame_known {if known && (j==0x2c?selection.flag:j==0x18?selection.winner.command:j==0x12?selection.output1:j==0x13?selection.output2:j==0x20?u8(u16(selection.winner.score)):j==0x21?u8(u16(selection.winner.score)>>8):prefix.local_frame[j])!=em[48+j] {fail(k,"prefix local frame")}}}
   // The production adapter rejects missing reached metadata before the prefix.
   selected:=int(input[subject+0x27]==0);for j in selected*20..<selected*20+20 {if config.record5d_present[j] {bad:=config;bad.record5d_present[j]=false;_,accepted:=g.decision_execution_prefix(bad,table[:]);if accepted {fail(k,"missing record accepted")};missing_rejections+=1;break}}
  }
  for j in 0..<40 {p,player_ok:=g.decision_execution_follow_player(&comment_stage,&follow_stage,j);if carrier_stage.called{p,player_ok=carrier_player(&carrier_stage,j)};if !player_ok{fail(k,"player view")};for v,t in p {if v!=world_after[j*446+t] {fmt.eprintln("player",j,"offset",t,"port",v,"x86",world_after[j*446+t],"boundary",post_stage.post.boundary,"helpers",post_stage.helpers.direction_called,post_stage.helpers.role_called);fail(k,"players")}}};for side in 0..<2 {if action.cached[side]!=u32le(world_after[17840+side*4:]) {fail(k,"keeper caches")}}
  for v,j in late.frame {if v!=after[j] {fail(k,"parent frame")}}
  cached:u32;if decision.cached>=0 {cached=0x20004796+u32(decision.cached)*446}
  expected_word:=out.player_29;if carrier_stage.called{at:=0x4796+int(world.model.subject)*446+0x29;expected_word=u16(carrier_stage.match[at])|u16(carrier_stage.match[at+1])<<8};if expected_word!=u16(u32le(result)) || u32(u8(late.ebx))!=u32le(result[8:]) || cached!=u32le(result[12:]) || random!=state(result[16:]) || u32(pressure.pressure_called)!=u32le(result[32:]) || u32(u8(pressure.pressure_count))!=u32le(result[36:]) || i32(pressure.pressure_sum)!=i32(u32le(result[40:])) || u32(pressure.list_count)!=u32le(result[48:]) {fail(k,"legacy state")}
  flag:=input[0x8eb2];if out.choice_called {flag=out.choice.match_flag};if u32(flag)!=u32le(result[44:]) {fail(k,"match flag")}
  for j in 0..<int(pressure.appended_count) {for v,t in pressure.payloads[j] {if v!=payload[(int(u16(before[0x78])|u16(before[0x79])<<8)+j)*446+t] {fail(k,"pressure payload")}}}
  expected_site:u32;if out.choice_called {expected_site=g.position_box_target(u8(input[subject+0x27]==0),i8(input[subject+0x102]),i8(input[subject+0x103]))?0x711309:0x711296};if expected_site!=u32le(result[52:]) {fail(k,"choice call site")}
  total:=int(pressure.draws.count)+out.choice.draw_count+int(tactic.draws.count)+action.draw_count+action.shot.selection.draw_count+int(margin.draws.count)+int(distance.draws.count)+int(late.draws.count)+int(stage.draws.count)+tail_count;if total!=dc {fail(k,"draw count")}
  old_dc:=dc-int(stage.draws.count)-tail_count;previous_dc:=old_dc-int(late.draws.count)
  for j in 0..<dc {
   expected:r.Draw_Record;candidate:u32=0xffffffff
   if j>=dc-tail_count {expected=tail_draws[j-(dc-tail_count)]}else if j>=old_dc {expected=stage.draws.records[j-old_dc]}else if j>=previous_dc {expected=late.draws.records[j-previous_dc]}else if j<int(pressure.draws.count) {expected=pressure.draws.records[j]}else if j<int(pressure.draws.count)+out.choice.draw_count {d:=out.choice.draws[j-int(pressure.draws.count)];expected=d.record;candidate=d.candidate}else if j<int(pressure.draws.count)+out.choice.draw_count+int(tactic.draws.count) {expected=tactic.draws.records[j-int(pressure.draws.count)-out.choice.draw_count]}else if j>=previous_dc-int(distance.draws.count) {expected=distance.draws.records[j-(previous_dc-int(distance.draws.count))]}else if j>=previous_dc-int(distance.draws.count)-int(margin.draws.count) {expected=margin.draws.records[j-(previous_dc-int(distance.draws.count)-int(margin.draws.count))]}else{
    offset:=j-int(pressure.draws.count)-out.choice.draw_count-int(tactic.draws.count)
    if action.shot_called && offset>=action.before_shot_count && offset<action.before_shot_count+action.shot.selection.draw_count {expected=action.shot.selection.draws[offset-action.before_shot_count]}else{at:=offset;if action.shot_called && at>=action.before_shot_count+action.shot.selection.draw_count {at-=action.shot.selection.draw_count};expected=action.draws[at]}
   }
   actual:=draws[j*44:];if expected.site!=u32le(actual) || expected.depth!=u32le(actual[4:]) || candidate!=u32le(actual[8:]) || expected.bound!=i32(u32le(actual[12:])) || expected.result!=i32(u32le(actual[16:])) || expected.before!=state(actual[20:]) || expected.after!=state(actual[32:]) {fmt.eprintln("rng",j,"expected",expected,"candidate",candidate,"native",u32le(actual),u32le(actual[4:]),u32le(actual[8:]),i32(u32le(actual[12:])),i32(u32le(actual[16:])),state(actual[20:]),state(actual[32:]));fail(k,"ordered RNG")}
  }
  cx:=em[4146:];if u32(comment_stage.called)!=u32le(cx)||comment_stage.after_call!=u32le(cx[4:]){fail(k,"commentary continuation")}
  final_queue:=comment_context.queue.queue;if comment_stage.called{final_queue=comment_stage.commentary.queue}
  for b,j in final_queue{if b!=cx[16+j]{fmt.eprintln("comment queue",k,j,b,cx[16+j]);fail(k,"commentary queue")}}
  for side in 0..<2{for code in 0..<677{at:=4*(0x1f40+code+1000*side)-0x7ae2;expected:=u32le(input[at:]);if comment_stage.called{for mark in comment_stage.commentary.marks{if mark==u32(at){expected=1}}};if expected!=u32le(cx[11644+(side*677+code)*4:]){fail(k,"commentary marks")}}}
  cm:=em[21206:];if u32(post_stage.source198_stored)!=u32le(cm)||u32le(cm)!=u32le(cm[4:]){fail(k,"continuous cleanup reach")}
  if post_stage.source198_stored {
   initial_count:=int(u16(before[0x78])|u16(before[0x79])<<8);list:=rec.Owned_List{count=pressure.list_count};track:=Cleanup_Tracking{backing=context.allocator};ca:=mem.Allocator{procedure=cleanup_release,data=&track}
   for j in 0..<int(pressure.list_count){node:=new(rec.Owned_List_Node);data:=make([]u8,446);if j>=initial_count{copy(data,pressure.payloads[j-initial_count][:])};node.payload=raw_data(data);node.size=446;node.previous=list.tail;if list.tail!=nil{list.tail.next=node}else{list.head=node};list.tail=node;cleanup_register(&track,rawptr(node),100+u32(j));cleanup_register(&track,node.payload,200+u32(j))}
   saved_tail:=list.tail;co,err:=g.decision_execution_cleanup_owned(&comment_stage,&list,ca)
   if err!=nil||!co.called||co.cleanup.state!= -1||co.cleanup.value!=0||list.head!=nil||list.tail!=saved_tail||list.count!=pressure.list_count||list.extra!=0{fail(k,"portable continuous cleanup")}
   if u32le(cm[8:])!=1||u32le(cm[12:])!=0x2c0||i32(u32le(cm[16:]))!= -1||u32le(cm[20:])!=0||u32le(cm[24:])!=1||u32le(cm[28:])!=u32(track.events)||u32le(cm[48:])!=0||u32le(cm[52:])!=u32(list.count)||u32le(cm[56:])!=(list.count!=0?99+u32(list.count):0)||u32le(cm[60:])!=0{fail(k,"native cleanup ABI/header")}
   for token,j in track.journal[:track.events]{if token!=u32le(cm[32+j*4:]){fail(k,"free order")}}
  }
  if follow_stage.called{if !carrier_stage.called{for b,j in follow_stage.follow.match{if b!=em[21270+j]{fmt.eprintln("follow full world",k,j,b,em[21270+j]);fail(k,"follow world")}}};delete(follow_stage.follow.draws);free(follow_stage.follow)}
  if carrier_stage.called{for b,j in carrier_stage.match{if b!=em[21270+j]{fmt.eprintln("carrier full world",k,j,b,em[21270+j]);fail(k,"carrier world")}}}
  if comment_stage.called{delete(comment_stage.commentary.draws);delete(comment_stage.commentary.marks);delete(comment_stage.commentary.codes);delete(comment_stage.commentary.entries)};free(dictionary);free(comment_stage.previous)
  draw_count+=dc
 }
 if pos!=len(raw) || prefix_calls==0 || missing_rejections==0 {fmt.eprintln("bad end",pos,len(raw),prefix_calls,missing_rejections);os.exit(2)}
 fmt.printf("cases=422 action_prefix_calls=%d missing_record_rejections=%d RNG=%d mismatches=0\n",prefix_calls,missing_rejections,draw_count)
}
