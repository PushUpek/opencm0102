package numeric
import "core:math/bits"

//4198BE..41994A, preserving all three x87 rounding points and real ftol
// truncation. Exact binary64 operands1.0 and0.01 are read from the target PE.
parent_event_decay_value :: proc(value:i16,draw:i32,p:Precision)->(word:i16,integer:i32,extended:[10]u8,ok:bool){
 if draw<0 || draw>40 || (p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64) {return 0,0,extended,false}
 product:=sb_mul(sb_int(draw),sb_f64(0x3f847ae147ae147b),p)
 factor:=sb_sub(sb_f64(0x3ff0000000000000),product,p)
 result:=sb_mul(sb_int(i32(value)),factor,p)
 integer=sb_ftol(result);word=i16(integer)
 if result.mantissa!=0 {
  width:=64-int(bits.leading_zeros(result.mantissa))
  significand:=result.mantissa<<uint(64-width)
  exponent:=u16(result.exponent+width-1+16383)|u16(result.negative)<<15
  for j in 0..<8 {extended[j]=u8(significand>>uint(8*j))}
  extended[8]=u8(exponent);extended[9]=u8(exponent>>8)
 }
 return word,integer,extended,true
}
