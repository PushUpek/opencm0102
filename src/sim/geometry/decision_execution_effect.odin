package geometry
import n "../numeric"
Decision_Execution_Effect_Result :: struct {
 previous:Decision_Execution_Tail_Result,
 players:[40][446]u8,effect_called:bool,
}
// Existing first-candidate continuous dispatcher domain, now including the
// selector's actual post-selection006F56C0. Still stops before006CFE10.
decision_execution_effect :: proc(input:Decision_Execution_Prefix_Input,phase:i8,config:Decision_Execution_Factor_Context,source_role:u16,world:Action_Target_Common_Context,extra:Decision_Execution_Flags_Context,relation:i16,tail_context:Decision_Execution_Tail_Context,table:[]i32)->(out:Decision_Execution_Effect_Result,ok:bool){
 out.previous,ok=decision_execution_tail(input,phase,config,source_role,world,extra,relation,tail_context,table)
 execution:=&out.previous.previous.previous.previous.previous.previous.previous.previous.previous
 out.players=execution.players
 if !ok||out.previous.tail.winner.player==0{return out,ok}
 base:=input.previous.previous.previous.previous.previous.roster_base
 token:=out.previous.tail.winner.player
 if token<base||(token-base)%446!=0||(token-base)/446>=40{return out,false}
 index:=int((token-base)/446);player:=&out.players[index]
 raw,valid:=n.action_selection_effect(choice_u32(player^,0x4d),choice_u32(player^,0xd5),0xbf800000,i16(i8(out.previous.tail.winner.command)),n.Precision(input.previous.previous.previous.previous.previous.choice.precision))
 if !valid{return out,false}
 for j in 0..<4 {player[0x4d+j]=u8(raw>>uint(j*8))}
 out.effect_called=true;return out,true
}
