package geometry

Decision_Branch_Step_Result :: struct {
 previous:Decision_Execution_Prefix_Result,
 normal_called:bool,
 normal:Decision_Normal_Result,
}
// Continue both decision edges: early edge reaches the bounded action prefix;
// the normal edge reaches 00711B1A. Higher EBX knowledge is unchanged on the
// normal edge; that continuation neither reads nor changes EBX.
decision_branch_step :: proc(input:Decision_Execution_Prefix_Input,table:[]i32)->(out:Decision_Branch_Step_Result,ok:bool) {
 out.previous,ok=decision_execution_prefix(input,table);if !ok {return {},false}
 if out.previous.action_called {return out,true}
 config:=input.previous.previous.previous.previous.previous.choice
 out.normal_called=true
 out.normal,ok=decision_normal_continuation({source=out.previous.players[config.subject],frame=out.previous.previous.late.frame,tactics=config.tactics,precision=config.precision})
 if !ok {return {},false};return out,true
}
