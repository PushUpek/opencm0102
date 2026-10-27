package geometry
import n "../numeric"
import r "../random"
import rec "../records"

Action_First_Risk_Input :: struct {
 random:r.State,
 precision:n.Precision,
 field4d:u32,
 info2d:i8,
 recovery:rec.Recovery_Refresh_Input,
 injury_rows:[][48]u8,
 injury_classes:[]u8,
}
Action_First_Risk_Result :: struct {
 prefix:Action_Severity_Result,
 random:r.State,
 severity,injury_kind:[2]i8,
 factor_bits:[2]u32,
 recovery:rec.Recovery_Refresh_Result,
 lookup_token:u32,
 hint:u8,
 lookup_calls,class_calls,hint_calls:u32,
 injury_draw_called:bool,
 injury_draw:r.Draw_Record,
}

// Continuous 006CFE10..006CFFBE with the first player present. Stops before
// loading the second player, event selection or any event registration.
// Refresh retains its established initialized-static/clubless cold domain.
action_first_risk :: proc(input:Action_First_Risk_Input,table:[]i32)->(out:Action_First_Risk_Result,ok:bool){
 prefix,pre_ok:=action_severity_prefix(input.random,table,input.precision);if !pre_ok {return {},false}
 return action_first_risk_resume(input,prefix,table)
}

// Resume the connected caller after its severity draws; never draw the prefix twice.
action_first_risk_resume :: proc(input:Action_First_Risk_Input,prefix:Action_Severity_Result,table:[]i32)->(out:Action_First_Risk_Result,ok:bool){
 out.prefix=prefix;out.random=prefix.random;out.severity=prefix.severity
 out.injury_kind=prefix.injury_kind;out.factor_bits=prefix.factor_bits
 recovery:=input.recovery;recovery.precision=input.precision
 refreshed,token,lookup_ok:=rec.recovery_lookup_clubless(recovery,len(input.injury_rows));if !lookup_ok {return {},false}
 out.recovery=refreshed;out.lookup_token=token;out.lookup_calls=1
 if token!=0 {
  kind,kind_ok:=rec.injury_class(u32(input.injury_rows[token-1][0]),input.injury_classes);if !kind_ok {return {},false}
  out.injury_kind[0]=kind;out.class_calls=1
  before:=out.random
  draw,draw_ok:=r.bounded(&out.random,table,25,input.precision);if !draw_ok {return {},false}
  out.injury_draw_called=true;out.injury_draw={site=0x6cfee7,bound=25,result=draw,before=before,after=out.random}
  if draw!=0 {out.severity[0]=i8(u8(out.severity[0])<<1)}
 }
 recovery.row=refreshed.row;recovery.date_scratch=refreshed.date_scratch
 hint,hint_ok:=rec.recovery_hint(recovery);if !hint_ok {return {},false}
 out.hint=hint;out.hint_calls=1
 if hint!=0 {
  hint_again,again_ok:=rec.recovery_hint(recovery);if !again_ok||hint_again!=hint {return {},false}
  out.hint_calls=2
 }
 factor,factor_ok:=n.action_first_injury_risk(input.field4d,input.info2d,token!=0,hint,input.precision);if !factor_ok {return {},false}
 out.factor_bits[0]=factor
 return out,true
}
