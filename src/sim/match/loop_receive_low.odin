package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 006F6DC6..006F6E96: low-angle reception and its real orientation call.
loop_receive_low :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 roll,ok:=r.bounded(&s.model.random,table,200,s.model.precision);if !ok{return {subject=p}}
 turn:=i32(i8(a[p+0x105]))*i32(i8(a[p+0x10C]))>roll
 if !turn {
  distance,valid:=n.sb_f32(s.loop_arrival_values[1]);if !valid{return {subject=p}}
  turn=n.sb_compare(distance,n.sb_int(2))<0
  if !turn {
   state:g.Role_State
   for side in 0..<2 {
    words,valid:=loop_record(a,read_u32(a,0x8EBC+side*4),22);if !valid{return {subject=p}}
    for &word,j in state.tactics[side]{word=read_u16(words,j*2)}
   }
   for &player,j in state.players{q:=PLAYERS+j*STRIDE;player={slot=i8(a[q+0x19]),side=i8(a[q+0x27]),busy=a[q+0x2B],x=i8(a[q+0x102]),y=i8(a[q+0x103]),has_match=u8(read_u32(a,q+0x19E)!=0)}}
   cells:=arena_cells(a);if !cells.ok{return {subject=p}}
   counts:[2][108]i8;for side in 0..<2{for cell,j in cells.cells[side]{counts[side][j]=cell.count}}
   valid:bool;turn,valid=g.forward_roster_clear({state=state,counts=counts,subject_index=u8((p-PLAYERS)/STRIDE),ignore_cell=0});if !valid{return {subject=p}}
  }
 }
 if turn {
  y:=i8(a[p+0x103]);target:=a[p+0x27]==0?min(i32(11),i32(y)+3):max(i32(0),i32(y)-3)
  if !loop_turn(s,table,p,4,i8(target)){return {subject=p}}
 }else if i8(a[0x8EA9])<4 {
  if !loop_turn(s,table,p,i8(s.loop_arrival_args[1]),i8(s.loop_arrival_args[2])){return {subject=p}}
 }
 return {ok=true,subject=p}
}

loop_receive_checkpoint :: proc(s:^Match_State,address:u32)->bool {
 if s.loop_checkpoint_mid_phase{return s.loop_checkpoint==address&&s.loop_receive_mid_seen}
 return s.loop_checkpoint==address&&(!s.loop_checkpoint_low_angle||i16(s.loop_arrival_values[2])<=90)
}
