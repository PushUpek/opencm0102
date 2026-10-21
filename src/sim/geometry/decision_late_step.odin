package geometry
import r "../random"
import rec "../records"

Decision_Late_Step_Input :: struct {
 previous:Decision_Distance_Step_Input,
 clock:i16,
 record5c:i8,
 fixture_type,fixture_byte:u8,
 calendar_blocks:[][2]u32,
}
Decision_Late_Step_Result :: struct {
 previous:Decision_Distance_Step_Result,
 late:Decision_Late_Result,
 // Previous boundary promises BL only. High bits become defined after
 // 00711921; consumers must mask late.ebx with this field on skipped paths.
 ebx_known_mask:u32,
}
// One independent pipeline; no captured intermediate frame, score or RNG input.
decision_late_step :: proc(input:Decision_Late_Step_Input,table:[]i32)->(out:Decision_Late_Step_Result,ok:bool) {
 previous,valid:=decision_distance_step(input.previous,table);if !valid {return {},false}
 config:=input.previous.previous.previous.previous.choice
 source:=previous.previous.players[config.subject];side:=source[0x27];if side>1 {return {},false}
 score:=input.previous.previous.previous.previous.decision.score;score.mode=1;score.side=side
 eligibility:=rec.Decision_Eligibility_Input{
  graph=config.external[side],calendar_blocks=input.calendar_blocks,side=side,
  fixture_type=input.fixture_type,fixture_byte=input.fixture_byte,
  side_state=input.previous.previous.match_bytes,side_flags=config.match_tactics,
 }
 late,late_ok:=decision_late_gate({source=source,state=config.state,clock=input.clock,record5c=input.record5c,frame=previous.distance.frame,ebx=u32(previous.distance.bl),eligibility=eligibility,score=score,random=previous.distance.random,precision=config.precision},table)
 if !late_ok {return {},false}
 mask:u32=0xff;if late.draws.count!=0 {mask=0xffffffff}
 return {previous,late,mask},true
}
