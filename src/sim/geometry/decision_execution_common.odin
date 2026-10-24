package geometry
import r "../random"
Action_Target_Common_Context :: struct {roles:[2][11]u16,angles:[407]i16,bucket_counts:[108][2]i8}
Decision_Execution_Common_Result :: struct {previous:Decision_Execution_Variant_Result,cover:Action_Target_Cover_Result,ahead_count:u8,cached:bool}
// First kind16 candidate through006C949B. No winner or downstream flags.
decision_execution_common :: proc(input:Decision_Execution_Prefix_Input,phase:i8,config:Decision_Execution_Factor_Context,source_role:u16,world:Action_Target_Common_Context,table:[]i32)->(out:Decision_Execution_Common_Result,ok:bool){
 out.previous,ok=decision_execution_variant(input,phase,config,source_role,table);if !ok||!out.previous.previous.previous.factor_called||!out.previous.previous.gate.accepted {return out,ok}
 execution:=out.previous.previous.previous.previous.previous;subject:=input.previous.previous.previous.previous.previous.choice.subject;source:=execution.players[subject];side:=source[0x27];x,y:=i8(source[0x102]),i8(source[0x103]);if side>1||x<0||x>8||y<0||y>11 {return out,false}
 index:=203+(4-int(x))*24+((side==0?11:0)-int(y));bucket:=world.bucket_counts[int(x)*12+int(y)][int(side==0)]
 out.cover,ok=action_target_cover({source=source,players=execution.players,roles=world.roles,goal_angle=world.angles[index],bucket_count=bucket,precision=input.previous.previous.previous.previous.previous.choice.precision});if !ok {return out,false}
 for j in int(side)*20..<int(side)*20+20 {p:=execution.players[j];if i8(p[0x19])<0 {continue};py:=i8(p[0x103]);if (side==1&&py<y)||(side==0&&py>y) {out.ahead_count+=1}}
 out.cached=true;return out,true
}
