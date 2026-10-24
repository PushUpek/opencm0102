package geometry
import rec "../records"
import r "../random"


Decision_Execution_Post_Direction_Result :: struct {
 previous:Decision_Execution_Registered_Loop_Result,
 post:Action_Post_Route_Result,helpers:Action_Post_Direction_Result,
 called,source198_stored:bool,source_index:u8,
 random:r.State,
}
decision_execution_post_direction :: proc(input:Decision_Execution_Prefix_Input,phase:i8,world:Action_Target_Select_Context,recovery:Decision_Execution_Risk_Context,counter:i16,match_flag:u8,post_context:Decision_Post_Context,helpers_context:Action_Post_Direction_Context,table:[]i32,registry:^^rec.Event_Registry,allocator:=context.allocator)->(out:Decision_Execution_Post_Direction_Result,ok:bool){
 out.previous,ok=decision_execution_registered_loop(input,phase,world,recovery,counter,match_flag,table,registry,allocator)
 if !ok{return {},false}
 out.source_index=input.previous.previous.previous.previous.previous.choice.subject
 out.random=out.previous.random
 risk:=&out.previous.previous.previous
 selected:=&risk.previous;execution:=&selected.previous.previous
 if !execution.action_called{return out,true}
 if !execution.action.continuation{out.source198_stored=true;return out,true}
 choice:=input.previous.previous.previous.previous.previous.choice
 source,source_ok:=decision_execution_registered_loop_player(&out.previous,int(choice.subject));if !source_ok{return {},false}
 i:=Action_Post_Route_Input{tokens={risk.arguments[0],risk.arguments[2]},winner_score=selected.target.selection.winner.score,command=i8(selected.target.selection.winner.command),bp=selected.previous.action.ebp,counters=execution.counters,flag1c=execution.action.local_frame[0x1c],flag2c=selected.target.selection.flag,argument=execution.action.bl,match_side=post_context.match_side,phase=phase,commentary_context=post_context.commentary_context,staff5d=input.record5d[choice.subject],random=out.random,precision=choice.precision}
 i.players[0]=source
 if risk.second_index>=0{i.players[1],ok=decision_execution_registered_loop_player(&out.previous,int(risk.second_index));if !ok{return {},false}}
 helper_context:=helpers_context;helper_context.target_increment=selected.target.selection.output2
 helper_context.full.staff5c=input.previous.record5c;helper_context.full.staff5d=input.record5d[choice.subject]
 helper_context.frame28=execution.action.local_frame[0x28]
 helper_context.roster_base=input.previous.previous.previous.previous.previous.roster_base
 for j in 0..<40 {helper_context.roster[j],ok=decision_execution_registered_loop_player(&out.previous,j);if !ok{return {},false}}
 out.helpers,ok=action_post_direction(i,helper_context,table);if !ok{return {},false};out.post=out.helpers.route
 out.called=true;out.source198_stored=out.post.returned;out.random=out.post.random
 return out,true
}
decision_execution_post_direction_player :: proc(out:^Decision_Execution_Post_Direction_Result,index:int)->(player:[446]u8,ok:bool){
 if out==nil||index<0||index>=40{return {},false}
 risk:=&out.previous.previous.previous
 source_index:=int(out.source_index)
 if out.called&&index==source_index{player=out.post.players[0]}else if out.called&&index==int(risk.second_index){player=out.post.players[1]}else{player,ok=decision_execution_registered_loop_player(&out.previous,index);if !ok{return {},false}}
 if out.source198_stored&&index==source_index{event_put16(player[:],0x198,16)}
 return player,true
}
