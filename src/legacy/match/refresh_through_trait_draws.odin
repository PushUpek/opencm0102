package legacy_match
import p "../../sim/penalty"
import rng "../../sim/random"
Refresh_Through_Trait_Draws_Result :: struct #packed {previous:Refresh_Through_Link_Flags_Result,traits:p.Working_Trait_Result,continues:bool}
refresh_through_trait_draws :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41:i8,
 player_0d:i16,player_12:u8,manager_0e:i8,skill43:i8,context71:p.Working_71_Input,skill1d:i8,skill1c:i8,skill1f:i8,skill20:i8,skill22:i8,skill28:i8,skill29:i8,skill2e:i8,skill36:i8,d5_context:p.Working_D5_Input,skill3f:i8,skill40:i8,skill42:i8,f5_context:p.Working_F5_Context,post_context:p.Working_After_F5_Input,state:^rng.State,table:[]i32,staff57:i8,staff5d:i8,other0d:i16,record40:u8,precision:p.Precision)->(r:Refresh_Through_Trait_Draws_Result,ok:bool) {
 r.previous,ok=refresh_through_link_flags(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41,player_0d,player_12,manager_0e,skill43,context71,skill1d,skill1c,skill1f,skill20,skill22,skill28,skill29,skill2e,skill36,d5_context,skill3f,skill40,skill42,f5_context,post_context,state,table,staff57,precision)
 if !ok {return {},false}
 values:=r.previous.previous.after.values
 values[(0xf5-0x71)/4]=r.previous.field_f5
 input:=p.Working_Trait_Input{active=r.previous.previous.after.continues && post_context.has_link,flags=post_context.link_flags,staff5a=post_context.staff_5a,staff5b=post_context.staff_5b,staff5d=staff5d,has_other=post_context.has_other,other0d=other0d}
 r.traits,ok=p.working_trait_draws(values,input,state,table,precision)
 if !ok {return {},false}
 // 006EE72E..006EE744: original match/record pointers must be non-null.
 r.continues=r.previous.previous.after.continues && record40!=0
 return
}
