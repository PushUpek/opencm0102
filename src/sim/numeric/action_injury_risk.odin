package numeric
import "core:math/bits"

// Encode an already PC-rounded normal binary value with the original f32 store.
// The injury-risk domain cannot reach subnormal or overflow results.
action_risk_store :: proc(v:Shot_Binary)->(raw:u32,ok:bool){
 if v.mantissa==0 {return u32(v.negative)<<31,true}
 rounded:=sb_normal(u128(v.mantissa),v.exponent,v.negative,.Bits_24)
 width:=64-int(bits.leading_zeros(rounded.mantissa))
 exponent:=rounded.exponent+width-1
 if exponent< -126||exponent>127 {return 0,false}
 significand:=rounded.mantissa
 if width<24 {significand<<=uint(24-width)}else{significand>>=uint(width-24)}
 return u32(rounded.negative)<<31|u32(exponent+127)<<23|u32(significand&0x7fffff),true
}

// 006CFEF9..006CFFBE for the first player. Every operation rounds at x87 PC;
// factor is stored to f32 before the optional hint factor is evaluated.
// field4d: signed zero or finite absolute 2^-32..32768; hint: 0..127.
action_first_injury_risk :: proc(field4d:u32,info2d:i8,active_injury:bool,hint:u8,p:Precision)->(raw:u32,ok:bool){
 return action_injury_risk(field4d,info2d,info2d,active_injury,hint,p)
}

// The second player uses the FIRST player's info2D to select the branch,
// but the second player's info2D as the operand inside that branch.
action_second_injury_risk :: proc(field4d:u32,info2d,first_info2d:i8,active_injury:bool,hint:u8,p:Precision)->(raw:u32,ok:bool){
 return action_injury_risk(field4d,info2d,first_info2d,active_injury,hint,p)
}

action_injury_risk :: proc(field4d:u32,info2d,branch_info2d:i8,active_injury:bool,hint:u8,p:Precision)->(raw:u32,ok:bool){
 if p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64||hint>127 {return 0,false}
 field,valid:=sb_f32(field4d);if !valid {return 0,false}
 denominator:=sb_add(sb_mul(field,sb_f64(0x3fe0000000000000),p),sb_int(5000),p)
 if sb_compare(denominator,sb_int(1000))<=0 {denominator=sb_int(1000)}
 ratio,div_ok:=sb_div(sb_int(10000),denominator,p);if !div_ok {return 0,false}
 factor:=sb_mul(ratio,sb_int(active_injury?6:4),p)
 // Original coefficient at 0096AFC4 is f32 0x3DCCCCCD, not binary64 0.1.
 coefficient,_:=sb_f32(0x3dcccccd)
 if branch_info2d>10 {
  factor=sb_mul(sb_mul(sb_int(i32(info2d)),factor,p),coefficient,p)
 }else{
  modifier:=sb_add(sb_mul(sb_int(i32(info2d)-10),coefficient,p),sb_int(1),p)
  factor=sb_mul(modifier,factor,p)
 }
 raw,ok=action_risk_store(factor);if !ok {return 0,false}
 if hint!=0 {
  modifier:=sb_add(sb_mul(sb_int(i32(hint)),sb_f64(0x3fe0000000000000),p),sb_f64(0x3ff8000000000000),p)
  if sb_compare(modifier,sb_int(3))>0 {modifier=sb_int(3)}
  // A stored factor may be smaller than sb_f32's generic input bound after
  // cancellation at info2d=0, so decode the known finite stored normal here.
  stored:=Shot_Binary{u64(raw&0x7fffff|0x800000),int(raw>>23&255)-150,raw>>31!=0}
  if raw&0x7fffffff==0 {stored={}}
  return action_risk_store(sb_mul(modifier,stored,p))
 }
 return raw,true
}
