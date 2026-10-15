package tactics
Cell_Buffer :: [11]Point
Grid_Buffer :: [12]Cell_Buffer
copy_grid_cell :: proc(tactic: ^Partial_Tactic,state,x,y: int)->(b:Cell_Buffer,ok:bool) {
 if state<0||state>1||x<0||x>2||y<0||y>3 {return {},false}
 for slot in 0..<11 {b[slot]=tactic.grid[slot][state][x*4+y]};return b,true
}
paste_grid_cell :: proc(tactic: ^Partial_Tactic,state,x,y:int,b:Cell_Buffer)->bool {
 if state<0||state>1||x<0||x>2||y<0||y>3 {return false}
 for slot in 0..<11 {_,ok:=set_grid_point(tactic,slot,state,x,y,b[slot]);if !ok{return false}};return true
}
copy_grid_state :: proc(tactic: ^Partial_Tactic,state:int)->(b:Grid_Buffer,ok:bool) {
 if state<0||state>1 {return {},false}
 for x in 0..<3 {for y in 0..<4 {b[x*4+y],_=copy_grid_cell(tactic,state,x,y)}};return b,true
}
paste_grid_state :: proc(tactic: ^Partial_Tactic,state:int,b:Grid_Buffer)->bool {
 if state<0||state>1 {return false}
 for x in 0..<3 {for y in 0..<4 {if !paste_grid_cell(tactic,state,x,y,b[x*4+y]) {return false}}};return true
}
