package geometry
import r "../random"
Decision_Execution_Tail_Context :: struct {staff5c:i8,match_intensity:i8,match_angle:i16,distance_bits:u32,carrier_present,carrier_self:bool}
Decision_Execution_Tail_Result :: struct {previous:Decision_Execution_Score_Result,tail:Action_Target_Tail_Result,called:bool}
// Continuous kind16 first-candidate domain through strict winner reduction.
// The selector's6F56C0 side effect and downstream006CFE10 are outside boundary.
decision_execution_tail :: proc(input:Decision_Execution_Prefix_Input,phase:i8,config:Decision_Execution_Factor_Context,source_role:u16,world:Action_Target_Common_Context,extra:Decision_Execution_Flags_Context,relation:i16,tail_context:Decision_Execution_Tail_Context,table:[]i32)->(out:Decision_Execution_Tail_Result,ok:bool){
 out.previous,ok=decision_execution_score(input,phase,config,source_role,world,extra,relation,table);if !ok||!out.previous.called{return out,ok}
 execution:=&out.previous.previous.previous.previous.previous.previous.previous.previous
 candidate:=execution.players[config.candidate_index]
 side:=candidate[0x27];slot:=i8(candidate[0x19]);role:u16;if side>1{return out,false};if slot>=0&&slot<=10{role=world.roles[side][slot]}
 variant:=&out.previous.previous.previous.previous
 source:=input.previous.previous.previous.previous.previous.choice.subject
 cs:=execution.players[source][0x27]==0
 out.tail,ok=action_target_tail({classify={candidate=candidate,base_score=out.previous.score.score,context_action=16,side=u8(cs),first_command=variant.commands[0],second_command=0,fallback_command=variant.commands[2],bonus_command=out.previous.score.command,flag=out.previous.previous.flags.flag,match_state=u8(phase),staff5c=tail_context.staff5c,role=role,distance_bits=out.previous.previous.previous.previous.previous.previous.factor.distance,random=out.previous.score.random,precision=input.previous.previous.previous.previous.previous.choice.precision},final={match_state=phase,match_intensity=tail_context.match_intensity,match_angle=tail_context.match_angle,role=role,distance_bits=tail_context.distance_bits,carrier_present=tail_context.carrier_present,carrier_self=tail_context.carrier_self},current={score=0},candidate_token=input.previous.previous.previous.previous.previous.roster_base+u32(config.candidate_index)*446},table)
 out.called=ok;return out,ok
}
