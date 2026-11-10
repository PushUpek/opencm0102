package records
import n "../numeric"

// 007C1E30 regular history kinds1..6, actual32-byte007C3920 row.
// Composite kinds100..102/field19 and error-dialog paths remain unsupported.
Player_History_Input :: struct {
 player_id,player_count:i32,
 kind,field:u8,
 row_present:bool,
 row:[32]u8,
 fallback_bits:u32,
 precision:n.Precision,
}
player_history :: proc(i:Player_History_Input)->(n.Shot_Binary,bool) {
 if i.precision!=.Bits_24&&i.precision!=.Bits_53&&i.precision!=.Bits_64{return {},false}
 if i.player_id<0||i.player_count<0{return {},false}
 if i.player_id>=i.player_count{return {},true}
 if i.kind<1||i.kind>6||i.field<1||i.field>22||i.field==19{return {},false}
 if !i.row_present{
  if i.field==18||i.field==20{return n.sb_f32(i.fallback_bits)}
  return {},true
 }
 return player_history_row(i.row,i.field,i.fallback_bits,i.precision)
}

@(private)
player_history_row :: proc(a:[32]u8,field:u8,fallback:u32,pc:n.Precision)->(n.Shot_Binary,bool) {
 read_word :: proc(a:[32]u8,at:int)->i32{return i32(i16(u16(a[at])|u16(a[at+1])<<8))}
 if field<=12{
  offsets:=[12]int{0,2,3,4,6,7,8,9,10,11,12,13}
  return n.sb_int(i32(a[offsets[field-1]])),true
 }
 numerator,denominator:i32
 switch field {
 case 13,16:
  at:=field==13 ? 16 : 24;denominator=read_word(a,at)
  if denominator<=0{return {},true}
  value,ok:=n.sb_div(n.sb_int(read_word(a,at+2)),n.sb_int(denominator),pc)
  return n.sb_mul(value,n.sb_int(100),pc),ok
 case 14,15,17,21:
  if a[0]==0{return {},true}
  at:=14
  switch field{case 14:at=20;case 15:at=22;case 21:at=24}
  return n.sb_div(n.sb_int(read_word(a,at)),n.sb_int(i32(a[0])),pc)
 case 18:
  if a[0]<20{
   base,valid:=n.sb_f32(fallback);if !valid{return {},false}
   value:=n.sb_add(n.sb_mul(n.sb_int(20-i32(a[0])),base,pc),n.sb_int(read_word(a,14)),pc)
   factor,_:=n.sb_f32(0x3D4CCCCD)
   return n.sb_mul(value,factor,pc),true
  }
  return n.sb_div(n.sb_int(read_word(a,14)),n.sb_int(i32(a[0])),pc)
 case 20:
  if a[0]==0{value,_:=n.sb_f32(0x3FC00000);return value,true}
  numerator=i32(a[9])*2-i32(a[10])+i32(a[0])
  if a[0]<20{
   value:=n.sb_add(n.sb_int(numerator),n.sb_mul(n.sb_int(20-i32(a[0])),n.sb_f64(0x3FF8000000000000),pc),pc)
   factor,_:=n.sb_f32(0x3D4CCCCD)
   return n.sb_mul(value,factor,pc),true
  }
  return n.sb_div(n.sb_int(numerator),n.sb_int(i32(a[0])),pc)
 case 22:
  value:=u32(a[28])|u32(a[29])<<8|u32(a[30])<<16|u32(a[31])<<24
  return n.sb_int(transmute(i32)value),true
 }
 return {},false
}
