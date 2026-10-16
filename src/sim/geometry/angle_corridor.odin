package geometry

// Distinct endpoint rules; cell eligibility is identical in these two mode-2 paths.
// 006CBC00 -> 006CD330 mode 2 in the dispatcher pitch domain. Preserve original traversal order,
// endpoint reordering and byte accumulation, including sums above signed 127.
angle_corridor_count :: proc(input:Corridor_Input)->(value:u8,ok:bool) {
 x,y,tx,ty:=int(input.x),int(input.y),int(input.target_x),int(input.target_y)
 if x<0 || x>8 || tx<0 || tx>8 || y<0 || y>11 || ty<0 || ty>11 {return 0,false}
 side:=input.match_side==0?1:0
 dx,dy:=abs(tx-x),abs(ty-y)
 // Original swaps whole endpoint pairs according to the major axis.
 if dx==0 {if ty<y {y,ty=ty,y}} else if dy==0 {if tx<x {x,tx=tx,x}} else if (dx>=dy && tx<x) || (dx<dy && ty<y) {x,tx=tx,x;y,ty=ty,y}
 if dx>=dy {
  error:=0;step:=ty>=y?1:-1
  end_x:=tx;if dy==0 {end_x-=1}
  for cx in x..=end_x {
   if dx!=0 && error>=dx {error-=dx;y+=step}
   cell,valid:=corridor_cell_count(input.cells[side][y+cx*12]);if !valid {return 0,false};value=u8(u16(value)+u16(cell));error+=dy
  }
 } else {
  error:=0;step:=tx>=x?1:-1
  end_y:=ty;if dx==0 {end_y-=1}
  for cy in y..=end_y {
   if error>=dy {error-=dy;x+=step}
   cell,valid:=corridor_cell_count(input.cells[side][cy+x*12]);if !valid {return 0,false};value=u8(u16(value)+u16(cell));error+=dx
  }
 }
 return value,true
}
