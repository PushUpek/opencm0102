package records

import rng "../random"

Notify_Reaction_Input :: struct {
 message:Notify_Message_Input,
 source59,source57,source5d:u8,
 row12,row13,global_flags:u8,
}
Notify_Reaction_Result :: struct {
 message:[222]u8,
 row12,row13,global_flags:u8,
 trace:rng.Draw_Trace,
}
// Types77..80, no source club/nation. Real RNG state/table are explicit inputs.
// Manager relation helpers and type81 remain outside this bounded interface.
notify_reaction_no_club :: proc(input:Notify_Reaction_Input,state:^rng.State,table:[]i32)->(out:Notify_Reaction_Result,ok:bool){
 kind:=u8(input.message.kind)
 if u8(input.message.route)==0 || kind<77 || kind>80 {return out,false}
 out.row12=input.row12;out.row13=input.row13;out.global_flags=input.global_flags
 // The payload layout is shared; category12 requires reaction parameters below.
 base:=input.message;base.kind=0
 out.message,ok=notify_message_payload(base);if !ok {return out,false}
 recovery_put32(out.message[9:],u32(i32(i8(kind))))
 draw,draw_ok:=rng.bounded_traced(state,table,32000,.Bits_53,&out.trace,0x63101e)
 if !draw_ok {return out,false}
 value:=i16(u16(draw));reaction:i32= -1;effect:i32=0
 if u8(input.message.first)==0 {
  if kind==77 {
   if value==0 {
    reaction=2;out.row12=255;out.row13=0
    if i8(input.source59)>10 {effect=1}
   } else if value<5 {
    reaction=1;out.row13=0
    if i8(input.source59)>15 && i8(input.source57)>10 {effect=1}
   } else {
    reaction=0
    if i8(input.source5d)<5 {effect= -1}
   }
  }
 } else {
  if kind==79 {
   if value<30000 {reaction=2;out.row12=255;out.row13=0} else {
    next,next_ok:=rng.bounded_traced(state,table,5,.Bits_53,&out.trace,0x63146e)
    if !next_ok {return out,false}
    if next!=0 {reaction=1;out.row13=0} else {
     last,last_ok:=rng.bounded_traced(state,table,4,.Bits_53,&out.trace,0x6314a3)
     if !last_ok {return out,false}
     reaction=3;out.row13+=u8(last+1)
    }
   }
  } else if kind==78 {
   if value<29500 {reaction=2;out.row12=255;out.row13=0} else if value<30000 {reaction=1;out.row13=0} else {reaction=0}
  }
  out.global_flags &= 0xfe
 }
 recovery_put32(out.message[41:],u32(reaction))
 recovery_put32(out.message[45:],u32(effect))
 return out,true
}
