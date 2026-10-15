package penalty
Refresh_Section_Input :: struct {
 player_05,player_07,player_0d:i16,
 earlier,context_value:f32,
 modern_record,related_modern:bool,
 database_byte:u8,
 field_100,player_21,field_17,field_118,field_119,correction,link_adjustment:i8,
 first_mask:u16,
 has_record,has_competition:bool,
 record_type:u8,
 competition_value:i16,
 staff_age,staff_5a,player_0f:i8,
}
// 0x006EC859..0x006EC9C5, including the intervening common correction.
refresh_late_modifier :: proc(common:i16,modifier:f32,x:Refresh_Section_Input,p:Precision)->(value:i16,result:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,0,false}
 if !rc_float_valid(modifier) {return 0,0,false}
 result=modifier
 if x.related_modern && x.first_mask!=1 {result=rf_store(rf_add(rf_32(result),rf_i(5),p))}
 value,ok=refresh_common_adjust(common,x.field_17,x.field_118,p)
 if !ok {return 0,0,false}
 if x.has_record && x.has_competition && x.record_type!=6 && x.competition_value!=0 && !x.modern_record && x.staff_age<24 {
  target:=int(transmute(i16)u16((int(x.competition_value)*500)&65535))
  strength:=int(x.staff_5a)*150
  if x.player_0f!=20 {
   if x.staff_age>21 {strength+=750} else if x.staff_age>18 {strength+=250}
  }
  strength=int(transmute(i16)u16(strength&65535))
  gap:=target-strength
  if gap>4500 && int(x.player_0d)<gap {
   residual:=int(x.player_0d)-target+strength
   delta:=2.5
   if x.first_mask==1 {
    if residual>2500 {delta=5}
   } else if residual>2500 {delta=7.5}
   else if residual>1250 {delta=5}
   result=rf_store(rf_add(rf_32(result),rf_64(delta),p))
  }
 }
 return value,result,true
}

// Whole verified interval 0x006EC647..0x006ECA83. Upstream local floats,
// correction and link lookup are explicit inputs; alias generation is separate.
refresh_common_section :: proc(x:Refresh_Section_Input,p:Precision)->(common:i16,modifier:f32,ok:bool) {
 common,modifier,ok=refresh_initial_modifier(x.player_05,x.earlier,x.context_value,x.modern_record,
 x.database_byte,x.field_100,x.player_21,x.field_17,x.field_118,x.field_119,x.correction,x.link_adjustment,p)
 if !ok {return 0,0,false}
 common,modifier,ok=refresh_late_modifier(common,modifier,x,p)
 if !ok {return 0,0,false}
 common,ok=refresh_common_finish(common,x.player_05,x.player_07,true,x.first_mask,x.modern_record,p)
 return
}
