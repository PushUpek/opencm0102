package numeric

//0070A916..0070A98C, after the two independently generated draws.
// Zero distance is replaced by binary32 one; FTOL is truncated to signed16.
goal_line_keeper_threshold :: proc(delta:i32,distance_bits:u32,pc:Precision)->(i16,bool){
 distance,valid:=sb_f32(distance_bits);if !valid{return 0,false}
 if distance.mantissa==0{distance=sb_int(1)}
 value,ok:=sb_div(sb_int(delta),distance,pc);if !ok{return 0,false}
 return i16(sb_ftol(value)),true
}
