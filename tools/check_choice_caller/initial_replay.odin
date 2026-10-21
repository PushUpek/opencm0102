package main
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"

Initial_Replay :: struct {seen:[40]bool,results:[40]g.Choice_Initial_Result,goals:[40]g.Choice_Goal_Result,role_state:g.Role_State}
check_initial :: proc(input,events:[]u8,k:int,p:n.Precision)->Initial_Replay {
 state:g.Role_State
 for side in 0..<2 {
  at:=arena_offset(input,u32le(input[0x8ebc+side*4:]),22,k)
  for slot in 0..<11 {state.tactics[side][slot]=u16(input[at+slot*2])|u16(input[at+slot*2+1])<<8}
 }
 for &player,i in state.players {
  at:=0x4796+i*446;mp:=u32le(input[at+0x19e:]);if mp!=0 && mp!=0x20000000 {fail(k,"initial match identity")}
  player.busy=input[at+0x2b];player.slot=i8(input[at+0x19]);player.side=i8(input[at+0x27]);player.x=i8(input[at+0x102]);player.y=i8(input[at+0x103]);player.has_match=u8(mp!=0)
 }
 replay:=Initial_Replay{role_state=state}
 for j in 0..<len(events)/440 {
  e:=events[j*440:];candidate:=u32le(e);if candidate>=40 || replay.seen[candidate] {fail(k,"initial candidate")}
  at:=0x4796+int(candidate)*446
  init:=g.Choice_Initial_Input{state=state,match_side=input[0x8eae],candidate=u8(candidate),word35=i16(u16(input[at+0x35])|u16(input[at+0x36])<<8),field4d=u32le(input[at+0x4d:]),precision=p}
  c:=state.players[candidate];subject:=arena_offset(input,u32le(input[0xf582:]),446,k);ss:=i8(input[subject+0x27]);slot:=i8(input[subject+0x19]);if ss<0 || ss>1 {fail(k,"goal subject side")}
  flags_at:=0xaa6d+int(ss)*0x18e3+int(slot)*8
  gy:=0;if c.side==0 {gy=11};angle_index:=gy-int(c.y)+(4-int(c.x))*24
  target:=i16(((angle_index+406)*17)%360);if c.x==4 && int(c.y)==gy {target=i16(u16(input[0x8ed8])|u16(input[0x8ed9])<<8)}
  blocked_at:=0x215e+(int(c.y)+int(c.x)*12)*90+0x58+int(c.side==0)
  adjusted,ok:=g.choice_goal_adjust({initial=init,blocked_count=i8(input[blocked_at]),current_angle=i16(u16(input[at+0x19a])|u16(input[at+0x19b])<<8),target_angle=target,subject_flags=u64le(input[flags_at:])})
  out:=adjusted.initial
  if !ok || u32(adjusted.called)!=u32le(e[20:]) || u32(adjusted.goal)!=u32le(e[24:]) || adjusted.bound_score!=i32(u32le(e[28:])) || adjusted.quality_score!=i32(u32le(e[32:])) {fail(k,"independent goal adjustment")}
  if !ok || out.distance_bits!=u32le(e[4:]) || u32(out.tactic)!=u32le(e[8:]) || out.bound_score!=i32(u32le(e[12:])) || out.quality_score!=i32(u32le(e[16:])) {fail(k,"independent initial scores")}
  replay.seen[candidate]=true;replay.results[candidate]=out;replay.goals[candidate]=adjusted
 }
 return replay
}
f80_fixed :: proc(f:[]u8,scale_bits:int)->(v:i128,ok:bool) {
 mantissa:=u64le(f);exponent:=int(u16(f[8])|u16(f[9]&0x7f)<<8)
 if exponent==0x7fff {return 0,false};if mantissa==0 {return 0,true}
 shift:=exponent-16383-63+scale_bits
 if shift>=0 {if shift>63 {return 0,false};v=i128(mantissa)<<uint(shift)}else{
  right:= -shift;if right>=64 || mantissa&((u64(1)<<uint(right))-1)!=0 {return 0,false};v=i128(mantissa>>uint(right))
 }
 if f[9]&0x80!=0 {v= -v};return v,true
}
