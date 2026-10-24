package geometry
Decision_Execution_Severity_Result :: struct {
 previous:Decision_Execution_Select_Result,severity:Action_Severity_Result,
 called:bool,arguments:[5]u32,match_token:u32,
}
// Continuous initialized kind16 selection -> real caller argument construction
// ->006CFE10 severity prefix. Stops before either recovery lookup/player access.
decision_execution_severity :: proc(input:Decision_Execution_Prefix_Input,phase:i8,world:Action_Target_Select_Context,table:[]i32)->(out:Decision_Execution_Severity_Result,ok:bool){
 out.previous,ok=decision_execution_select(input,phase,world,table);if !ok{return out,false}
 execution:=&out.previous.previous.previous
 if !execution.action_called||!execution.action.continuation{return out,true}
 choice:=input.previous.previous.previous.previous.previous.choice
 source:=out.previous.target.selection.players[choice.subject]
 token:=input.previous.previous.previous.previous.previous.roster_base+u32(choice.subject)*446
 winner:=out.previous.target.selection.winner
 out.arguments={token,16,winner.player,(winner.player&0xffff0000)|u32(u16(i16(i8(winner.command)))),0}
 out.match_token=choice_u32(source,0x19e)
 random:=out.previous.previous.action.random
 if out.previous.selection_called {random=out.previous.target.selection.random}
 out.severity,ok=action_severity_prefix(random,table,choice.precision);out.called=ok;return out,ok
}
