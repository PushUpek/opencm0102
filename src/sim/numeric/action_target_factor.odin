package numeric
// Native intermediate stores can exceed the external attribute range accepted
// by sb_f32. Reload finite normals directly; this domain never underflows.
action_target_reload :: proc(raw:u32)->Shot_Binary {
 if raw&0x7fffffff==0 {return {0,0,raw>>31!=0}}
 return {u64(raw&0x7fffff|0x800000),int(raw>>23&255)-150,raw>>31!=0}
}
// Original distance setup006C88AE..006C88F8, with x87 PC rounding at every
// arithmetic instruction and explicit f32 stores at native boundaries.
action_target_distance :: proc(distance:u32,p:Precision)->(raw:u32,ok:bool){
 d,valid:=sb_f32(distance);if !valid {return 0,false}
 raw,ok=action_risk_store(sb_add(d,sb_f64(0x3fe0000000000000),p));if !ok {return 0,false}
 d,_=sb_f32(raw)
 if sb_compare(d,sb_int(1))>0 {
  d=sb_mul(d,sb_f64(0x3fe0000000000000),p)
  d=sb_add(sb_add(sb_mul(d,d,p),d,p),sb_int(1),p)
  raw,ok=action_risk_store(d)
 };return raw,ok
}
Action_Target_Factor_Input :: struct {distance,flags,team_flags,field75,field4d:u32,phase,attribute24,attribute106:i8,source_word:i16,first,second:i32,tactic:u16,match_byte:u8,related_first,related_second:bool,precision:Precision}
action_target_factor_value :: proc(i:Action_Target_Factor_Input)->(raw:u32,ok:bool){
 p:=i.precision;if p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64 {return 0,false}
 distance,valid:=sb_f32(i.distance);if !valid {return 0,false}
 value:=sb_int(2)
 if i.phase==4 {value=sb_f64(0x400c000000000000)
 }else if i.flags&0x200!=0 {
  if i.team_flags&0x20!=0 {value=sb_f64(0x3fe0000000000000)}else if i.team_flags&0x40!=0 {value=sb_int(4)}
 }else if i.flags&0x800!=0 {value=sb_f64(0x3fe0000000000000)}else if i.flags&0x1000!=0 {value=sb_int(4)}
 // Each FSTS writes memory but leaves the extended accumulator on x87.
 memory,_:=action_risk_store(value)
 if sb_compare(distance,sb_int(5))>0 {coefficient,_:=sb_f32(0x3d4ccccd);value=sb_mul(value,coefficient,p);memory,ok=action_risk_store(value);if !ok {return 0,false}}
 if i.related_first {value=sb_mul(value,sb_f64(0x4002000000000000),p);memory,ok=action_risk_store(value);if !ok {return 0,false}}
 if i.related_second {value=sb_add(value,value,p);memory,ok=action_risk_store(value);if !ok {return 0,false}}
 if i.phase<4 {
  delta:=i16(u16(i.source_word)+u16(u32(i.second)-u32(i.first))*6)
  stored:=action_target_reload(memory)
  value=sb_mul(sb_add(sb_mul(sb_int(i32(delta)),sb_f64(0x3f647ae147ae147b),p),sb_int(1),p),stored,p)
 }
 field,field_ok:=sb_f32(i.field75);if !field_ok {return 0,false}
 modifier:=sb_sub(sb_f64(0x3fb3333333333333),sb_mul(sb_int(i32(i.attribute24)*i32(i.attribute106)),sb_f64(0x3f647ae147ae147b),p),p)
 modifier=sb_add(sb_mul(modifier,field,p),sb_f64(0x3fe0000000000000),p)
 raw,ok=action_risk_store(sb_mul(modifier,value,p));if !ok {return 0,false}
 if i.tactic!=1 {
  field,field_ok=sb_f32(i.field4d);if !field_ok {return 0,false};stored:=action_target_reload(raw)
  raw,ok=action_risk_store(sb_mul(sb_mul(sb_mul(field,sb_f64(0x3e45798ee2308c3a),p),field,p),stored,p));if !ok {return 0,false}
 }
 if i.match_byte==5 {stored:=action_target_reload(raw);raw,ok=action_risk_store(sb_mul(stored,sb_f64(0x3fd0000000000000),p));if !ok {return 0,false}}
 final:=action_target_reload(raw);if sb_compare(final,sb_f64(0x3fa999999999999a))<0 {raw=0x3d4ccccd}
 return raw,true
}
