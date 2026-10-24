package geometry
import r "../random"
Decision_Execution_Variant_Result :: struct {previous:Decision_Execution_Admission_Result,index:i32,commands:[3]u8,random:r.State,draws:r.Draw_Trace}
// Continuous dispatcher through first kind16 candidate's variant commands.
decision_execution_variant :: proc(input:Decision_Execution_Prefix_Input,phase:i8,config:Decision_Execution_Factor_Context,source_role:u16,table:[]i32)->(out:Decision_Execution_Variant_Result,ok:bool){
 out.previous,ok=decision_execution_admission(input,phase,config,source_role,table);if !ok {return out,false}
 out.random=out.previous.gate.random;if !out.previous.previous.factor_called||!out.previous.gate.accepted {return out,true}
 out.index,ok=r.bounded_traced(&out.random,table,4,input.previous.previous.previous.previous.previous.choice.precision,&out.draws,0x6c8dec);if !ok||out.index<0||out.index>3 {return out,false}
 codes:=[4]u8{42,45,43,46};out.commands={codes[out.index],44,33};return out,true
}
