package legacy_match
import p "../../sim/penalty"
Refresh_Through_95_Result :: struct {previous:Refresh_Through_8D_Result,decisions,field_95:f32}
// Continuous prefix 0x006EC010..0x006ECDC9, including Decisions and field +0x95.
refresh_through_95 :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26:i8,
 precision:p.Precision)->(r:Refresh_Through_95_Result,ok:bool) {
 r.previous,ok=refresh_through_8d(x,working,positions,skill_23,precision)
 if !ok {return {},false}
 prefix:=r.previous.masked.previous.prefix
 r.decisions,ok=p.working_attribute_float(prefix.common,skill_24,prefix.locals[4],precision)
 if !ok {return {},false}
 first,_,_,valid:=position_masks(positions,working.player)
 if !valid {return {},false}
 r.field_95,ok=p.working_95_attribute(prefix.common,skill_26,prefix.locals[4],first,precision)
 return
}
