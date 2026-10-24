package geometry
import r "../random"
Decision_Execution_Flags_Context :: struct {keeper_present:bool,keeper_index:i32,keeper_y:i8,flag:u8}
Decision_Execution_Flags_Result :: struct {previous:Decision_Execution_Common_Result,flags:Action_Target_Flags_Result,called:bool}
// Continuous dispatcher through006C955D. Keeper slot resolves after player
// updates; an external keeper position is an explicit caller input.
decision_execution_flags :: proc(input:Decision_Execution_Prefix_Input,phase:i8,config:Decision_Execution_Factor_Context,source_role:u16,world:Action_Target_Common_Context,extra:Decision_Execution_Flags_Context,table:[]i32)->(out:Decision_Execution_Flags_Result,ok:bool){
 out.previous,ok=decision_execution_common(input,phase,config,source_role,world,table);if !ok||!out.previous.cached {return out,ok}
 execution:=out.previous.previous.previous.previous.previous.previous;candidate:=execution.players[config.candidate_index];slot:=i8(candidate[0x19]);role:u16;if slot>=0&&slot<=10 {role=world.roles[candidate[0x27]][slot]}
 y:=extra.keeper_y;if extra.keeper_present&&extra.keeper_index>=0 {if extra.keeper_index>=40 {return out,false};y=i8(execution.players[extra.keeper_index][0x103])}
 out.flags,ok=action_target_flags({candidate=candidate,cover=out.previous.cover.value,ahead=out.previous.ahead_count,flag=extra.flag,keeper_present=extra.keeper_present,keeper_y=y,role=role,random=out.previous.previous.random,precision=input.previous.previous.previous.previous.previous.choice.precision},table);out.called=ok;return out,ok
}
