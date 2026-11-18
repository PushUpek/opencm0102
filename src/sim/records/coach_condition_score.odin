package records
import n "../numeric"

Coach_Condition_Score_Input :: struct {
 policy:u32,
 score,position:i32,
 live_present:bool,
 slot:i8,
 energy_bits,reserve_bits:u32,
 period,initial_condition,recovery_delta:i16,
 staff_id,staff_limit:i32,
 options:u64,
 team_options:u32,
 precision:n.Precision,
}
Coach_Condition_Score_Result :: struct {score,condition,value:i32,terminal:bool}
// 006E50AD..006E5232. Stops before the potentially mutating injury lookup.
coach_condition_score :: proc(i:Coach_Condition_Score_Input)->(out:Coach_Condition_Score_Result,ok:bool) {
 pc:=i.precision;if pc!=.Bits_24&&pc!=.Bits_53&&pc!=.Bits_64{return {},false}
 out.score=i.score
 if i.policy&0x800!=0{return out,true}
 condition:=i32(i.initial_condition)
 if i.live_present{
  if i.slot== -2{return {score=i.score,value= -1000000,terminal=true},true}
  energy,valid:=n.sb_f32(i.energy_bits);reserve,good:=coach_condition_reserve(i.reserve_bits);if !valid||!good{return {},false}
  condition=i32(i16(n.sb_ftol(n.sb_add(n.sb_add(reserve,reserve,pc),energy,pc))))
  if i.period==495{condition=min(10000,condition+1500)}
 }
 if i.policy&0x200000==0&&i.staff_id<i.staff_limit&&i.recovery_delta>1000{condition+=500-i32(i.recovery_delta)}
 out.condition=condition
 if condition<5750{
  out.terminal=true;out.value=condition+(i.position*5-1250)*20
  if condition<3500{out.value-=500000}
  return out,true
 }
 if i.options&0x8000!=0||(i.options&0x2000!=0&&i.team_options&0x100!=0){
  value:=n.sb_int(condition)
  condition=n.sb_ftol(n.sb_mul(n.sb_mul(value,n.sb_f64(0x3F1A36E2EB1C432D),pc),value,pc))
 }
 out.condition=condition
 if condition<9000{out.score+= -280+condition*3/100}else{out.score+=(condition-10000)/100}
 return out,true
}

// 006E50DC loads the actual binary32 reserve, including values which have
// decayed below the generic shot-arithmetic decoder's bounded domain.
// Keep the existing upper bound; non-finite and oversized inputs stay unknown.
@(private)
coach_condition_reserve :: proc(bits:u32)->(n.Shot_Binary,bool) {
 magnitude:=bits&0x7FFFFFFF
 if magnitude==0{return {},true}
 if magnitude>0x47000000{return {},false}
 exponent:=int(magnitude>>23)
 mantissa:=u64(magnitude&0x7FFFFF)
 if exponent==0{return {mantissa,-149,bits>>31!=0},true}
 return {mantissa|0x800000,exponent-150,bits>>31!=0},true
}
