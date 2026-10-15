package legacy_match
import p "../../sim/penalty"
// Compact snapshots avoid exponential recursive LLVM alignment work.
// Internal value records only; no game-memory layout or external ABI.
Refresh_Through_F1_Result :: struct #packed {previous:Refresh_Through_E9_Result,field_f1:f32}
refresh_through_f1 :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41:i8,
 player_0d:i16,player_12:u8,manager_0e:i8,skill43:i8,precision:p.Precision)->(r:Refresh_Through_F1_Result,ok:bool) {
 r.previous,ok=refresh_through_e9(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41,player_0d,player_12,manager_0e,precision)
 if !ok {return {},false}
 prefix:=r.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.prefix
 first,second,_,valid:=position_masks(positions,working.player);if !valid {return {},false}
 forward,predicate_ok:=forward_tactic_predicate(positions,working.player.side);if !predicate_ok {return {},false}
 r.field_f1,ok=p.working_f1_attribute(prefix.common,x.current.player_05,skill43,skill_3a,x.current.staff_age,prefix.locals[4],first,second,forward,r.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.previous.masked.previous.high,precision)
 return
}
