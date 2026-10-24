package geometry
Decision_Execution_Cell_Result :: struct {previous:Decision_Execution_Random_Result,selection:Action_Target_Cell_Result,selection_called:bool}
// Dispatcher/action preparation then complete kind16 body in a single selected
// cell. Caller provides raw cell/world metadata, not candidate scores.
decision_execution_cell :: proc(input:Decision_Execution_Prefix_Input,phase:i8,cell:Action_Target_Cell_Context,table:[]i32)->(out:Decision_Execution_Cell_Result,ok:bool){
 out.previous,ok=decision_execution_random(input,phase,table);if !ok{return out,false}
 execution:=&out.previous.previous
 out.selection.players=execution.players
 if !execution.action_called||!execution.action.continuation{return out,true}
 caches:=execution.previous.previous.previous.previous.action.cached
 choice:=input.previous.previous.previous.previous.previous.choice
 if phase== -1 {for cache in caches {if cache==u32(choice.subject)+1{return out,true}}}
 c:=cell;c.players=execution.players;c.random=out.previous.action.random;c.source_index=choice.subject;c.roster_base=input.previous.previous.previous.previous.previous.roster_base;c.precision=choice.precision;c.phase=phase
 out.selection,ok=action_target_select_cell(c,table);out.selection_called=ok;return out,ok
}
