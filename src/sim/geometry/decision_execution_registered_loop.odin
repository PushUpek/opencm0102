package geometry
import r "../random"
import rec "../records"

Decision_Execution_Registered_Loop_Result :: struct {
 previous:Decision_Execution_Low_Event_Result,
 loop:Action_Loop_Events_Result,
 random:r.State,
 counter:i16,
 match_flag:u8,
 loop_called:bool,
}

// Actual kind16 caller, complete normal flag-zero loop with owned registration.
// Earlier low-field calls use the same continuous prefix/risk/PRNG result.
decision_execution_registered_loop :: proc(input:Decision_Execution_Prefix_Input,phase:i8,world:Action_Target_Select_Context,recovery:Decision_Execution_Risk_Context,counter:i16,match_flag:u8,table:[]i32,registry:^^rec.Event_Registry,allocator:=context.allocator)->(out:Decision_Execution_Registered_Loop_Result,ok:bool){
 out.previous,ok=decision_execution_low_event(input,phase,world,recovery,counter,match_flag,table)
 if !ok{return {},false}
 out.random=out.previous.random;out.counter=out.previous.counter;out.match_flag=out.previous.match_flag
 if out.previous.continuation!=0x6d0107{return out,true}
 risk:=&out.previous.previous
 if risk.arguments[4]&255!=0||registry==nil{return {},false}
 choice:=input.previous.previous.previous.previous.previous.choice
 loop_input:=Action_Loop_Events_Input{tokens={risk.arguments[0],risk.arguments[2]},commands={i16(u16(risk.arguments[1])),i16(u16(risk.arguments[3]))},match_mode=u8(phase),counter=out.counter,match_flag=out.match_flag,random=out.random,precision=choice.precision,factors=risk.risk.factor_bits,kind=risk.risk.injury_kind,severity=risk.risk.severity}
 if input.current_source_token!=0{loop_input.designated=input.previous.previous.previous.previous.previous.roster_base+(input.current_source_token-1)*446}
 loop_input.players[0]=risk.previous.target.selection.players[risk.first_index]
 loop_input.record_ids[0]=recovery.recovery[risk.first_index].id;loop_input.info2d[0]=recovery.info2d[risk.first_index]
 if risk.second_index>=0 {
  loop_input.players[1]=risk.previous.target.selection.players[risk.second_index]
  loop_input.record_ids[1]=recovery.recovery[risk.second_index].id;loop_input.info2d[1]=recovery.info2d[risk.second_index]
 }
 out.loop,ok=action_loop_events(loop_input,table,registry,allocator)
 if !ok{return {},false}
 out.loop_called=true;out.random=out.loop.random;out.counter=out.loop.counter;out.match_flag=out.loop.match_flag
 return out,true
}

decision_execution_registered_loop_player :: proc(out:^Decision_Execution_Registered_Loop_Result,index:int)->(player:[446]u8,ok:bool){
 if out==nil||index<0||index>=40{return {},false}
 if out.loop_called {
  risk:=&out.previous.previous
  if index==int(risk.first_index){return out.loop.players[0],true}
  if index==int(risk.second_index){return out.loop.players[1],true}
 }
 return decision_execution_low_event_player(&out.previous,index)
}
