package legacy_match
import p "../../sim/penalty"
Refresh_Through_Handling_Result :: struct {previous:Refresh_Through_99_Result,handling:f32}
refresh_through_handling :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a:i8,
 precision:p.Precision)->(r:Refresh_Through_Handling_Result,ok:bool) {
 r.previous,ok=refresh_through_99(x,working,positions,skill_23,skill_24,skill_26,skill_27,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.masked.previous.prefix
 r.handling,ok=p.working_attribute_float(prefix.common,skill_2a,prefix.locals[4],precision)
 return
}
