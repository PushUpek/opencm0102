package penalty
Derived_Tail :: [45]i16
DERIVED_TAIL_OFFSETS :: [45]int{0x136,0x138,0x13a,0x13c,0x13e,0x142,0x146,0x148,0x14a,0x14c,0x150,0x14e,0x152,0x154,0x156,0x192,0x158,0x15a,0x194,0x15c,0x140,0x15e,0x160,0x162,0x166,0x168,0x16a,0x16e,0x16c,0x178,0x172,0x174,0x170,0x176,0x17a,0x17c,0x17e,0x180,0x182,0x184,0x144,0x186,0x188,0x164,0x18a}
// 006EFC1C..006F0425. Each component is converted to signed int16 first.
derived_tail :: proc(values:[34]f32,goalkeeper_seed:i8,p:Precision)->(r:Derived_Tail,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 l,s:[34]int
 for off in ([20]int{0xe5,0x79,0x81,0xd9,0x71,0x95,0xc1,0x99,0xc5,0x9d,0xa9,0xdd,0x7d,0x85,0xa5,0xc9,0x89,0xa1,0xad,0xe9}) {
  value:=values[(off-0x71)/4];b:=(transmute(u32)value)&0x7fffffff
  if b!=0 && (b<0x2f800000 || b>0x4b800000) {return {},false}
  l[(off-0x71)/4]=int(dh_linear(value,p));s[(off-0x71)/4]=int(dh_square(rf_32(value),p))
 }
 qe5:=int(dt_double_square(values[(0xe5-0x71)/4],p));qdd:=int(dt_double_square(values[(0xdd-0x71)/4],p))
 g:=int(dh_square(rf_i(int(goalkeeper_seed)),p))
 r[0]=i16((s[(0xe5-0x71)/4]+l[(0xe5-0x71)/4])/2) // +136
 r[1]=i16((l[(0xe5-0x71)/4]+l[(0x79-0x71)/4]+l[(0x81-0x71)/4]+l[(0xd9-0x71)/4])/4) // +138
 r[2]=i16((l[(0xe5-0x71)/4]+l[(0x81-0x71)/4]+l[(0xd9-0x71)/4])/3) // +13A
 r[3]=i16(int(dt_weight(s[(0xe5-0x71)/4]+int(do_double_linear(values[(0xe5-0x71)/4],p))+l[(0x71-0x71)/4],0x3fcd6cdfa1d6cdfb,p))) // +13C
 r[4]=i16(int(dt_weight(int(do_double_linear(values[(0xc1-0x71)/4],p))+int(do_double_linear(values[(0x95-0x71)/4],p))+s[(0x95-0x71)/4]+l[(0xe5-0x71)/4],0x3fc3b13b13b13b14,p))) // +13E
 r[5]=i16((l[(0x79-0x71)/4]+l[(0x81-0x71)/4])/2) // +142
 r[6]=i16(l[(0x99-0x71)/4]) // +146
 r[7]=i16(l[(0x99-0x71)/4]) // +148
 r[8]=i16((s[(0xe5-0x71)/4]+l[(0x99-0x71)/4])/2) // +14A
 r[9]=i16((l[(0xe5-0x71)/4]+l[(0x99-0x71)/4])/2) // +14C
 r[10]=i16((qe5+int(do_double_linear(values[(0x99-0x71)/4],p))+l[(0xc5-0x71)/4])/5) // +150
 r[11]=i16((qe5+int(do_double_linear(values[(0x99-0x71)/4],p))+l[(0xc5-0x71)/4])/5) // +14E
 r[12]=i16((s[(0x9d-0x71)/4]+int(do_double_linear(values[(0x99-0x71)/4],p))+qe5+l[(0xc5-0x71)/4])/6) // +152
 r[13]=i16((l[(0xd9-0x71)/4]+l[(0x99-0x71)/4])/2) // +154
 r[14]=i16(s[(0xc5-0x71)/4]) // +156
 r[15]=i16(s[(0xc5-0x71)/4]) // +192
 r[16]=i16((s[(0xe5-0x71)/4]+l[(0xc5-0x71)/4])/2) // +158
 r[17]=i16((s[(0xe5-0x71)/4]+l[(0xc5-0x71)/4])/2) // +15A
 r[18]=i16(l[(0xa9-0x71)/4]) // +194
 r[19]=i16((l[(0x81-0x71)/4]+l[(0x7d-0x71)/4]+qdd)/4) // +15C
 r[20]=i16((s[(0xc1-0x71)/4]+l[(0x81-0x71)/4]+l[(0x7d-0x71)/4]+qdd)/5) // +140
 r[21]=i16(s[(0xdd-0x71)/4]) // +15E
 r[22]=i16(int(dt_weight(s[(0x85-0x71)/4],0x3fed1745d1745d17,p))) // +160
 r[23]=i16(int(dt_weight(l[(0x7d-0x71)/4]+l[(0x79-0x71)/4],0x3fd999999999999a,p))) // +162
 r[24]=i16((s[(0xd9-0x71)/4]+l[(0x81-0x71)/4])/2) // +166
 r[25]=i16((g+l[(0xa5-0x71)/4]+l[(0x79-0x71)/4])/3) // +168
 r[26]=i16((g+l[(0xa5-0x71)/4]+l[(0x79-0x71)/4])/3) // +16A
 r[27]=i16(200) // +16E
 r[28]=i16((l[(0x85-0x71)/4]+g+l[(0xa5-0x71)/4])/3) // +16C
 r[29]=i16(200) // +178
 r[30]=i16(400) // +172
 r[31]=i16(400) // +174
 r[32]=i16((int(do_double_linear(values[(0xd9-0x71)/4],p))+400)/2) // +170
 r[33]=i16((int(do_double_linear(values[(0xd9-0x71)/4],p))+400)/2) // +176
 r[34]=i16(200) // +17A
 r[35]=i16(200) // +17C
 r[36]=i16(200) // +17E
 r[37]=i16((l[(0xc9-0x71)/4]+200)/2) // +180
 r[38]=i16(s[(0x89-0x71)/4]) // +182
 r[39]=i16(s[(0xa1-0x71)/4]) // +184
 r[40]=i16(s[(0xad-0x71)/4]) // +144
 r[41]=i16(l[(0xe9-0x71)/4]) // +186
 r[42]=i16(s[(0xa1-0x71)/4]) // +188
 r[43]=i16(200) // +164
 r[44]=i16((s[(0x81-0x71)/4]+s[(0xd9-0x71)/4])/2) // +18A
 return r,true
}
dt_double_square :: proc(value:f32,p:Precision)->i16 {
 n:=rf_mul(rf_32(value),rf_32(value),p);n=rf_add(n,n,p)
 n=rf_add(n,rf_i(1),p);return rc_low_word(rf_mul(n,rf_64(0.5),p))
}
dt_weight :: proc(sum:int,coefficient:u64,p:Precision)->i16 {
 return rc_low_word(rf_mul(rf_i(sum),rf_64(transmute(f64)coefficient),p))
}
// All63 input slots are explicitly populated; no unknown zero-filled outputs.
build_derived_inputs :: proc(values:[34]f32,goalkeeper_seed:i8,p:Precision)->(r:Derived_Attributes,ok:bool) {
 head,valid:=derived_head(values,goalkeeper_seed,p);if !valid {return {},false}
 opening,valid2:=derived_opening_extra(values,p);if !valid2 {return {},false}
 tail,valid3:=derived_tail(values,goalkeeper_seed,p);if !valid3 {return {},false}
 for value,i in head {r[i]=value}
 opening_offsets:=DERIVED_OPENING_OFFSETS;tail_offsets:=DERIVED_TAIL_OFFSETS
 for value,i in opening {r[(opening_offsets[i]-0x11a)/2]=value}
 for value,i in tail {r[(tail_offsets[i]-0x11a)/2]=value}
 return r,true
}
