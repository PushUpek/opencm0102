package geometry
import r "../random"

Decision_Execution_Low_Event_Result :: struct {
 previous:Decision_Execution_Risk_Result,
 random:r.State,
 counter:i16,
 match_flag:u8,
 event_called,full_return:bool,
 continuation:u32,
 event:Action_Event_Result,
}

// Continuous initialized kind16 choice -> pair risk -> strict source+4D<4000
// event(code=-1,severity=0,other=null). Normal path stops before006D0107.
decision_execution_low_event :: proc(input:Decision_Execution_Prefix_Input,phase:i8,world:Action_Target_Select_Context,recovery:Decision_Execution_Risk_Context,counter:i16,match_flag:u8,table:[]i32)->(out:Decision_Execution_Low_Event_Result,ok:bool){
 out.previous,ok=decision_execution_risk(input,phase,world,recovery,table)
 if !ok{return {},false}
 out.counter=counter;out.match_flag=match_flag
 selected:=&out.previous.previous
 execution:=&selected.previous.previous
 out.random=execution.previous.late.random
 if execution.action_called {out.random=selected.previous.action.random}
 if selected.selection_called {out.random=selected.target.selection.random}
 if !out.previous.called {return out,true}
 out.random=out.previous.risk.random
 source:=int(out.previous.first_index)
 player:=selected.target.selection.players[source];field:=choice_u32(player,0x4d)
 if field>>31==0 && field>=0x457a0000 {out.continuation=0x6d0107;return out,true}
 choice:=input.previous.previous.previous.previous.previous.choice
 event_input:=Action_Event_Input{player=player,source_token=out.previous.arguments[0],info2d=recovery.info2d[source],counter=counter,match_flag=match_flag,code=0xffffffff,severity=0,precision=choice.precision,random=out.random}
 out.event,ok=action_event(event_input,table)
 if !ok{return {},false}
 out.event_called=true;out.full_return=true
 out.random=out.event.random;out.counter=out.event.counter;out.match_flag=out.event.match_flag
 return out,true
}

// Read the final player view without duplicating the full roster in each result.
decision_execution_low_event_player :: proc(out:^Decision_Execution_Low_Event_Result,index:int)->(player:[446]u8,ok:bool){
 if out==nil||index<0||index>=40{return {},false}
 if out.event_called&&index==int(out.previous.first_index){return out.event.player,true}
 return out.previous.previous.target.selection.players[index],true
}
