package numeric

// 006DF9FC..006DFB74. Input is the spilled local stored at006DF8AB.
// The table lookup and rank-byte comparison belong to the caller.
domestic_rank_factor :: proc(stored:u64,count,competition,reputation:i16,difference:u8,status:i8,form_bits:u32)->(Shot_Binary,bool) {
 p:=Precision.Bits_53;one:=sb_int(1);base:=one
 if count>0{
  divided,ok:=sb_div(sb_int(22),sb_int(i32(count)),p);if !ok{return {},false}
  base=sb_f64(action_direction_double_bits(divided))
 }
 if competition>=10&&i32(reputation)>i32(competition)*500{
  delta:=i32(reputation)-i32(competition)*500+i32(reputation)-5000
  scale:=sb_add(sb_mul(sb_int(delta),sb_f64(0x3F2A36E2EB1C432D),p),one,p)
  base=sb_f64(action_direction_double_bits(sb_mul(scale,base,p)))
 }
 power,ok:=domestic_power_15(action_direction_double_bits(base),p);if !ok{return {},false}
 x:=sb_mul(power,sb_int(i32(difference)),p)
 cube:=sb_mul(sb_mul(x,x,p),x,p)
 denominator:=sb_add(sb_mul(sb_int(i32(status)*i32(status)),sb_int(50),p),sb_int(250),p)
 ratio,good:=sb_div(cube,denominator,p);if !good{return {},false}
 ratio=sb_add(ratio,one,p)
 if sb_compare(ratio,one)<=0{ratio=one}else if sb_compare(ratio,sb_int(10))>0{ratio=sb_int(10)}
 value:=sb_mul(ratio,sb_f64(stored),p)
 form,valid:=sb_f32(form_bits);if !valid{return {},false}
 scale:=sb_add(sb_mul(form,sb_f64(0x3F8B4E81B4E81B4F),p),one,p)
 if sb_compare(scale,sb_f64(0x3FD0000000000000))<=0{scale=sb_f64(0x3FD0000000000000)}
 if sb_compare(scale,sb_int(5))>0{scale=sb_int(5)}
 return sb_mul(scale,value,p),true
}
