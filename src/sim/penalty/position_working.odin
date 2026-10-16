package penalty
// 006EF5AF..006EF5D7 consumes the refreshed binary32 +ED, including zero
// and signed staff bytes outside the older integer 1..20 scaling contract.
scale_working :: proc(value:i16,versatility:f32,p:Precision)->(result:i16,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(versatility) {return 0,false}
 factor:=rf_mul(rf_32(versatility),rf_64(0.0395),p)
 factor=rf_sub(rf_64(1.079),factor,p)
 return rc_low_word(rf_mul(rf_i(int(value)),factor,p)),true
}
Position_Penalty_Context :: struct {attributes:Position_Attributes,tactical_flag,update_state:bool,team_counter:u8}
compute_working :: proc(x:Position_Penalty_Context,first,second:u16,versatility:f32,p:Precision)->(value:i16,counter:u8,ok:bool) {
 raw,next,valid:=compute_unscaled(x.attributes,first,second,x.tactical_flag,x.update_state,x.team_counter,p)
 if !valid {return 0,x.team_counter,false}
 value,valid=scale_working(raw,versatility,p)
 if !valid {return 0,x.team_counter,false}
 return value,next,true
}
