package penalty

import rng "../random"

Working_After_F5_Input :: struct {
 staff_id,staff_limit:i32,
 database_0a:u8,
 staff_5b,staff_5a,age:i8,
 has_link:bool,
 link_flags:u32,
 link_44:i8,
 has_other:bool,
 other_44:i8,
 other_0b,club_80:i16,
}
Working_After_F5_Result :: struct {
 values:[34]f32,
 continues,random_drawn:bool,
 random_value:i32,
}
wa_values_valid :: proc(values:[34]f32)->bool {
 for value in values {
  magnitude:=transmute(u32)value&0x7fffffff
  // Leave headroom for later positive multipliers and avoid subnormal reloads.
  if magnitude!=0 && (magnitude<0x03800000 || magnitude>0x7b800000) {return false}
 }
 return true
}
wa_scale :: proc(values:^[34]f32,offset:int,factor:u32,p:Precision) {
 i:=(offset-0x71)/4
 // All factors here are positive: retain either sign of zero.
 if values[i]==0 {return}
 values[i]=re_product_store(values[i],rf_32(transmute(f32)factor),p)
}
// 006EE239..006EE2CC. The original staff pointer must be non-null.
working_after_f5_gate :: proc(values:[34]f32,x:Working_After_F5_Input,p:Precision)->(r:Working_After_F5_Result,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if x.staff_id<0 || x.staff_limit<0 || !wa_values_valid(values) {return {},false}
 r.values=values;r.continues=x.staff_id<x.staff_limit
 if !r.continues {return r,true}
 // Database byte is unsigned; staff quality comparison is signed.
 if x.database_0a>8 && x.staff_5b<15 {
  for offset in ([3]int{0x7d,0xf5,0xc1}) {wa_scale(&r.values,offset,0x3f733333,p)}
  for offset in ([3]int{0xf1,0x9d,0x95}) {wa_scale(&r.values,offset,0x3f666666,p)}
 }
 return r,true
}
// 006EE2CD..006EE36D. Consume exactly one bounded(50) draw when flag40000 is set.
working_after_f5_random :: proc(previous:Working_After_F5_Result,x:Working_After_F5_Input,state:^rng.State,table:[]i32,p:Precision)->(r:Working_After_F5_Result,ok:bool) {
 r=previous
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if !r.continues || !x.has_link || x.link_flags&0x40000==0 {return r,true}
 if state==nil {return {},false}
 r.random_value,ok=rng.bounded(state,table,50,rng.Precision(p))
 if !ok {return {},false}
 r.random_drawn=true
 if int(x.staff_5a)+int(x.age)<int(r.random_value) {
  for offset in ([4]int{0xf5,0x95,0x91,0xc1}) {wa_scale(&r.values,offset,0x3f733333,p)}
  for offset in ([2]int{0x9d,0xf1}) {wa_scale(&r.values,offset,0x3f666666,p)}
 }
 return r,true
}
// 006EE36E..006EE45A. Retain the order of every binary32 store.
working_after_f5_other :: proc(previous:Working_After_F5_Result,x:Working_After_F5_Input,p:Precision)->(r:Working_After_F5_Result,ok:bool) {
 r=previous
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if !r.continues || !x.has_link || !x.has_other || x.link_44>=-25 || x.other_44>=15 || x.staff_5b>=10 || x.other_0b<=3750 || int(x.other_0b)<=int(x.club_80)+250 {return r,true}
 wa_scale(&r.values,0xf5,0x3f733333,p)
 wa_scale(&r.values,0x7d,0x3f666666,p)
 if x.link_44< -75 {
  for offset in ([3]int{0xf1,0x9d,0x99}) {
   wa_scale(&r.values,offset,0x3f666666,p)
  }
  for offset in ([2]int{0x95,0xc1}) {wa_scale(&r.values,offset,0x3f733333,p)}
 }
 return r,true
}
