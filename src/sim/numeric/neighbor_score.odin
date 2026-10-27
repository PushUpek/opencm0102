package numeric

// Scores are exact dyadics on a 2^-48 grid. Distance-table f32 values are
// zero or >=1, so decoding on 2^-24 and squaring is lossless before PC rounding.
NEIGHBOR_SCALE :: i128(1)<<48
neighbor_distance_fixed24 :: proc(bits:u32)->i128 {
 if bits==0 {return 0}
 return i128((bits&0x7fffff)|0x800000)<<uint(int(bits>>23)-126)
}
neighbor_score :: proc(noise:i32,count:u8,distance_bits:u32,backward,same_y,near_end,central,center_bonus:bool,edge_penalty:i32,p:Precision,line_penalty:i32=0,allow_backward_bonus:bool=false)->i128 {
 score:=i128(noise)*NEIGHBOR_SCALE
 if count!=0 {score=round_dyadic(score-i128(count)*i128(count)*2*NEIGHBOR_SCALE,p)} else {
  d:=neighbor_distance_fixed24(distance_bits)
  square:=round_dyadic(d*d,p)
  score=round_dyadic(square+score,p)
 }
 if backward {if !allow_backward_bonus {score=round_dyadic(score-9*(NEIGHBOR_SCALE/2),p)}} else {
  add:=4*NEIGHBOR_SCALE;if same_y {add=NEIGHBOR_SCALE/2}
  score=round_dyadic(score+add,p)
 }
 if line_penalty>0 {score=round_dyadic(score-i128(line_penalty)*4*NEIGHBOR_SCALE,p)}
 if !backward || allow_backward_bonus {
  if near_end && central {score=round_dyadic(score+7*(NEIGHBOR_SCALE/2),p)}
  if center_bonus {score=round_dyadic(score+3*NEIGHBOR_SCALE,p)}
  if edge_penalty!=0 {score=round_dyadic(score-i128(edge_penalty)*NEIGHBOR_SCALE,p)}
 }
 return score
}
neighbor_f32_bits :: proc(value:i128)->u32 {
 rounded:=round_dyadic(value,.Bits_24)
 // The rounded value has <=24 significant bits, hence both conversions and
 // the power-of-two scale are exact. No host FP rounding models x87 here.
 return transmute(u32)f32(f64(rounded)/f64(NEIGHBOR_SCALE))
}
