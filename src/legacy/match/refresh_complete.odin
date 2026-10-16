package legacy_match
import p "../../sim/penalty"
import rng "../../sim/random"
Refresh_Complete_Result :: struct #packed {previous:Refresh_Through_Selected_Relation_Result,values:[34]f32}
// Full arithmetic path, with explicit stable snapshots of unresolved native records.
refresh_complete :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41:i8,
 player_0d:i16,player_12:u8,manager_0e:i8,skill43:i8,context71:p.Working_71_Input,skill1d:i8,skill1c:i8,skill1f:i8,skill20:i8,skill22:i8,skill28:i8,skill29:i8,skill2e:i8,skill36:i8,d5_context:p.Working_D5_Input,skill3f:i8,skill40:i8,skill42:i8,f5_context:p.Working_F5_Context,post_context:p.Working_After_F5_Input,state:^rng.State,table:[]i32,staff57:i8,staff5d:i8,other0d:i16,record40:u8,relation_context:p.Working_Relation_Context,staff_identities:[2][20]u32,record41:u8,balance_context:p.Working_Final_Balance_Input,precision:p.Precision)->(r:Refresh_Complete_Result,ok:bool) {
 r.previous,ok=refresh_through_selected_relation(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41,player_0d,player_12,manager_0e,skill43,context71,skill1d,skill1c,skill1f,skill20,skill22,skill28,skill29,skill2e,skill36,d5_context,skill3f,skill40,skill42,f5_context,post_context,state,table,staff57,staff5d,other0d,record40,relation_context,staff_identities,record41,precision)
 if !ok {return {},false}
 balance:=balance_context
 balance.active=r.previous.previous.previous.continues
 balance.staff5b=x.staff_5b
 r.values,ok=p.working_final_balance(r.previous.values,balance,precision)
 return
}
