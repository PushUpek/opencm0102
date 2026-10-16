package legacy_match
import p "../../sim/penalty"
Refresh_Through_CD_Result :: struct {previous:Refresh_Through_C9_Result,cd:p.Working_CD_Result}
refresh_through_cd :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39:i8,
 player_0d:i16,player_12:u8,manager_0e:i8,precision:p.Precision)->(r:Refresh_Through_CD_Result,ok:bool) {
 r.previous,ok=refresh_through_c9(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,player_12,manager_0e,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.prefix
 first,second,_,valid:=position_masks(positions,working.player);if !valid {return {},false}
 human,human_ok:=refresh_human_optional(x.club,x.limits,working.human_states,x.graph,int(x.side));if !human_ok {return {},false}
 manager:=working.managers[int(working.player.side)]
 input:=p.Working_CD_Input{common=prefix.common,player_0d=player_0d,manager_04=manager.field_04,skill_39=skill_39,age=x.current.staff_age,manager_21=manager.field_21,manager_0e=manager_0e,modifier=prefix.locals[4],old_local28=prefix.locals[2],b9_local18=r.previous.previous.previous.previous.b9.local18,first=first,second=second,high=r.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.high,human=human,has_manager=manager.present}
 r.cd,ok=p.working_cd_attribute(input,precision)
 return
}
