package penalty
Working_B9_Input :: struct {
 common:i16,
 skill_33,age,manager_21,manager_0e:i8,
 player_12:u8,
 modifier,b5_curve,old_local24:f32,
 first,second:u16,
 opponent_predicate,forward_predicate,human,has_manager:bool,
 manager_04:i16,
}
Working_B9_Result :: struct {value,local18,local24,local1c:f32}
working_b9_attribute :: proc(x:Working_B9_Input,p:Precision)->(r:Working_B9_Result,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if !rc_float_valid(x.modifier) {return {},false}
 // old_local24 is only preserved, never used in arithmetic here. It may
 // contain a tiny finite cancellation residue from the 64-bit prefix.
 if !(x.old_local24>=-65536 && x.old_local24<=65536) {return {},false}
 if !(x.b5_curve>=1 && x.b5_curve<=2147483648) {return {},false}
 factor:f64=0.8
 if x.age>36 {factor=0.75}
 else if x.first&0x40!=0 {factor=1}
 else if x.first&0x20!=0 {factor=0.95}
 else if x.first&0x18!=0 {factor=0.9;if x.player_12==20 {factor=0.85}}
 r.local18=rf_store(rf_mul(rf_i(int(x.skill_33)),rf_64(factor),p))
 both:=x.first&0x880!=0 && x.second&0x880!=0
 if both {
  if x.first&0x30!=0 {r.local18=re_product_store(r.local18,rf_64(1.04),p)}
  else if (x.first|x.second)&0x08!=0 {r.local18=re_product_store(r.local18,rf_64(1.025),p)}
 }
 if x.opponent_predicate && both && (x.first|x.second)&0x60!=0 {r.local18=re_product_store(r.local18,rf_64(1.025),p)}
 if x.forward_predicate && (x.first|x.second)&0x78!=0 {r.local18=re_product_store(r.local18,rf_64(0.925),p)}
 scaled:=rf_round(rf_mul(rf_32(x.modifier),rf_64(0.8),p),.Bits_53)
 n:=rf_add(rf_32(r.local18),rf_32(r.local18),p)
 n=rf_add(n,rf_i(int(x.common)),p);n=rf_sub(n,scaled,p)
 r.value=rf_store(rf_mul(n,rf_64(0.1),p))
 r.local24=x.old_local24;r.local1c=x.b5_curve
 if !x.human && x.has_manager {
  n=rf_mul(rf_i(int(x.manager_0e)),rf_32(transmute(f32)u32(0x3ca3d70a)),p)
  // At original FSTP [ESP+0x24], two arguments are still pushed: this is
  // frame local +0x1C, not +0x24. It replaces the earlier B5 curve.
  r.local1c=rf_store(rf_add(n,rf_32(transmute(f32)u32(0x3dcccccd)),p))
  score,valid:=working_staff_score(x.manager_04,x.manager_21,p)
  if !valid {return {},false}
  n=rf_mul(rf_i(int(score)-13),rf_32(r.local1c),p)
  n=rf_add(n,rf_32(r.value),p)
 } else {n=rf_add(rf_32(r.value),rf_64(0.125),p)}
 r.value=rf_store(n)
 n=rf_mul(rf_32(r.value),rf_32(transmute(f32)u32(0x3f266666)),p)
 n=rf_add(n,rf_i(7),p);r.value=rf_store(n)
 if n.n<0 {r.value=0}
 return r,true
}
