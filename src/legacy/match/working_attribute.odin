package legacy_match
import p "../../sim/penalty"
Working_Manager :: struct {present:bool,field_04:i16,field_21:i8}
Working_Attribute_Input :: struct {
 common:i16,
 skill,age:i8,
 modifier:f32,
 clubs:[2]Source_Club,
 limits:Source_Limits,
 human_states:[]Human_Control_State,
 managers:[2]Working_Manager,
 player:Player_Position,
 graph:^Refresh_Graph,
}
// Continuous 0x006ECA84..0x006ECBC9, valid match, fixed resolver call.
working_attribute_7d :: proc(x:^Working_Attribute_Input,positions:^Position_Context,
 precision:p.Precision)->(value:f32,high,ok:bool) {
 if positions==nil || x.player.side<0 || x.player.side>1 {return 0,false,false}
 side:=int(x.player.side)
 base,flag,valid:=p.working_base(x.common,x.skill,x.age,x.modifier,precision)
 if !valid {return 0,false,false}
 human:bool
 human,valid=refresh_human_optional(x.clubs[side],x.limits,x.human_states,x.graph,side)
 if !valid {return 0,false,false}
 mask:u16
 mask,_,_,valid=position_masks(positions,x.player)
 if !valid {return 0,false,false}
 manager:=x.managers[side]
 value,ok=p.working_finish(base,human,manager.present,manager.field_04,manager.field_21,mask,precision)
 return value,flag,ok
}
