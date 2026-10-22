package numeric

// 006D0125..006D0139: f32 factor * f32 10, original signed64 __ftol,
// then signed comparison against its low32. Finite zero or normal |x|<=2^58.
action_event_threshold :: proc(raw:u32,p:Precision)->(threshold:i32,ok:bool){
 if p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64 {return 0,false}
 magnitude:=raw&0x7fffffff
 if magnitude>0x5c800000||magnitude!=0&&magnitude<0x00800000 {return 0,false}
 value:=Shot_Binary{}
 if magnitude!=0 {value={u64(raw&0x7fffff|0x800000),int(raw>>23&255)-150,raw>>31!=0}}
 low,valid:=decision_trunc_low32(sb_mul(value,sb_int(10),p))
 return i32(low),valid
}
