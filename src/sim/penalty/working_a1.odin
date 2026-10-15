package penalty
working_a1_attribute :: proc(skill:i8,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 n:=rf_mul(rf_i(int(skill)),rf_64(transmute(f64)u64(0x3fe2492492492492)),p)
 return rf_store(rf_add(n,rf_64(transmute(f64)u64(0x3fc99999a0000000)),p)),true
}
