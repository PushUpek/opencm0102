package geometry
Decision_Execution_Target_None_Result :: struct {previous:Decision_Execution_Random_Result,target:Action_Target_None_Result}
// Original dispatcher and action through0070ED8E, restricted to an empty
// target bucket at match coordinates0,0. No candidate score is substituted.
decision_execution_target_none :: proc(input:Decision_Execution_Prefix_Input,match8ea9:i8,table:[]i32)->(out:Decision_Execution_Target_None_Result,ok:bool){
 out.previous,ok=decision_execution_random(input,match8ea9,table);if !ok {return out,false}
 if !out.previous.previous.action_called {return out,true}
 execution:=out.previous.previous
 caches:=execution.previous.previous.previous.previous.action.cached
 choice:=input.previous.previous.previous.previous.previous.choice
 config:Action_Target_None_Config
 for cache,j in caches {if cache==u32(choice.subject)+1 {config.blocked_cache=u8(j+1);break}}
 out.target,ok=action_target_none_continue(out.previous.action,config,match8ea9)
 return out,ok
}
