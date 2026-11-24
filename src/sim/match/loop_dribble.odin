package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 007139C9 calls0070EC80(player,0), then stores state16 at its return.
loop_dribble :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 s.loop_dribble_values={FIXTURE_BASE+u32(p),0,0x007139D2,0,0}
 if read_u32(a,0xFF324)<30{return {ok=true,subject=p,boundary=0x0070EC80}}
 prefix,ok:=g.action_prefix({field4d=read_u32(a,p+0x4D),source_side=a[p+0x27],source_is_current=read_u32(a,0xF582)==FIXTURE_BASE+u32(p),argument=0,counters={a[0x8D46],a[0x8D47]},roster={precision=s.model.precision},random=s.model.random},table);if !ok{return {subject=p}}
 if !prefix.continuation{s.model.random=prefix.random;put_u16(a,p+0x198,16);return loop_dispatch_finish(s,p)}
 result,valid:=g.action_random_continue(prefix,i16(read_u16(a,p+0x13A)),i16(read_u16(a,p+0x19C)),i8(a[0x8EA9]),s.model.precision,table);if !valid{return {subject=p}}
 s.model.random=result.random;s.loop_dribble_values[3]=result.ebp;s.loop_dribble_values[4]=result.edi
 if read_u32(a,0xFF324)<31{return {ok=true,subject=p,boundary=0x0070ED5F}}
 return loop_dribble_target(s,table,p)
}

// Actual kind16 candidate scoring, reduction and selected-player effect.
loop_dribble_target :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;source:=FIXTURE_BASE+u32(p);s.loop_dribble_selected={}
 initial,ok:=g.action_target_initialize({x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),source_present=true,source_token=source,source_side=a[p+0x27],caches={read_u32(a,0xF59E),read_u32(a,0xF5A2)},precision=pc});if !ok{return {subject=p}}
 if initial.early_return{
  if read_u32(a,0xFF324)<40{return {ok=true,subject=p,boundary=0x0070ED8C}}
  return loop_dribble_post(s,table,p)
 }
 bucket:=int(initial.bucket_offset);side:=int(initial.side);count:=int(i8(a[bucket+0x58+side]));if count>11{return {subject=p}}
 winner:g.Action_Target_Winner;flag,out1,out2:u8
 for j in 0..<max(0,count) {
  token:=read_u32(a,bucket+side*44+j*4);record,valid:=loop_record(a,token,STRIDE);if !valid{return {subject=p}}
  q:=int(token-FIXTURE_BASE);if i8(record[0x19])<0||i8(record[0x2B])>=2{continue}
  src,candidate:[446]u8;copy(src[:],a[p:p+STRIDE]);copy(candidate[:],record)
  role:=role_query(a,0,q);flag_at:=0xAA6D+int(record[0x27])*0x18E3+int(i8(record[0x19]))*8
  factor,good:=g.action_target_factor({source=src,candidate=candidate,source_token=source,x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),flags=read_u32(a,flag_at),team_flags=read_u32(a,0x9766+side*0x18E3),tactic=role,match_byte=a[0x1AB+side],random=s.model.random,precision=pc},table);if !good{return {subject=p}}
  s.model.random=factor.random
  base:=i32(10);if role_query(a,0,p)==1{base=3}else if read_u16(a,q+0x198)&0x100!=0{base=5}
  gate,gate_ok:=g.action_target_gate({factor=factor.factor,distance=factor.distance,base=base,attribute10a=i8(a[q+0x10A]),attribute10d=i8(a[q+0x10D]),random=s.model.random,precision=pc},table);if !gate_ok{return {subject=p}}
  s.model.random=gate.random;if !gate.accepted{continue}
  variant,variant_ok:=r.bounded(&s.model.random,table,4,pc);if !variant_ok||variant<0||variant>3{return {subject=p}}
  codes:=[4]u8{42,45,43,46};first_command:=codes[variant]
  cover,ahead,cover_ok:=loop_selector_cover(s,p);if !cover_ok{return {subject=p}}
  keeper:=read_u32(a,0xF58E+int(record[0x27])*4);keeper_y:=i8(0)
  if keeper!=0{k,keeper_ok:=loop_record(a,keeper,STRIDE);if !keeper_ok{return {subject=p}};keeper_y=i8(k[0x103])}
  flags,flags_ok:=g.action_target_flags({candidate=candidate,cover=cover,ahead=ahead,flag=flag,keeper_present=keeper!=0,keeper_y=keeper_y,role=role,random=s.model.random,precision=pc},table);if !flags_ok{return {subject=p}}
  flag=flags.flag;s.model.random=flags.random
  relation,relation_ok:=loop_receive_relation(a,q,p)
  score,score_ok:=g.action_target_score({candidate=candidate,source=src,source_present=true,source_matches=read_u32(a,q+0x1A6)==source,flag=flag,command=44,relation=relation,random=s.model.random,precision=pc},table);if !score_ok||(!relation_ok&&score.relation_calls!=0){return {subject=p}}
  s.model.random=score.random
  staff,staff_ok:=loop_record(a,read_u32(a,q+0x69),110);if !staff_ok{return {subject=p}}
  dx:=abs(int(i8(record[0x102]))-4);dy:=abs(int(i8(record[0x103]))-(record[0x27]==1?11:0));if dx>8||dy>11{return {subject=p}}
  distances:=g.DISTANCE_BITS
  tail,tail_ok:=g.action_target_tail({classify={candidate=candidate,base_score=score.score,context_action=16,side=initial.side,first_command=first_command,fallback_command=33,bonus_command=score.command,flag=flag,match_state=a[0x8EA9],staff5c=i8(staff[0x5C]),role=role,distance_bits=factor.distance,random=s.model.random,precision=pc},final={match_state=i8(a[0x8EA9]),match_intensity=i8(a[0x8EAA]),match_angle=i16(read_u16(a,0x8ED8)),role=role,distance_bits=distances[dy*9+dx],carrier_present=read_u32(a,0xF582)!=0,carrier_self=read_u32(a,0xF582)==token},current=winner,candidate_token=token},table);if !tail_ok{return {subject=p}}
  s.model.random=tail.random;winner=tail.winner
  if tail.final_called{out1=tail.final.output1;out2=tail.final.output2}
 }
 if winner.player!=0 {
  q:=int(winner.player-FIXTURE_BASE)
  energy,energy_ok:=n.action_selection_effect(read_u32(a,q+0x4D),read_u32(a,q+0xD5),0xBF800000,i16(i8(winner.command)),pc);if !energy_ok{return {subject=p}}
  put_u32(a,q+0x4D,energy)
 }
 s.loop_dribble_selected={winner.player,u32(u16(winner.score)),u32(winner.command),u32(flag),u32(out1),u32(out2)}
 if read_u32(a,0xFF324)<32{return {ok=true,subject=p,boundary=0x0070ED8C}}
 return loop_dribble_post(s,table,p)
}


// NULL winner: actual risk call, counter/score suffix and next commentary ABI.
loop_dribble_post :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];selected:=s.loop_dribble_selected
 if selected[0]!=0{
  if read_u32(a,0xFF324)<34{return {ok=true,subject=p,boundary=0x0070ED8C}}
  risk:=loop_pair_risk(s,table,p,selected,16);if !risk.ok||risk.boundary!=0{return risk}
  if read_u32(a,0xFF324)<35{return {ok=true,subject=p,boundary=0x0070EDA6}}
  return loop_dribble_contest(s,table,p)
 }
 severity,ok:=g.action_severity_prefix(s.model.random,table,s.model.precision);if !ok{return {subject=p}}
 s.loop_severity=severity;s.model.random=severity.random
 represented,valid:=loop_first_risk(s,table,p);if !valid{return {subject=p}};if !represented{return {ok=true,subject=p,boundary=0x006CFEBB}}
 events:=loop_post_risk_events(s,table,p,16)
 if !events.ok||events.boundary!=0{return events}
 players:[2][446]u8;copy(players[0][:],a[p:p+STRIDE]);tokens:=[2]u32{FIXTURE_BASE+u32(p),0}
 staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),110);if !staff_ok{return {subject=p}}
 route,route_ok:=g.action_post_route({players=players,tokens=tokens,winner_score=i16(selected[1]),command=i8(selected[2]),bp=s.loop_dribble_values[3],flag1c=u8(selected[3]),flag2c=0,argument=0,counters={a[0x8D46],a[0x8D47]},match_side=a[0x8EAB],phase=i8(a[0x8EA9]),commentary_context=read_u32(a,0x8F7A),staff5d=i8(staff[0x5D]),random=s.model.random,precision=s.model.precision},table);if !route_ok{return {subject=p}}
 copy(a[p:p+STRIDE],route.players[0][:]);s.model.random=route.random;a[0x8D46]=route.counters[0];a[0x8D47]=route.counters[1];a[0x8EAB]=route.match_side
 if route.returned{put_u16(a,p+0x198,16);return loop_dispatch_finish(s,p)}
 if route.boundary==0x007100CE&&read_u32(a,0xFF324)>=144 {
  // 007100CE notice211D, then007100D3..00710179. The NULL-winner
  // branch has no target busy-byte write at0071014A.
  s.loop_action_message={route.args[0],FIXTURE_BASE,route.args[2],route.args[3],route.args[4],route.args[5],route.args[6],1}
  message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
  side:=int(a[p+0x27]);if side>1{return {subject=p}}
  a[0x8EAB]=u8(side);a[0x8D46+side]+=1
  if i8(a[0x8D46+1-side])>0 {a[0x8D46+1-side]-=10}
  next:=i16(read_u16(a,p+0x19C)+u16(route.bp)-u16(selected[1]))
  put_u16(a,p+0x19C,u16(clamp(next,i16(-200),i16(200))))
  if a[0x8EA9]==255||read_u16(a,p+0x198)==16 {put_u16(a,p+0x198,16);return loop_dispatch_finish(s,p)}
  route.boundary=0x0071019A
 }
 if route.boundary!=0x0071019A{return {ok=true,subject=p,boundary=route.boundary}}
 side,y:=a[p+0x27],i8(a[p+0x103]);code:=u32(0x1F40)
 if role_query(a,0,p)&1==0&&!((side==1&&y<3)||(side==0&&y>8)) {
  candidates:[20]g.Distance_Candidate
  for &candidate,j in candidates{q:=PLAYERS+(int(side)*20+j)*STRIDE;candidate={slot=i8(a[q+0x19]),tactical_word=role_query(a,0,q),busy=a[q+0x2B],x=i8(a[q+0x102]),y=i8(a[q+0x103])}}
  count,count_ok:=g.weighted_nearby_count(candidates,i8(a[p+0x102]),y,1);if !count_ok{return {subject=p}};if count==0{code=0x21DE}
 }
 s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
 if read_u32(a,0xFF324)<33{return {ok=true,subject=p,boundary=0x0071024E}}
 commentary:=loop_commentary_apply(s,table,p,s.loop_action_message);if !commentary.ok||commentary.boundary!=0{return commentary}
 a[0x8EA9]=0;put_u16(a,p+0x198,16)
 return loop_dispatch_finish(s,p)
}
