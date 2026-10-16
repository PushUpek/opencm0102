package geometry

Corridor_Player :: struct {slot,busy:i8}
Corridor_Cell :: struct {count:i8,players:[11]Corridor_Player}
Corridor_Input :: struct {cells:[2][108]Corridor_Cell,match_side:u8,x,y,target_x,target_y:i8}
// 006CD3D0 mode 2 only: signed busy <=1 and signed slot >=0.
// Other modes can mutate player/match state and call 0070DFD0; not this API.
corridor_cell_count :: proc(cell:Corridor_Cell)->(value:u8,ok:bool) {
 if cell.count>11 {return 0,false}
 for k in 0..<max(0,int(cell.count)) {p:=cell.players[k];if p.busy<=1 && p.slot>=0 {value+=1}}
 return value,true
}
// 006CC070 in the dispatcher pitch domain. Preserve original traversal order,
// endpoint reordering and byte accumulation, including sums above signed 127.
corridor_count :: proc(input:Corridor_Input)->(value:u8,ok:bool) {
 x,y,tx,ty:=int(input.x),int(input.y),int(input.target_x),int(input.target_y)
 if x<0 || x>8 || tx<0 || tx>8 || y<0 || y>11 || ty<0 || ty>11 {return 0,false}
 side:=input.match_side==0?1:0
 dx,dy:=abs(tx-x),abs(ty-y)
 // Original swaps whole endpoint pairs according to the major axis.
 if dx==0 {if ty<y {y,ty=ty,y}} else if dy==0 {if tx<x {x,tx=tx,x}} else if (dx>=dy && tx<x) || (dx<dy && ty<y) {x,tx=tx,x;y,ty=ty,y}
 if dx>=dy {
  error:=0;step:=ty>=y?1:-1
  for cx in x..=tx {
   if dx!=0 && error>=dx {error-=dx;y+=step}
   cell,valid:=corridor_cell_count(input.cells[side][y+cx*12]);if !valid {return 0,false};value=u8(u16(value)+u16(cell));error+=dy
  }
 } else {
  error:=0;step:=tx>=x?1:-1
  for cy in y..=ty {
   if error>=dy {error-=dy;x+=step}
   cell,valid:=corridor_cell_count(input.cells[side][cy+x*12]);if !valid {return 0,false};value=u8(u16(value)+u16(cell));error+=dx
  }
 }
 return value,true
}
