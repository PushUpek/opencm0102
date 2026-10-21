package main
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"

check_neighbor_step :: proc(input,event,draws,numerics:[]u8,k:int,precision:n.Precision,initial:Initial_Replay,gate:g.Choice_Attribute_Gate_Result,gate_after:r.State,table:[]i32,quality,context_four,context_adjustment,context_score:i32,source_x,source_y,selector:i8) {
 candidate:=u32le(event);at:=0x4796+int(candidate)*446
 cells:[2][108]g.Neighbor_Cell
 if gate.neighbor_called {
  for side in 0..<2 {for &cell,i in cells[side] {
   base:=0x215e+i*90;cell.count=i8(input[base+0x58+side]);if cell.count>11 {fail(k,"neighbor cell count")}
   for j in 0..<max(0,int(cell.count)) {
    ptr:=u32le(input[base+side*44+j*4:]);if ptr<0x20004796 || (ptr-0x20004796)%446!=0 || (ptr-0x20004796)/446>=40 {fail(k,"neighbor cell identity")};cell.ids[j]=u8((ptr-0x20004796)/446)
   }
  }}
 }
 io:=u32le(event[104:]);if io&65535!=0 {fail(k,"neighbor normalized inputs")}
 out,ok:=g.choice_neighbor_step({state=initial.role_state,cells=cells,match_side=input[0x8eae],candidate=u8(candidate),gate=gate,attribute104=i8(input[at+0x104]),attribute105=input[at+0x105],attribute107=input[at+0x107],incoming_x=0,incoming_y=0,random=gate_after,precision=precision,distance_bits=initial.results[candidate].distance_bits,quality_score=quality},table)
 target:=u32(out.x)|u32(out.y)<<8|u32(out.moved)<<16
 if !ok || target!=u32le(event[136:]) || out.distance_bits!=u32le(event[140:]) || out.quality_score!=i32(u32le(event[144:])) {fail(k,"independent neighbor caller step")}
 if gate.neighbor_called {
  if state(event[112:])!=gate_after || state(event[124:])!=out.random || u32(out.helper.accepted)!=u32le(event[108:]) || io!=(u32(out.helper.x)<<16|u32(out.helper.y)<<24) {fail(k,"independent neighbor result")}
 }else {for b in event[104:136] {if b!=0 {fail(k,"unexpected neighbor payload")}}}
 index:=0
 for j in 0..<len(draws)/44 {
  actual:=draws[j*44:];site:=u32le(actual);if u32le(actual[8:])!=candidate || (site!=0x6bceec && site!=0x6bcef5) {continue}
  if index>=int(out.helper.draws.count) {fail(k,"extra neighbor RNG")};expected:=out.helper.draws.records[index];index+=1
  if expected.site!=site || expected.depth!=u32le(actual[4:]) || expected.bound!=i32(u32le(actual[12:])) || expected.result!=i32(u32le(actual[16:])) || expected.before!=state(actual[20:]) || expected.after!=state(actual[32:]) {fail(k,"independent neighbor RNG")}
 }
 if index!=int(out.helper.draws.count) {fail(k,"missing neighbor RNG")}
 before:=state(event[148:]);if gate.called && before!=out.random {fail(k,"neighbor to lane RNG continuity")}
 subject:=arena_offset(input,u32le(input[0xf582:]),446,k);side:=input[at+0x27]
 lane,lane_ok:=g.choice_lane_adjust({candidate_side=side,candidate_y=i8(input[at+0x103]),line_af=input[0x8eaf],line_b0=input[0x8eb0],opponent_tactic=u32le(input[0x9766+(1-int(side))*0x18e3:]),subject106=input[subject+0x106],candidate107=i8(input[at+0x107]),subject10b=i8(input[subject+0x10b]),selector=selector,quality=out.quality_score,target_x=out.x,target_y=out.y,source_x=source_x,source_y=source_y,match_side=input[0x8eae],random=before,precision=precision},table)
 flags:=u32(u8(lane.lane))|u32(lane.attack_box)<<8|u32(lane.own_box)<<16
 if !lane_ok || flags!=u32le(event[180:]) || lane.quality!=i32(u32le(event[184:])) || lane.distance_bits!=u32le(event[188:]) || lane.random!=state(event[164:]) {fail(k,"independent lane adjustment")}
 start,end:=int(u32le(event[160:])),int(u32le(event[176:]))
 if start>end || end>len(draws)/44 || end-start!=int(lane.draws.count) {fail(k,"lane RNG interval")}
 for j in 0..<int(lane.draws.count) {
  expected:=lane.draws.records[j];actual:=draws[(start+j)*44:]
  if u32le(actual[8:])!=candidate || expected.site!=u32le(actual) || expected.depth!=u32le(actual[4:]) || expected.bound!=i32(u32le(actual[12:])) || expected.result!=i32(u32le(actual[16:])) || expected.before!=state(actual[20:]) || expected.after!=state(actual[32:]) {fail(k,"independent lane RNG")}
 }

 density,density_ok:=g.choice_density_adjust({state=initial.role_state,match_side=input[0x8eae],target_x=out.x,target_y=out.y,lane=lane,precision=precision})
 if !density_ok || u32(density.count)!=u32le(event[192:]) || density.quality!=i32(u32le(event[196:])) || u32(density.power_called)!=u32le(event[200:]) || density.power_bonus!=i32(u32le(event[204:])) {fail(k,"independent density adjustment")}
 power_count:=0
 for j in 0..<len(numerics)/26 {actual:=numerics[j*26:];if u32le(actual)!=0x6c76b9 || u32le(actual[4:])!=candidate {continue};power_count+=1;if !density.power_called || i32(u32le(actual[18:]))!=density.power_bonus {fail(k,"density power conversion")}}
 if power_count!=int(density.power_called) {fail(k,"density power presence")}

 action_before:=state(event[220:]);if action_before!=lane.random {fail(k,"density to action RNG continuity")}
 aux:=arena_offset(input,u32le(input[subject+0x6d:]),0x3c,k)
 angle_index:=int(out.y)-int(source_y)+(int(out.x)-int(source_x))*24
 if angle_index< -203 || angle_index>203 {fail(k,"action angle table domain")}
 action,action_ok:=g.choice_action_adjust({source_x=source_x,source_y=source_y,target_x=i8(out.x),target_y=i8(out.y),current_angle=i16(u16(input[subject+0x19a])|u16(input[subject+0x19b])<<8),match_angle=i16(u16(input[0x8ed8])|u16(input[0x8ed9])<<8),table_angle=i16(((angle_index+406)*17)%360),argument=lane.distance_bits,field=u32le(input[subject+0xe5:]),state=input[subject+0x2c],attribute2d=i8(input[subject+0x2d]),attribute30=i8(input[aux+0x30]),attribute3b=i8(input[aux+0x3b]),quality=density.quality,random=action_before,precision=precision},table)
 coords:=u32(u8(source_x))|u32(u8(source_y))<<8|u32(out.x)<<16|u32(out.y)<<24
 returned:=u32(action.direction.value)|u32(u16(action.direction.output))<<8
 if !action_ok || coords!=u32le(event[208:]) || lane.distance_bits!=u32le(event[212:]) || returned!=u32le(event[216:]) || action.quality!=i32(u32le(event[252:])) || action.random!=state(event[236:]) {fail(k,"independent action adjustment")}
 action_start,action_end:=int(u32le(event[232:])),int(u32le(event[248:]))
 if action_start>action_end || action_end>len(draws)/44 || action_end-action_start!=int(action.draws.count) {fail(k,"action RNG interval")}
 for j in 0..<int(action.draws.count) {
  expected:=action.draws.records[j];actual:=draws[(action_start+j)*44:]
  if u32le(actual[8:])!=candidate || expected.site!=u32le(actual) || expected.depth!=u32le(actual[4:]) || expected.bound!=i32(u32le(actual[12:])) || expected.result!=i32(u32le(actual[16:])) || expected.before!=state(actual[20:]) || expected.after!=state(actual[32:]) {fail(k,"independent action RNG")}
 }

 selector_out,selector_ok:=g.choice_selector_adjust({selector=selector,candidate=initial.role_state.players[candidate],lane=lane,count=density.count,field_ad=u32le(input[at+0xad:]),field9d=u32le(input[at+0x9d:]),field99=u32le(input[at+0x99:]),field8d=u32le(input[at+0x8d:]),quality=action.quality,precision=precision})
 if !selector_ok || u32(selector_out.score.called)!=u32le(event[256:]) || selector_out.score.bonus!=i32(u32le(event[260:])) || selector_out.quality!=i32(u32le(event[264:])) {fail(k,"independent selector score")}
 selector_count:=0
 for j in 0..<len(numerics)/26 {
  actual:=numerics[j*26:];if u32le(actual)!=0x6c77f6 || u32le(actual[4:])!=candidate {continue};selector_count+=1
  raw,valid:=f80_fixed(actual[8:18],64)
  if !selector_out.score.called || !valid || raw!=selector_out.score.raw || i32(u32le(actual[18:]))!=selector_out.score.bonus {fail(k,"selector raw arithmetic")}
 }
 if selector_count!=int(selector_out.score.called) {fail(k,"selector conversion presence")}

 record:=arena_offset(input,u32le(input[subject+0x69:]),0x1e,k);class_pointer:=u32le(input[record+0x1a:]);coefficient:u32=0x3e4ccccd
 if class_pointer!=0 {class_at:=arena_offset(input,class_pointer,4,k);id:=u32le(input[class_at:]);if id>=101 && id<=106 {coefficient=0x3f800000}else if id>=201 && id<=203 {coefficient=0x3f19999a}}
 pressure,pressure_ok:=g.choice_pressure_adjust(out.distance_bits,lane.attack_box,out.moved,i8(input[subject+0x106]),i8(input[subject+0x10b]),u32le(input[at+0xad:]),coefficient,context_four,precision)
 if !pressure_ok || u32(pressure.numeric.branch)!=u32le(event[268:]) || coefficient!=u32le(event[272:]) || pressure.context_four!=i32(u32le(event[276:])) || pressure.secondary!=i32(u32le(event[280:])) {fail(k,"independent pressure adjustment")}
 pressure_index:=0
 for j in 0..<len(numerics)/26 {
  actual:=numerics[j*26:];site:=u32le(actual);if u32le(actual[4:])!=candidate || site!=0x6c784e && site!=0x6c78cb && site!=0x6c78e0 {continue}
  expected_site:=u32(0x6c78e0);expected_raw:=pressure.numeric.second_raw;expected_score:=pressure.numeric.second
  if pressure_index==0 {expected_site=pressure.numeric.branch==1?0x6c784e:0x6c78cb;expected_raw=pressure.numeric.first_raw;expected_score=pressure.numeric.first}
  raw,valid:=f80_fixed(actual[8:18],64)
  if pressure.numeric.branch==0 || pressure_index>=2 || site!=expected_site || !valid || raw!=expected_raw || i32(u32le(actual[18:]))!=expected_score {fail(k,"pressure raw arithmetic")};pressure_index+=1
 }
 if pressure_index!=(pressure.numeric.branch==0?0:2) {fail(k,"pressure conversion presence")}

 tactic,tactic_ok:=g.choice_tactic_one({tactic=initial.results[candidate].tactic,source_side=input[subject+0x27],source_y=i8(input[subject+0x103]),source106=i8(input[subject+0x106]),distance=out.distance_bits,quality=selector_out.quality,context_four=pressure.context_four,secondary=pressure.secondary,adjustment=context_adjustment,random=action.random,precision=precision},table)
 if !tactic_ok || state(event[284:])!=action.random || state(event[300:])!=tactic.random || u32(tactic.reached_end)!=u32le(event[316:]) || tactic.quality!=i32(u32le(event[320:])) || tactic.context_four!=i32(u32le(event[324:])) || tactic.secondary!=i32(u32le(event[328:])) || tactic.adjustment!=i32(u32le(event[332:])) {fail(k,"independent tactic-one adjustment")}
 tactic_start,tactic_end:=int(u32le(event[296:])),int(u32le(event[312:]))
 if tactic_start>tactic_end || tactic_end>len(draws)/44 || tactic_end-tactic_start!=int(tactic.draws.count) {fail(k,"tactic-one RNG interval")}
 for j in 0..<int(tactic.draws.count) {
  expected:=tactic.draws.records[j];actual:=draws[(tactic_start+j)*44:]
  if u32le(actual[8:])!=candidate || expected.site!=u32le(actual) || expected.depth!=u32le(actual[4:]) || expected.bound!=i32(u32le(actual[12:])) || expected.result!=i32(u32le(actual[16:])) || expected.before!=state(actual[20:]) || expected.after!=state(actual[32:]) {fail(k,"independent tactic-one RNG")}
 }
 tactic_numeric:=0
 for j in 0..<len(numerics)/26 {
  actual:=numerics[j*26:];if u32le(actual)!=0x6c7961 || u32le(actual[4:])!=candidate {continue};tactic_numeric+=1
  raw,valid:=f80_fixed(actual[8:18],64)
  if !tactic.called || !valid || raw!=tactic.raw || i32(u32le(actual[18:]))!=tactic.bonus {fail(k,"tactic-one raw arithmetic")}
 }
 if !tactic.reached_end {for j in 0..<len(numerics)/26 {actual:=numerics[j*26:];if u32le(actual[4:])==candidate && u32le(actual)>=0x6c79d5 {fail(k,"numeric after tactic rejection")}}}
 if tactic_numeric!=int(tactic.called) {fail(k,"tactic-one conversion presence")}
 if !tactic.reached_end {for b in event[336:440] {if b!=0 {fail(k,"score payload after rejected candidate")}};return}
 subject_index:=u8((subject-0x4796)/446)
 box,box_ok:=g.choice_box_adjust({state=initial.role_state,subject=subject_index,candidate=u8(candidate),match_side=input[0x8eae],source_x=source_x,source_y=source_y,target_own_box=lane.own_box,distance=out.distance_bits,source106=i8(input[subject+0x106]),quality=tactic.quality,precision=precision})
 if !box_ok || u32le(event[336:])!=1 || u32(box.numeric.mask)!=u32le(event[340:]) || box.numeric.square!=i32(u32le(event[344:])) || box.numeric.linear!=i32(u32le(event[348:])) || box.quality!=i32(u32le(event[352:])) {fail(k,"independent source/target box adjustment")}
 box_count:=0
 for j in 0..<len(numerics)/26 {
  actual:=numerics[j*26:];site:=u32le(actual);if u32le(actual[4:])!=candidate || site!=0x6c7a6f && site!=0x6c7aa1 {continue}
  expected:=box.numeric.linear_raw;bonus:=box.numeric.linear;mask:u8=2
  if site==0x6c7a6f {expected=box.numeric.square_raw;bonus=box.numeric.square;mask=1}
  raw,valid:=f80_fixed(actual[8:18],64)
  if box.numeric.mask&mask==0 || !valid || raw!=expected || i32(u32le(actual[18:]))!=bonus {fail(k,"box raw arithmetic")};box_count+=int(mask)
 }
 if box_count!=int(box.numeric.mask) {fail(k,"box conversion presence")}
 source_side:=input[subject+0x27];source_slot:=i8(input[subject+0x19]);flags_at:=0xaa6d+int(source_side)*0x18e3+int(source_slot)*8
 cross,cross_ok:=g.choice_cross_adjust({source_side=source_side,match_side=input[0x8eae],source_x=i8(input[subject+0x102]),source_y=i8(input[subject+0x103]),target_x=i8(out.x),target_y=i8(out.y),candidate_x=i8(input[at+0x102]),source106=i8(input[subject+0x106]),source_flags=u64le(input[flags_at:]),candidate_ad=u32le(input[at+0xad:]),source8d=u32le(input[subject+0x8d:]),source_e1=u32le(input[subject+0xe1:]),quality=box.quality,context_four=tactic.context_four,adjustment=tactic.adjustment,context_score=context_score,precision=precision})
 if !cross_ok || u32le(event[356:])!=1 || u32(cross.cross)!=u32le(event[360:]) || u32(cross.numeric.mask)!=u32le(event[364:]) || cross.numeric.first!=i32(u32le(event[368:])) || cross.numeric.second!=i32(u32le(event[372:])) || cross.context_four!=i32(u32le(event[376:])) || cross.adjustment!=i32(u32le(event[380:])) || cross.context_score!=i32(u32le(event[384:])) || cross.quality!=i32(u32le(event[388:])) {fail(k,"independent cross/flag adjustment")}
 cross_mask:u8
 for j in 0..<len(numerics)/26 {
  actual:=numerics[j*26:];site:=u32le(actual);if u32le(actual[4:])!=candidate || site!=0x6c7b15 && site!=0x6c7b30 && site!=0x6c7b67 {continue}
  expected:=cross.numeric.bonus_raw;mask:u8=4
  if site==0x6c7b15 {expected=cross.numeric.first_raw;mask=1}else if site==0x6c7b30 {expected=cross.numeric.second_raw;mask=2}
  raw,valid:=f80_fixed(actual[8:18],64)
  if cross.numeric.mask&mask==0 || cross_mask&mask!=0 || !valid || raw!=expected {fail(k,"cross raw arithmetic")};cross_mask|=mask
 }
 if cross_mask!=cross.numeric.mask {fail(k,"cross conversion presence")}
 candidate_flags_at:=0xaa6d+int(input[at+0x27])*0x18e3+int(i8(input[at+0x19]))*8
 route,route_ok:=g.choice_route_adjust({state=initial.role_state,match_side=input[0x8eae],candidate=u8(candidate),source_x=source_x,source_y=source_y,target_x=i8(out.x),target_y=i8(out.y),lane=lane.lane,source_attack=g.position_box_target(u8(input[0x8eae]==0),source_x,source_y),target_attack=lane.attack_box,candidate_flags=u64le(input[candidate_flags_at:]),distance=out.distance_bits,quality=cross.quality,context_four=cross.context_four,adjustment=cross.adjustment,secondary=tactic.secondary,precision=precision})
 if !route_ok || u32le(event[392:])!=1 || u32(route.mask)!=u32le(event[396:]) || route.distance!=u32le(event[400:]) || route.quality!=i32(u32le(event[404:])) || route.context_four!=i32(u32le(event[408:])) || route.adjustment!=i32(u32le(event[412:])) || route.secondary!=i32(u32le(event[416:])) {fail(k,"independent route adjustment")}
 route_mask:u8
 for j in 0..<len(numerics)/26 {
  actual:=numerics[j*26:];site:=u32le(actual);if u32le(actual[4:])!=candidate {continue}
  index:= -1;switch site {case 0x6c7df5:index=0;case 0x6c7e64:index=1;case 0x6c7f61:index=2;case 0x6c7f86:index=3}
  if index<0 {continue};mask:=u8(1)<<uint(index);raw,valid:=f80_fixed(actual[8:18],64)
  if route.mask&mask==0 || route_mask&mask!=0 || !valid || raw!=route.raw[index] || i32(u32le(actual[18:]))!=route.bonus[index] {fail(k,"route raw arithmetic")};route_mask|=mask
 }
 if route_mask!=route.mask {fail(k,"route conversion presence")}
 counts:[2][108]i8
 for side in 0..<2 {for i in 0..<108 {counts[side][i]=i8(input[0x215e+i*90+0x58+side])}}
 near,near_ok:=g.choice_near_adjust({state=initial.role_state,counts=counts,match_side=input[0x8eae],candidate=u8(candidate),source_y=source_y,target_y=i8(out.y),source106=i8(input[subject+0x106]),source10b=i8(input[subject+0x10b]),tactic=initial.results[candidate].tactic,distance=route.distance,quality=route.quality,precision=precision})
 if !near_ok || u32le(event[420:])!=1 || u32(near.mask)!=u32le(event[424:]) || u32(near.queries)!=u32le(event[428:]) || u32(near.results)!=u32le(event[432:]) || near.quality!=i32(u32le(event[436:])) {fail(k,"independent near/forward/busy adjustment")}
 near_mask:u8
 for j in 0..<len(numerics)/26 {
  actual:=numerics[j*26:];site:=u32le(actual);if u32le(actual[4:])!=candidate {continue}
  index:= -1;switch site {case 0x6c802f:index=0;case 0x6c8069:index=1;case 0x6c810c:index=2;case 0x6c820a:index=3}
  if index<0 {continue};mask:=u8(1)<<uint(index);raw,valid:=f80_fixed(actual[8:18],64)
  if near.mask&mask==0 || near_mask&mask!=0 || !valid || raw!=near.raw[index] || i32(u32le(actual[18:]))!=near.bonus[index] {fail(k,"near raw arithmetic")};near_mask|=mask
 }
 if near_mask!=near.mask {fail(k,"near conversion presence")}
}
