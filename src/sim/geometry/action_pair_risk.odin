package geometry
import n "../numeric"
import r "../random"
import rec "../records"

Action_Risk_Link :: enum {Absent,Distinct,Same_Player,Shared_Metadata}
Action_Pair_Risk_Input :: struct {
 first:Action_First_Risk_Input,
 link:Action_Risk_Link,
 second_field4d:u32,
 second_info2d:i8,
 second_recovery:rec.Recovery_Refresh_Input,
}
Action_Pair_Risk_Result :: struct {
 first:Action_First_Risk_Result,
 random:r.State,
 severity,injury_kind:[2]i8,
 factor_bits:[2]u32,
 second_recovery:rec.Recovery_Refresh_Result,
 second_lookup_token:u32,
 second_hint:u8,
 second_lookup_calls,second_class_calls,second_hint_calls:u32,
 second_injury_draw_called:bool,
 second_injury_draw:r.Draw_Record,
}

// Continuous 006CFE10..006D00DB, first player required, second optional.
// Same_Player and Shared_Metadata reuse the first lookup's updated row and
// metadata. Every second lookup starts with the first lookup's date scratch.
action_pair_risk :: proc(input:Action_Pair_Risk_Input,table:[]i32)->(out:Action_Pair_Risk_Result,ok:bool){
 if input.link!=.Absent&&input.link!=.Distinct&&input.link!=.Same_Player&&input.link!=.Shared_Metadata {return {},false}
 first,first_ok:=action_first_risk(input.first,table);if !first_ok {return {},false}
 out.first=first;out.random=first.random;out.severity=first.severity
 out.injury_kind=first.injury_kind;out.factor_bits=first.factor_bits
 out.second_recovery.row=input.second_recovery.row
 out.second_recovery.date_scratch=first.recovery.date_scratch
 if input.link==.Absent {return out,true}
 recovery:=input.second_recovery
 field,info:=input.second_field4d,input.second_info2d
 if input.link==.Same_Player||input.link==.Shared_Metadata {
  recovery=input.first.recovery;recovery.row=first.recovery.row
  if input.link==.Same_Player {field=input.first.field4d;info=input.first.info2d}
 }else if recovery.id==input.first.recovery.id||recovery.record_count!=input.first.recovery.record_count||recovery.index_limit!=input.first.recovery.index_limit {return {},false}
 recovery.precision=input.first.precision;recovery.date_scratch=first.recovery.date_scratch
 refreshed,token,lookup_ok:=rec.recovery_lookup_clubless(recovery,len(input.first.injury_rows));if !lookup_ok {return {},false}
 out.second_recovery=refreshed;out.second_lookup_token=token;out.second_lookup_calls=1
 if token!=0 {
  kind,kind_ok:=rec.injury_class(u32(input.first.injury_rows[token-1][0]),input.first.injury_classes);if !kind_ok {return {},false}
  out.injury_kind[1]=kind;out.second_class_calls=1
  before:=out.random
  draw,draw_ok:=r.bounded(&out.random,table,25,input.first.precision);if !draw_ok {return {},false}
  out.second_injury_draw_called=true;out.second_injury_draw={site=0x6cfff9,bound=25,result=draw,before=before,after=out.random}
  if draw!=0 {out.severity[1]=i8(u8(out.severity[1])<<1)}
 }
 recovery.row=refreshed.row;recovery.date_scratch=refreshed.date_scratch
 hint,hint_ok:=rec.recovery_hint(recovery);if !hint_ok {return {},false}
 out.second_hint=hint;out.second_hint_calls=1
 if hint!=0 {
  again,again_ok:=rec.recovery_hint(recovery);if !again_ok||again!=hint {return {},false}
  out.second_hint_calls=2
 }
 factor,factor_ok:=n.action_second_injury_risk(field,info,input.first.info2d,token!=0,hint,input.first.precision);if !factor_ok {return {},false}
 out.factor_bits[1]=factor
 return out,true
}
