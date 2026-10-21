package numeric

// 0062CB35..0062CDD7 when local+14=elapsed and other elapsed counters=0.
// Original signed byte/word narrowing is intentional, including low AX of ftol.
recovery_clubless_values :: proc(field8,fielda,fieldc:i16,row1e,info34:i8,elapsed:i32,p:Precision)->(i16,i16,bool){
 if elapsed<0 || elapsed>4096 || (p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64) {return 0,0,false}
 delta:=i32(i8(u8(row1e)-u8(info34)));delta=clamp(delta,0,100)
 rate:=1000-12*delta
 ability:=i32(info34)
 threshold:=i32(i16((ability*25/20+15)*100))
 old:=i32(field8);value:=old
 if value<threshold {value=4000}
 limit:=i32(i16((ability*16/20+84)*100))
 limit=max(limit,value)
 value=min(value,limit)
 value+=rate*elapsed
 if old>9850 {
  value=old+recovery_low_ftol(value-old,0x3fb999999999999a,p)
 }else{
  if old>9000 {
   value=old+recovery_low_ftol(value-old,0x3fc999999999999a,p)
  }else if value>7000 {
   value=7000+recovery_low_ftol(value-7000,0x3fed99999999999a,p)
   if value>9000 {value=9000+recovery_low_ftol(value-9000,0x3fcc28f5c28f5c29,p)}
  }
  if value>9850 {value=9850+recovery_low_ftol(value-9850,0x3fe0000000000000,p)}
 }
 value=min(value,10000)
 if value<threshold {value=5000}
 narrow:=i32(i16(max(ability*16/20+84,value)))
 value=min(value,narrow)
 factor:=sb_int(1)
 if fieldc>1000 {
  factor=sb_sub(sb_f64(0x3ff6666666666666),sb_mul(sb_int(i32(fieldc)),sb_f64(0x3f3a36e2eb1c432d),p),p)
 }
 extra:=sb_ftol(sb_mul(sb_int(elapsed*500),factor,p))
 a:=min(10000,i32(fielda)+extra)
 return i16(value),i16(a),true
}
recovery_low_ftol :: proc(v:i32,bits:u64,p:Precision)->i32 {
 return i32(i16(sb_ftol(sb_mul(sb_int(v),sb_f64(bits),p))))
}
