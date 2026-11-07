package match
import n "../numeric"
import r "../random"

// 007172D0: signed-byte adjustment and the activity-dependent lower limit.
loop_attribute17 :: proc(s:^Match_State,table:[]i32,p:int,change:i8)->(changed,ok:bool) {
 a:=s.fixture.arena[:];old:=i8(a[p+0x17]);activity:=i16(read_u16(a,p+0x35));pc:=s.model.precision
 if change==0&&read_i32(a,0x477A)== -1&&(activity<=7500||old>=10){return false,true}
 value:=old+change
 if change>0&&i32(old)+i32(change)>10{
  draw,valid:=r.bounded(&s.model.random,table,21,pc);if !valid{return false,false}
  if draw<i32(old)+i32(change){extra,good:=r.bounded(&s.model.random,table,i32(change)+1,pc);if !good{return false,false};value=i8(i32(old)+extra)}
 }else if change<0&&i32(old)+i32(change)<10{
  draw,valid:=r.bounded(&s.model.random,table,11,pc);if !valid{return false,false}
  if draw>i32(old)+i32(change){extra,good:=r.bounded(&s.model.random,table,i32(change)-1,pc);if !good{return false,false};value=i8(i32(old)+extra)}
 }
 if activity>=7500{
  limit:=n.sb_sub(n.sb_mul(n.sb_int(i32(activity)),n.sb_f64(0x3F70624DD2F1A9FC),pc),n.sb_f64(0x4034800000000000),pc)
  limit=n.sb_f64(n.action_direction_double_bits(limit))
  if n.sb_compare(n.sb_int(i32(value)),limit)<=0{value=i8(n.sb_ftol(limit))}
 }
 value=clamp(value,i8(1),i8(20));a[p+0x17]=u8(value)
 return value!=old,true
}
