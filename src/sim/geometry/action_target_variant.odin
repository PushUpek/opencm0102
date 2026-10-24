package geometry
import r "../random"
Action_Target_Variant_Result :: struct {previous:Action_Target_Admission_Result,index:i32,commands:[3]u8,random:r.State,draws:r.Draw_Trace}
// Kind16 through original006C8CCC, after variant RNG(4). Commands are raw
// bytes, not guessed semantic names. Common corrections/winner remain open.
action_target_variant :: proc(i:Action_Target_Factor_Input,source_role:u16,table:[]i32)->(out:Action_Target_Variant_Result,ok:bool){
 out.previous,ok=action_target_admission(i,source_role,table);if !ok {return out,false};out.random=out.previous.gate.random
 if !out.previous.gate.accepted {return out,true}
 out.index,ok=r.bounded_traced(&out.random,table,4,i.precision,&out.draws,0x6c8dec);if !ok||out.index<0||out.index>3 {return out,false}
 codes:=[4]u8{42,45,43,46};out.commands={codes[out.index],44,33}
 return out,true
}
