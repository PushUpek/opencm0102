package records
Parent_Event_Followup_Input :: struct {
 source_present,club_present,aux_present,argument_club_present:bool,
 source_id:u32,names:[3]u32,argument_club_id,club_id:u32,
 route,extra:u32,club_nation,source_nation:u32,club_nation_id:u32,
 aux_word:i16,current:[8]u8,global_flag:u8,
}
Parent_Event_Followup_Call :: struct {site,kind,target:u32}
Parent_Event_Followup_Result :: struct {message:[222]u8,calls:[2]Parent_Event_Followup_Call,count:u32}
// Entire419AD0 preparation, with786780/7863F0 as call-capture boundaries.
// A targeted null argument is an attempted helper call, not delivery.
parent_event_followup :: proc(input:Parent_Event_Followup_Input)->(out:Parent_Event_Followup_Result){
 if !input.source_present || !input.club_present || !input.aux_present || !input.argument_club_present {return}
 recovery_put32(out.message[:],3013)
 nation_id:=u32(0xffff_ffff);if input.club_nation!=0 {nation_id=input.club_nation_id}
 values:=[9]u32{input.source_id,input.names[0],input.names[1],input.names[2],input.argument_club_id,input.club_id,u32(i32(i8(input.route))),u32(i32(i16(input.extra))),nation_id}
 for value,j in values {recovery_put32(out.message[5+j*4:],value)}
 for value,j in input.current {out.message[205+j]=value};out.message[213]=input.global_flag
 if input.aux_word>7500 {out.calls[0]={0x419c05,1,0};out.count=1;return}
 if input.club_nation!=0 {out.calls[out.count]={0x419c26,2,input.club_nation};out.count+=1}
 if input.club_nation!=input.source_nation {out.calls[out.count]={0x419c42,2,input.source_nation};out.count+=1}
 return
}
