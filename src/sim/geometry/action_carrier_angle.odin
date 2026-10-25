package geometry
import r "../random"

Action_Carrier_Angle_Input :: struct {
 player:[446]u8,from,to:[2]i8,info30,info3b:i8,
 angles:[407]i16,random:r.State,precision:r.Precision,
}
Action_Carrier_Angle_Result :: struct {player:[446]u8,random:r.State,draws:r.Draw_Trace}

// Complete006F4920. Subtraction and angle updates retain the original byte/word
// wrapping. The final correction adds or subtracts360 once, rather than modulo.
action_carrier_angle :: proc(i:Action_Carrier_Angle_Input,table:[]i32)->(o:Action_Carrier_Angle_Result,ok:bool){
 if !r.valid(i.random,table,i.precision){return {},false}
 o.player=i.player;o.random=i.random
 dx,dy:=i8(u8(i.to[0])-u8(i.from[0])),i8(u8(i.to[1])-u8(i.from[1]))
 angle:i16
 if dx==0&&dy==0{
  if i.to==([2]i8{4,11}){angle=0}else if i.to==([2]i8{4,0}){angle=180}else{
   draw,valid:=r.bounded_traced(&o.random,table,360,i.precision,&o.draws,0x6f4970);if !valid{return {},false};angle=i16(draw)
  }
 }else{
  index:=int(dx)*24+int(dy);if index< -203||index>203{return {},false};angle=i.angles[index+203]
 }
 draw,valid:=r.bounded_traced(&o.random,table,120,i.precision,&o.draws,0x6f49a7);if !valid{return {},false}
 if i32(i8(i.player[0x10c]))*i32(i8(i.player[0x105]))<draw{
  a,aok:=r.bounded_traced(&o.random,table,30,i.precision,&o.draws,0x6f49c1);if !aok{return {},false}
  b,bok:=r.bounded_traced(&o.random,table,30,i.precision,&o.draws,0x6f49ca);if !bok{return {},false}
  angle=i16(u16(angle)+u16(a-b))
 }
 angle=i16(u16(angle)+u16((i32(i.info3b)-i32(i.info30))*2))
 if angle<0{angle=i16(u16(angle)+360)}else if angle>359{angle=i16(u16(angle)-360)}
 event_put16(o.player[:],0x19a,u16(angle));return o,true
}
