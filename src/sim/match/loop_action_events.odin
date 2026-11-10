package match
import g "../geometry"

// Unflagged, single-player 006CFE10 continuation. Risk/recovery has already
// run; execute the real event loop before returning to the action caller.
loop_post_risk_events :: proc(s:^Match_State,table:[]i32,p:int,command:i16)->Loop_Off_Ball {
 a:=s.fixture.arena[:];field:=read_u32(a,p+0x4D)
 if field&0x7F800000==0x7F800000{return {subject=p}}
 if field>>31!=0||field<0x457A0000 {
  if s.loop_checkpoint==0x006D0980{return {ok=true,subject=p,boundary=0x006D0980}}
  // 006D00EF passes code=-1, severity=0: this call never reads the registry.
  if !loop_apply_single_event(s,table,p,-1,0){return {subject=p}}
  return {ok=true,subject=p}
 }
 players:[2][446]u8;copy(players[0][:],a[p:p+STRIDE])
 tokens:=[2]u32{FIXTURE_BASE+u32(p),0}
 if s.loop_event_registry!=nil&&s.loop_checkpoint!=0x006D0980 {
  staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),4)
  aux,aux_ok:=loop_record(a,read_u32(a,p+0x6D),0x2E)
  if !staff_ok||!aux_ok{return {subject=p}}
  events,valid:=g.action_loop_events({players=players,tokens=tokens,
   record_ids={read_i32(staff,0),0},info2d={i8(aux[0x2D]),0},commands={command,0},
   factors=s.loop_first_risk.factor_bits,kind=s.loop_first_risk.injury_kind,
   severity=s.loop_first_risk.severity,designated=read_u32(a,0xF582),match_mode=a[0x8EA9],
   counter=i16(read_u16(a,0xF639)),match_flag=a[0x8EB5],random=s.model.random,
   precision=s.model.precision},table,s.loop_event_registry)
  if !valid{return {subject=p}}
  copy(a[p:p+STRIDE],events.players[0][:])
  put_u16(a,0xF639,u16(events.counter));a[0x8EB5]=events.match_flag;s.model.random=events.random
  return {ok=true,subject=p}
 }
 // Existing captures without a registry can still execute a no-event return.
 corrected,ok:=g.action_loop_correction({players=players,tokens=tokens,
  designated=read_u32(a,0xF582),side=0,commands={command,0},
  factors=s.loop_first_risk.factor_bits,severity=s.loop_first_risk.severity,
  precision=s.model.precision});if !ok{return {subject=p}}
 selected,valid:=g.action_loop_selection({side=0,tokens=tokens,commands={command,0},
  kind=s.loop_first_risk.injury_kind,severity=corrected.severity,factor=corrected.factors[0],
  match_mode=a[0x8EA9],random=s.model.random,precision=s.model.precision},table)
 if !valid{return {subject=p}}
 s.model.random=selected.random
 if selected.count!=0{return {ok=true,subject=p,boundary=0x006D0980}}
 return {ok=true,subject=p}
}
