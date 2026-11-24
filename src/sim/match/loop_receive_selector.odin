package match
import records "../records"
import g "../geometry"
import n "../numeric"
import r "../random"

// Shared selection for reception, the reached shot response and unclaimed balls.
loop_receive_selector :: proc(s:^Match_State,table:[]i32,p:int,shot:^Loop_Shot_Contest=nil,accepting:bool=false,loose_side:i8=-1)->Loop_Off_Ball {
 after_shot:=shot!=nil
 a:=s.fixture.arena[:];pc:=s.model.precision;source:=FIXTURE_BASE+u32(p)
 source_present:=loose_side<0
 if !source_present{source=0}
 return_site:=after_shot?u32(0x007024B9):u32(0x006F72E6)
 context_command:=after_shot?u8(0x6D):u8(s.loop_arrival_values[6])
 if accepting{context_command=0x6C;return_site=0x006C8850}
 if !source_present{context_command=21;s.loop_receive_selected={}}
 initial,ok:=g.action_target_initialize({x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),source_present=source_present,source_token=source,source_side=a[p+0x27],fallback_side=u8(loose_side),caches={read_u32(a,0xF59E),read_u32(a,0xF5A2)},precision=pc});if !ok{return {subject=p}}
 if initial.early_return{
  if !source_present{return {ok=true,subject=p}}
  if accepting{
   s.loop_selector_values={}
   return loop_action_risk(s,table,p)
  }
  return {ok=true,subject=p,boundary=return_site}
 }
 bucket:=int(initial.bucket_offset);side:=int(initial.side);count:=int(i8(a[bucket+0x58+side]));if count>11{return {subject=p}}
 winner:g.Action_Target_Winner;flag,out1,out2:u8
 for j in 0..<max(0,count) {
  token:=read_u32(a,bucket+side*44+j*4);record,valid:=loop_record(a,token,STRIDE);if !valid{return {subject=p}}
  q:=int(token-FIXTURE_BASE);if i8(record[0x19])<0||i8(record[0x2B])>=2{continue}
  src,candidate:[446]u8;copy(candidate[:],record)
  role:=role_query(a,0,q);flag_at:=0xAA6D+int(record[0x27])*0x18E3+int(i8(record[0x19]))*8
  factor:=g.Action_Target_Factor_Result{distance=initial.distance}
  if source_present{
   copy(src[:],a[p:p+STRIDE])
   good:bool
   factor,good=g.action_target_factor({source=src,candidate=candidate,source_token=source,x=i8(a[0x8EA7]),y=i8(a[0x8EA8]),phase=i8(a[0x8EA9]),flags=read_u32(a,flag_at),team_flags=read_u32(a,0x9766+side*0x18E3),tactic=role,match_byte=a[0x1AB+side],random=s.model.random,precision=pc},table);if !good{return {subject=p}}
   s.model.random=factor.random
  }
  first_command,fallback_command:=u8(46),u8(21);bonus_command:=i8(-1);admission_value:=i32(0)
  // 006C880D defaults ahead to 1. Context21 skips the cover calculation at
  // 006C8CEF even when a source exists, so it retains that default as well.
  cover,ahead:=u8(0),u8(1)
  if accepting {
   s.loop_selector_values[9]=u32(initial.side)
   s.loop_selector_values[10]=initial.distance
   s.loop_selector_values[14]=factor.factor
   gate:=loop_selector_gate(s,table,p,q)
   if !gate.ok{return gate}
   if gate.boundary==0{continue}
   if gate.boundary!=0x006C915A{return gate}
   variant,valid_variant:=r.bounded(&s.model.random,table,4,pc);if !valid_variant||variant<0||variant>3{return {subject=p}}
   codes:=[4]u8{42,45,43,46};first_command=codes[variant];fallback_command=34;bonus_command=44
   cover_ok:bool;cover,ahead,cover_ok=loop_selector_cover(s,p);if !cover_ok{return {subject=p}}
  }else if context_command==12||context_command==13 {
   base:=i32(20);if role_query(a,0,p)==1{base=3}else if read_u16(a,q+0x198)&0x100!=0{base=10}
   gate,valid:=g.action_target_gate({factor=factor.factor,distance=initial.distance,base=base,attribute10a=i8(a[q+0x10A]),attribute10d=i8(a[q+0x10D]),random=s.model.random,precision=pc},table);if !valid{return {subject=p}}
   s.model.random=gate.random;if !gate.accepted{continue};admission_value=gate.result
   variant,valid_variant:=r.bounded(&s.model.random,table,4,pc);if !valid_variant||variant<0||variant>3{return {subject=p}}
   codes:=[4]u8{42,45,43,46};first_command=codes[variant];fallback_command=34;bonus_command=44
   cover_ok:bool;cover,ahead,cover_ok=loop_selector_cover(s,p);if !cover_ok{return {subject=p}}
  }else if context_command==21||read_u32(a,0xFF324)>=113&&context_command==46 {
   distance:=n.action_target_reload(initial.distance)
   bound:=i32(0)
   needs_contest:=role==1
   if role==1 {
    central_goal:=record[0x102]==4&&(record[0x103]==0||record[0x103]==11)
    weight:=n.sb_power(n.sb_int(i32(count)),5,pc)
    bound=n.sb_ftol(n.sb_add(n.sb_mul(weight,n.sb_int(i32(i8(record[0x106]))),pc),n.sb_int(central_goal?10:3),pc))
   }else{
    first,draw_ok:=r.bounded(&s.model.random,table,n.sb_compare(distance,n.sb_int(2))<0?i32(100):i32(10),pc);if !draw_ok{return {subject=p}}
    admission_value=first
    needs_contest=n.sb_compare(n.sb_int(first),distance)<=0
    bound=3
    if read_u16(a,q+0x198)&0x100!=0||(source_present&&role_query(a,0,p)==1){bound=1}
   }
   if needs_contest {
    attr,attr_ok:=n.sb_f32(read_u32(a,q+0xAD));if !attr_ok{return {subject=p}}
    second,second_ok:=r.bounded(&s.model.random,table,n.sb_ftol(n.sb_add(attr,attr,pc)),pc);if !second_ok{return {subject=p}}
    //006C8C8E sign-extends DI before the contest draw. Crowded keeper
    //bounds can exceed signed16 even though the fifth-power FTOL is i32.
    third,third_ok:=r.bounded(&s.model.random,table,i32(i16(bound)),pc);if !third_ok{return {subject=p}}
    admission_value=second+i32(i8(a[q+0x10A]))
    if admission_value<=third{continue}
   }
   variant,variant_ok:=r.bounded(&s.model.random,table,5,pc);if !variant_ok{return {subject=p}};bonus_command=variant==0?i8(47):i8(-1)
   if context_command==46{cover_ok:bool;cover,ahead,cover_ok=loop_selector_cover(s,p);if !cover_ok{return {subject=p}}}
  }else if read_u32(a,0xFF324)>=113&&context_command==59 {
   // 006C9366: source keeper uses3; candidate command-bit100 selects20/60.
   base:=i32(60)
   if source_present&&role_query(a,0,p)==1{base=3}else if read_u16(record,0x198)&0x100!=0{base=20}
   raw_factor,valid_factor:=n.sb_f32(factor.factor);if !valid_factor{return {subject=p}}
   quotient,valid_quotient:=n.sb_div(n.sb_int(base),raw_factor,pc);if !valid_quotient{return {subject=p}}
   admission_value,ok=r.bounded(&s.model.random,table,n.sb_ftol(quotient),pc);if !ok{return {subject=p}}
   attributes:=n.sb_int(i32(i8(record[0x10D]))+i32(i8(record[0x10A])))
   threshold,valid_threshold:=loop_stored(n.sb_sub(attributes,n.action_target_reload(initial.distance),pc))
   if !valid_threshold{return {subject=p}}
   if n.sb_compare(n.sb_int(admission_value),threshold)>=0{continue}
   first_command=50;fallback_command=12;bonus_command=50
   // Context59 skips the cover calculation at006C8CE7.
  }else if after_shot {
   keeper_out:=read_u32(a,0xFF324)>=157&&shot.keeper_out!=0
   skip_gate:=false
   if role==1 {
    if !g.position_box_target(initial.side,i8(record[0x102]),i8(record[0x103])){skip_gate=true}
   } else if keeper_out&&record[0x105]!=0 {
    skip_gate=true
   }
   if !skip_gate {
    base:=i32(4)
    if role==1 {
     if a[0x8EB3]!=0{base=5}else if keeper_out{base=6}else{base=30}
    } else if keeper_out {
     base=2
    } else if read_u16(record,0x198)&0x100!=0 {
     base=2
    }
    raw_factor,valid_factor:=n.sb_f32(factor.factor);if !valid_factor{return {subject=p}}
    quotient,valid_quotient:=n.sb_div(n.sb_int(base),raw_factor,pc);if !valid_quotient{return {subject=p}}
    admission_value,ok=r.bounded(&s.model.random,table,n.sb_ftol(quotient),pc);if !ok{return {subject=p}}
    attributes:=n.sb_int(i32(i8(record[0x10D]))+i32(i8(record[0x10A])))
    threshold,valid_threshold:=loop_stored(n.sb_sub(attributes,n.action_target_reload(initial.distance),pc))
    if !valid_threshold{return {subject=p}}
    if n.sb_compare(n.sb_int(admission_value),threshold)>=0{continue}
   }
   if i8(a[0x8EA9])<2 {
    variant,valid_variant:=r.bounded(&s.model.random,table,4,pc);if !valid_variant||variant<0||variant>3{return {subject=p}}
    codes:=[4]u8{42,45,43,46};first_command=codes[variant];fallback_command=34;bonus_command=44
   }else{
    first_command=46;fallback_command=12;bonus_command=46
   }
   cover_ok:bool;cover,ahead,cover_ok=loop_selector_cover(s,p);if !cover_ok{return {subject=p}}
  }else{return {ok=true,subject=p,boundary=0x006C8B3C}}
  s.loop_receive_selector_values={source,token,initial.distance,factor.factor,transmute(u32)admission_value,u32(first_command),u32(u8(bonus_command)),u32(context_command)}
  if loop_receive_checkpoint(s,0x006C8CCC){return {ok=true,subject=p,boundary=0x006C8CCC}}
  keeper:=read_u32(a,0xF58E+int(record[0x27])*4);keeper_y:=i8(0)
  if keeper!=0{k,keeper_ok:=loop_record(a,keeper,STRIDE);if !keeper_ok{return {subject=p}};keeper_y=i8(k[0x103])}
  flags,flags_ok:=g.action_target_flags({candidate=candidate,cover=cover,ahead=ahead,flag=flag,keeper_present=keeper!=0,keeper_y=keeper_y,role=role,random=s.model.random,precision=pc},table);if !flags_ok{return {subject=p}}
  flag=flags.flag;s.model.random=flags.random
  relation,relation_ok:=i16(0),false
  if source_present{relation,relation_ok=loop_receive_relation(a,q,p)}
  score,score_ok:=g.action_target_score({candidate=candidate,source=src,source_present=source_present,source_matches=source_present&&read_u32(a,q+0x1A6)==source,flag=flag,command=i8(s.loop_receive_selector_values[6]),relation=relation,random=s.model.random,precision=pc},table);if !score_ok||(!relation_ok&&score.relation_calls!=0){return {subject=p}}
  s.model.random=score.random
  staff,staff_ok:=loop_record(a,read_u32(a,q+0x69),110);if !staff_ok{return {subject=p}}
  dx:=abs(int(i8(record[0x102]))-4);dy:=abs(int(i8(record[0x103]))-(record[0x27]==1?11:0));if dx>8||dy>11{return {subject=p}}
  distances:=g.DISTANCE_BITS
  tail,tail_ok:=g.action_target_tail({classify={candidate=candidate,base_score=score.score,context_action=context_command,side=initial.side,first_command=first_command,fallback_command=fallback_command,bonus_command=score.command,flag=flag,match_state=a[0x8EA9],staff5c=i8(staff[0x5C]),role=role,distance_bits=factor.distance,random=s.model.random,precision=pc},final={match_state=i8(a[0x8EA9]),match_intensity=i8(a[0x8EAA]),match_angle=i16(read_u16(a,0x8ED8)),role=role,distance_bits=distances[dy*9+dx],carrier_present=read_u32(a,0xF582)!=0,carrier_self=read_u32(a,0xF582)==token},current=winner,candidate_token=token},table);if !tail_ok{return {subject=p}}
  s.model.random=tail.random;winner=tail.winner
  if tail.final_called{out1=tail.final.output1;out2=tail.final.output2}
 }
 if winner.player!=0 {
  q:=int(winner.player-FIXTURE_BASE)
  energy,energy_ok:=n.action_selection_effect(read_u32(a,q+0x4D),read_u32(a,q+0xD5),0xBF800000,i16(i8(winner.command)),pc);if !energy_ok{return {subject=p}}
  put_u32(a,q+0x4D,energy)
 }
 s.loop_receive_selected={winner.player,u32(u16(winner.score)),u32(winner.command),u32(flag),u32(out1),u32(out2)}
 if !source_present{return {ok=true,subject=p}}
 if accepting {
  s.loop_selector_values={}
  if winner.player==0{return loop_action_risk(s,table,p)}
  risk:=loop_pair_risk(s,table,p,s.loop_receive_selected,0x6C);if !risk.ok||risk.boundary!=0{return risk}
  if i32(winner.score)>=i32(i16(read_u16(a,p+0x19C)))+200{return loop_accept_defender(s,table,p)}
  return loop_action_effects(s,table,p,winner.score)
 }
 if after_shot {
  risk:=loop_pair_risk(s,table,p,s.loop_receive_selected,0x6D);if !risk.ok||risk.boundary!=0{return risk}
  if winner.player==0&&read_u32(a,0xFF324)>=110&&!loop_receive_checkpoint(s,return_site) {
   return loop_shot_without_defender(s,table,p,shot^)
  }
  if winner.player!=0&&winner.score>=i16(read_u16(a,p+0x19C)){
   direction:=loop_receive_direction(s,table,p,true)
   if !direction.ok||direction.boundary!=0x007024F9{return direction}
   return loop_shot_after_contest(s,table,p,shot^)
  }
  if winner.player!=0&&read_u32(a,0xFF324)>=110&&!loop_receive_checkpoint(s,return_site){
   return loop_shot_after_contest(s,table,p,shot^,skip_direction=true)
  }
  return {ok=true,subject=p,boundary=return_site}
 }
 if loop_receive_checkpoint(s,0x006F72E6){return {ok=true,subject=p,boundary=0x006F72E6}}
 return loop_receive_risk(s,table,p)
}

// Direct 005408C0 classes whose complete dependencies are already captured.
loop_receive_relation :: proc(a:[]u8,candidate,source:int)->(i16,bool) {
 // 006C95DF passes source staff before candidate staff to 005407E0.
 q,p:=candidate,source
 if read_u32(a,0xFF324)>=110{q,p=p,q}
 first,ok:=loop_record(a,read_u32(a,q+0x69),110);if !ok{return 0,false}
 second,valid:=loop_record(a,read_u32(a,p+0x69),110);if !valid{return 0,false}
 field:=0
 if read_u32(first,0x39)!=0&&read_u32(first,0x39)==read_u32(second,0x39){field=11
 }else if read_u32(first,0x1A)==read_u32(second,0x1A){field=9
 }else{return loop_carrier_relation(a,first,second)}
 info,info_ok:=loop_record(a,read_u32(first,0x61),64);if !info_ok{return 0,false}
 return i16(read_u16(info,field)),true
}

// Raw-state adapter for 006CB780 and the own-team ahead count used by kind13.
loop_selector_cover :: proc(s:^Match_State,p:int)->(cover,ahead:u8,ok:bool){
 a:=s.fixture.arena[:];side:=a[p+0x27];if side>1{return}
 input:g.Action_Target_Cover_Input;input.precision=s.model.precision;copy(input.source[:],a[p:p+STRIDE])
 for &player,j in input.players{q:=PLAYERS+j*STRIDE;copy(player[:],a[q:q+STRIDE]);slot:=i8(a[q+0x19]);team:=a[q+0x27];if slot>=0&&slot<=10&&team<=1&&read_u32(a,q+0x19E)!=0{input.roles[team][slot]=role_query(a,0,q)}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);index:=203+(4-int(x))*24+int(side==0?i8(11):i8(0))-int(y);if index<0||index>=407{return}
 input.goal_angle=s.model.angles[index];cell,valid:=grid_cell(a,0,x,y);if !valid{return}
 input.bucket_count=i8(a[cell+0x58+int(side==0)])
 result,valid_cover:=g.action_target_cover(input);if !valid_cover{return};cover=result.value
 for j in int(side)*20..<int(side)*20+20{q:=PLAYERS+j*STRIDE;if i8(a[q+0x19])<0{continue};py:=i8(a[q+0x103]);if (side==1&&py<y)||(side==0&&py>y){ahead+=1}}
 ok=true;return
}

// Opposing clubs/nations: reuse the independently checked005408C0 relation
// classification with the captured raw clubs, nation IDs and staff limit.
loop_carrier_relation :: proc(a:[]u8,first,second:[]u8)->(i16,bool) {
 info,ok:=loop_record(a,read_u32(first,0x61),16);if !ok{return 0,false}
 i:=records.Player_Rating_Input{coach_present=true,relation9=i16(read_u16(info,9)),relation11=i16(read_u16(info,11)),relation13=i16(read_u16(info,13)),player_club=read_u32(first,0x39),coach_club=read_u32(second,0x39),player_nation=read_u32(first,0x1A),coach_nation=read_u32(second,0x1A),coach_secondary=read_u32(second,0x1E),partner_id=read_u32(second,0)}
 if i.player_club!=0{club,valid:=loop_record(a,i.player_club,0x57);if !valid{return 0,false};i.player_country=read_u32(club,0x53)}
 if i.coach_club!=0{club,valid:=loop_record(a,i.coach_club,0x82);if !valid{return 0,false};i.coach_country=read_u32(club,0x53);i.coach_club_rating=i16(read_u16(club,0x80))}
 if read_u32(a,0xFF170)==0x3154414E {
  i.eligibility_present=true;i.staff_limit=read_u32(a,0xFF174)
  for &value,j in i.nation_ids{value=read_u32(a,0xFF178+j*4)}
  tokens:=[4]u32{i.player_nation,i.coach_nation,i.coach_secondary,i.player_country};ids:[4]u32
  for token,j in tokens{if token!=0{nation,valid:=loop_record(a,token,4);if !valid{return 0,false};ids[j]=read_u32(nation,0)}}
  i.player_nation_id=ids[0];i.coach_nation_id=ids[1];i.coach_secondary_id=ids[2];i.player_country_id=ids[3]
 }
 return records.player_rating_relation(i)
}
