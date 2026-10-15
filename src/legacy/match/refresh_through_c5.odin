package legacy_match
import p "../../sim/penalty"
Refresh_Through_C5_Result :: struct {previous:Refresh_Through_BD_Result,field_c5:f32}
refresh_through_c5 :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37:i8,
 player_12:u8,manager_0e:i8,precision:p.Precision)->(r:Refresh_Through_C5_Result,ok:bool) {
 r.previous,ok=refresh_through_bd(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,player_12,manager_0e,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.prefix
 first,second,_,masks_ok:=position_masks(positions,working.player)
 opponent,predicate_ok:=opponent_tactic_predicate(positions,working.player.side)
 if !masks_ok || !predicate_ok {return {},false}
 r.field_c5,ok=p.working_c5_attribute(prefix.common,skill_37,prefix.locals[4],first,second,opponent,r.previous.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.high,precision)
 return
}
