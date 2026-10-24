package numeric

// 006F56C0..006F57D9. Only player+4D is written; no RNG. The command
// argument is a signed word. All inputs must be finite in sb_f32's domain.
action_selection_effect :: proc(field4d,fieldd5,amount:u32,command:i16,p:Precision)->(raw:u32,ok:bool){
 if p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64 {return 0,false}
 field,valid:=sb_f32(field4d);if !valid {return 0,false}
 value:Shot_Binary
 if command== -1 {
  a,a_ok:=sb_f32(amount);if !a_ok{return 0,false}
  multiplier:=6
  if sb_compare(field,sb_int(9500))>0 {multiplier=12
  }else if sb_compare(field,sb_int(8750))>0 {multiplier=10
  }else if sb_compare(field,sb_int(7750))>0 {multiplier=8}
  coefficient,_:=sb_f32(0x3dba2e8c)
  loss:=sb_mul(sb_mul(a,sb_int(i32(multiplier)),p),coefficient,p)
  value=sb_sub(field,loss,p)
  // This branch reloads the stored binary32 before comparing with zero.
  raw,ok=action_risk_store(value);if !ok{return 0,false}
  if value.negative&&value.mantissa!=0 {raw=0};if value.mantissa==0&&field4d==0x80000000&&amount==0 {raw=0x80000000};return raw,true
 }
 attribute,a_ok:=sb_f32(fieldd5);if !a_ok{return 0,false}
 coefficient:=sb_f64(0x3fc4f2094f2094f2)
 switch command {case 19,33:coefficient=sb_f64(0x3fd86fb586fb586f)
 case 21,36,46:coefficient=sb_f64(0x3fe1745d1745d174)}
 loss:=sb_sub(sb_int(200),sb_mul(attribute,sb_f64(0x4021000000000000),p),p)
 value=sb_sub(field,sb_mul(loss,coefficient,p),p)
 // Normal command branches compare the unrounded extended result after FST.
 raw,ok=action_risk_store(value);if !ok{return 0,false}
 if value.negative&&value.mantissa!=0 {raw=0};return raw,true
}
