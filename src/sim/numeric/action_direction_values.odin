package numeric
import "core:math/bits"

action_direction_stored :: proc(v:Shot_Binary)->Shot_Binary {
 return sb_normal(u128(v.mantissa),v.exponent,v.negative,.Bits_53)
}
action_direction_double_bits :: proc(v:Shot_Binary)->u64 {
 if v.mantissa==0{return u64(v.negative)<<63}
 x:=action_direction_stored(v);width:=64-int(bits.leading_zeros(x.mantissa));m:=x.mantissa
 if width<53{m<<=uint(53-width)}else{m>>=uint(width-53)}
 return u64(x.negative)<<63|u64(x.exponent+width-1+1023)<<52|(m&0xfffffffffffff)
}
action_direction_energy :: proc(raw:u32,amount,staff5d:i8,p:Precision)->(u32,bool){
 a:=raw&0x7fffffff;if a!=0&&(a<0x37800000||a>0x459c4000){return 0,false}
 value,ok:=action_loop_load(raw);if !ok{return 0,false}
 factor:=sb_add(sb_mul(sb_int(i32(amount)),sb_f64(0x3fc999999999999a),p),sb_int(1),p)
 factor_raw,valid:=action_risk_store(factor);if !valid{return 0,false}
 factor,ok=action_direction_load(factor_raw);if !ok{return 0,false}
 value=action_loop_mul(value,factor,p)
 minimum:=sb_int((25-i32(staff5d))*2)
 if sb_compare(value,minimum)<=0{value=minimum}
 if sb_compare(value,sb_int(100))>0{value=sb_int(100)}
 return action_risk_store(value)
}

// Post-multiply energy and its f32 coefficient can be much smaller than
// the generic numeric input domain after cancellation around amount=-5.
action_direction_load :: proc(raw:u32)->(Shot_Binary,bool){
 a:=raw&0x7fffffff
 if a==0{return {negative=raw>>31!=0},true}
 if a<0x00800000||a>=0x7f800000{return {},false}
 return {u64(a&0x7fffff|0x800000),int(a>>23)-150,raw>>31!=0},true
}
