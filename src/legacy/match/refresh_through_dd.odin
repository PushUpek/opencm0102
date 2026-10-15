package legacy_match
import p "../../sim/penalty"
Refresh_Through_DD_Result :: struct {previous:Refresh_Through_D1_Result,field_dd:f32}
refresh_through_dd :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e:i8,
 player_0d:i16,player_12:u8,manager_0e:i8,precision:p.Precision)->(r:Refresh_Through_DD_Result,ok:bool) {
 r.previous,ok=refresh_through_d1(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,player_0d,player_12,manager_0e,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.prefix
 r.field_dd,ok=p.working_dd_attribute(prefix.common,skill_3e,prefix.locals[4],precision)
 return
}
