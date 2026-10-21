package numeric

// After FSTP double the original integer-base power is exactly n^3 for n=0..32
// in PC24/53/64, both CRT math flags. No promise about its internal f80 residue.
decision_distance_cube :: proc(distance:u32,p:Precision)->(bits:u64,ok:bool){
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 d,valid:=sb_f32(distance);if !valid || d.negative {return 0,false}
 value:=sb_ftol(d);if value<0 || value>32 {return 0,false}
 cube:=value*value*value
 return transmute(u64)f64(cube),true
}

// __ftol returns EDX:EAX from signed 64-bit FISTP. This caller consumes EAX;
// values outside i32 therefore wrap rather than saturate to INT_MIN.
decision_trunc_low32 :: proc(value:Shot_Binary)->(bits:u32,ok:bool){
 m:=u128(value.mantissa)
 if value.exponent>=0 {if value.exponent>=64 {return 0,false};m<<=uint(value.exponent)}else{if value.exponent<= -128 {m=0}else{m>>=uint(-value.exponent)}}
 limit:=u128(0x7fffffffffffffff);if value.negative {limit+=1};if m>limit {return 0,false}
 result:=u32(m);if value.negative {result=0-result};return result,true
}
