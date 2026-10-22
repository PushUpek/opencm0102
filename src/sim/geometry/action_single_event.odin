package geometry
import rec "../records"

Action_Single_Event_Result :: struct {
 base:Action_Low_Event_Result,
 selection:Action_Single_Selection,
}

// Continuous 006CFE10 -> both-player risk -> flagged first-player selection ->
// actual positive registration/event effects -> parent return. First field>=4000,
// first player present, flag low byte nonzero. Inherited pair refresh/alias domain.
action_single_event :: proc(input:Action_Low_Event_Input,flag:u8,table:[]i32,registry:^^rec.Event_Registry,allocator:=context.allocator)->(out:Action_Single_Event_Result,ok:bool){
 field:=input.risk.first.field4d
 if flag==0||registry==nil||field>>31!=0||field<0x457a0000 {return {},false}
 base,base_ok:=action_low_event(input,table);if !base_ok||base.full_return||base.continuation!=0x6d0107 {return {},false}
 selected,selection_ok:=action_single_selection(base.risk.factor_bits[0],base.risk.injury_kind[0],base.risk.severity[0],base.random,table,input.risk.first.precision)
 if !selection_ok {return {},false}
 out.base=base;out.selection=selected;out.base.random=selected.random;out.base.full_return=true;out.base.continuation=0
 if !selected.selected {return out,true}
 event_input:=Action_Event_Input{player=base.players[0],source_token=input.tokens[0],info2d=input.risk.first.info2d,counter=base.counter,match_flag=base.match_flag,code=u32(u8(selected.code)),severity=u32(u8(selected.severity)),precision=input.risk.first.precision,random=selected.random}
 event,event_ok:=action_event_registered(event_input,table,registry,input.risk.first.recovery.id,allocator);if !event_ok {return {},false}
 out.base.event=event;out.base.event_called=true;out.base.players[0]=event.player
 if input.risk.link==.Same_Player {out.base.players[1]=event.player}
 out.base.random=event.random;out.base.counter=event.counter;out.base.match_flag=event.match_flag
 return out,true
}
