package legacy_match
import p "../../sim/penalty"
Refresh_Through_BD_Result :: struct {previous:Refresh_Through_B9_Result,field_bd:f32}
refresh_through_bd :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35:i8,
 player_12:u8,manager_0e:i8,precision:p.Precision)->(r:Refresh_Through_BD_Result,ok:bool) {
 r.previous,ok=refresh_through_b9(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,player_12,manager_0e,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.prefix
 r.field_bd,ok=p.working_attribute_float(prefix.common,skill_35,prefix.locals[4],precision)
 return
}
