package penalty
Working_CD_Input :: struct {
 common,player_0d,manager_04:i16,
 skill_39,age,manager_21,manager_0e:i8,
 modifier,old_local28,b9_local18:f32,
 first,second:u16,
 high,human,has_manager:bool,
}
Working_CD_Result :: struct {value,local1c,local28:f32}
wc_position :: proc(mask:u16)->int {
 if mask&1!=0 {return 0};if mask&4!=0 {return 1};if mask&8!=0 {return 2}
 if mask&16!=0 {return 3};if mask&32!=0 {return 4};if mask&64!=0 {return 5};return 3
}
// 0x006ED56C..0x006ED926; local18 comes from B9, not the old prefix.
working_cd_attribute :: proc(x:Working_CD_Input,p:Precision)->(r:Working_CD_Result,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if !rc_float_valid(x.modifier) {return {},false}
 if !(x.old_local28>=-65536 && x.old_local28<=65536 && x.b9_local18>=-65536 && x.b9_local18<=65536) {return {},false}
 factor:f64=1;if x.age>36 {factor=0.75}
 r.local1c=rf_store(rf_mul(rf_i(int(x.skill_39)),rf_64(factor),p))
 if x.first&0x880!=0 && x.second&0x880!=0 {
  if x.first&4!=0 {r.local1c=re_product_store(r.local1c,rf_64(1.04),p)}
  else if x.first&8!=0 {r.local1c=re_product_store(r.local1c,rf_64(1.0325),p)}
  else if x.first&16!=0 || x.second&12!=0 {r.local1c=re_product_store(x.b9_local18,rf_64(1.025),p)}
 }
 if x.first==1 {
  if x.age<21 || x.player_0d<3750 {r.local1c=re_product_store(r.local1c,rf_64(0.925),p)}
  else if x.age<23 {r.local1c=re_product_store(r.local1c,rf_64(0.975),p)}
 }
 if (x.first|x.second)&4!=0 && x.first!=x.second {
  factor=0.95;if abs(wc_position(x.first)-wc_position(x.second))>1 {factor=0.875}
  r.local1c=re_product_store(r.local1c,rf_64(factor),p)
 }
 scaled:=rf_round(rf_mul(rf_32(x.modifier),rf_64(0.6),p),.Bits_53)
 n:=rf_add(rf_32(r.local1c),rf_32(r.local1c),p)
 n=rf_add(n,rf_i(int(x.common)),p);n=rf_sub(n,scaled,p)
 n=rf_add(n,rf_32(x.old_local28),p)
 base:=rf_store(rf_mul(n,rf_64(0.1),p));r.local28=x.old_local28
 if !x.human && x.has_manager {
  n=rf_mul(rf_i(int(x.manager_0e)),rf_32(transmute(f32)u32(0x3ca3d70a)),p)
  // Two arguments pushed: [ESP+30] stores frame local28.
  r.local28=rf_store(rf_sub(rf_32(0.5),n,p))
  score,valid:=working_staff_score(x.manager_04,x.manager_21,p);if !valid {return {},false}
  n=rf_mul(rf_i(int(score)-13),rf_32(r.local28),p)
  n=rf_add(n,rf_32(base),p)
 } else {n=rf_add(rf_32(base),rf_64(0.125),p)}
 base=rf_store(n)
 // Negative fractional power produces unordered; original subsequent clamp sets zero.
 if base<0 {r.value=0;return r,true}
 r.value,ok=working_b5_curve(base,x.high && x.first!=1,p)
 return
}
