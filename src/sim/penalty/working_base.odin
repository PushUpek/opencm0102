package penalty

// 0x006ECA84..0x006ECADC: base of object+0x7D, before club/mask corrections.
working_base :: proc(common:i16,skill,age:i8,modifier:f32,p:Precision)->(value:f32,high:bool,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false,false}
 if !rc_float_valid(modifier) {return 0,false,false}
 n:=rf_i(int(skill))
 if age>36 {n=rf_mul(n,rf_64(0.75),p)}
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.8),p),.Bits_53)
 n=rf_add(n,n,p)
 n=rf_add(n,rf_i(int(common)),p)
 n=rf_sub(n,scaled,p)
 n=rf_mul(n,rf_64(0.1),p)
 return rf_store(n),common>150,true
}
