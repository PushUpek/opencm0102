package geometry
import n "../numeric"
import r "../random"
Action_Target_Gate_Input :: struct {factor,distance:u32,base:i32,attribute10a,attribute10d:i8,random:r.State,precision:r.Precision}
Action_Target_Gate_Result :: struct {threshold:u32,bound,result:i32,accepted:bool,random:r.State,draws:r.Draw_Trace}
action_target_gate :: proc(i:Action_Target_Gate_Input,table:[]i32)->(out:Action_Target_Gate_Result,ok:bool){
 out.random=i.random
 out.threshold,out.bound,ok=n.action_target_gate_parameters(i.factor,i.distance,i.base,i.attribute10a,i.attribute10d,i.precision);if !ok {return out,false}
 out.result,ok=r.bounded_traced(&out.random,table,out.bound,i.precision,&out.draws,0x6c8dc6);if !ok {return out,false}
 out.accepted=n.action_target_gate_accepts(out.threshold,out.result)
 return out,true
}
