package geometry
import n "../numeric"
import r "../random"
import rec "../records"

Action_Loop_Events_Input :: struct {
 players:[2][446]u8,
 tokens:[2]u32,
 record_ids:[2]i32,
 info2d:[2]i8,
 commands:[2]i16,
 factors:[2]u32,
 kind,severity:[2]i8,
 designated:u32,
 match_mode:u8,
 counter:i16,
 match_flag:u8,
 random:r.State,
 precision:n.Precision,
}
Action_Loop_Event_Step :: struct {
 side:u8,
 selected:Action_Loop_Selected_Event,
 event:Action_Event_Result,
}
Action_Loop_Events_Result :: struct {
 players:[2][446]u8,
 factors:[2]u32,
 severity:[2]i8,
 random:r.State,
 counter:i16,
 match_flag:u8,
 visited:[2]bool,
 corrections:[2]Action_Loop_Correction_Result,
 selections:[2]Action_Loop_Selection_Result,
 events:[2]Action_Loop_Event_Step,
 count:u32,
 early_return:bool,
}

// Complete post-risk loop 006D01FC -> original parent return. The risk locals
// are inputs; this API does not assert equivalence of the preceding caller.
action_loop_events :: proc(input:Action_Loop_Events_Input,table:[]i32,registry:^^rec.Event_Registry,allocator:=context.allocator)->(out:Action_Loop_Events_Result,ok:bool){
 if registry==nil||!r.valid(input.random,table,input.precision) {return {},false}
 if input.tokens[0]!=0&&input.tokens[0]==input.tokens[1] {
  if input.players[0]!=input.players[1]||input.record_ids[0]!=input.record_ids[1]||input.info2d[0]!=input.info2d[1] {return {},false}
 }
 out.players=input.players;out.factors=input.factors;out.severity=input.severity
 out.random=input.random;out.counter=input.counter;out.match_flag=input.match_flag
 for side in 0..<2 {
  if input.tokens[side]==0 {continue}
  other:=1-side;out.visited[side]=true
  correction,valid:=action_loop_correction({players=out.players,tokens=input.tokens,designated=input.designated,side=u8(side),commands=input.commands,factors=out.factors,severity=out.severity,precision=input.precision});if !valid {return {},false}
  out.corrections[side]=correction;out.factors=correction.factors;out.severity=correction.severity
  selection,selection_ok:=action_loop_selection({side=u8(side),tokens=input.tokens,commands=input.commands,kind=input.kind,severity=out.severity,factor=out.factors[side],match_mode=input.match_mode,random=out.random,precision=input.precision},table)
  if !selection_ok {return {},false};out.selections[side]=selection;out.random=selection.random
  for j in 0..<int(selection.count) {
   if out.count>=2 {return {},false};selected:=selection.events[j]
   event_input:=Action_Event_Input{player=out.players[side],source_token=selected.source,other_token=selected.other,info2d=input.info2d[side],counter=out.counter,match_flag=out.match_flag,code=u32(u8(selected.code)),severity=u32(u8(selected.severity)),precision=input.precision,random=out.random}
   if selected.other!=0 {event_input.other31=choice_i16(out.players[other],0x31)}
   event,event_ok:=action_event_registered(event_input,table,registry,input.record_ids[side],allocator);if !event_ok {return {},false}
   out.events[out.count]={u8(side),selected,event};out.count+=1
   out.players[side]=event.player
   if input.tokens[0]==input.tokens[1] {out.players[other]=event.player}else if selected.other!=0 {event_put16(out.players[other][:],0x31,u16(event.other31))}
   out.random=event.random;out.counter=event.counter;out.match_flag=event.match_flag
  }
  if selection.early_return {out.early_return=true;return out,true}
 }
 return out,true
}
