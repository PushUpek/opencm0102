package penalty
Working_Final_Balance_Input :: struct {
 active,present:bool,
 denominator,negative,positive:i32,
 staff5b:i8,
}
// 006EEBDA..006EECA9. Inputs come from the link saved at original ESP+2C.
working_final_balance :: proc(values:[34]f32,x:Working_Final_Balance_Input,p:Precision,phase:int=2)->(r:[34]f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if phase<1 || phase>2 {return {},false}
 for value in values {b:=(transmute(u32)value)&0x7fffffff;if b!=0 && (b<0x2f800000 || b>0x4f800000) {return {},false}}
 r=values
 if !x.active || !x.present || x.denominator<=0 {return r,true}
 threshold:=rf_64(transmute(f64)u64(0x3ff028f5c28f5c29))
 for stage in 0..<phase {
  numerator:=x.negative;if stage==1 {numerator=x.positive}
  if numerator<0 {continue}
  ratio:=rf_div(rf_mul(rf_i(int(numerator)),rf_i(40),p),rf_i(int(x.denominator)),p)
  // FCOM reads a binary64 threshold without rounding it to the control precision.
  if rf_sub(ratio,threshold,.Bits_64).n<=0 {continue}
  amount:=rf_mul(rf_i(25-int(x.staff5b)),ratio,p)
  amount=rf_mul(amount,rf_32(transmute(f32)u32(0x3e088889)),p)
  wrc_adjust(&r,0xe1,amount,stage==0,p)
 }
 return r,true
}
