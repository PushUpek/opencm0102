package geometry

// Leaf predicates used by 006C6A30. Coordinates are signed bytes; side is
// compared for exact 0/1, except box_target which treats every selector !=1 alike.
position_half :: proc(side:u8,y:i8)->bool {return (side==1 && y>=6) || (side==0 && y<6)} // 0070DFA0
position_end :: proc(side:u8,y:i8)->bool {return (side==1 && y<3) || (side==0 && y>8)} // 0070DF40
position_own_end :: proc(side:u8,y:i8)->bool {return (side==0 && y<3) || (side==1 && y>8)} // 0070DEF0
position_wide :: proc(x:i8)->bool {return x<2 || x>6} // 0070DF20
position_box_target :: proc(selector:u8,x,y:i8)->bool { // 006F5B20
 if x<2 || x>6 {return false}
 if selector==1 {return y>=10 && y<=11}
 return y>=0 && y<=1
}
