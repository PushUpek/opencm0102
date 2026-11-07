package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Actual 006F0E58 selection for the reached kinds 15, 17 and 18.
loop_carrier_selector :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];source:=FIXTURE_BASE+u32(p)
 later15:=!s.loop_carrier_scoped&&read_u32(a,0xFF324)>=14&&s.loop_carrier_values[2]==15
 initial,ok:=g.action_target_initialize({x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),source_present=true,source_token=source,source_side=a[p+0x27],caches={read_u32(a,0xF59E),read_u32(a,0xF5A2)},precision=s.model.precision});if !ok{return {subject=p}}
 s.loop_carrier_selected={}
 winner:g.Action_Target_Winner;flag,out1,out2:u8
 if !initial.early_return {
  bucket:=int(initial.bucket_offset);side:=int(initial.side);count:=int(i8(a[bucket+0x58+side]));if count>11{return {subject=p}}
  for j in 0..<max(0,count){
   q,valid:=link_pointer(a,bucket+side*44+j*4,STRIDE);if !valid{return {subject=p}}
   if i8(a[q+0x19])<0||i8(a[q+0x2B])>=2{continue}
   s.loop_carrier_candidate={source,FIXTURE_BASE+u32(q),0,0,s.loop_carrier_values[2],u32(side),0,0,0}
   if (!s.loop_carrier_scoped&&!later15)||read_u32(a,0xFF324)<8||(s.loop_checkpoint==0x006C8964&&read_u32(a,0xFF324)<13){return {ok=true,subject=p,boundary=0x006C8964}}
   if a[q+0x27]>1{return {subject=p}}
   src,candidate:[446]u8;copy(src[:],a[p:p+STRIDE]);copy(candidate[:],a[q:q+STRIDE])
   flag_at:=0xAA6D+int(a[q+0x27])*0x18E3+int(i8(a[q+0x19]))*8
   factor,factor_ok:=g.action_target_factor({source=src,candidate=candidate,source_token=source,x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),flags=read_u32(a,flag_at),team_flags=read_u32(a,0x9766+side*0x18E3),tactic=role_query(a,0,q),match_byte=a[0x1AB+side],random=s.model.random,precision=s.model.precision},table);if !factor_ok{return {subject=p}}
   s.model.random=factor.random
   s.loop_carrier_candidate={source,FIXTURE_BASE+u32(q),factor.factor,factor.distance,s.loop_carrier_values[2],u32(side),0,0,0}
   if read_u32(a,0xFF324)<9||(s.loop_checkpoint==0x006C8B3C&&(read_u32(a,0xFF324)<14||later15)){return {ok=true,subject=p,boundary=0x006C8B3C}}
   pc:=s.model.precision
   fallback:=u8(19)
   if later15 {
    if read_u32(a,0xFF324)<15{return {ok=true,subject=p,boundary=0x006C8B3C}}
    base:=i32(10);if role_query(a,0,p)==1{base=3}else if read_u16(a,q+0x198)&0x100!=0{base=5}
    gate,gate_ok:=g.action_target_gate({factor=factor.factor,distance=initial.distance,base=base,attribute10a=i8(a[q+0x10A]),attribute10d=i8(a[q+0x10D]),random=s.model.random,precision=s.model.precision},table);if !gate_ok{return {subject=p}}
    s.model.random=gate.random;s.loop_carrier_candidate[6]=gate.threshold;s.loop_carrier_candidate[8]=transmute(u32)gate.result
    if read_u32(a,0xFF324)<16||s.loop_checkpoint==0x006C8DD2{return {ok=true,subject=p,boundary=0x006C8DD2}}
    if !gate.accepted{continue}
    if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006C8DE5{return {ok=true,subject=p,boundary=0x006C8DE5}}
    fallback=33
   } else {
    if role_query(a,0,q)==1{return {ok=true,subject=p,boundary=s.loop_carrier_values[2]==18?u32(0x006C8F49):u32(0x006C8E11)}}
    // Actual kind17/18 branches, zero final selector argument. Keep PC rounding
    // and the double spill before comparing the signed draw plus source104.
    base:=i32(s.loop_carrier_values[2]==18?8:12);if role_query(a,0,p)==1{base=3}else if read_u16(a,q+0x198)&0x100!=0{base=s.loop_carrier_values[2]==18?4:8}
    threshold:=n.sb_sub(n.sb_int(i32(i8(a[q+0x10A]))+i32(i8(a[q+0x10D]))),n.sb_mul(n.action_target_reload(initial.distance),n.sb_f64(0x3fe0000000000000),pc),pc)
    raw:=n.action_direction_double_bits(threshold)
    bound,bound_ok:=n.sb_div(n.sb_int(base),n.action_target_reload(factor.factor),pc);if !bound_ok{return {subject=p}}
    draw,draw_ok:=r.bounded(&s.model.random,table,n.sb_ftol(bound),pc);if !draw_ok{return {subject=p}}
    result:=draw+i32(i8(a[p+0x104]))
    s.loop_carrier_candidate[6]=u32(raw);s.loop_carrier_candidate[7]=u32(raw>>32);s.loop_carrier_candidate[8]=transmute(u32)result
    if read_u32(a,0xFF324)<10||s.loop_checkpoint==0x006C8F0A{return {ok=true,subject=p,boundary=0x006C8F0A}}
    if n.sb_compare(n.sb_int(result),n.sb_f64(raw))>=0{continue}
    if read_u32(a,0xFF324)<72{return {ok=true,subject=p,boundary=0x006C8F1D}}
   }
   role:=role_query(a,0,q);token:=FIXTURE_BASE+u32(q)
   variant,variant_ok:=r.bounded(&s.model.random,table,4,pc);if !variant_ok||variant<0||variant>3{return {subject=p}}
   codes:=[4]u8{42,45,43,46};first_command:=codes[variant]
   cover,ahead,cover_ok:=loop_selector_cover(s,p);if !cover_ok{return {subject=p}}
   keeper:=read_u32(a,0xF58E+int(candidate[0x27])*4);keeper_y:=i8(0)
   if keeper!=0{k,keeper_ok:=loop_record(a,keeper,STRIDE);if !keeper_ok{return {subject=p}};keeper_y=i8(k[0x103])}
   flags,flags_ok:=g.action_target_flags({candidate=candidate,cover=cover,ahead=ahead,flag=flag,keeper_present=keeper!=0,keeper_y=keeper_y,role=role,random=s.model.random,precision=pc},table);if !flags_ok{return {subject=p}}
   flag=flags.flag;s.model.random=flags.random
   relation,relation_ok:=loop_receive_relation(a,q,p)
   score,score_ok:=g.action_target_score({candidate=candidate,source=src,source_present=true,source_matches=read_u32(a,q+0x1A6)==source,flag=flag,command=44,relation=relation,random=s.model.random,precision=pc},table);if !score_ok||(!relation_ok&&score.relation_calls!=0){return {subject=p}}
   s.model.random=score.random
   staff,staff_ok:=loop_record(a,read_u32(a,q+0x69),110);if !staff_ok{return {subject=p}}
   dx:=abs(int(i8(candidate[0x102]))-4);dy:=abs(int(i8(candidate[0x103]))-(candidate[0x27]==1?11:0));if dx>8||dy>11{return {subject=p}}
   distances:=g.DISTANCE_BITS
   tail,tail_ok:=g.action_target_tail({classify={candidate=candidate,base_score=score.score,context_action=u8(s.loop_carrier_values[2]),side=initial.side,first_command=first_command,fallback_command=fallback,bonus_command=score.command,flag=flag,match_state=a[0x8EA9],staff5c=i8(staff[0x5C]),role=role,distance_bits=factor.distance,random=s.model.random,precision=pc},final={match_state=i8(a[0x8EA9]),match_intensity=i8(a[0x8EAA]),match_angle=i16(read_u16(a,0x8ED8)),role=role,distance_bits=distances[dy*9+dx],carrier_present=read_u32(a,0xF582)!=0,carrier_self=read_u32(a,0xF582)==token},current=winner,candidate_token=token},table);if !tail_ok{return {subject=p}}
   s.model.random=tail.random;winner=tail.winner
   if tail.final_called{out1=tail.final.output1;out2=tail.final.output2}
  }
 }
 if winner.player!=0 {
  q:=int(winner.player-FIXTURE_BASE)
  energy,energy_ok:=n.action_selection_effect(read_u32(a,q+0x4D),read_u32(a,q+0xD5),0xBF800000,i16(i8(winner.command)),s.model.precision);if !energy_ok{return {subject=p}}
  put_u32(a,q+0x4D,energy)
 }
 s.loop_carrier_selected={winner.player,u32(u16(winner.score)),u32(winner.command),u32(flag),u32(out1),u32(out2)}
 if read_u32(a,0xFF324)>=72&&winner.player!=0{
  if read_u32(a,0xFF324)<73{return {ok=true,subject=p,boundary=0x006F0E5D}}
  risk:=loop_pair_risk(s,table,p,s.loop_carrier_selected,i16(s.loop_carrier_values[2]));if !risk.ok||risk.boundary!=0{return risk}
  if read_u32(a,0xFF324)<74{return {ok=true,subject=p,boundary=0x006F0E7A}}
  return loop_carrier_contest(s,table,p)
 }
 if s.loop_checkpoint==0x006F0E5D&&(read_u32(a,0xFF324)<72||s.loop_notice_carrier_active)&&((read_u32(a,0xFF324)<14&&(read_u32(a,0xFF324)<7||s.loop_carrier_scoped))||later15){return {ok=true,subject=p,boundary=0x006F0E5D}}
 return loop_carrier_outcome(s,table,p)
}
