package geometry
import n "../numeric"
import r "../random"

Angle_Input :: struct {
 corridor:Corridor_Input,
 current_angle,target_angle:i16,attribute:i8,mode:u8,box_side:u8,has_box_side:bool,
 first,second:u32,output_present:bool,output_byte:u8,
 random:r.State,precision:n.Precision,
}
Angle_Result :: struct {accepted:bool,output_byte:u8,random:r.State,draws:r.Draw_Trace,threshold_called:bool,threshold:i16,box_called,box_result:bool}
// Shared literal short-word comparison, also reached by 006F4650 mode 0.
angle_passes :: proc(current,target,threshold:i16)->bool {
 difference:=abs(i32(current)-i32(target))
 if i16(difference)>180 {difference=360-difference}
 return i16(difference)<threshold
}
// 006CB9B0 for pitch coordinates. Return AL only, unrelated high bits ignored.
angle_box_test :: proc(side:u8,x,y,tx,ty:i8)->bool {
 if tx<2 || tx>6 {return false}
 if side==0 {if ty<10 || ty>11 {return false}} else {if ty<0 || ty>1 {return false}}
 if x==4 {return false}
 if side==0 {
  if x>2 && x<6 && ty<y {return false}
  if y<9 {return false}
 } else {
  if x>2 && x<6 && y<ty {return false}
  if y>2 {return false}
 }
 if tx>2 && tx<6 && abs(int(x)-int(tx))>1 {
  distance,ok:=pitch_distance(x,y,tx,ty);return ok && distance>1.5
 }
 return false
}
// Complete 006F9F90 in the finite pitch/float domain, with the actual selected
// runtime angle-table word supplied explicitly. No angle table is fabricated.
angle_gate :: proc(input:Angle_Input,table:[]i32)->(out:Angle_Result,ok:bool) {
 out.output_byte=input.output_byte;out.random=input.random
 p:=input.corridor
 if p.match_side>1 || p.x<0 || p.x>8 || p.target_x<0 || p.target_x>8 || p.y<0 || p.y>11 || p.target_y<0 || p.target_y>11 || !r.valid(input.random,table,input.precision) {return {},false}
 if input.current_angle==input.target_angle {out.accepted=true;return out,true}
 out.threshold_called=true;out.threshold=75
 if input.mode!=0 {
  distances:=DISTANCE_BITS;bits:=distances[abs(int(p.y)-int(p.target_y))*9+abs(int(p.x)-int(p.target_x))]
  out.box_called=true;out.box_result=angle_box_test(input.has_box_side?input.box_side:p.match_side,p.x,p.y,p.target_x,p.target_y)
  value,valid:=n.angle_threshold(input.attribute,out.box_result,input.first,input.second,bits,input.precision)
  if !valid {return {},false};out.threshold=value
 }
 if !angle_passes(input.current_angle,input.target_angle,out.threshold) {return out,true}
 if input.output_present {
  count,valid:=angle_corridor_count(p);if !valid {return {},false}
  out.output_byte=count;bound:=i32(i8(count))*i32(i8(count))
  value,draw_ok:=r.bounded_traced(&out.random,table,bound,input.precision,&out.draws,0x6fa116);if !draw_ok {return {},false}
  if i32(input.attribute)<value {return out,true}
 }
 out.accepted=true;return out,true
}
