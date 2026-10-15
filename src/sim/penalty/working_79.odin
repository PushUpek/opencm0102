package penalty
working_79_attribute :: proc(skill:i8,age:i8,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 n:=rf_i(int(skill))
 factor:f64=1;if age>39 {factor=0.8} else if age>37 {factor=0.9}
 n=rf_mul(n,rf_64(factor),p)
 n=rf_mul(n,rf_64(0.5),p)
 n=rf_add(n,rf_64(transmute(f64)u64(0x3fc99999a0000000)),p)
 return rf_store(n),true
}
