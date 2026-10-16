package geometry
import n "../numeric"

Action_Direction_Input :: struct {
 action:i16,
 source_x,source_y,target_x,target_y:i8,
 current_angle,match_angle,table_angle:i16,
 argument,field:u32,
 state:u8,
 attribute_30,attribute_3b:i8,
 precision:n.Precision,
}
Action_Direction_Result :: struct {value:u8,output:i16,threshold_called:bool,threshold:i32,delta:i16}
// Complete 00713E90 with the selected runtime table word supplied explicitly.
// Output is a separate non-aliasing short. Equal coordinates select match+8ED8.
action_direction :: proc(input:Action_Direction_Input)->(out:Action_Direction_Result,ok:bool) {
 switch input.action {case 0x5b,0x5c,0x3d,0x36,0x34,0x37,0x5a,0x33,0x35,0x39,3: out.value=2;return out,true}
 angle:=input.table_angle
 if input.source_x==input.target_x && input.source_y==input.target_y {angle=input.match_angle}
 delta:=i16(u16(angle)-u16(input.current_angle))
 sign:i32=1;if delta<0 {sign= -1}
 magnitude:=i16(i32(delta)*sign)
 if magnitude>180 {magnitude=i16(360-i32(magnitude))}
 out.delta=i16(sign*i32(magnitude))
 threshold,valid:=n.action_threshold(input.argument,input.field,input.precision);if !valid {return {},false}
 out.threshold_called=true;out.threshold=threshold
 attr:=input.attribute_30
 if out.delta>i16(threshold) {out.value=0
 } else if out.delta<i16(-threshold) {out.value=1;attr=input.attribute_3b
 } else {out.value=input.state;return out,true}
 out.output=i16((20-i32(attr))*12)
 return out,true
}
