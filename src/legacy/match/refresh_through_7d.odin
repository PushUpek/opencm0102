package legacy_match
import p "../../sim/penalty"
Refresh_Through_7D_Result :: struct {prefix:Refresh_Pipeline_Result,working:f32,high:bool}
// Continuous prefix through +0x7D. Current player, club and masks must describe
// one stable match snapshot; source players remain separately selected.
refresh_through_7d :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,precision:p.Precision)->(r:Refresh_Through_7D_Result,ok:bool) {
 if x.side>1 || working.player.side!=i8(x.side) || positions==nil {return {},false}
 mask,_,_,valid:=position_masks(positions,working.player)
 if !valid || mask!=x.current.first_mask {return {},false}
 r.prefix,ok=refresh_pipeline(x,precision)
 if !ok {return {},false}
 w:=working^
 w.graph=x.graph
 w.common=r.prefix.common;w.modifier=r.prefix.locals[4];w.age=x.current.staff_age
 w.clubs[int(x.side)]=x.club;w.limits=x.limits
 r.working,r.high,ok=working_attribute_7d(&w,positions,precision)
 return
}
