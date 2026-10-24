package records
import rng "../random"
Parent_Event_Complete_Input :: struct {
 registered:Parent_Event_Registered_Input,
 names:[3]u32,club_nation,source_nation:u32,global_flag:u8,
}
Parent_Event_Complete_Result :: struct {registered:Parent_Event_Registered_Result,followup:Parent_Event_Followup_Result}
// Original419840 +419AD0 preparation, ending at786780/7863F0 capture.
// Canonical separate auxiliary/name records; no source61==source alias here.
parent_event_complete :: proc(input:Parent_Event_Complete_Input,state:^rng.State,table:[]i32)->(out:Parent_Event_Complete_Result,ok:bool){
 out.registered,ok=parent_event_registered(input.registered,state,table)
 if !ok || out.registered.followup[0]==0 {return out,ok}
 args:=out.registered.followup
 follow:Parent_Event_Followup_Input
 follow.source_present=input.registered.combined.prefix.source_present
 follow.club_present=input.registered.combined.club.club_present
 follow.aux_present=input.registered.combined.prefix.aux_present
 follow.argument_club_present=args[1]!=0
 follow.source_id=u32(input.registered.combined.prefix.source_id);follow.names=input.names
 follow.argument_club_id=0;if args[1]==2 {follow.argument_club_id=701}
 follow.club_id=0;follow.route=args[2];follow.extra=args[3]
 follow.club_nation=input.club_nation;follow.source_nation=input.source_nation
 follow.club_nation_id=900+input.club_nation
 follow.aux_word=out.registered.combined.prefix.words[2]
 packed:=u32(u16(input.registered.current_date.day))|u32(input.registered.current_date.year)<<16
 for j in 0..<4 {follow.current[j]=u8(packed>>uint(8*j));follow.current[4+j]=u8(input.registered.current_date.leap>>uint(8*j))}
 follow.global_flag=input.global_flag
 out.followup=parent_event_followup(follow)
 return out,true
}
