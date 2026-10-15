package legacy_match
import p "../../sim/penalty"
Refresh_Through_B5_Result :: struct {previous:Refresh_Through_LongShots_Result,field_b5:f32}
refresh_through_b5 :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32:i8,
 precision:p.Precision)->(r:Refresh_Through_B5_Result,ok:bool) {
 r.previous,ok=refresh_through_longshots(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,precision)
 if !ok {return {},false}
 previous_7d:=r.previous.previous.previous.previous.previous.previous.masked.previous
 prefix:=previous_7d.prefix
 r.field_b5,ok=p.working_b5_attribute(prefix.common,skill_32,prefix.locals[4],previous_7d.high,precision)
 return
}
