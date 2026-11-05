package match
import r "../random"

// Reached006C4AA4 arm: side0 at(2,3), negative layout flag, no role overrides.
loop_restart7_mid :: proc(s:^Match_State,table:[]i32,side:u8)->Loop_Off_Ball {
 a:=s.fixture.arena[:];a[0x8EB1]=255
 first,ok1:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok1{return {}}
 second,ok2:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok2{return {}}
 column:=4-int(first)+int(second);row:=clamp(int(i8(a[0x8EA8]))+3,0,11)
 for team in 0..<2{for slot in 0..<20{
  p:=PLAYERS+(team*20+slot)*STRIDE;role:=i8(a[p+0x19]);if role<0{continue};if role>10{return {}}
  grid,valid:=loop_record(a,read_u32(a,0xF56E+team*4),2376);if !valid{return {}}
  index:=(int(role)*2+int(team==int(side)))*108+column*12+row
  target:=grid[index];x,y:=i8(target&15),i8(target>>4)
  move:=grid_move(a,p,x,y);if !move.ok||move.fatal{return {}}
  if !update_y_max(a,0){return {}}
  offset,offset_ok:=goal_side_offset(a,p);if !offset_ok{return {}}
  if read_u32(a,0xF582)==FIXTURE_BASE+u32(p)||offset>=0{boundary,_,_,step_ok:=step_vertical(a,p,true);if !step_ok{return {}};if boundary!=0{return {ok=true,boundary=boundary}}}
  a[p+0x2B]=0
 }}
 s.loop_restart_selection_args={u32(side),u32(a[0x8EB2]),0}
 if read_u32(a,0xFF324)<64{return {ok=true,boundary=0x006C49DF}}
 return loop_restart7_taker(s,table)
}
