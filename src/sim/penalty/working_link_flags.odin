package penalty

// 006EE45B..006EE502. These three independent tests can accumulate stores.
working_link_flags :: proc(value:f32,flags:u32,staff5b,staff57:i8,has_other:bool,other0b:i16,p:Precision,phase:int=3)->(result:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if phase<1 || phase>3 {return 0,false}
 magnitude:=transmute(u32)value&0x7fffffff
 if magnitude!=0 && (magnitude<0x03800000 || magnitude>0x7b800000) {return 0,false}
 if phase>=2 && flags&0x2088!=0 && !has_other {return 0,false}
 result=value
 if flags&0x17!=0 {
  factor:u32=0
  if staff5b>15 && staff57>15 {factor=0x3f8ccccd} else if staff5b<5 {factor=0x3f666666}
  if factor!=0 && result!=0 {result=re_product_store(result,rf_32(transmute(f32)factor),p)}
 }
 if phase>=2 && flags&0x2088!=0 && ((other0b>4250 && staff5b<10) || staff5b<5) {
  if result!=0 {result=re_product_store(result,rf_32(transmute(f32)u32(0x3f666666)),p)}
 }
 if phase>=3 && flags&0x38da00!=0 {
  factor:u32=0
  if staff5b==1 {factor=0x3f4ccccd} else if staff5b<6 {factor=0x3f733333}
  if factor!=0 && result!=0 {result=re_product_store(result,rf_32(transmute(f32)factor),p)}
 }
 return result,true
}
