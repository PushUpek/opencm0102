package geometry
Decision_Execution_Select_Result :: struct {previous:Decision_Execution_Random_Result,target:Action_Target_Select_Result,selection_called:bool}
// Dispatcher -> initialized present-source normal kind16 selector. Raw grid,
// roles and staff metadata are inputs; selected cell and scores are computed.
decision_execution_select :: proc(input:Decision_Execution_Prefix_Input,phase:i8,world:Action_Target_Select_Context,table:[]i32)->(out:Decision_Execution_Select_Result,ok:bool){
 out.previous,ok=decision_execution_random(input,phase,table);if !ok{return out,false}
 execution:=&out.previous.previous
 out.target.selection.players=execution.players
 if !execution.action_called||!execution.action.continuation{return out,true}
 choice:=input.previous.previous.previous.previous.previous.choice
 c:=world;c.cell.players=execution.players;c.cell.random=out.previous.action.random;c.cell.source_index=choice.subject;c.cell.roster_base=input.previous.previous.previous.previous.previous.roster_base;c.cell.precision=choice.precision;c.cell.phase=phase
 caches:=execution.previous.previous.previous.previous.action.cached
 for j in 0..<2 {if caches[j]!=0{c.caches[j]=c.cell.roster_base+(caches[j]-1)*446}else{c.caches[j]=0}}
 out.target,ok=action_target_select(c,table);out.selection_called=ok&&!out.target.initialization.early_return;return out,ok
}
