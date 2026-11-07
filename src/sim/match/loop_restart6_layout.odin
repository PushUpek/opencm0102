package match

import r "../random"

// Attacking layouts in 006C4820: side 0 at 006C4A75, side 1 at 006C4AD4.
loop_restart6_layout :: proc(s: ^Match_State, table: []i32, side: u8) -> Loop_Off_Ball {
 a := s.fixture.arena[:]
 a[0x8EB1] = 7
 column, valid := restart_layout_column(s, table, 4)
 if !valid {return {}}
 row := clamp(int(i8(a[0x8EA8])) + (side==0 ? 4 : -4), 0, 11)

 for team in 0..<2 {
  for slot in 0..<20 {
   p := PLAYERS + (team*20+slot)*STRIDE
   role := i8(a[p+0x19])
   if role < 0 {continue}
   if role > 10 {return {}}

   grid, ok := loop_record(a, read_u32(a, 0xF56E+team*4), 2376)
   if !ok {return {}}
   target := grid[(int(role)*2+int(team==int(side)))*108 + column*12 + row]
   x, y := i8(target&15), i8(target>>4)

   filter := team==int(side) ? tactic_filter_first(a,p) : tactic_filter_second(a,p)
   switch filter {
   case 1, 4:
    alternate, column_ok := restart_layout_column(s, table, column)
    if !column_ok {return {}}
    draw, draw_ok := r.bounded(&s.model.random, table, 2, s.model.precision)
    if !draw_ok {return {}}
    x, y = i8(alternate), i8(side==0 ? 11-draw : draw)
   case 2, 3:
    alternate, column_ok := restart_layout_column(s, table, 4)
    if !column_ok {return {}}
    x, y = i8(alternate), team==0 ? i8(5) : i8(6)
   }

   moved := grid_move(a,p,x,y)
   if !moved.ok || moved.fatal || !update_y_max(a,0) {return {}}
   offset, offset_ok := goal_side_offset(a,p)
   if !offset_ok {return {}}
   if read_u32(a,0xF582)==FIXTURE_BASE+u32(p) || offset>=0 {
    boundary, _, _, step_ok := step_vertical(a,p,true)
    if !step_ok {return {}}
    if boundary!=0 {return {ok=true,boundary=boundary}}
   }
   a[p+0x2B]=0
  }
 }
 s.loop_restart_selection_args = {u32(side), 6, 0}
 if read_u32(a,0xFF324)==92 {return {ok=true,boundary=0x006C49DF}}
 return loop_restart7_taker(s,table)
}

@(private)
restart_layout_column :: proc(s: ^Match_State, table: []i32, base: int) -> (int,bool) {
 first, ok := r.bounded(&s.model.random,table,2,s.model.precision)
 if !ok {return 0,false}
 second, valid := r.bounded(&s.model.random,table,2,s.model.precision)
 return base-int(first)+int(second),valid
}
