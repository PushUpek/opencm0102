package match
import r "../random"

// 006C4A67: set-piece layout outside the defending team's own end.
loop_restart7_mid :: proc(s:^Match_State,table:[]i32,side:u8)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 ball_y:=int(i8(a[0x8EA8]))
 attacking:=side==0&&ball_y>6||side==1&&ball_y<5
 a[0x8EB1]=attacking?7:255
 first,ok1:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok1{return {}}
 second,ok2:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok2{return {}}
 column:=4-int(first)+int(second)
 shift:=attacking?4:3
 row:=clamp(ball_y+(side==0?shift:-shift),0,11)
 for team in 0..<2{for slot in 0..<20{
  p:=PLAYERS+(team*20+slot)*STRIDE;role:=i8(a[p+0x19]);if role<0{continue};if role>10{return {}}
  own:=team==int(side)
  grid,valid:=loop_record(a,read_u32(a,0xF56E+team*4),2376);if !valid{return {}}
  gx,gy,cell_ok:=tactic_cell(grid,i8(column),i8(row),role,u8(own));if !cell_ok{return {}}
  x,y:=i8(gx),i8(gy)
  if attacking {
   // 006C4BC0: the two role filters select a randomized set-piece position.
   class:=own?tactic_filter_first(a,p):tactic_filter_second(a,p)
   if class!=0 {
    near_goal:=class==1||class==4
    center:=near_goal?column:4
    left,ok_left:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok_left{return {}}
    right,ok_right:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok_right{return {}}
    x=i8(center-int(left)+int(right))
    if near_goal {
     edge,ok_edge:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok_edge{return {}}
     y=side==0?11-i8(edge):i8(edge)
    }else{
     y=team==0?5:6
    }
   }
  }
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
