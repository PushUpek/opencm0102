package geometry

Decision_Execution_Prefix_Input :: struct {
 previous:Decision_Late_Step_Input,
 current_source_token:u32, // zero or roster identity+1
 counters:[2]u8,
 record5d:[40]i8,
 record5d_present:[40]bool,
}
Decision_Execution_Prefix_Result :: struct {
 previous:Decision_Late_Step_Result,
 action_called:bool,
 action:Action_Prefix_Result,
 action_ebx,action_ebx_known_mask:u32,
 players:[40][446]u8,
 counters:[2]u8,
}
// Continuous decision state followed by the action prefix only on 007139CB.
// Stops at the ordinary decision exit or inside the action at 0070ED1F;
// source+198=0x10 and the rest of the action are outside this boundary.
decision_execution_prefix :: proc(input:Decision_Execution_Prefix_Input,table:[]i32)->(out:Decision_Execution_Prefix_Result,ok:bool) {
 out.previous,ok=decision_late_step(input.previous,table);if !ok {return {},false}
 out.players=out.previous.previous.previous.players;out.counters=input.counters
 if out.previous.late.exit_address!=0x7139cb {return out,true}
 if input.current_source_token>40 {return {},false}
 config:=input.previous.previous.previous.previous.previous.choice
 subject:=config.subject;source:=out.players[subject]
 roster:Action_Side_Adjust_Input;roster.precision=config.precision;roster.record5d=input.record5d
 for p,i in out.players {
  roster.field1a2[i]=choice_u32(p,0x1a2);roster.has_record[i]=choice_u32(p,0x69)!=0
  if input.current_source_token==u32(subject)+1 && roster.has_record[i] && i/20==int(source[0x27]==0) && !input.record5d_present[i] {return {},false}
 }
 out.action_called=true
 out.action,ok=action_prefix({field4d=choice_u32(source,0x4d),source_side=source[0x27],source_is_current=input.current_source_token==u32(subject)+1,argument=u8(out.previous.late.pushed_argument),counters=input.counters,roster=roster,random=out.previous.late.random},table)
 if !ok {return {},false}
 if out.action.continuation {out.action_ebx=(out.previous.late.ebx&0xffffff00)|u32(out.action.bl);out.action_ebx_known_mask=out.previous.ebx_known_mask|0xff}
 out.counters=out.action.counters
 for &p,i in out.players {v:=out.action.roster.field1a2[i];for j in 0..<4 {p[0x1a2+j]=u8(v>>uint(j*8))}}
 return out,true
}
