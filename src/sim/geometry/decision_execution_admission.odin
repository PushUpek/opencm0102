package geometry
import r "../random"
Decision_Execution_Admission_Result :: struct {previous:Decision_Execution_Factor_Result,gate:Action_Target_Gate_Result,base:i32}
// Continuous dispatcher through kind16 admission of first eligible candidate.
// Caller supplies source role word selected after player updates. No winner.
decision_execution_admission :: proc(input:Decision_Execution_Prefix_Input,phase:i8,config:Decision_Execution_Factor_Context,source_role:u16,table:[]i32)->(out:Decision_Execution_Admission_Result,ok:bool){
 out.previous,ok=decision_execution_factor(input,phase,config,table);if !ok||!out.previous.factor_called {return out,ok}
 execution:=out.previous.previous.previous;subject:=input.previous.previous.previous.previous.previous.choice.subject
 source:=execution.players[subject];candidate:=execution.players[config.candidate_index];role:=source_role;if i8(source[0x19])<0||i8(source[0x19])>10 {role=0}
 out.base=10;if role==1 {out.base=3}else if candidate[0x199]&1!=0 {out.base=5}
 factor:=out.previous.factor
 out.gate,ok=action_target_gate({factor=factor.factor,distance=factor.distance,base=out.base,attribute10a=i8(candidate[0x10a]),attribute10d=i8(candidate[0x10d]),random=factor.random,precision=input.previous.previous.previous.previous.previous.choice.precision},table)
 return out,ok
}
