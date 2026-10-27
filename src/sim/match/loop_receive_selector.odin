package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Receiver caller 006F72E1, through the first admitted command-21 candidate.
loop_receive_selector :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;source:=FIXTURE_BASE+u32(p)
 initial,ok:=g.action_target_initialize({x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),source_present=true,source_token=source,source_side=a[p+0x27],caches={read_u32(a,0xF59E),read_u32(a,0xF5A2)},precision=pc});if !ok{return {subject=p}}
 if initial.early_return{return {ok=true,subject=p,boundary=0x006F72E6}}
 bucket:=int(initial.bucket_offset);side:=int(initial.side);count:=int(i8(a[bucket+0x58+side]));if count>11{return {subject=p}}
 winner:g.Action_Target_Winner;flag,out1,out2:u8
 for j in 0..<max(0,count) {
  token:=read_u32(a,bucket+side*44+j*4);record,valid:=loop_record(a,token,STRIDE);if !valid{return {subject=p}}
  q:=int(token-FIXTURE_BASE);if i8(record[0x19])<0||i8(record[0x2B])>=2{continue}
  src,candidate:[446]u8;copy(src[:],a[p:p+STRIDE]);copy(candidate[:],record)
  role:=role_query(a,0,q);flag_at:=0xAA6D+int(record[0x27])*0x18E3+int(i8(record[0x19]))*8
  factor,good:=g.action_target_factor({source=src,candidate=candidate,source_token=source,x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),flags=read_u32(a,flag_at),team_flags=read_u32(a,0x9766+side*0x18E3),tactic=role,match_byte=a[0x1AB+side],random=s.model.random,precision=pc},table);if !good{return {subject=p}}
  s.model.random=factor.random
  if s.loop_arrival_values[6]!=0x15{return {ok=true,subject=p,boundary=0x006C8B3C}}
  if role==1{return {ok=true,subject=p,boundary=0x006C8B70}}
  distance:=n.action_target_reload(initial.distance)
  first,draw_ok:=r.bounded(&s.model.random,table,n.sb_compare(distance,n.sb_int(2))<0?i32(100):i32(10),pc);if !draw_ok{return {subject=p}}
  admission_value:=first
  // 006C8C32 rejects the simple admission when draw <= distance.
  if n.sb_compare(n.sb_int(first),distance)<=0 {
   bound:=i32(3);if read_u16(a,q+0x198)&0x100!=0||role_query(a,0,p)==1{bound=1}
   attr,attr_ok:=n.sb_f32(read_u32(a,q+0xAD));if !attr_ok{return {subject=p}}
   second,second_ok:=r.bounded(&s.model.random,table,n.sb_ftol(n.sb_add(attr,attr,pc)),pc);if !second_ok{return {subject=p}}
   third,third_ok:=r.bounded(&s.model.random,table,bound,pc);if !third_ok{return {subject=p}}
   admission_value=second+i32(i8(a[q+0x10A]))
   if admission_value<=third{continue}
  }
  variant,variant_ok:=r.bounded(&s.model.random,table,5,pc);if !variant_ok{return {subject=p}}
  s.loop_receive_selector_values={source,token,initial.distance,factor.factor,transmute(u32)admission_value,46,variant==0?u32(47):u32(255),21}
  if s.loop_checkpoint==0x006C8CCC{return {ok=true,subject=p,boundary=0x006C8CCC}}
  keeper:=read_u32(a,0xF58E+int(record[0x27])*4);keeper_y:=i8(0)
  if keeper!=0{k,keeper_ok:=loop_record(a,keeper,STRIDE);if !keeper_ok{return {subject=p}};keeper_y=i8(k[0x103])}
  flags,flags_ok:=g.action_target_flags({candidate=candidate,flag=flag,keeper_present=keeper!=0,keeper_y=keeper_y,role=role,random=s.model.random,precision=pc},table);if !flags_ok{return {subject=p}}
  flag=flags.flag;s.model.random=flags.random
  relation,relation_ok:=loop_receive_relation(a,q,p)
  score,score_ok:=g.action_target_score({candidate=candidate,source=src,source_present=true,source_matches=read_u32(a,q+0x1A6)==source,flag=flag,command=i8(s.loop_receive_selector_values[6]),relation=relation,random=s.model.random,precision=pc},table);if !score_ok||(!relation_ok&&score.relation_calls!=0){return {subject=p}}
  s.model.random=score.random
  staff,staff_ok:=loop_record(a,read_u32(a,q+0x69),110);if !staff_ok{return {subject=p}}
  dx:=abs(int(i8(record[0x102]))-4);dy:=abs(int(i8(record[0x103]))-(record[0x27]==1?11:0));if dx>8||dy>11{return {subject=p}}
  distances:=g.DISTANCE_BITS
  tail,tail_ok:=g.action_target_tail({classify={candidate=candidate,base_score=score.score,context_action=21,side=initial.side,first_command=46,fallback_command=21,bonus_command=score.command,flag=flag,match_state=a[0x8EA9],staff5c=i8(staff[0x5C]),role=role,distance_bits=factor.distance,random=s.model.random,precision=pc},final={match_state=i8(a[0x8EA9]),match_intensity=i8(a[0x8EAA]),match_angle=i16(read_u16(a,0x8ED8)),role=role,distance_bits=distances[dy*9+dx],carrier_present=read_u32(a,0xF582)!=0,carrier_self=read_u32(a,0xF582)==token},current=winner,candidate_token=token},table);if !tail_ok{return {subject=p}}
  s.model.random=tail.random;winner=tail.winner
  if tail.final_called{out1=tail.final.output1;out2=tail.final.output2}
 }
 if winner.player!=0 {
  q:=int(winner.player-FIXTURE_BASE)
  energy,energy_ok:=n.action_selection_effect(read_u32(a,q+0x4D),read_u32(a,q+0xD5),0xBF800000,i16(i8(winner.command)),pc);if !energy_ok{return {subject=p}}
  put_u32(a,q+0x4D,energy)
 }
 s.loop_receive_selected={winner.player,u32(u16(winner.score)),u32(winner.command),u32(flag),u32(out1),u32(out2)}
 if s.loop_checkpoint==0x006F72E6{return {ok=true,subject=p,boundary=0x006F72E6}}
 return loop_receive_risk(s,table,p)
}

// Direct 005408C0 classes whose complete dependencies are already captured.
loop_receive_relation :: proc(a:[]u8,q,p:int)->(i16,bool) {
 first,ok:=loop_record(a,read_u32(a,q+0x69),110);if !ok{return 0,false}
 second,valid:=loop_record(a,read_u32(a,p+0x69),110);if !valid{return 0,false}
 field:=0
 if read_u32(first,0x39)!=0&&read_u32(first,0x39)==read_u32(second,0x39){field=11
 }else if read_u32(first,0x1A)==read_u32(second,0x1A){field=9
 }else{return 0,false}
 info,info_ok:=loop_record(a,read_u32(first,0x61),64);if !info_ok{return 0,false}
 return i16(read_u16(info,field)),true
}
