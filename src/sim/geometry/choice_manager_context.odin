package geometry
import rec "../records"
import n "../numeric"

Choice_Manager_Input :: struct {
 external:rec.External_Input,
 candidate_record:u32,
 roster_records:[20]u32,
 roster_slots:[20]i8,
 has_context:bool,
 context_word:i16,
 quality_score:i32,
 field_f1:u32,
 precision:n.Precision,
}
Choice_Manager_Result :: struct {
 context_score,context_score_times_minus_four,numeric_adjustment,quality_score:i32,
 query_count:u8,
 tokens:[3]u32,
 roster_called:bool,
 roster_index:i32,
 numeric_called:bool,
 numeric:n.Choice_Manager_Value,
}
// 006C6FC6..006C711A. External club/mode are selected using candidate side;
// roster is selected using subject side. Tokens preserve pointer identity/null.
choice_manager_context :: proc(input:Choice_Manager_Input)->(out:Choice_Manager_Result,ok:bool) {
 if input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64 {return {},false}
 out.quality_score=input.quality_score;out.roster_index= -1
 if input.has_context {out.context_score=(i32(input.context_word)-12)*25}
 out.context_score_times_minus_four= -4*out.context_score
 query:=input.external;query.selector=0
 first,valid:=rec.external_lookup(query);if !valid {return {},false}
 out.tokens[0]=first.token;out.query_count=1
 if first.token==input.candidate_record {
  out.quality_score=transmute(i32)(transmute(u32)out.quality_score+1000);return out,true
 }
 query.selector=1;second,second_ok:=rec.external_lookup(query);if !second_ok {return {},false}
 out.tokens[1]=second.token;out.query_count=2
 if second.token!=input.candidate_record {
  value,value_ok:=n.choice_manager_value(input.field_f1,input.precision);if !value_ok {return {},false}
  out.numeric_called=true;out.numeric=value
  out.context_score=transmute(i32)(transmute(u32)out.context_score-transmute(u32)value.score)
  out.numeric_adjustment=transmute(i32)(u32(0)-transmute(u32)value.score)
  return out,true
 }
 query.selector=0;third,third_ok:=rec.external_lookup(query);if !third_ok {return {},false}
 out.tokens[2]=third.token;out.query_count=3;out.roster_called=true
 out.roster_index=record_lookup(input.roster_records,third.token)
 if out.roster_index<0 || input.roster_slots[out.roster_index]<0 {out.quality_score=transmute(i32)(transmute(u32)out.quality_score+1000)}
 return out,true
}
