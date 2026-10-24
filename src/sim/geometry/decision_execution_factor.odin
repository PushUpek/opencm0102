package geometry
Decision_Execution_Factor_Context :: struct {candidate_index:u8,flags,team_flags:u32,tactic:u16,match_byte:u8}
Decision_Execution_Factor_Result :: struct {previous:Decision_Execution_Random_Result,factor:Action_Target_Factor_Result,factor_called:bool}
// Dispatcher -> action -> first eligible target's factor at006C8B3C. Single
// candidate at pitch0,0; does not return a winner or execute006CFE10.
decision_execution_factor :: proc(input:Decision_Execution_Prefix_Input,phase:i8,config:Decision_Execution_Factor_Context,table:[]i32)->(out:Decision_Execution_Factor_Result,ok:bool){
 out.previous,ok=decision_execution_random(input,phase,table);if !ok {return out,false}
 execution:=out.previous.previous
 if !execution.action_called||!execution.action.continuation {return out,true}
 caches:=execution.previous.previous.previous.previous.action.cached
 choice:=input.previous.previous.previous.previous.previous.choice
 if phase== -1 {for cache in caches {if cache==u32(choice.subject)+1 {return out,true}}}
 if config.candidate_index>=40 {return out,false}
 source:=execution.players[choice.subject];candidate:=execution.players[config.candidate_index]
 out.factor,ok=action_target_factor({source=source,candidate=candidate,source_token=input.previous.previous.previous.previous.previous.roster_base+u32(choice.subject)*446,x=0,y=0,phase=phase,flags=config.flags,team_flags=config.team_flags,tactic=config.tactic,match_byte=config.match_byte,random=out.previous.action.random,precision=choice.precision},table)
 out.factor_called=ok
 return out,ok
}
