package penalty
working_9d_attribute :: proc(skill,age:i8,modifier:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 factor:f64=1;if age>36 {factor=0.5} else if age>34 {factor=0.75}
 n:=rf_mul(rf_i(int(skill)),rf_64(factor),p)
 n=rf_sub(n,rf_mul(rf_32(modifier),rf_32(transmute(f32)u32(0x3dcccccd)),p),p)
 return rf_store(n),true
}
