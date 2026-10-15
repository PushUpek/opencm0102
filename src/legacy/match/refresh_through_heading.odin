package legacy_match
import p "../../sim/penalty"
Refresh_Through_Heading_Result :: struct {previous:Refresh_Through_Handling_Result,heading:f32}
refresh_through_heading :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b:i8,
 precision:p.Precision)->(r:Refresh_Through_Heading_Result,ok:bool) {
 r.previous,ok=refresh_through_handling(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,precision)
 if !ok {return {},false}
 previous_7d:=r.previous.previous.previous.previous.masked.previous
 prefix:=previous_7d.prefix
 r.heading,ok=p.working_heading_attribute(prefix.common,skill_2b,prefix.locals[4],previous_7d.high,precision)
 return
}
