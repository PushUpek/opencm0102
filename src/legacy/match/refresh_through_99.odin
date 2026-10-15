package legacy_match
import p "../../sim/penalty"
Refresh_Through_99_Result :: struct {previous:Refresh_Through_95_Result,field_99:f32}
// Continuous prefix 0x006EC010..0x006ECEF6, including the guarded nonlinear +0x99.
refresh_through_99 :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27:i8,
 precision:p.Precision)->(r:Refresh_Through_99_Result,ok:bool) {
 r.previous,ok=refresh_through_95(x,working,positions,skill_23,skill_24,skill_26,precision)
 if !ok {return {},false}
 first,second,_,valid:=position_masks(positions,working.player)
 if !valid {return {},false}
 previous_7d:=r.previous.previous.masked.previous
 prefix:=previous_7d.prefix
 r.field_99,ok=p.working_99_attribute(prefix.common,skill_27,prefix.locals[4],first,second,
  previous_7d.high,x.current.related_modern,precision)
 return
}
