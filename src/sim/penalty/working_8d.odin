package penalty
// 0x006ECBCA..0x006ECC06, before opponent tactic and nonlinear corrections.
working_8d_base :: proc(common:i16,skill:i8,modifier:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.6),p),.Bits_53)
 n:=rf_add(rf_i(int(skill)*2),rf_i(int(common)),p)
 n=rf_sub(n,scaled,p)
 return rf_store(rf_mul(n,rf_64(0.1),p)),true
}
// 0x006ECC07..0x006ECCB5. Nonlinear correction from 0x006ECCB6 remains separate.
working_8d_masks :: proc(base:f32,opponent_predicate:bool,first,second:u16,
 p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(base) {return 0,false}
 value=base
 if opponent_predicate && first&0x880!=0 && second&0x880!=0 && (first|second)&0x60!=0 {
  value=re_product_store(value,rf_64(1.025),p)
 }
 if value<0 {value=0}
 return value,true
}
