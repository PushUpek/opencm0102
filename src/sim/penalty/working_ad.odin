package penalty
working_ad_attribute :: proc(skill:i8,modifier:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 n:=rf_mul(rf_32(modifier),rf_32(transmute(f32)u32(0x3d088889)),p)
 return rf_store(rf_sub(rf_i(int(skill)),n,p)),true
}
