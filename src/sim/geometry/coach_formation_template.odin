package geometry
import n "../numeric"

Coach_Formation_Template_Input :: struct {
 primary,secondary:[11]u16,
 ratings:[7][5]i32,
 statistics:[40]u8,
 denominator:i32,
 style:u8,
 precision:n.Precision,
}

//006E0609..006E0B81, already computed role matrix and no explicit manager.
// Each template is scored in native slot order. Secondary roles replace
// the matrix band but do not replace primary side or keeper column.
coach_formation_template :: proc(i:Coach_Formation_Template_Input)->(u64,bool){
 offset:=24
 if i.style==1{offset=16}else if i.style>=3&&i.style<=5{offset=32}
 metric:=u64(0);for j in 0..<8{metric|=u64(i.statistics[offset+j])<<uint(j*8)}
 weight:=i16(u16(i.statistics[2])|u16(i.statistics[3])<<8)
 bias,valid:=n.coach_formation_bias(weight,metric,i.precision);if !valid{return 0,false}
 units:[7]int
 sum:=i32(0)
 for primary,j in i.primary{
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
 return n.coach_formation_balance({counts=counts,bias=bias,sum=sum,denominator=i.denominator,style=i.style,precision=i.precision})
}
