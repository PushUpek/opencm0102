package records
import rng "../random"

// 004CF5A0: nonnegative source-ID domain. Negative IDs would index before
// the mapping table in the original and are outside this bounded resolver.
notify_player_resolve :: proc(source_id:u32,count:i32,mapped_index:i32,player_base:u32)->(address:u32,ok:bool){
 if source_id>0x7fff_ffff {return 0,false}
 if i32(source_id)>=count || mapped_index<0 {return 0,true}
 return player_base+u32(mapped_index)*80,true
}
Notify_Reaction_Fallback_Input :: struct {
 message:Notify_Message_Input,
 count,mapped_index:i32,
 player_base:u32,
 source61_present,club_present:bool,
}
Notify_Reaction_Fallback_Result :: struct {
 message:[222]u8,
 trace:rng.Draw_Trace,
 resolved_player:u32,
}
// Type81 fallback only. Active player/source61/club reaction is not implemented.
notify_reaction_81_fallback :: proc(input:Notify_Reaction_Fallback_Input,state:^rng.State,table:[]i32)->(out:Notify_Reaction_Fallback_Result,ok:bool){
 if u8(input.message.kind)!=81 || u8(input.message.route)==0 {return out,false}
 player,lookup_ok:=notify_player_resolve(input.message.source_id,input.count,input.mapped_index,input.player_base)
 if !lookup_ok || (player!=0 && input.source61_present && input.club_present) {return out,false}
 base:=input.message;base.kind=0
 out.message,ok=notify_message_payload(base);if !ok {return out,false}
 recovery_put32(out.message[9:],81)
 _,draw_ok:=rng.bounded_traced(state,table,32000,.Bits_53,&out.trace,0x63101e)
 if !draw_ok {return out,false}
 out.resolved_player=player
 recovery_put32(out.message[41:],0);recovery_put32(out.message[45:],1)
 return out,true
}
