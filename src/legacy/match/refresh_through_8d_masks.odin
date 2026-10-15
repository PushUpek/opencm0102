package legacy_match
import p "../../sim/penalty"
Refresh_Through_8D_Masks_Result :: struct {previous:Refresh_Through_7D_Result,value:f32}
// Continuous prefix 0x006EC010..0x006ECCB5. Stops before nonlinear pow correction.
refresh_through_8d_masks :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23:i8,precision:p.Precision)->(r:Refresh_Through_8D_Masks_Result,ok:bool) {
 r.previous,ok=refresh_through_7d(x,working,positions,precision)
 if !ok {return {},false}
 predicate,valid:=opponent_tactic_predicate(positions,working.player.side)
 if !valid {return {},false}
 first,second,_,masks_ok:=position_masks(positions,working.player)
 if !masks_ok {return {},false}
 base,base_ok:=p.working_8d_base(r.previous.prefix.common,skill_23,r.previous.prefix.locals[4],precision)
 if !base_ok {return {},false}
 r.value,ok=p.working_8d_masks(base,predicate,first,second,precision)
 return
}
