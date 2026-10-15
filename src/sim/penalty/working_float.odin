package penalty
// General finite float32 modifier domain for Decisions and Handling. The older
// working_attribute entry point retains its previously tested 2^-16 grid contract.
working_attribute_float :: proc(common:i16,skill:i8,modifier:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 n:=rf_add(rf_i(2*int(skill)),rf_i(int(common)),p)
 n=rf_sub(n,rf_32(modifier),p)
 n=rf_mul(n,rf_64(0.1),p)
 value=rf_store(n)
 // The original compares the unpopped extended value after FST float32.
 if n.n<0 {value=0}
 return value,true
}
// Whole 0x006ECD32..0x006ECDC9, player+0x26 -> object+0x95.
working_95_attribute :: proc(common:i16,skill:i8,modifier:f32,first_mask:u16,
 p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.35),p),.Bits_53)
 n:=rf_add(rf_i(2*int(skill)),rf_i(int(common)),p)
 n=rf_sub(n,scaled,p)
 value=rf_store(rf_mul(n,rf_64(0.1),p))
 if first_mask&0x20!=0 && first_mask&0x0c!=0 {value=re_product_store(value,rf_64(0.95),p)}
 // Here FSTP precedes reloading/comparing the stored binary32 value.
 if value<0 {value=0}
 return value,true
}
