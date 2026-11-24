package geometry
import n "../numeric"

Coach_Formation_Template_Input :: struct {
 primary,secondary:[11]u16,
 ratings:[7][5]i32,
 statistics:[40]u8,
 denominator:i32,
 style:u8,
 precision:n.Precision,
 manager_present:bool,
 manager:[70]u8,
 tactic_flags:u32,
 formation_id:u32,
 preferred_ids:[10]u32,
 player_count:i8,
 slot_flags:[11]u64,
 slot_options:[11]u8,
}

//006E0609..006E0B81, already computed role matrix, with optional explicit manager.
// Each template is scored in native slot order. Secondary roles replace
// the matrix band but do not replace primary side or keeper column.
coach_formation_template :: proc(i:Coach_Formation_Template_Input)->(u64,bool){
 pc:=i.precision
 offset:=24
 if i.style==1{offset=16}else if i.style>=3&&i.style<=5{offset=32}
 metric:=u64(0);for j in 0..<8{metric|=u64(i.statistics[offset+j])<<uint(j*8)}
 weight:=i16(u16(i.statistics[2])|u16(i.statistics[3])<<8)
 bias,valid:=n.coach_formation_bias(weight,metric,pc);if !valid{return 0,false}
 if i.manager_present {
  val:=n.sb_f64(bias)
  if i.tactic_flags&0x400!=0{val=n.sb_add(val,n.sb_int(i32(i8(i.manager[0x1C]))-10),pc)}
  if i.tactic_flags&0x1000!=0{val=n.sb_add(val,n.sb_int(10-i32(i8(i.manager[0x0E]))),pc)}
  if i.tactic_flags&0x100!=0{val=n.sb_add(val,n.sb_int(i32(i8(i.manager[0x1F]))-10),pc)}
  pref:=i8(i.manager[0x43])
  matched:=pref>0&&pref<10&&i.preferred_ids[pref]!=0&&i.formation_id==i.preferred_ids[pref]
  if matched {
   if i.player_count>=11 {
    factor:=n.sb_sub(n.sb_mul(n.sb_int(i32(i.player_count)),n.sb_f64(0x3FC999999999999A),pc),n.sb_f64(0x3FC999999999999A),pc)
    if n.sb_compare(n.sb_f64(0x400E000000000000),factor)<0{factor=n.sb_f64(0x400E000000000000)}
    val=n.sb_mul(factor,val,pc)
   } else {
    val=n.sb_mul(val,n.sb_f64(0x3FF199999999999A),pc)
   }
  } else {
   val=n.sb_mul(val,n.sb_f64(0x3FB999999999999A),pc)
  }
  bias=val.mantissa==0?(u64(val.negative)<<63):n.action_direction_double_bits(val)
 }
 units:[7]int
 sum:=i32(0)
 for primary,j in i.primary{
  if i.manager_present {
   val:=n.sb_f64(bias)
   if i.slot_flags[j]&0x8000!=0&&i.tactic_flags&0x100==0 {
    val=n.sb_add(n.sb_sub(n.sb_mul(n.sb_int(i32(i8(i.manager[0x1F]))),n.sb_f64(0x3FD0000000000000),pc),n.sb_f64(0x4004000000000000),pc),val,pc)
    bias=val.mantissa==0?(u64(val.negative)<<63):n.action_direction_double_bits(val);val=n.sb_f64(bias)
   }
   if i.slot_flags[j]&0x200000!=0 {
    val=n.sb_add(n.sb_sub(n.sb_int(i32(i8(i.manager[0x15]))),n.sb_f64(0x4024000000000000),pc),val,pc)
    bias=val.mantissa==0?(u64(val.negative)<<63):n.action_direction_double_bits(val);val=n.sb_f64(bias)
   }
   if i.slot_flags[j]&0x800000!=0 {
    val=n.sb_add(n.sb_sub(n.sb_mul(n.sb_int(i32(i8(i.manager[0x0E]))),n.sb_f64(0x3FE0000000000000),pc),n.sb_f64(0x4014000000000000),pc),val,pc)
    bias=val.mantissa==0?(u64(val.negative)<<63):n.action_direction_double_bits(val);val=n.sb_f64(bias)
   }
   if i.slot_options[j]&0x04!=0 {
    val=n.sb_add(n.sb_sub(n.sb_mul(n.sb_int(i32(i8(i.manager[0x1A]))),n.sb_f64(0x3FF8000000000000),pc),n.sb_f64(0x402E000000000000),pc),val,pc)
    bias=val.mantissa==0?(u64(val.negative)<<63):n.action_direction_double_bits(val)
   }
  }
  band:=6;column:=4
  for k in 0..<6{if primary&(u16(1)<<uint(k))!=0{band=k;break}}
  if band!=0{units[band]+=2}
  if band==0{column=2}else{
   for k in 0..<4{if primary&(u16(0x80)<<uint(k))!=0{column=k;break}}
  }
  secondary:=i.secondary[j]
  for k in 1..<7{if secondary&(u16(1)<<uint(k))!=0{band=k;units[band]+=1;break}}
  sum+=i.ratings[band][column]
 }
 counts:=[4]u32{
  transmute(u32)(f32(units[1]+units[2])*0.5),
  transmute(u32)(f32(units[5])*0.5),
  transmute(u32)(f32(units[6])*0.5),
  transmute(u32)(f32(units[3])*0.5),
 }
 return n.coach_formation_balance({counts=counts,bias=bias,sum=sum,denominator=i.denominator,style=i.style,precision=pc})
}
