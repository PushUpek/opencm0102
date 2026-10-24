package geometry
import rec "../records"
import r "../random"

Decision_Execution_Commentary_Result :: struct {
 previous:^Decision_Execution_Post_Direction_Result,commentary:Commentary_Run_Result,
 called:bool,after_call:u32,random:r.State,
}
// Continue the same original caller into its actual prepared commentary call.
// Caller frees previous and all dynamic commentary outputs. Registry allocator
// owns event nodes only; the result uses context.allocator.
// after_call is an explicit boundary; later caller effects are not invented.
decision_execution_commentary :: proc(input:Decision_Execution_Prefix_Input,phase:i8,world:Action_Target_Select_Context,recovery:Decision_Execution_Risk_Context,counter:i16,match_flag:u8,post_context:Decision_Post_Context,helpers_context:Action_Post_Direction_Context,comment_context:Commentary_Run_Input,table:[]i32,registry:^^rec.Event_Registry,allocator:=context.allocator)->(out:Decision_Execution_Commentary_Result,ok:bool){
 out.previous=new(Decision_Execution_Post_Direction_Result);if out.previous==nil{return {},false}
 owner:=out.previous;defer {if !ok{free(owner)}}
 out.previous^,ok=decision_execution_post_direction(input,phase,world,recovery,counter,match_flag,post_context,helpers_context,table,registry,allocator);if !ok{return {},false}
 out.random=out.previous.random;p:=&out.previous.post
 switch p.boundary{case 0x70eee4,0x70fa6f,0x70fbcc,0x7100ce,0x71024e:case:return out,true}
 if p.argc!=7{return {},false}
 c:=comment_context;c.message={code=i16(p.args[0]),player=u8(p.args[2]),side=u8(p.args[3]),other=u8(p.args[4]),other_side=u8(p.args[5]),extra=p.args[6]};c.queue.random=out.random;c.queue.precision=input.previous.previous.previous.previous.previous.choice.precision
 out.commentary,ok=commentary_run(c,table);if !ok{return {},false}
 out.called=true;out.random=out.commentary.random;out.after_call=out.commentary.boundary;if out.after_call==0{out.after_call=p.boundary+5}
 return out,true
}
decision_execution_commentary_player :: proc(out:^Decision_Execution_Commentary_Result,index:int)->(player:[446]u8,ok:bool){if out==nil{return {},false};return decision_execution_post_direction_player(out.previous,index)}
