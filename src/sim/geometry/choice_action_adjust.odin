package geometry
import n "../numeric"
import r "../random"
Choice_Action_Input :: struct {source_x,source_y,target_x,target_y:i8,current_angle,match_angle,table_angle:i16,argument,field:u32,state:u8,attribute2d,attribute30,attribute3b:i8,quality:i32,random:r.State,precision:n.Precision}
Choice_Action_Result :: struct {direction:Action_Direction_Result,penalty_called:bool,bound,penalty,quality:i32,random:r.State,draws:r.Draw_Trace}
// 006C76C6..006C771E, actual action 5D. Compare the returned raw byte
// with source+2C; only a difference consumes the bound-400*source2D draw.
choice_action_adjust :: proc(input:Choice_Action_Input,table:[]i32)->(out:Choice_Action_Result,ok:bool) {
 if !r.valid(input.random,table,input.precision) {return {},false}
 direction,valid:=action_direction({action=0x5d,source_x=input.source_x,source_y=input.source_y,target_x=input.target_x,target_y=input.target_y,current_angle=input.current_angle,match_angle=input.match_angle,table_angle=input.table_angle,argument=input.argument,field=input.field,state=input.state,attribute_30=input.attribute30,attribute_3b=input.attribute3b,precision=input.precision});if !valid {return {},false}
 out.direction=direction;out.quality=input.quality;out.random=input.random
 if direction.value!=input.state {
  out.penalty_called=true;out.bound=i32(input.attribute2d)*400
  value,draw_ok:=r.bounded_traced(&out.random,table,out.bound,input.precision,&out.draws,0x6c770c);if !draw_ok {return {},false}
  out.penalty=value;out.quality=transmute(i32)(transmute(u32)out.quality-transmute(u32)value)
 }
 return out,true
}
