package tactics

// Original 0x005B47A0: reflect one cell, pair points within role groups,
// then write the opposite column through eleven sequential classifier calls.
mirror_grid_cell :: proc(tactic: ^Partial_Tactic,state,x,y: int)->bool {
 if state<0||state>1||x<0||x>2||y<0||y>3 {return false}
 points:[11]Point
 for slot in 0..<11 {p:=tactic.grid[slot][state][x*4+y];points[slot]={26-p.x,p.y}}
 used:[11]bool
 for role:u16=1;role<=64;role*=2 {
  for {
   lo,hi,min_x,max_x:=-1,-1,i16(27),i16(-1)
   for slot in 0..<11 {
    if used[slot] || tactic.first[slot]&role==0 {continue}
    if points[slot].x<min_x {min_x=points[slot].x;lo=slot}
    if points[slot].x>max_x {max_x=points[slot].x;hi=slot}
   }
   if lo<0||hi<0||lo==hi {break}
   points[lo],points[hi]=points[hi],points[lo]
   used[lo]=true;used[hi]=true
  }
 }
 for slot in 0..<11 {_,ok:=set_grid_point(tactic,slot,state,2-x,y,points[slot]);if !ok {return false}}
 return true
}
