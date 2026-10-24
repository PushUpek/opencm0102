package geometry
import rec "../records"
Decision_Execution_Risk_Context :: struct {
 recovery:[40]rec.Recovery_Refresh_Input,info2d:[40]i8,
 injuries:[][48]u8,classes:[]u8,
}
Decision_Execution_Risk_Result :: struct {
 previous:Decision_Execution_Select_Result,risk:Action_Pair_Risk_Result,
 called:bool,arguments:[5]u32,match_token:u32,first_index:u8,second_index:i32,
}
// Selected player fields, not captured risk factors, feed the composed original
// prefix/lookup/refresh/classification/hint paths. Inherited bounded recovery
// domain applies. Stops006D00DB before low-field/event branches.
decision_execution_risk :: proc(input:Decision_Execution_Prefix_Input,phase:i8,world:Action_Target_Select_Context,recovery:Decision_Execution_Risk_Context,table:[]i32)->(out:Decision_Execution_Risk_Result,ok:bool){
 out.second_index= -1
 out.previous,ok=decision_execution_select(input,phase,world,table);if !ok{return out,false}
 execution:=&out.previous.previous.previous
 if !execution.action_called||!execution.action.continuation{return out,true}
 choice:=input.previous.previous.previous.previous.previous.choice
 players:=&out.previous.target.selection.players
 source:=players[choice.subject];out.first_index=choice.subject
 token:=input.previous.previous.previous.previous.previous.roster_base+u32(choice.subject)*446
 winner:=out.previous.target.selection.winner
 out.arguments={token,16,winner.player,(winner.player&0xffff0000)|u32(u16(i16(i8(winner.command)))),0}
 out.match_token=choice_u32(source,0x19e)
 random:=out.previous.previous.action.random
 if out.previous.selection_called{random=out.previous.target.selection.random}
 pair:Action_Pair_Risk_Input
 pair.first={random=random,precision=choice.precision,field4d=choice_u32(source,0x4d),info2d=recovery.info2d[choice.subject],recovery=recovery.recovery[choice.subject],injury_rows=recovery.injuries,injury_classes=recovery.classes}
 if winner.player!=0 {
  base:=input.previous.previous.previous.previous.previous.roster_base
  if winner.player<base||(winner.player-base)%446!=0||(winner.player-base)/446>=40{return out,false}
  second:=int((winner.player-base)/446);out.second_index=i32(second)
  pair.link=.Distinct
  if winner.player==token{pair.link=.Same_Player}else if choice_u32(source,0x69)==choice_u32(players[second],0x69){pair.link=.Shared_Metadata}
  pair.second_field4d=choice_u32(players[second],0x4d);pair.second_info2d=recovery.info2d[second];pair.second_recovery=recovery.recovery[second]
 }
 out.risk,ok=action_pair_risk(pair,table);out.called=ok;return out,ok
}
