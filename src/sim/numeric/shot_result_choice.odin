package numeric

// 00703B25..00703BEB. At most one draw is requested by this decision.
// The caller first obtains bound/needs_draw, then repeats with the real draw.
shot_result_choice :: proc(score,threshold:i16,style:bool,draw:i32)->(value:u8,bound:i32,needs_draw:bool) {
 if score>threshold {
  return draw<10?u8(14+int(style)):u8(1),i32(score),true
 }
 if score<10 {
  if !style{return 2,0,false}
  return draw==0?u8(4):u8(3),4,true
 }
 delta:=i32(threshold)-i32(score)
 if delta>60 {
  if !style{return 5,0,false}
  return draw==0?u8(7):u8(6),4,true
 }
 if delta>25{return u8(8+int(style)),0,false}
 if delta>14{return u8(10+int(style)),0,false}
 return u8(12+int(style)),0,false
}
