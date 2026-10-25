package geometry
import r "../random"
Decision_Execution_Follow_Result :: struct {follow:^Action_Post_Follow_Result,called:bool}
// Experimental dispatcher adapter; not yet exercised by a native dispatcher
// case reaching these boundaries. Only the separate controlled suffix is validated.
// Continue only the three reached helper boundaries. The preceding registry and
// selection are not replayed: their computed player state constructs the input.
decision_execution_follow :: proc(previous:^Decision_Execution_Commentary_Result,input:Decision_Execution_Prefix_Input,raw_match:[65536]u8,phase:i8,post_context:Decision_Post_Context,helpers_context:Action_Post_Direction_Context,comment_context:Commentary_Run_Input,table:[]i32)->(out:Decision_Execution_Follow_Result,ok:bool){
 if previous==nil||previous.previous==nil{return {},false};stage:=previous.previous
 switch stage.post.boundary{case 0x70fbd3,0x70ef39,0x70ef71:case:return out,true}
 risk:=&stage.previous.previous.previous;selected:=&risk.previous;execution:=&selected.previous.previous;choice:=input.previous.previous.previous.previous.previous.choice
 i:=Action_Post_Route_Input{tokens={risk.arguments[0],risk.arguments[2]},winner_score=selected.target.selection.winner.score,command=i8(selected.target.selection.winner.command),bp=selected.previous.action.ebp,counters=execution.counters,flag1c=execution.action.local_frame[0x1c],flag2c=selected.target.selection.flag,argument=execution.action.bl,match_side=post_context.match_side,phase=phase,commentary_context=post_context.commentary_context,staff5d=input.record5d[choice.subject],random=stage.previous.random,precision=choice.precision}
 c:=helpers_context;c.target_increment=selected.target.selection.output2;c.full.staff5c=input.previous.record5c;c.full.staff5d=input.record5d[choice.subject];c.frame28=execution.action.local_frame[0x28];c.roster_base=input.previous.previous.previous.previous.previous.roster_base
 m:=raw_match
 for j in 0..<40{player,valid:=decision_execution_registered_loop_player(&stage.previous,j);if !valid{return {},false};c.roster[j]=player;copy(m[0x4796+j*446:0x4796+(j+1)*446],player[:])}
 // Preserve writes computed by the selection and registry stages.
 event_put16(m[:],0xf639,u16(stage.previous.counter));m[0x8eb5]=stage.previous.match_flag
 step:=execution.previous.previous.previous.previous.previous.step;if step.followup.choice_called{m[0x8eb2]=0}
 action:=execution.previous.previous.previous.previous.action
 for side in 0..<2{event_put32(m[:],0xf59e+side*4,action.cached[side]==0?0:c.roster_base+(action.cached[side]-1)*446)}
 i.players[0]=c.roster[choice.subject];if risk.second_index>=0{i.players[1]=c.roster[risk.second_index]}
 out.follow=new(Action_Post_Follow_Result);owner:=out.follow;defer {if !ok{free(owner)}}
 out.follow^,ok=action_post_follow_helpers(i,c,m,c.roster_base-0x4796,table);if !ok{return {},false};out.called=true
 p:=&out.follow.previous.route
 stage.helpers=out.follow.previous;stage.post=p^;stage.post.boundary=out.follow.boundary;stage.random=out.follow.random;stage.source198_stored=p.returned;previous.random=out.follow.random
 stage.post.counters={out.follow.match[0x8d46],out.follow.match[0x8d47]};stage.post.match_side=out.follow.match[0x8eab]
 if out.follow.apply_called{stage.post.field14_cleared=false;stage.helpers.outgoing_argc=0}
 if out.follow.carrier_called{stage.helpers.outgoing_argc=0}
 for side in 0..<2{if i.tokens[side]!=0{index,valid:=carrier_index(i.tokens[side],c.roster_base-0x4796);if !valid{return {},false};copy(stage.post.players[side][:],out.follow.match[0x4796+index*446:0x4796+(index+1)*446])}}
 if stage.source198_stored{index:=int(stage.source_index);event_put16(out.follow.match[0x4796+index*446:0x4796+(index+1)*446],0x198,16)}
 switch out.follow.boundary{
 case 0x70eee4,0x70fa6f,0x70fbcc,0x7100ce,0x71024e:
  ci:=comment_context;ci.message={code=i16(p.args[0]),player=u8(p.args[2]),side=u8(p.args[3]),other=u8(p.args[4]),other_side=u8(p.args[5]),extra=p.args[6]};ci.queue.random=out.follow.random;ci.queue.precision=choice.precision
  previous.commentary,ok=commentary_run(ci,table);if !ok{return {},false};previous.called=true;previous.after_call=out.follow.boundary+5;previous.random=previous.commentary.random
 }
 return out,true
}
decision_execution_follow_player :: proc(previous:^Decision_Execution_Commentary_Result,follow:^Decision_Execution_Follow_Result,index:int)->(player:[446]u8,ok:bool){
 if index<0||index>=40{return {},false};if follow!=nil&&follow.called{copy(player[:],follow.follow.match[0x4796+index*446:0x4796+(index+1)*446]);return player,true};return decision_execution_commentary_player(previous,index)
}
