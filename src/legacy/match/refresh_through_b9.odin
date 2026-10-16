package legacy_match
import p "../../sim/penalty"
Refresh_Through_B9_Result :: struct {previous:Refresh_Through_B5_Result,b9:p.Working_B9_Result}
refresh_through_b9 :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33:i8,
 player_12:u8,manager_0e:i8,precision:p.Precision)->(r:Refresh_Through_B9_Result,ok:bool) {
 r.previous,ok=refresh_through_b5(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.previous.previous.previous.previous.masked.previous.prefix
 b5_curve,valid:=p.working_b5_attribute(prefix.common,skill_32,prefix.locals[4],false,precision)
 if !valid {return {},false}
 human,human_ok:=refresh_human_optional(x.club,x.limits,working.human_states,x.graph,int(x.side))
 opponent,opponent_ok:=opponent_tactic_predicate(positions,working.player.side)
 forward,forward_ok:=forward_tactic_predicate(positions,working.player.side)
 first,second,_,masks_ok:=position_masks(positions,working.player)
 if !human_ok || !opponent_ok || !forward_ok || !masks_ok {return {},false}
 manager:=working.managers[int(working.player.side)]
 input:=p.Working_B9_Input{common=prefix.common,skill_33=skill_33,age=x.current.staff_age,manager_21=manager.field_21,manager_0e=manager_0e,player_12=player_12,modifier=prefix.locals[4],b5_curve=b5_curve,old_local24=prefix.locals[1],first=first,second=second,opponent_predicate=opponent,forward_predicate=forward,human=human,has_manager=manager.present,manager_04=manager.field_04}
 r.b9,ok=p.working_b9_attribute(input,precision)
 return
}
