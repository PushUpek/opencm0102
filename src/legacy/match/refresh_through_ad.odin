package legacy_match
import p "../../sim/penalty"
// Compact snapshots avoid exponential recursive LLVM alignment work.
// Internal value records only; no game-memory layout or external ABI.
Refresh_Through_AD_Result :: struct #packed {previous:Refresh_Through_A1_Result,field_ad:f32}
refresh_through_ad :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41:i8,
 player_0d:i16,player_12:u8,manager_0e:i8,skill43:i8,context71:p.Working_71_Input,skill1d:i8,skill1c:i8,skill1f:i8,skill20:i8,skill22:i8,skill28:i8,skill29:i8,skill2e:i8,precision:p.Precision)->(r:Refresh_Through_AD_Result,ok:bool) {
 r.previous,ok=refresh_through_a1(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41,player_0d,player_12,manager_0e,skill43,context71,skill1d,skill1c,skill1f,skill20,skill22,skill28,skill29,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.prefix
 r.field_ad,ok=p.working_ad_attribute(skill2e,prefix.locals[4],precision)
 return
}
