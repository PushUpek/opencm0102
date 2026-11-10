package match
import g "../geometry"
import n "../numeric"

// 00711F38..0071217D: lane, forward guards, both boxes and the real mode-zero
// angle predicate. None of the helper return values is supplied by a capture.
loop_dispatch_lane :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];frame:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);pc:=s.model.precision
 blocked:=lane_delta(a,0,i8(side),y)<0
 if blocked{
  state:g.Role_State
  for team in 0..<2{
   words,ok:=loop_record(a,read_u32(a,0x8EBC+team*4),22);if !ok{return {subject=p}}
   for &word,j in state.tactics[team]{word=read_u16(words,j*2)}
  }
  for &player,j in state.players{q:=PLAYERS+j*STRIDE;player={slot=i8(a[q+0x19]),side=i8(a[q+0x27]),busy=a[q+0x2B],x=i8(a[q+0x102]),y=i8(a[q+0x103]),has_match=u8(read_u32(a,q+0x19E)!=0)}}
  cells:=arena_cells(a);if !cells.ok{return {subject=p}}
  counts:[2][108]i8;for team in 0..<2{for cell,j in cells.cells[team]{counts[team][j]=cell.count}}
  clear,ok:=g.forward_roster_clear({state=state,counts=counts,subject_index=u8((p-PLAYERS)/STRIDE),ignore_cell=0});if !ok{return {subject=p}}
  blocked= !clear||frame[0x53]!=0||role_query(a,0,p)==1
 }
 if blocked{
  if g.position_box_target(u8(side==0),x,y){put_u32(frame,0x44,read_u32(frame,0x44)-1000)}
  if g.position_box_target(side,x,y){put_u32(frame,0x44,read_u32(frame,0x44)-1000);put_u32(frame,0x14,read_u32(frame,0x14)-1200)
  }else if g.position_half(side,y)&&!((y==(side==0?i8(11):i8(0)))&&x>=3&&x<=5){
   target_y:=side==0?i8(11):i8(0);index:=int(target_y)-int(y)+(4-int(x))*24
   if index< -203||index>203{return {subject=p}}
   angle,ok:=g.angle_gate({corridor={match_side=a[0x8EAE],x=x,y=y,target_x=4,target_y=target_y},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index+203],mode=0,output_present=false,random=s.model.random,precision=pc},table)
   if !ok{return {subject=p}};s.model.random=angle.random
   if !angle.accepted{put_u32(frame,0x14,read_u32(frame,0x14)+transmute(u32)((-5-i32(i16(read_u16(frame,0x70))))*100))}
  }
 }else{
  distance,ok:=n.sb_f32(read_u32(frame,0x18));if !ok{return {subject=p}}
  put_u32(frame,0x44,read_u32(frame,0x44)-5000)
  value:=n.sb_sub(n.sb_mul(distance,n.sb_int(1500),pc),n.sb_int(1500),pc)
  put_u32(frame,0x14,read_u32(frame,0x14)+transmute(u32)n.sb_ftol(value))
  if frame[0x2BC]==4{
   // Original 0096D404 is binary32 2000.
   value=n.sb_sub(n.sb_mul(distance,n.sb_int(2000),pc),n.sb_int(1500),pc)
   put_u32(frame,0x14,read_u32(frame,0x14)+transmute(u32)n.sb_ftol(value))
  }
  if g.position_half(side,y){put_u32(frame,0x10,read_u32(frame,0x10)-3000)}
  // 0071212B..00712179 tests the attacking goal box.
  if g.position_box_target(u8(side==0),x,y){put_u32(frame,0x44,read_u32(frame,0x44)-1000);put_u32(frame,0x10,read_u32(frame,0x10)+1000)}
 }
 return {ok=true,subject=p}
}
