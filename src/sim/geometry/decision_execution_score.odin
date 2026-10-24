package geometry
import r "../random"
Decision_Execution_Score_Result :: struct {previous:Decision_Execution_Flags_Result,score:Action_Target_Score_Result,called:bool}
// Continuous first accepted candidate through006C9613, before action kind
// classification, final score and winner selection. Relation is raw external input.
decision_execution_score :: proc(input:Decision_Execution_Prefix_Input,phase:i8,config:Decision_Execution_Factor_Context,source_role:u16,world:Action_Target_Common_Context,extra:Decision_Execution_Flags_Context,relation:i16,table:[]i32)->(out:Decision_Execution_Score_Result,ok:bool){
 out.previous,ok=decision_execution_flags(input,phase,config,source_role,world,extra,table);if !ok||!out.previous.called {return out,ok}
 execution:=&out.previous.previous.previous.previous.previous.previous.previous
 subject:=input.previous.previous.previous.previous.previous.choice.subject
 precision:=input.previous.previous.previous.previous.previous.choice.precision
 candidate:=execution.players[config.candidate_index];source:=execution.players[subject]
 source_token:=input.previous.previous.previous.previous.previous.roster_base+u32(subject)*446
 out.score,ok=action_target_score({candidate=candidate,source=source,source_present=true,source_matches=choice_u32(candidate,0x1a6)==source_token,flag=out.previous.flags.flag,command=i8(out.previous.previous.previous.commands[1]),relation=relation,random=out.previous.flags.random,precision=precision},table)
 out.called=ok;return out,ok
}
