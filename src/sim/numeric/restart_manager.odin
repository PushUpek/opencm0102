package numeric
// 006DFE1A..006DFEA4 at PC53, for staff field 1..20. The original
// CRT integer-square result and complete block are checked by a native oracle.
restart_manager :: proc(input:u64,field:i32)->(u64,bool){
 if field<1||field>20{return 0,false}
 pc:=Precision.Bits_53;one:=sb_int(1);value:=sb_f64(input)
 scale:=sb_add(sb_mul(sb_int(field-10),sb_f64(0x3FB1111111111111),pc),one,pc)
 value=sb_f64(action_direction_double_bits(sb_mul(scale,value,pc)))
 square:=sb_int(field*field)
 if sb_compare(value,sb_mul(square,sb_f64(0x3F747AE147AE147B),pc))<0{
  value=sb_add(sb_mul(value,sb_f64(0x3FE0000000000000),pc),sb_mul(square,sb_f64(0x3F647AE147AE147B),pc),pc)
 }
 floor:=sb_f64(action_direction_double_bits(sb_sub(sb_f64(input),one,pc)))
 if sb_compare(value,floor)<0{value=floor}
 return action_direction_double_bits(value),true
}
