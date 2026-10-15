package legacy_match
import p "../../sim/penalty"
Refresh_Through_LongShots_Result :: struct {previous:Refresh_Through_Heading_Result,longshots:f32}
refresh_through_longshots :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31:i8,
 precision:p.Precision)->(r:Refresh_Through_LongShots_Result,ok:bool) {
 r.previous,ok=refresh_through_heading(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.previous.previous.masked.previous.prefix
 r.longshots,ok=p.working_attribute_float(prefix.common,skill_31,prefix.locals[4],precision)
 return
}
