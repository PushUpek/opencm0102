package geometry
import r "../random"

Decision_Execution_Normal_Select_Result :: struct {
 previous:Decision_Execution_Low_Event_Result,
 random:r.State,
 factors:[2]u32,
 severity:[2]i8,
 visited:[2]bool,
 corrections:[2]Action_Loop_Correction_Result,
 selections:[2]Action_Loop_Selection_Result,
 selected:Action_Loop_Selected_Event,
 selected_side:u8,
 event_pending,full_return:bool,
}

// Follow the real caller's flag-zero normal loop until the first event CALL.
// No selected event is applied. If neither side selects an event, the original
// loop returns normally. The earlier low-field path retains its own return.
decision_execution_normal_select :: proc(input:Decision_Execution_Prefix_Input,phase:i8,world:Action_Target_Select_Context,recovery:Decision_Execution_Risk_Context,counter:i16,match_flag:u8,table:[]i32)->(out:Decision_Execution_Normal_Select_Result,ok:bool){
 out.previous,ok=decision_execution_low_event(input,phase,world,recovery,counter,match_flag,table)
 if !ok{return {},false}
 out.random=out.previous.random
 if out.previous.continuation!=0x6d0107{return out,true}
 risk:=&out.previous.previous
 if risk.arguments[4]&255!=0{return {},false}
 out.factors=risk.risk.factor_bits;out.severity=risk.risk.severity
 tokens:=[2]u32{risk.arguments[0],risk.arguments[2]}
 commands:=[2]i16{i16(u16(risk.arguments[1])),i16(u16(risk.arguments[3]))}
 players:[2][446]u8
 players[0]=risk.previous.target.selection.players[risk.first_index]
 if risk.second_index>=0{players[1]=risk.previous.target.selection.players[risk.second_index]}
 choice:=input.previous.previous.previous.previous.previous.choice
 designated:u32
 if input.current_source_token!=0{designated=input.previous.previous.previous.previous.previous.roster_base+(input.current_source_token-1)*446}
 for side in 0..<2 {
  if tokens[side]==0{continue}
  out.visited[side]=true
  correction,valid:=action_loop_correction({players=players,tokens=tokens,designated=designated,side=u8(side),commands=commands,factors=out.factors,severity=out.severity,precision=choice.precision})
  if !valid{return {},false}
  out.corrections[side]=correction;out.factors=correction.factors;out.severity=correction.severity
  selection,selected_ok:=action_loop_selection({side=u8(side),tokens=tokens,commands=commands,kind=risk.risk.injury_kind,severity=out.severity,factor=out.factors[side],match_mode=u8(phase),random=out.random,precision=choice.precision},table)
  if !selected_ok{return {},false}
  out.selections[side]=selection;out.random=selection.random
  if selection.count!=0{out.event_pending=true;out.selected=selection.events[0];out.selected_side=u8(side);return out,true}
 }
 out.full_return=true
 return out,true
}
