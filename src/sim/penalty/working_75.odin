package penalty
working_75_attribute :: proc(skill:i8,age:i8,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 n:=rf_i(int(skill))
 
 n=rf_mul(n,rf_64(0.5),p)
 
 return rf_store(n),true
}
