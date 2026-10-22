package records

Recovery_Partition :: struct {
 half_rate,full_rate,injured,penalty:i32,
 expire:bool,
}
// 0062C83A..0062C8B5, with four zero-initialized counters. Inputs are
// already-derived day counts; this does not execute date helpers or 0062E700.
recovery_active_partition :: proc(elapsed,injury_elapsed:i32,lower,upper:i16)->(out:Recovery_Partition,ok:bool){
 if elapsed<0||elapsed>4096||injury_elapsed<0||injury_elapsed>4096 {return out,false}
 lo,hi:=i32(lower),i32(upper)
 if injury_elapsed<lo {out.injured=elapsed;return out,true}
 if injury_elapsed<hi {
  if elapsed<lo+injury_elapsed {out.half_rate=injury_elapsed-lo;out.injured=elapsed-out.half_rate
  }else{out.half_rate=elapsed}
  return out,true
 }
 delta:=injury_elapsed-lo
 out.expire=true
 if elapsed>delta {
  out.full_rate=elapsed-hi
  out.half_rate=delta-out.full_rate
  out.injured=elapsed-out.full_rate-out.half_rate
 }else{out.full_rate=elapsed}
 return out,true
}
