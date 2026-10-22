package geometry
import rec "../records"

Action_Risk_Loop_Input :: struct {
 base:Action_Low_Event_Input,
 commands:[2]i16,
 designated:u32,
 match_mode:u8,
}
Action_Risk_Loop_Result :: struct {risk:Action_Pair_Risk_Result,loop:Action_Loop_Events_Result}

// Continuous first-present, field4D>=4000, flag-low-byte-zero 006CFE10 path.
// first-null and the other entry branches retain separate verified APIs.
action_risk_loop :: proc(input:Action_Risk_Loop_Input,table:[]i32,registry:^^rec.Event_Registry,allocator:=context.allocator)->(out:Action_Risk_Loop_Result,ok:bool){
 if registry==nil||input.base.risk.first.field4d>>31!=0||input.base.risk.first.field4d<0x457a0000 {return {},false}
 base,valid:=action_low_event(input.base,table);if !valid||base.full_return||base.continuation!=0x6d0107 {return {},false}
 loop_input:=Action_Loop_Events_Input{players=base.players,tokens=input.base.tokens,commands=input.commands,designated=input.designated,match_mode=input.match_mode,counter=base.counter,match_flag=base.match_flag,random=base.random,precision=input.base.risk.first.precision,factors=base.risk.factor_bits,kind=base.risk.injury_kind,severity=base.risk.severity}
 loop_input.record_ids={input.base.risk.first.recovery.id,input.base.risk.second_recovery.id};loop_input.info2d={input.base.risk.first.info2d,input.base.risk.second_info2d}
 if input.base.risk.link==.Same_Player||input.base.risk.link==.Shared_Metadata {loop_input.record_ids[1]=loop_input.record_ids[0]}
 if input.base.risk.link==.Same_Player {loop_input.info2d[1]=loop_input.info2d[0]}
 loop,loop_ok:=action_loop_events(loop_input,table,registry,allocator);if !loop_ok {return {},false}
 return {base.risk,loop},true
}
