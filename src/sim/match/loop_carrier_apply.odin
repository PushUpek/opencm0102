package match
import g "../geometry"
import r "../random"

//006F13D5: a successful direction result applies disciplinary effects before
// choosing the command-specific commentary. No helper outcome is supplied.
loop_carrier_apply :: proc(s:^Match_State,table:[]i32,p,q:int,prelude_done:=false)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_carrier_direction_values;selected:=s.loop_carrier_selected
 if !prelude_done&&a[0x8EBB]!=0&&g.position_box_target(u8(a[p+0x27]==0),i8(a[q+0x102]),i8(a[q+0x103])){
  if read_u32(a,0xFF324)>=110&&s.loop_checkpoint!=0x006F137A{return loop_carrier_return(s,table,p)}
  return {ok=true,subject=p,boundary=0x006F137A}
 }
 if v[0]==0{return loop_carrier_return(s,table,p)}
 // The later secondary-comment comparison is score > RNG(7)+2. Both
 // alternatives <=2 guarantee the same false result, including signed wrap.
 if s.loop_carrier_score_unknown&&(i8(v[1])>2||i8(s.loop_carrier_score_alternative)>2){return {ok=true,subject=p,boundary=0x006F13D5}}
 draw,ok:=r.bounded(&s.model.random,table,30,s.model.precision);if !ok{return {subject=p}}
 if draw==0&&selected[3]==0{return {ok=true,subject=p,boundary=0x006F13F7}}
 input:=g.Action_Direction_Apply_Input{tokens={selected[0],FIXTURE_BASE+u32(p)},flag=u8(v[0]),kind=u8(v[3]),score=i8(v[1]),special=u8(selected[3]),extra=u8(v[2]),match_present=read_u32(a,0xF5B2)!=0,match_mode=a[0x8EB3],clock=i16(read_u16(a,0x8ED0)),counters={a[0xF5C9],a[0xF5FF]},random=s.model.random,precision=s.model.precision}
 copy(input.players[0][:],a[q:q+STRIDE]);copy(input.players[1][:],a[p:p+STRIDE])
 if s.loop_carrier_score_unknown {
  // Evaluate the pure alternatives on copied RNG state. Diagnostic probes
  // must not appear as additional calls in the actual ordered RNG stream.
  same,known:=g.action_direction_apply_agrees(input,i8(s.loop_carrier_score_alternative),table)
  if !known{return {subject=p}}
  if !same{return {ok=true,subject=p,boundary=0x006F142F}}
 }
 result,valid:=g.action_direction_apply(input,table);if !valid{return {subject=p}}
 s.loop_carrier_score_unknown=false
 copy(a[q:q+STRIDE],result.players[0][:]);copy(a[p:p+STRIDE],result.players[1][:])
 a[0xF5C9]=result.counters[0];a[0xF5FF]=result.counters[1];s.model.random=result.random
 s.loop_carrier_apply={u32(result.flag),result.float_bits,0,0,0}
 if read_u32(a,0xFF324)<85{return {ok=true,subject=p,boundary=0x006F1462}}
 if selected[2]!=45&&read_u32(a,0xFF324)<110{return {ok=true,subject=p,boundary=0x006F1462}}
 code:=u32(0x1FE9)
 switch u8(selected[2]) {
 case 1:code=0x1FF1
 case 12:code=0x1FF4
 case 19,33:code=0x1FEE
 case 21:code=0x1FF0
 case 34:code=0x1FF2
 case 41:code=0x1FEF
 case 42:code=0x1FEB
 case 43:code=0x1FEC
 case 44:code=0x1FED
 case 45:code=0x1FEA
 case 46:code=0x1FF3
 }
 s.loop_action_message={code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),u32(a[p+0x2E]),u32(a[p+0x27]),0,1}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 if read_u32(a,0xFF324)<86{return {ok=true,subject=p,boundary=0x006F161E}}
 secondary:=u32(0xFFFFFFFF)
 switch result.flag{case 2:secondary=0x1FF9;case 3:secondary=0x1FF7;case 4:secondary=0x1FF8;case 5:secondary=0x1FF6;case:
  draw,ok:=r.bounded(&s.model.random,table,7,s.model.precision);if !ok{return {subject=p}}
  if i32(i8(v[1]))>draw+2{secondary=0x210A}
 }
 if result.flag==7{a[0x8EB2]=7
 }else if !g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103])){a[0x8EB2]=6
 }else{return {ok=true,subject=p,boundary=0x006F16EA}}
 s.loop_carrier_apply[2]=0x1F79;s.loop_carrier_apply[3]=secondary;s.loop_carrier_apply[4]=u32(a[0x8EB2])
 if read_u32(a,0xFF324)<87{return {ok=true,subject=p,boundary=0x006F17C2}}
 return loop_carrier_event_phase(s,table,p,q)
}
