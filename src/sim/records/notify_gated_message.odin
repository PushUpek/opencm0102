package records

Notify_Gated_Message :: struct {produced:bool,message:[222]u8}
// Route low byte 0, present source, direct-root recipient domain. Rejected
// gates do not inspect message fields or enter category-12 reactions.
notify_gated_message :: proc(club_present:bool,gate:Club_Notify_Input,input:Notify_Message_Input)->(out:Notify_Gated_Message,ok:bool){
 if u8(input.route)!=0 {return out,false}
 admit,gate_ok:=notify_gate_direct(club_present,gate)
 if !gate_ok {return out,false}
 if !admit {return out,true}
 out.message,ok=notify_message_payload(input)
 if !ok {return out,false}
 out.produced=true
 return out,true
}
