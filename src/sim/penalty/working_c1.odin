package penalty
working_c1_attribute :: proc(skill36:i8,x:Working_71_Input,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 skill:=int(skill36)
 if x.mode==1 || x.mode==8 || x.mode==32 {
  sum:=int(transmute(i8)(u8(x.player44)+u8(x.player3d)))
  if sum==40 {if skill==20 {skill=19}}
  else if x.mode==32 {
   if sum>35 {skill=min(skill,18)} else if sum>30 {skill=min(skill,17)}
   else if sum<20 {skill=min(skill,16)} else if sum<15 {skill=min(skill,15)} else {skill=min(skill,14)}
  } else {
   if sum>30 {skill=min(skill,18)} else if sum>25 {skill=min(skill,17)}
   else if sum<15 {skill=min(skill,16)} else {skill=min(skill,15)}
  }
 }
 n:=rf_mul(rf_i(skill),rf_64(transmute(f64)u64(0x3fe5555555555555)),p)
 n=rf_add(n,rf_64(transmute(f64)u64(0x3fc99999a0000000)),p);value=rf_store(n)
 if rf_sub(n,rf_i(12),p).n<=0 {return value,true}
 delta:=rf_round(rf_sub(rf_32(value),rf_32(transmute(f32)u32(0x41400000)),p),.Bits_53)
 logarithm:=wp_log_125(delta);exponent:=wp_nearest(logarithm)
 fraction:=rf_sub(logarithm,rf_i(exponent),p)
 n=rf_add(wp_expm1_2(fraction),rf_i(1),p);n.e+=exponent
 return rf_store(rf_add(n,rf_i(12),p)),true
}
