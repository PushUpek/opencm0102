package geometry
import r "../random"
Action_Target_Admission_Result :: struct {factor:Action_Target_Factor_Result,gate:Action_Target_Gate_Result,base:i32}
// Kind16, present source and first eligible candidate. Source_role is the
// word selected by original717410/6C38C0, zero for slots outside0..10.
// Acceptance ends before RNG(4), not a final selected target.
action_target_admission :: proc(i:Action_Target_Factor_Input,source_role:u16,table:[]i32)->(out:Action_Target_Admission_Result,ok:bool){
 out.factor,ok=action_target_factor(i,table);if !ok {return out,false}
 role:=source_role;if i8(i.source[0x19])<0||i8(i.source[0x19])>10 {role=0}
 out.base=10;if role==1 {out.base=3}else if i.candidate[0x199]&1!=0 {out.base=5}
 out.gate,ok=action_target_gate({factor=out.factor.factor,distance=out.factor.distance,base=out.base,attribute10a=i8(i.candidate[0x10a]),attribute10d=i8(i.candidate[0x10d]),random=out.factor.random,precision=i.precision},table)
 return out,ok
}
