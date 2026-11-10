package numeric

// 006C578D..006C57A3 and 00716450. Keep the product in x87 precision
// across its intermediate store; clamp against the staff floor and 100.
restart_delay_energy :: proc(raw:u32,staff5d:i8,delay:i8,pc:Precision)->(u32,bool){
 scale:=sb_add(sb_mul(sb_int(i32(delay)),sb_f64(0x3FBC71C71C71C71C),pc),sb_int(1),pc)
 scale_bits,ok:=action_risk_store(scale);if !ok{return 0,false}
 factor,factor_ok:=action_direction_load(scale_bits);energy,energy_ok:=action_direction_load(raw)
 if !factor_ok||!energy_ok{return 0,false}
 value:=sb_mul(factor,energy,pc)
 if value.mantissa==0{value.negative=energy.negative!=factor.negative}
 floor:=sb_int((25-i32(staff5d))*2)
 if sb_compare(value,floor)<=0{value=floor}
 if sb_compare(value,sb_int(100))>0{value=sb_int(100)}
 return action_risk_store(value)
}
