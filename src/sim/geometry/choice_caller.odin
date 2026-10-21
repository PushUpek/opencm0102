package geometry
import n "../numeric"
import r "../random"
import rec "../records"

Choice_Player :: struct {data:[446]u8,record:u32,aux30,aux3b:i8}
Choice_Caller_Input :: struct {
 players:[40]Choice_Player,tactics:[2][11]u16,flags:[2][256]u64,cells:[2][108]Neighbor_Cell,
 external:[2]rec.External_Input,roster_records:[2][20]u32,roster_slots:[2][20]i8,
 has_context:bool,context_word:i16,
 subject,match_side:u8,source_x,source_y,selector,state:i8,line_af,line_b0:u8,
 match_tactics:[2]u32,match_angle:i16,angles:[407]i16,
 class_present:bool,class_id:i32,class_ids:[9]i32,source_trait:i8,relations:Choice_Relations,
 random:r.State,precision:n.Precision,initial_outputs:[4]u8,
}
Choice_Full_Proposal :: struct {candidate:u8,outputs:[4]u8,old_score,score:i32}
Choice_Caller_Draw :: struct {candidate:u32,record:r.Draw_Record}
Choice_Caller_Result :: struct {
 best:Choice_Reduction,random:r.State,match_flag:u8,entered:[40]bool,status:[40]u8,
 proposal_count:int,proposals:[40]Choice_Full_Proposal,
 draw_count:int,draws:[1024]Choice_Caller_Draw,
}
choice_u32 :: proc(b:[446]u8,at:int)->u32 {return u32(b[at])|u32(b[at+1])<<8|u32(b[at+2])<<16|u32(b[at+3])<<24}
choice_i16 :: proc(b:[446]u8,at:int)->i16 {return i16(u16(b[at])|u16(b[at+1])<<8)}
choice_trace :: proc(out:^Choice_Caller_Result,candidate:u32,trace:r.Draw_Trace)->bool {
 if out.draw_count+int(trace.count)>len(out.draws) {return false}
 for j in 0..<int(trace.count) {out.draws[out.draw_count]={candidate,trace.records[j]};out.draw_count+=1}
 return true
}
choice_target_angle :: proc(input:^Choice_Caller_Input,x,y,tx,ty:i8)->(angle:i16,ok:bool) {
 if x==tx && y==ty {return input.match_angle,true}
 index:=int(ty)-int(y)+(int(tx)-int(x))*24
 if index< -203 || index>203 {return 0,false};return input.angles[index+203],true
}
choice_role_state :: proc(input:^Choice_Caller_Input)->(state:Role_State) {
 state.tactics=input.tactics
 for &p,i in state.players {b:=input.players[i].data;p.slot=i8(b[0x19]);p.side=i8(b[0x27]);p.busy=b[0x2b];p.x=i8(b[0x102]);p.y=i8(b[0x103]);p.has_match=u8(choice_u32(b,0x19e)!=0)}
 return
}
choice_flags :: proc(input:^Choice_Caller_Input,p:Role_Player)->(flags:u64,ok:bool) {
 if p.side<0 || p.side>1 || p.has_match==0 {return 0,false}
 return input.flags[p.side][int(p.slot)+128],true
}
// Independent full 006C6A30 generation in the finite pitch/record domain.
// Only raw/normalized source data is supplied; no helper answer or score is input.
choice_caller :: proc(configuration:Choice_Caller_Input,table:[]i32)->(out:Choice_Caller_Result,ok:bool) {
 input:=configuration
 if input.subject>=40 || input.match_side>1 || !r.valid(input.random,table,input.precision) {return {},false}
 state:=choice_role_state(&input);subject:=state.players[input.subject];source:=input.players[input.subject];s:=source.data
 if subject.side<0 || subject.side>1 || subject.x<0 || subject.x>8 || subject.y<0 || subject.y>11 || source.record==0 {return {},false}
 p:=input.precision;out.random=input.random;out.best.outputs=input.initial_outputs
 trace:r.Draw_Trace
 first,first_ok:=r.bounded_traced(&out.random,table,500,p,&trace,0x6c6ac1);if !first_ok {return {},false}
 second,second_ok:=r.bounded_traced(&out.random,table,500,p,&trace,0x6c6ae3);if !second_ok || !choice_trace(&out,0xffffffff,trace) {return {},false}
 out.best.score=(i32(choice_i16(s,0x29))-1000)*3-first+second
 counts:[2][108]i8;corridor_cells:[2][108]Corridor_Cell
 for side in 0..<2 {for cell,i in input.cells[side] {
  counts[side][i]=cell.count;corridor_cells[side][i].count=cell.count
  for j in 0..<max(0,min(11,int(cell.count))) {id:=cell.ids[j];if id>=40 {return {},false};player:=state.players[id];corridor_cells[side][i].players[j]={player.slot,i8(player.busy)}}
 }}
 source_goal_angle,angle_ok:=choice_target_angle(&input,subject.x,subject.y,4,subject.side==0?i8(11):i8(0));if !angle_ok {return {},false}
 if !position_half(u8(subject.side),subject.y) {
  goal,goal_ok:=goal_predicate({state=state,subject_index=input.subject,blocked_count=counts[1-int(subject.side)][int(subject.y)+int(subject.x)*12],current_angle=choice_i16(s,0x19a),target_angle=source_goal_angle,precision=p});if !goal_ok {return {},false}
  if goal.value==1 {facing,facing_ok:=goal_facing(u8(subject.side),subject.x,subject.y,choice_i16(s,0x19a),source_goal_angle);if !facing_ok {return {},false};if facing {return out,true}}
 }
 opponents:[20]Distance_Candidate;other:=1-int(input.match_side)
 for &q,i in opponents {player:=state.players[other*20+i];word:u16;if player.has_match!=0 && player.slot>=0 && player.slot<11 {if player.side<0 || player.side>1 {return {},false};word=role_word(&state,player,player.slot)};q={slot=player.slot,tactical_word=word,busy=player.busy,x=player.x,y=player.y}}
 source_distance,distance_ok:=minimum_candidate_distance(opponents,subject.x,subject.y,1);if !distance_ok {return {},false}
 source_flags,flags_ok:=choice_flags(&input,subject);if !flags_ok {return {},false}
 coefficient:u32=0x3e4ccccd
 if input.class_present {
  for i in 0..<6 {if input.class_id==input.class_ids[i] {coefficient=0x3f800000;break}}
  if coefficient!=0x3f800000 {for i in 6..<9 {if input.class_id==input.class_ids[i] {coefficient=0x3f19999a;break}}}
 }
 source_word:=role_word(&state,subject,subject.slot)
 for i in int(input.match_side)*20..<int(input.match_side)*20+20 {
  c:=state.players[i];b:=input.players[i].data;if c.slot<0 || i==int(input.subject) {continue}
  if c.side<0 || c.side>1 {return {},false}
  if source_word==1 && (input.match_side==0 && c.y<input.source_y || input.match_side==1 && c.y>input.source_y) {continue}
  candidate_distance,candidate_distance_ok:=minimum_candidate_distance(opponents,c.x,c.y,1);if !candidate_distance_ok {return {},false}
  corridor:u8
  if input.selector!=54 && input.selector!=55 {
   // 006F9F90 indexes the angle table inline, including displacement zero.
   // Unlike 006CB6C0, it does not substitute match+8ED8 for coincident cells.
   angle_index:=int(c.y)-int(subject.y)+(int(c.x)-int(subject.x))*24
   if angle_index< -203 || angle_index>203 {return {},false}
   angle:=input.angles[angle_index+203]
   gate,gate_ok:=angle_gate({corridor={cells=corridor_cells,match_side=input.match_side,x=subject.x,y=subject.y,target_x=c.x,target_y=c.y},current_angle=choice_i16(s,0x19a),target_angle=angle,attribute=i8(s[0x10b]),mode=1,box_side=u8(subject.side),has_box_side=true,first=transmute(u32)source_distance,second=transmute(u32)candidate_distance,output_present=true,output_byte=0,random=out.random,precision=p},table)
   if !gate_ok || !choice_trace(&out,u32(i),gate.draws) {return {},false};out.random=gate.random;corridor=gate.output_byte;if !gate.accepted {continue}
  }
  initial,initial_ok:=choice_initial({state=state,match_side=input.match_side,candidate=u8(i),word35=choice_i16(b,0x35),field4d=choice_u32(b,0x4d),precision=p});if !initial_ok {return {},false}
  out.entered[i]=true;out.status[i]=1
  target_angle,goal_angle_ok:=choice_target_angle(&input,c.x,c.y,4,c.side==0?i8(11):i8(0));if !goal_angle_ok {return {},false}
  goal,goal_ok:=choice_goal_adjust({initial={state=state,match_side=input.match_side,candidate=u8(i),word35=choice_i16(b,0x35),field4d=choice_u32(b,0x4d),precision=p},blocked_count=counts[1-int(c.side)][int(c.y)+int(c.x)*12],current_angle=choice_i16(b,0x19a),target_angle=target_angle,subject_flags=source_flags});if !goal_ok {return {},false}
  manager,manager_ok:=choice_manager_context({external=input.external[c.side],candidate_record=input.players[i].record,roster_records=input.roster_records[subject.side],roster_slots=input.roster_slots[subject.side],has_context=input.has_context,context_word=input.context_word,quality_score=goal.quality_score,field_f1=choice_u32(b,0xf1),precision=p});if !manager_ok {return {},false}
  position,position_ok:=choice_position_adjust({manager=manager,candidate_side=u8(c.side),candidate_x=c.x,candidate_y=c.y,subject_side=u8(subject.side),subject_y=subject.y,subject_flags=source_flags,match_tactic=input.match_tactics[subject.side],field99=choice_u32(b,0x99),field_e5=choice_u32(b,0xe5),field_c1=choice_u32(b,0xc1),precision=p});if !position_ok {return {},false}
  attribute,attribute_ok:=choice_attribute_gate(initial.tactic,i8(b[0x104]),i8(b[0x105]),i8(s[0x10b]),goal.bound_score,p);if !attribute_ok {return {},false}
  if attribute.called {
   trace={};draw,valid:=r.bounded_traced(&out.random,table,attribute.bound,p,&trace,0x6c7293);if !valid || !choice_trace(&out,u32(i),trace) {return {},false};attribute.neighbor_called=choice_attribute_gate_passes(attribute,draw)
  }
  neighbor,neighbor_ok:=choice_neighbor_step({state=state,cells=input.cells,match_side=input.match_side,candidate=u8(i),gate=attribute,attribute104=i8(b[0x104]),attribute105=b[0x105],attribute107=b[0x107],random=out.random,precision=p,distance_bits=initial.distance_bits,quality_score=manager.quality_score},table)
  if !neighbor_ok || !choice_trace(&out,u32(i),neighbor.helper.draws) {return {},false};out.random=neighbor.random
  lane,lane_ok:=choice_lane_adjust({candidate_side=u8(c.side),candidate_y=c.y,line_af=input.line_af,line_b0=input.line_b0,opponent_tactic=input.match_tactics[1-int(c.side)],subject106=s[0x106],candidate107=i8(b[0x107]),subject10b=i8(s[0x10b]),selector=input.selector,quality=neighbor.quality_score,target_x=neighbor.x,target_y=neighbor.y,source_x=input.source_x,source_y=input.source_y,match_side=input.match_side,random=out.random,precision=p},table)
  if !lane_ok || !choice_trace(&out,u32(i),lane.draws) {return {},false};out.random=lane.random
  density,density_ok:=choice_density_adjust({state=state,match_side=input.match_side,target_x=neighbor.x,target_y=neighbor.y,lane=lane,precision=p});if !density_ok {return {},false}
  action_angle,action_angle_ok:=choice_target_angle(&input,input.source_x,input.source_y,i8(neighbor.x),i8(neighbor.y));if !action_angle_ok {return {},false}
  action,action_ok:=choice_action_adjust({source_x=input.source_x,source_y=input.source_y,target_x=i8(neighbor.x),target_y=i8(neighbor.y),current_angle=choice_i16(s,0x19a),match_angle=input.match_angle,table_angle=action_angle,argument=lane.distance_bits,field=choice_u32(s,0xe5),state=s[0x2c],attribute2d=i8(s[0x2d]),attribute30=source.aux30,attribute3b=source.aux3b,quality=density.quality,random=out.random,precision=p},table)
  if !action_ok || !choice_trace(&out,u32(i),action.draws) {return {},false};out.random=action.random
  selector,selector_ok:=choice_selector_adjust({selector=input.selector,candidate=c,lane=lane,count=density.count,field_ad=choice_u32(b,0xad),field9d=choice_u32(b,0x9d),field99=choice_u32(b,0x99),field8d=choice_u32(b,0x8d),quality=action.quality,precision=p});if !selector_ok {return {},false}
  pressure,pressure_ok:=choice_pressure_adjust(neighbor.distance_bits,lane.attack_box,neighbor.moved,i8(s[0x106]),i8(s[0x10b]),choice_u32(b,0xad),coefficient,position.context_times_minus_four,p);if !pressure_ok {return {},false}
  tactic,tactic_ok:=choice_tactic_one({tactic=initial.tactic,source_side=u8(subject.side),source_y=subject.y,source106=i8(s[0x106]),distance=neighbor.distance_bits,quality=selector.quality,context_four=pressure.context_four,secondary=pressure.secondary,adjustment=position.numeric_adjustment,random=out.random,precision=p},table)
  if !tactic_ok || !choice_trace(&out,u32(i),tactic.draws) {return {},false};out.random=tactic.random;if !tactic.reached_end {out.status[i]=2;continue}
  box,box_ok:=choice_box_adjust({state=state,subject=input.subject,candidate=u8(i),match_side=input.match_side,source_x=input.source_x,source_y=input.source_y,target_own_box=lane.own_box,distance=neighbor.distance_bits,source106=i8(s[0x106]),quality=tactic.quality,precision=p});if !box_ok {return {},false}
  cross,cross_ok:=choice_cross_adjust({source_side=u8(subject.side),match_side=input.match_side,source_x=subject.x,source_y=subject.y,target_x=i8(neighbor.x),target_y=i8(neighbor.y),candidate_x=c.x,source106=i8(s[0x106]),source_flags=source_flags,candidate_ad=choice_u32(b,0xad),source8d=choice_u32(s,0x8d),source_e1=choice_u32(s,0xe1),quality=box.quality,context_four=tactic.context_four,adjustment=tactic.adjustment,context_score=position.context_score,precision=p});if !cross_ok {return {},false}
  candidate_flags,candidate_flags_ok:=choice_flags(&input,c);if !candidate_flags_ok {return {},false}
  route,route_ok:=choice_route_adjust({state=state,match_side=input.match_side,candidate=u8(i),source_x=input.source_x,source_y=input.source_y,target_x=i8(neighbor.x),target_y=i8(neighbor.y),lane=lane.lane,source_attack=position_box_target(u8(input.match_side==0),input.source_x,input.source_y),target_attack=lane.attack_box,candidate_flags=candidate_flags,distance=neighbor.distance_bits,quality=cross.quality,context_four=cross.context_four,adjustment=cross.adjustment,secondary=tactic.secondary,precision=p});if !route_ok {return {},false}
  near,near_ok:=choice_near_adjust({state=state,counts=counts,match_side=input.match_side,candidate=u8(i),source_y=input.source_y,target_y=i8(neighbor.y),source106=i8(s[0x106]),source10b=i8(s[0x10b]),tactic=initial.tactic,distance=route.distance,quality=route.quality,precision=p});if !near_ok {return {},false}
  final,final_ok:=choice_final({selector=input.selector,state=input.state,cross=cross.cross,target_x=i8(neighbor.x),target_y=i8(neighbor.y),distance=lane.distance_bits,field_d9=choice_u32(s,0xd9),field_e9=choice_u32(s,0xe9),quality=near.quality,four=route.context_four,context_score=cross.context_score,adjustment=route.adjustment,secondary=route.secondary,first=cross.numeric.first,second=cross.numeric.second,corridor=corridor,source_trait=input.source_trait,source_record=source.record,candidate_record=input.players[i].record,relations=input.relations,random=out.random,precision=p},table)
  if !final_ok || !choice_trace(&out,u32(i),final.draws) {return {},false};out.random=final.random;if final.rejected {out.status[i]=3;continue};if !final.selection.proposed {out.status[i]=4;continue}
  outputs:=[4]u8{final.selection.action,u8(neighbor.moved),neighbor.x,neighbor.y}
  out.status[i]=5;out.proposals[out.proposal_count]={u8(i),outputs,out.best.score,final.selection.score};out.proposal_count+=1
  _,reduce_ok:=choice_consider(&out.best,u8(i),outputs,final.selection.score);if !reduce_ok {return {},false}
 }
 return out,true
}
