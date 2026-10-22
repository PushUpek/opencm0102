package numeric

// Preserve signed zero at the original f32 stores without changing shared math.
action_loop_load :: proc(raw:u32)->(v:Shot_Binary,ok:bool){
 v,ok=sb_f32(raw);if raw&0x7fffffff==0 {v.negative=raw>>31!=0};return
}
action_loop_mul :: proc(a,b:Shot_Binary,p:Precision)->Shot_Binary {
 v:=sb_mul(a,b,p);if v.mantissa==0 {v.negative=a.negative!=b.negative};return v
}

// 006D022D..006D038F for a present current player. All reached finite inputs
// are signed zero or magnitude 2^-32..32768. own79 may also be quiet NaN:
// the original unordered comparison selects the divisor floor of 2.
action_loop_correction :: proc(factor:u32,severity:i8,other_command,own_command:i16,other_d9,own79:u32,adjust_other:bool,p:Precision)->(raw:u32,next:i8,ok:bool){
 if p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64 {return 0,0,false}
 // Factor is not inspected when neither correction is reached.
 raw=factor;next=severity
 if !adjust_other&&own_command!=5 {return raw,next,true}
 value,valid:=action_loop_load(factor);if !valid {return 0,0,false}
 if adjust_other {
  other,other_ok:=action_loop_load(other_d9);if !other_ok {return 0,0,false}
  coefficient:u64=0x3fc999999999999a // default binary64 0.2
  switch other_command {
  case 1:coefficient=0x3fa2492492492492
  case 12:coefficient=0x3fb745d1745d1746
  case 19,33,45,46:coefficient=0x3fb999999999999a
  case 21:coefficient=0x3fb1111111111111
  case 34,41:coefficient=0x3fc0000000000000
  case 42:coefficient=0x3f947ae147ae147b
  case 43:coefficient=0x3fb0000000000000
  case 44:coefficient=0x3fe1c71c71c71c72
  case 47:coefficient=0x3fde79e79e79e79e
  }
  value=action_loop_mul(action_loop_mul(other,sb_f64(coefficient),p),value,p)
  raw,ok=action_risk_store(value);if !ok {return 0,0,false}
  if other_command==44||other_command==47 {next=i8(u8(next)<<1)}
  if other_command==34 {next=i8(u8(sb_ftol(sb_mul(sb_int(i32(next)),sb_f64(0x3ff199999999999a),p))))}
 }
 if own_command==5 {
  divisor:=sb_int(2)
  // A quiet NaN is unordered and takes the original floor branch.
  if own79&0x7f800000==0x7f800000&&own79&0x00400000!=0 {
  }else{
   source,source_ok:=action_loop_load(own79);if !source_ok {return 0,0,false}
   if sb_compare(source,divisor)>0 {divisor=source}
  }
  ratio,ratio_ok:=sb_div(sb_int(10),divisor,p);if !ratio_ok {return 0,0,false}
  stored,store_ok:=action_loop_load(raw);if !store_ok {
   // First correction can exceed the generic f32 input bound, but remains
   // finite normal. Decode that known result from its mandatory f32 store.
   if raw&0x7fffffff<0x00800000||raw&0x7fffffff>=0x7f800000 {return 0,0,false}
   stored={u64(raw&0x7fffff|0x800000),int(raw>>23&255)-150,raw>>31!=0}
  }
  raw,ok=action_risk_store(action_loop_mul(ratio,stored,p));if !ok {return 0,0,false}
 }
 return raw,next,true
}
