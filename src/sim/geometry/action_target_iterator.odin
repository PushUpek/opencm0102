package geometry
Action_Target_Iterator_Input :: struct {count:i8,present:[11]bool,slot,status:[11]i8}
Action_Target_Iterator_Result :: struct {visits,accepted:u32,order:[11]u8,null_diagnostic:bool}
// Actual cell-loop control8924..8964/9873..9889, with candidate body
// deliberately outside this contract. NULL is a diagnostic path, not a skip.
action_target_iterator :: proc(i:Action_Target_Iterator_Input)->(out:Action_Target_Iterator_Result,ok:bool){
 if i.count>11 {return out,false}
 if i.count<=0{return out,true}
 for j in 0..<int(i.count){out.visits+=1;if !i.present[j]{out.null_diagnostic=true;return out,true};if i.slot[j]<0||i.status[j]>=2{continue};out.order[out.accepted]=u8(j);out.accepted+=1}
 return out,true
}
