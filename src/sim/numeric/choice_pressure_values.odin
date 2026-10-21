package numeric
import "core:math/bits"
Choice_Pressure_Values :: struct {branch:u8,first_raw,second_raw:i128,first,second:i32}
choice_pressure_coefficient :: proc(raw:u32)->(mantissa:i128,shift:int,ok:bool) {
 switch raw {case 0x3e4ccccd:return 13421773,26,true;case 0x3f19999a:return 10066330,24,true;case 0x3f800000:return 1,0,true}
 return 0,0,false
}
// Rounded rational in 2^-64 units. FDIV has no intermediate double store.
choice_pressure_divide :: proc(value:i32,coefficient:u32,p:Precision)->(raw:i128,ok:bool) {
 if value< -100000 || value>100000 || p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 mantissa,shift,valid:=choice_pressure_coefficient(coefficient);if !valid {return 0,false};if value==0 {return 0,true}
 negative:=value<0;magnitude:=i64(value);if negative {magnitude= -magnitude}
 numerator:=u128(magnitude)<<uint(64+shift);denominator:=u128(mantissa)
 quotient:=numerator/denominator
 drop:=max(0,128-int(bits.leading_zeros(quotient))-int(p))
 denominator<<=uint(drop);q:=numerator/denominator;remainder:=numerator%denominator
 if remainder*2>denominator || remainder*2==denominator && q&1!=0 {q+=1}
 raw=i128(q<<uint(drop));if negative {raw= -raw};return raw,true
}
choice_pressure_values :: proc(division,moved:bool,source106,source10b:i8,field_ad,coefficient:u32,p:Precision)->(out:Choice_Pressure_Values,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 scale:=i128(1)<<64
 if division {
  factor:=i32(source106)+5
  first,va:=choice_pressure_divide(-700*factor,coefficient,p);second,vb:=choice_pressure_divide(-500*factor,coefficient,p);if !va || !vb {return {},false}
  out.first_raw=first;out.second_raw=second;out.branch=1
 }else if !moved {
  a,valid:=angle_fixed(field_ad);mantissa,shift,coefficient_ok:=choice_pressure_coefficient(coefficient);if !valid || !coefficient_ok {return {},false}
  v:=round_dyadic(10*scale-a,p);v=round_dyadic(v*i128(30-i32(source10b)),p)
  v=round_dyadic((v*mantissa)/(i128(1)<<uint(shift)),p)
  out.first_raw=round_dyadic(v*(-40),p);out.second_raw=round_dyadic(v*(-20),p);out.branch=2
 }else{return out,true}
 out.first=i32(out.first_raw/scale);out.second=i32(out.second_raw/scale);return out,true
}
