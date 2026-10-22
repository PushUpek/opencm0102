package geometry
import r "../random"

Action_Low_Event_Input :: struct {
 risk:Action_Pair_Risk_Input,
 players:[2][446]u8,
 tokens:[2]u32,
 counter:i16,
 match_flag:u8,
}
Action_Low_Event_Result :: struct {
 risk:Action_Pair_Risk_Result,
 players:[2][446]u8,
 random:r.State,
 counter:i16,
 match_flag:u8,
 full_return,event_called:bool,
 continuation:u32,
 event:Action_Event_Result,
}

// Continuous risk -> 006D0980(code=-1,severity=0,other=null) -> original RET20
// for finite first.field4D <4000. Other inputs stop before 006D0107.
action_low_event :: proc(input:Action_Low_Event_Input,table:[]i32)->(out:Action_Low_Event_Result,ok:bool){
 if input.tokens[0]==0||choice_u32(input.players[0],0x4d)!=input.risk.first.field4d||choice_u32(input.players[0],0x69)==0||choice_u32(input.players[0],0x6d)==0 {return {},false}
 switch input.risk.link {
 case .Absent:if input.tokens[1]!=0 {return {},false}
 case .Same_Player:if input.tokens[1]!=input.tokens[0]||input.players[1]!=input.players[0] {return {},false}
 case .Distinct,.Shared_Metadata:
  if input.tokens[1]==0||input.tokens[1]==input.tokens[0]||choice_u32(input.players[1],0x4d)!=input.risk.second_field4d||choice_u32(input.players[1],0x69)==0||choice_u32(input.players[1],0x6d)==0||choice_u32(input.players[1],0x6d)==choice_u32(input.players[0],0x6d) {return {},false}
  same_metadata:=choice_u32(input.players[1],0x69)==choice_u32(input.players[0],0x69)
  if same_metadata!=(input.risk.link==.Shared_Metadata) {return {},false}
 }
 risk,risk_ok:=action_pair_risk(input.risk,table);if !risk_ok {return {},false}
 out.risk=risk;out.players=input.players;out.random=risk.random;out.counter=input.counter;out.match_flag=input.match_flag
 field:=input.risk.first.field4d
 if field>>31==0 && field>=0x457a0000 {out.continuation=0x6d0107;return out,true}
 event_input:=Action_Event_Input{player=input.players[0],source_token=input.tokens[0],info2d=input.risk.first.info2d,counter=input.counter,match_flag=input.match_flag,code=0xffffffff,severity=0,precision=input.risk.first.precision,random=risk.random}
 event,event_ok:=action_event(event_input,table);if !event_ok {return {},false}
 out.event=event;out.event_called=true;out.full_return=true;out.players[0]=event.player
 if input.risk.link==.Same_Player {out.players[1]=event.player}
 out.random=event.random;out.counter=event.counter;out.match_flag=event.match_flag
 return out,true
}
