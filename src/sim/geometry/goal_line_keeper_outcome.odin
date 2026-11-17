package geometry

//0070AA7E..0070AAFE. draw=-1 asks whether the native conditional rng(4)
// is required; the caller supplies its own draw before asking for the result.
goal_line_keeper_outcome :: proc(score:i16,high:bool,draw:i32 = -1)->(outcome:u8,bound:i32,ok:bool){
 if score>240{return 1,0,true}
 base:=u8(0)
 if score<10{base=2}else if 240-i32(score)>50{base=5}
 if base!=0{
  if !high{return base,0,true}
  if draw== -1{return 0,4,true}
  if draw<0||draw>=4{return 0,4,false}
  return base+2-u8(draw!=0),4,true
 }
 margin:=240-i32(score)
 if margin>10{return 8+u8(high),0,true}
 if margin>6{return 10+u8(high),0,true}
 return 12+u8(high),0,true
}
