package legacy_match
import p "../../sim/penalty"
Refresh_Through_8D_Result :: struct {masked:Refresh_Through_8D_Masks_Result,value:f32}
// Continuous prefix 0x006EC010..0x006ECCEF, including bounded nonlinear +0x8D.
refresh_through_8d :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23:i8,precision:p.Precision)->(r:Refresh_Through_8D_Result,ok:bool) {
 r.masked,ok=refresh_through_8d_masks(x,working,positions,skill_23,precision)
 if !ok {return {},false}
 r.value,ok=p.working_8d_power(r.masked.value,r.masked.previous.high,precision)
 return
}
