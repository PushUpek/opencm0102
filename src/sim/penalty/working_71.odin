package penalty
Working_71_Input :: struct {mode,skill1b,player44,player3d:i8}
// 006EDB28..006EDBD0: signed comparisons after an eight-bit wrapping sum.
working_71_attribute :: proc(x:Working_71_Input,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 skill:=int(x.skill1b)
 if x.mode==1 || x.mode==8 || x.mode==32 {
  sum:=int(transmute(i8)(u8(x.player44)+u8(x.player3d)))
  if sum==40 {if skill==20 {skill=19}}
  else if sum>30 {skill=min(skill,18)}
  else if sum>25 {skill=min(skill,17)}
  else if sum<15 {skill=min(skill,16)}
  else {skill=min(skill,15)}
 }
 n:=rf_mul(rf_i(skill),rf_64(transmute(f64)u64(0x3fe5555555555555)),p)
 n=rf_add(n,rf_64(transmute(f64)u64(0x3fc99999a0000000)),p)
 value=rf_store(n)
 // FCOMP consumes extended n but power reloads the binary32 local28.
 if n.n<=0 || rf_store(rf_sub(n,rf_i(12),p))<=0 {return value,true}
 delta:=rf_round(rf_sub(rf_32(value),rf_i(12),p),.Bits_53)
 logarithm:=wp_log_125(delta);exponent:=wp_nearest(logarithm)
 fraction:=rf_sub(logarithm,rf_i(exponent),p)
 n=rf_add(wp_expm1_2(fraction),rf_i(1),p);n.e+=exponent
 return rf_store(rf_add(n,rf_i(12),p)),true
}
