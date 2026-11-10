package records
import n "../numeric"

// 006E6092..006E615F. Inputs describe raw pointer equality and the target
// club's nation+11C byte. The optional human-list tail is a later fragment.
Coach_Final_Score_Input :: struct {
 score,position:i32,
 policy:u32,
 staff_id,staff_limit:i32,
 club_present,nation_present,same_club:bool,
 nation11c:u8,
 precision:n.Precision,
}
Coach_Final_Score_Result :: struct {score,position,value:i32}

coach_final_score :: proc(i:Coach_Final_Score_Input)->(out:Coach_Final_Score_Result,ok:bool) {
 pc:=i.precision
 if pc!=.Bits_24&&pc!=.Bits_53&&pc!=.Bits_64{return {},false}
 out.score=i.score;out.position=i.position
 if i.staff_id>=i.staff_limit&&i.club_present&&i.nation_present&&i.nation11c!=0{
  out.score-=70;out.position-=120
 }
 if i.same_club{
  multiplied:=n.sb_mul(n.sb_int(out.score),n.sb_f64(0x3FF0CCCCCCCCCCCD),pc)
  // The original FSTP QWORD rounds to binary64 before FCOM and FTOL.
  stored:=n.sb_normal(u128(multiplied.mantissa),multiplied.exponent,multiplied.negative,.Bits_53)
  bonus:=n.sb_int(out.score+5)
  if n.sb_compare(bonus,stored)<=0{bonus=stored}
  // CRT945640 uses FISTP QWORD and callers consume EAX. A value just above
  // INT_MAX therefore wraps in the low32 bits rather than returning INT_MIN.
  magnitude:=bonus.mantissa
  if bonus.exponent>=0{magnitude<<=uint(bonus.exponent)}else{magnitude>>=uint(-bonus.exponent)}
  low:=u32(magnitude);if bonus.negative{low=0-low}
  out.score=transmute(i32)low
 }
 if i.policy==0x800{out.value=out.position
 }else if out.position<0{out.value=(500-out.score)*out.position
 }else if out.score<1{out.value=out.score+out.position
 }else{out.value=out.score*out.position}
 return out,true
}
