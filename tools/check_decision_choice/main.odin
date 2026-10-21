package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64 {return u64(u32le(b))|u64(u32le(b[4:]))<<32}
state :: proc(b:[]u8)->r.State {return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,kind:string){fmt.eprintf("decision-choice mismatch case=%d kind=%s\n",k,kind);os.exit(3)}
arena_offset :: proc(input:[]u8,pointer:u32,size,k:int)->int {if pointer<0x20000000 || u64(pointer)-0x20000000+u64(size)>u64(len(input)) {fail(k,"fixture pointer")};return int(pointer-0x20000000)}
put32 :: proc(b:[]u8,at:int,value:u32){b[at]=u8(value);b[at+1]=u8(value>>8);b[at+2]=u8(value>>16);b[at+3]=u8(value>>24)}
main :: proc() {
 if len(os.args)!=3 && len(os.args)!=4 {os.exit(1)};tactic:=len(os.args)==4;late_score:=tactic && os.args[3]=="late";distance_score:=tactic && (os.args[3]=="distance" || late_score);margin_score:=tactic && (os.args[3]=="margin" || distance_score);action_score:=tactic && (os.args[3]=="action" || margin_score)
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<16 || u32le(raw)!=(late_score?u32(0x32504344):u32(0x31504344)) || u32le(raw[4:])!=(late_score?u32(576):u32(432)) || u32le(raw[8:])!=768 || u32le(raw[12:])!=44 {os.exit(2)};defer delete(raw)
 tr,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(tr)!=51000*4 {os.exit(2)};defer delete(tr)
 table:[51000]i32;for &v,i in table {v=i32(u32le(tr[i*4:]))}
 gate_draws,gate_adjusted,shot_calls:=0,0,0
 late_adjusted,late_contexts,late_early:=0,0,0
 pos:=16;normal,mode4,corridor,attack,draws_count,appended,nonzero_pressure:=0,0,0,0,0,0,0
 for k in 0..<(late_score?576:432) {
  if pos+32>len(raw) {os.exit(2)};row:=raw[pos:pos+32];pos+=32
  if u32le(row)!=u32(k) || u32le(row[12:])!=1048576 || pos+1048576+2484>len(raw) {os.exit(2)}
  fixture:=int(u32le(row[4:]));p:=n.Precision(u32le(row[8:]));input:=raw[pos:pos+1048576];pos+=1048576;before:=raw[pos:pos+768];pos+=768;result:=raw[pos:pos+56];pos+=56;after:=raw[pos:pos+768];pos+=768;payloads:=raw[pos:pos+892];pos+=892
  extra:[]u8;if action_score {if pos+17848>len(raw) {os.exit(2)};extra=raw[pos:pos+17848];pos+=17848}
  late_metadata:[]u8;if late_score {if pos+32>len(raw) {os.exit(2)};late_metadata=raw[pos:pos+32];pos+=32}
  dc:=int(u32le(result[28:]));if dc>65536 || pos+dc*44>len(raw) {os.exit(2)};draws:=raw[pos:pos+dc*44];pos+=dc*44
  header:[96]u8;put32(header[:],4,u32(p));put32(header[:],16,0xffffffff);copy(header[28:40],row[20:32])
  subject:=arena_offset(input,u32le(input[0xf582:]),446,k);put32(header[:],8,u32(input[subject+0x102]));put32(header[:],12,u32(input[subject+0x103]))
  put32(header[:],20,u32(before[0x8c])|u32(before[0x54])<<8|u32(before[0x94])<<16|u32(before[0x98])<<24)
  world:Full_Fixture;full_fixture(&world,input,header[:],fixture*3+(k%3),p)
  meta:=arena_offset(input,u32le(input[0x4792:]),0x50,k)
  decision:g.Decision_Input;copy(decision.frame[:],before);decision.cached=i32(u32le(row[16:]))-1
  decision.score={side=input[subject+0x27],home=input[0xf5bd],away=input[0xf5f3],previous_home=input[meta+0x4b],previous_away=input[meta+0x4c],fixture_type=i16(u16(input[meta+0x30])|u16(input[meta+0x31])<<8),flags=u16(input[meta+0x38])|u16(input[meta+0x39])<<8,period=i16(u16(input[0x8ed4])|u16(input[0x8ed5])<<8)}
  for side in 0..<2 {copy(decision.pressure.roles[side][:],input[0x9796+side*0x18e3:0x9796+side*0x18e3+128])}
  model,valid:=g.decision_choice_step({decision=decision,choice=world.model,roster_base=0x20004796},table[:]);if !valid {fail(k,"composed port domain")}
  out:=model.followup;bl:=model.decision.bl;final_random:=out.random;final_frame:=out.frame;gate:g.Decision_Tactic_Gate_Result;action:g.Decision_Action_Result;margin:g.Decision_Score_Margin_Result;distance:g.Decision_Distance_Result;late:g.Decision_Late_Result
  if tactic {
   composed,gate_ok:=g.decision_choice_tactic_step({decision=decision,choice=world.model,roster_base=0x20004796},table[:]);if !gate_ok {fail(k,"tactic composed domain")}
   gate=composed.gate;bl=gate.bl;final_random=gate.random;final_frame=gate.frame
  }
  if action_score {
   caches:[2]u32;for side in 0..<2 {pointer:=u32le(input[0xf59e+side*4:]);if pointer!=0 {caches[side]=(pointer-0x20004796)/446+1}}
   composed,action_ok:=g.decision_action_step({previous={decision=decision,choice=world.model,roster_base=0x20004796},cached=caches,weather=i8(input[0x4756]),pitch=i8(input[1])},table[:]);if !action_ok {fail(k,"action composed domain")}
   action=composed.action;bl=action.bl;final_random=action.random;final_frame=action.frame
   players:=action.players
   if margin_score {
    record:=arena_offset(input,u32le(input[subject+0x69:]),0x5c,k)
    extended,margin_ok:=g.decision_score_margin_step({previous={previous={decision=decision,choice=world.model,roster_base=0x20004796},cached=caches,weather=i8(input[0x4756]),pitch=i8(input[1])},match_bytes={input[0x1ab],input[0x1ac]},record5b=i8(input[record+0x5b])},table[:]);if !margin_ok {fail(k,"margin composed domain")}
    margin=extended.margin;players=extended.players;final_frame=margin.frame;final_random=margin.random
   }
   if distance_score {
    record:=arena_offset(input,u32le(input[subject+0x69:]),0x5c,k)
    extended,distance_ok:=g.decision_distance_step({previous={previous={previous={decision=decision,choice=world.model,roster_base=0x20004796},cached=caches,weather=i8(input[0x4756]),pitch=i8(input[1])},match_bytes={input[0x1ab],input[0x1ac]},record5b=i8(input[record+0x5b])}},table[:]);if !distance_ok {fail(k,"distance composed domain")}
    distance=extended.distance;final_frame=distance.frame;final_random=distance.random;bl=distance.bl
   }
   if late_score {
    record:=arena_offset(input,u32le(input[subject+0x69:]),0x5d,k)
    blocks:[17][2]u32;calendar_blocks:[][2]u32
    if len(world.model.external[0].availability)!=0 {
     calendar:=arena_offset(input,u32le(input[0x18000:]),17*0xa6ef,k)
     for &v,i in blocks {v={u32le(input[calendar+i*0xa6ef+0x9ace:]),u32le(input[calendar+i*0xa6ef+0x9a01:])}}
     calendar_blocks=blocks[:]
    }
    extended,late_ok:=g.decision_late_step({previous={previous={previous={previous={decision=decision,choice=world.model,roster_base=0x20004796},cached=caches,weather=i8(input[0x4756]),pitch=i8(input[1])},match_bytes={input[0x1ab],input[0x1ac]},record5b=i8(input[record+0x5b])}},clock=i16(u16(input[0x8ed0])|u16(input[0x8ed1])<<8),record5c=i8(input[record+0x5c]),fixture_type=input[meta+0x3a],fixture_byte=input[meta+0x40],calendar_blocks=calendar_blocks},table[:]);if !late_ok {fail(k,"late composed domain")}
    late=extended.late;if late.adjusted {late_adjusted+=1};if late.context_called {late_contexts+=1};if late.stack_delta== -4 {late_early+=1};players=extended.previous.previous.players
    final_frame=late.frame;final_random=late.random;bl=u8(late.ebx)
    if late.exit_address!=u32le(late_metadata) || late.stack_delta!=i32(u32le(late_metadata[4:])) || late.pushed_argument!=u32le(late_metadata[8:]) || u32(late.fixture_called)!=u32le(late_metadata[12:]) || u32(late.context_called)!=u32le(late_metadata[16:]) || extended.ebx_known_mask!=u32le(late_metadata[24:]) || late.ebx&extended.ebx_known_mask!=u32le(late_metadata[20:])&extended.ebx_known_mask || u32le(late_metadata[28:])!=1 {fail(k,"late exit/stack/helper/EBX mask")}
   }
   for player,j in players {for value,t in player {if value!=extra[j*446+t] {fmt.eprintf("player=%d offset=%x actual=%x expected=%x\n",j,t,value,extra[j*446+t]);fail(k,"shot player writes")}}}
   for side in 0..<2 {if action.cached[side]!=u32le(extra[17840+side*4:]) {fail(k,"keeper cache writes")}}
  }
  cached_pointer:u32;if decision.cached>=0 {cached_pointer=0x20004796+u32(decision.cached)*446}
  if out.player_29!=u16(u32le(result)) || (!tactic && out.opponent_tactic!=u32le(result[4:])) || u32(bl)!=u32le(result[8:]) || cached_pointer!=u32le(result[12:]) || final_random!=state(result[16:]) || u32(model.decision.pressure_called)!=u32le(result[32:]) || u32(u8(model.decision.pressure_count))!=u32le(result[36:]) || i32(model.decision.pressure_sum)!=i32(u32le(result[40:])) {fmt.eprintf("followup valid=%v expected-word=%d actual=%d pressure=%v/%d/%d\n",valid,out.player_29,u32le(result),model.decision.pressure_called,model.decision.pressure_count,model.decision.pressure_sum);fail(k,"register/player/RNG outputs")}
  if u32(model.decision.appended_count)!=u32le(result[48:]) {fail(k,"pressure appended count")}
  for j in 0..<int(model.decision.appended_count) {for value,t in model.decision.payloads[j] {if value!=payloads[j*446+t] {fail(k,"pressure payload")}}}
  appended+=int(model.decision.appended_count);if model.decision.pressure_count!=0 {nonzero_pressure+=1}
  for value,j in final_frame {if value!=after[j] {fmt.eprintf("frame byte=%x expected=%x actual=%x\n",j,value,after[j]);fail(k,"dispatcher frame")}}
  expected_site:u32;if out.choice_called {expected_site=0x711296;if g.position_box_target(u8(input[subject+0x27]==0),i8(input[subject+0x102]),i8(input[subject+0x103])) {expected_site=0x711309}}
  if expected_site!=u32le(result[52:]) {fail(k,"actual dispatcher choice call site")}
  flag:=input[0x8eb2];if out.choice_called {flag=out.choice.match_flag};if u32(flag)!=u32le(result[44:]) {fail(k,"match write")}
  total:=int(model.decision.draws.count)+out.choice.draw_count+int(gate.draws.count)+action.draw_count+action.shot.selection.draw_count+int(margin.draws.count)+int(distance.draws.count)+int(late.draws.count);if total!=dc {fail(k,"composed RNG count")}
  previous_dc:=dc-int(late.draws.count)
  for j in 0..<dc {
   expected:r.Draw_Record;candidate:u32=0xffffffff
   if j>=previous_dc {expected=late.draws.records[j-previous_dc]}else if j<int(model.decision.draws.count) {expected=model.decision.draws.records[j]}else if j<int(model.decision.draws.count)+out.choice.draw_count {d:=out.choice.draws[j-int(model.decision.draws.count)];expected=d.record;candidate=d.candidate}else if j<int(model.decision.draws.count)+out.choice.draw_count+int(gate.draws.count) {expected=gate.draws.records[j-int(model.decision.draws.count)-out.choice.draw_count]}else if j>=previous_dc-int(distance.draws.count) {expected=distance.draws.records[j-(previous_dc-int(distance.draws.count))]}else if j>=previous_dc-int(distance.draws.count)-int(margin.draws.count) {expected=margin.draws.records[j-(previous_dc-int(distance.draws.count)-int(margin.draws.count))]}else{
    offset:=j-int(model.decision.draws.count)-out.choice.draw_count-int(gate.draws.count)
    if action.shot_called && offset>=action.before_shot_count && offset<action.before_shot_count+action.shot.selection.draw_count {expected=action.shot.selection.draws[offset-action.before_shot_count]}else{at:=offset;if action.shot_called && at>=action.before_shot_count+action.shot.selection.draw_count {at-=action.shot.selection.draw_count};expected=action.draws[at]}
   }
   actual:=draws[j*44:]
   if expected.site!=u32le(actual) || expected.depth!=u32le(actual[4:]) || candidate!=u32le(actual[8:]) || expected.bound!=i32(u32le(actual[12:])) || expected.result!=i32(u32le(actual[16:])) || expected.before!=state(actual[20:]) || expected.after!=state(actual[32:]) {fail(k,"composed RNG event")}
  }
  if model.decision.exit_id==1 {mode4+=1}else{normal+=1}
  if out.corridor_called {corridor+=1};if out.choice_called && g.position_box_target(u8(input[subject+0x27]==0),i8(input[subject+0x102]),i8(input[subject+0x103])) {attack+=1}
  if action.shot_called {shot_calls+=1}
  gate_draws+=int(gate.draws.count);if gate.adjusted {gate_adjusted+=1};draws_count+=dc
 }
 if pos!=len(raw) || normal==0 || mode4==0 || corridor==0 || attack==0 || appended==0 || nonzero_pressure==0 {os.exit(2)}
 if late_score {if late_adjusted==0 || late_contexts==0 || late_early==0 {os.exit(2)};fmt.printf("late-gate adjusted=%d contexts=%d early=%d\n",late_adjusted,late_contexts,late_early)}
 if action_score {if shot_calls==0 {os.exit(2)};fmt.printf("action-score shot-calls=%d\n",shot_calls)}
 if tactic {if gate_draws==0 || gate_adjusted==0 {os.exit(2)};fmt.printf("tactic-gate draws=%d adjusted=%d\n",gate_draws,gate_adjusted)}
 fmt.printf("decision-choice cases=%d normal=%d mode4=%d corridor=%d attack=%d draws=%d appended=%d pressure=%d mismatches=0\n",late_score?576:432,normal,mode4,corridor,attack,draws_count,appended,nonzero_pressure)
}
