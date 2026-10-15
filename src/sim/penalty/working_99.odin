package penalty
// 0x006ECDCA..0x006ECEA9: scaled modifier, extended-sign clamp, ordered masks.
working_99_masks :: proc(common:i16,skill:i8,modifier:f32,first,second:u16,
 p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.67),p),.Bits_53)
 n:=rf_add(rf_i(2*int(skill)),rf_i(int(common)),p)
 n=rf_sub(n,scaled,p)
 n=rf_mul(n,rf_64(0.1),p)
 value=rf_store(n)
 if n.n<0 {value=0}
 if first&0x880!=0 && second&0x880!=0 {value=re_product_store(value,rf_64(0.92),p)}
 if first&0x20!=0 && first&0x0c!=0 {value=re_product_store(value,rf_64(0.95),p)}
 return value,true
}
// Full 0x006ECDCA..0x006ECEF6. related_modern is the resolved classifier
// 0x0053B900 result for object+0xF9, not the current club or manager state.
working_99_attribute :: proc(common:i16,skill:i8,modifier:f32,first,second:u16,
 high,related_modern:bool,p:Precision)->(value:f32,ok:bool) {
 value,ok=working_99_masks(common,skill,modifier,first,second,p)
 if !ok {return 0,false}
 if value>16 && high && !related_modern {return working_8d_power(value,true,p)}
 return value,true
}
