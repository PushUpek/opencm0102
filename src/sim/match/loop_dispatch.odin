package match
import g "../geometry"

loop_dispatch :: proc(s:^Match_State,table:[]i32,p:int,mode:u8)->Loop_Off_Ball{
 a:=s.fixture.arena[:];side:=int(a[p+0x27]);if side>1{return {subject=p}}
 s.loop_dispatch_frame={};frame:=s.loop_dispatch_frame[:]
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);distance,valid:=g.pitch_distance(x,y,4,side==0 ? 11 : 0);if !valid{return {subject=p}}
 put_u32(frame,0x18,transmute(u32)distance)
 frame[0x88]=255
 state:=a[0x8EB2]
 if state==3&&read_u32(a,0xFF324)>=110{return loop_dispatch_throwin_choice(s,table,p,52)}
 if state==2&&read_u32(a,0xFF320)>=3{return loop_dispatch_throwin_choice(s,table,p)}
 if state==4&&read_u32(a,0xFF324)>=110&&s.loop_checkpoint!=0x00710AAF{return loop_dispatch_throwin_choice(s,table,p,90)}
 if state==6&&read_u32(a,0xFF324)>=95&&s.loop_checkpoint!=0x00710AAF{
  if x>=2&&x<=6&&f64(distance)<3.1{
   if s.loop_checkpoint==0x00710E14{return {ok=true,subject=p,boundary=0x00710E14}}
   return loop_dispatch_free_kick(s,table,p,distance)
  }
  return loop_dispatch_throwin_choice(s,table,p,55,true)
 }
 if state==7&&read_u32(a,0xFF324)>=50{return loop_dispatch_throwin_choice(s,table,p,55)}
 if state>=2&&state<=7{return {ok=true,subject=p,boundary=0x00710AAF}}
 if state==8 {a[0x8EB2]=0}
 distances:[108]f32;for bits,j in g.DISTANCE_BITS {distances[j]=transmute(f32)bits}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision,stop_before=s.loop_checkpoint}
 prologue,ok:=default_prologue(a,p,mode,distances[:],nil,&source);if !ok{return {subject=p}}
 frame[0x74]=prologue.cell;frame[0x36]=u8(prologue.lane)
 if prologue.has_distance {put_u32(frame,0x90,prologue.distance_bits)}
 frame[0x53]=u8(prologue.count)
 goal,goal_ok:=link_goal(s,p);if !goal_ok{return {subject=p}};frame[0x68]=goal
 minimum,minimum_ok:=loop_selected_minimum(a,int(side==0),x,y);if !minimum_ok{return {subject=p}}
 put_u32(frame,0x60,transmute(u32)minimum)
 candidates:[20]g.Distance_Candidate
 for &c,j in candidates {q:=PLAYERS+(int(side==0)*20+j)*STRIDE;c={slot=i8(a[q+0x19]),tactical_word=role_query(a,0,q),busy=a[q+0x2B],x=i8(a[q+0x102]),y=i8(a[q+0x103])}}
 weighted,weighted_ok:=g.weighted_nearby_count(candidates,x,y,1);if !weighted_ok{return {subject=p}}
 frame[0x2F]=weighted
 cached,keeper_ok:=loop_keeper(a,int(side==0));if !keeper_ok{return {subject=p}}
 s.loop_dispatch_cached=(cached-PLAYERS)/STRIDE
 if s.loop_checkpoint==0x007110BB {return {ok=true,subject=p,boundary=0x007110BB}}
 return loop_dispatch_pressure(s,table,p,mode)
}


loop_dispatch_pressure :: proc(s:^Match_State,table:[]i32,p:int,mode:u8)->Loop_Off_Ball{
 a:=s.fixture.arena[:];side:=int(a[p+0x27])
 meta,meta_ok:=loop_record(a,read_u32(a,0x4792),80);if !meta_ok{return {subject=p}}
 pressure:=g.Pressure_Input{subject_index=u8((p-PLAYERS)/STRIDE),list_present=true,precision=s.model.precision}
 for &player,j in pressure.players{
  q:=PLAYERS+j*STRIDE;copy(player[:],a[q:q+STRIDE])
  put_u32(player[:],0x19E,u32(read_u32(a,q+0x19E)!=0))
  for k in 0..<max(0,int(i8(player[0x101]))){
   if k>=4{return {subject=p}}
   ptr:=read_u32(a,q+0x1AE+k*4);if ptr<FIXTURE_BASE+PLAYERS||(ptr-FIXTURE_BASE-PLAYERS)%STRIDE!=0||(ptr-FIXTURE_BASE-PLAYERS)/STRIDE>=40{return {subject=p}}
   put_u32(player[:],0x1AE+k*4,(ptr-FIXTURE_BASE-PLAYERS)/STRIDE+1)
  }
 }
 for team in 0..<2{
  role_table,role_ok:=loop_record(a,read_u32(a,0x8EBC+team*4),22);if !role_ok{return {subject=p}}
  for &word,j in pressure.tactics[team]{word=read_u16(role_table,j*2)}
  for &bits,j in pressure.roles[team]{bits=a[0x91E2+team*TACTIC_FLAGS_STRIDE+ROLE_BITS_OFFSET+j]}
 }
 cell,cell_ok:=grid_cell(a,0,i8(a[p+0x102]),i8(a[p+0x103]));if !cell_ok{return {subject=p}}
 opponent:=int(side==0);pressure.count=i8(a[cell+0x58+opponent])
 if pressure.count>11{return {subject=p}}
 for j in 0..<max(0,int(pressure.count)){
  pointer:=read_u32(a,cell+opponent*44+j*4)
  if pointer<FIXTURE_BASE+PLAYERS||(pointer-FIXTURE_BASE-PLAYERS)%STRIDE!=0||(pointer-FIXTURE_BASE-PLAYERS)/STRIDE>=40{return {subject=p}}
  pressure.candidates[j]=u8((pointer-FIXTURE_BASE-PLAYERS)/STRIDE)
 }
 s.loop_dispatch_frame[0x2BC]=mode
 input:=g.Decision_Input{pressure=pressure,score={side=u8(side),mode=0,home=a[0xF5BD],away=a[0xF5F3],previous_home=meta[0x4B],previous_away=meta[0x4C],fixture_type=i16(read_u16(meta,0x30)),flags=read_u16(meta,0x38),period=i16(read_u16(a,0x8ED4))},match_flag=a[0x8EA9],cached=i32(s.loop_dispatch_cached),frame=s.loop_dispatch_frame,random=s.model.random}
 result,ok:=g.decision_step(input,table);if !ok{return {subject=p}}
 s.loop_pressure=result;s.loop_dispatch_frame=result.frame;s.model.random=result.random
 put_u16(a,p+0x29,result.player_29)
 boundary:=u32(result.exit_id==1 ? 0x00711339 : 0x007111F9)
 if s.loop_checkpoint==boundary || !s.loop_choice_known{return {ok=true,subject=p,boundary=boundary}}
 return loop_dispatch_choice(s,table,p,mode)
}


Loop_Choice_Source :: struct{present,class_present:bool,class_id:i32,source_trait:i8,relations:g.Choice_Relations}
Loop_Choice_Context :: struct{model:g.Choice_Caller_Input,sources:[40]Loop_Choice_Source,commentary:g.Commentary_Dictionary,commentary_present:bool,free_kick_takers:[][4]i32,corner_takers:[][4]i32,calendar_blocks:[][2]u32,calendar_unknown:bool}
loop_dispatch_choice :: proc(s:^Match_State,table:[]i32,p:int,mode:u8)->Loop_Off_Ball{
 a:=s.fixture.arena[:];config:=s.loop_choice_context.model
 subject:=(p-PLAYERS)/STRIDE;if subject<0||subject>=40{return {subject=p}}
 for &player,j in config.players{
  q:=PLAYERS+j*STRIDE;copy(player.data[:],a[q:q+STRIDE])
  if pointer:=read_u32(a,q+0x6D);pointer!=0{aux,ok:=loop_record(a,pointer,70);if !ok{return {subject=p}};player.aux30=i8(aux[0x30]);player.aux3b=i8(aux[0x3B])}
 }
 for side in 0..<2 {
  roles,ok:=loop_record(a,read_u32(a,0x8EBC+side*4),22);if !ok{return {subject=p}}
  for &role,j in config.tactics[side]{role=read_u16(roles,j*2)}
  for &flags,j in config.flags[side]{at:=0xAA6D+side*0x18E3+(j-128)*8;flags=u64(read_u32(a,at))|u64(read_u32(a,at+4))<<32}
  config.match_tactics[side]=read_u32(a,0x9766+side*0x18E3)
  meta,meta_ok:=loop_record(a,read_u32(a,0x4792),80);if !meta_ok{return {subject=p}}
  config.external[side].mode=i32(meta[0x40+side]==0)
 }
 cells:=arena_cells(a);if !cells.ok{return {subject=p}};config.cells=cells.cells
 config.subject=u8(subject);config.match_side=a[0x8EAE];config.state=i8(a[0x8EA9]);config.line_af=a[0x8EAF];config.line_b0=a[0x8EB0];config.match_angle=i16(read_u16(a,0x8ED8));config.angles=s.model.angles
 source:=s.loop_choice_context.sources[subject];if !source.present{return {subject=p}}
 config.class_present=source.class_present;config.class_id=source.class_id;config.source_trait=source.source_trait;config.relations=source.relations
 config.random=s.model.random;config.precision=s.model.precision
 result,ok:=g.decision_choice_followup({choice=config,frame=s.loop_dispatch_frame,pressure_count=s.loop_pressure.pressure_count,mode4=mode==4,roster_base=FIXTURE_BASE+PLAYERS},table)
 if !ok{return {subject=p}}
 s.loop_dispatch_frame=result.frame;s.loop_choice_result=result;s.model.random=result.random;put_u16(a,p+0x29,result.player_29)
 if result.choice_called{a[0x8EB2]=result.choice.match_flag}
 if s.loop_checkpoint==0x00711370 {return {ok=true,subject=p,boundary=0x00711370}}
 gate,valid:=g.decision_tactic_gate({opponent_tactic=result.opponent_tactic,side=a[p+0x27],x=i8(a[p+0x102]),y=i8(a[p+0x103]),attribute=i8(a[p+0x106]),bl=s.loop_pressure.bl,frame=s.loop_dispatch_frame,random=s.model.random,precision=s.model.precision},table)
 if !valid{return {subject=p}}
 s.loop_dispatch_frame=gate.frame;s.model.random=gate.random
 if s.loop_checkpoint==0x00711442 {return {ok=true,subject=p,boundary=0x00711442}}
 config.random=s.model.random;copy(config.players[subject].data[:],a[p:p+STRIDE])
 cached:[2]u32
 for &token,side in cached {pointer:=read_u32(a,0xF59E+side*4);if pointer!=0{q,ok:=link_pointer(a,0xF59E+side*4,STRIDE);if !ok{return {subject=p}};token=u32((q-PLAYERS)/STRIDE+1)}}
 action,action_ok:=g.decision_action_score({choice=config,cached=cached,weather=i8(a[0x4756]),pitch=i8(a[1]),frame=gate.frame,bl=gate.bl},table)
 if !action_ok{return {subject=p}}
 for j in 0..<40 {copy(a[PLAYERS+j*STRIDE:PLAYERS+(j+1)*STRIDE],action.players[j][:])}
 for token,side in action.cached {if token>40{return {subject=p}};pointer:u32;if token!=0{pointer=FIXTURE_BASE+PLAYERS+(token-1)*STRIDE};put_u32(a,0xF59E+side*4,pointer)}
 s.loop_dispatch_frame=action.frame;s.model.random=action.random
 if s.loop_checkpoint==0x007116A7 {return {ok=true,subject=p,boundary=0x007116A7}}
 margin,margin_ok:=g.decision_score_margin({side=a[p+0x27],match_byte=a[0x1AB+int(a[p+0x27])],has_match=read_u32(a,p+0x19E)!=0,slot=i8(a[p+0x19]),tactics=config.tactics,record5b=source.source_trait,source100=a[p+0x100],frame=s.loop_dispatch_frame,random=s.model.random,precision=s.model.precision},table)
 if !margin_ok{return {subject=p}}
 a[p+0x100]=margin.source100;s.loop_dispatch_frame=margin.frame;s.model.random=margin.random
 if s.loop_checkpoint==0x00711761 {return {ok=true,subject=p,boundary=0x00711761}}
 cached_player:[446]u8
 if s.loop_dispatch_cached>=0 {q:=PLAYERS+s.loop_dispatch_cached*STRIDE;copy(cached_player[:],a[q:q+STRIDE])}
 current:[446]u8;copy(current[:],a[p:p+STRIDE]);cell,cell_ok:=grid_cell(a,0,i8(a[p+0x102]),i8(a[p+0x103]));if !cell_ok{return {subject=p}}
 distance,distance_ok:=g.decision_distance_adjust({source=current,cached=cached_player,has_cached=s.loop_dispatch_cached>=0,state=i8(a[0x8EA9]),opponent_count=i8(a[cell+0x58+int(a[p+0x27]==0)]),frame=s.loop_dispatch_frame,bl=action.bl,random=s.model.random,precision=s.model.precision},table)
 if !distance_ok{return {subject=p}}
 s.loop_dispatch_frame=distance.frame;s.model.random=distance.random
 if s.loop_checkpoint==0x007118EA {return {ok=true,subject=p,boundary=0x007118EA}}
 staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),110);if !staff_ok{return {subject=p}}
 meta,meta_ok:=loop_record(a,read_u32(a,0x4792),80);if !meta_ok{return {subject=p}}
 side:=a[p+0x27]
 late,late_ok:=g.decision_late_gate({source=current,state=i8(a[0x8EA9]),clock=i16(read_u16(a,0x8ED0)),record5c=i8(staff[0x5C]),frame=s.loop_dispatch_frame,ebx=u32(distance.bl),eligibility={graph=config.external[side],calendar_blocks=s.loop_choice_context.calendar_blocks,calendar_unknown=s.loop_choice_context.calendar_unknown,side=side,fixture_type=meta[0x3A],fixture_byte=meta[0x40],side_state={a[0x1AB],a[0x1AC]},side_flags=config.match_tactics},score={side=side,mode=1,home=a[0xF5BD],away=a[0xF5F3],previous_home=meta[0x4B],previous_away=meta[0x4C],fixture_type=i16(read_u16(meta,0x30)),flags=read_u16(meta,0x38),period=i16(read_u16(a,0x8ED4))},random=s.model.random,precision=s.model.precision},table)
 // Missing calendar blocks are rejected by the existing eligibility model if reached.
 if !late_ok{return {subject=p}}
 s.loop_dispatch_frame=late.frame;s.model.random=late.random
 if late.exit_address!=0x00711A87{return {ok=true,subject=p,boundary=late.exit_address}}
 if s.loop_checkpoint==0x00711A87{return {ok=true,subject=p,boundary=0x00711A87}}
 normal,normal_ok:=g.decision_normal_continuation({source=current,frame=s.loop_dispatch_frame,tactics=config.tactics,precision=s.model.precision})
 if !normal_ok{return {subject=p}}
 s.loop_dispatch_frame=normal.frame
 if s.loop_checkpoint==0x00711B1A{return {ok=true,subject=p,boundary=0x00711B1A}}
 keeper:=loop_dispatch_keeper(s,table,p);if !keeper.ok||keeper.boundary!=0{return keeper}
 if s.loop_checkpoint==0x00711D32{return {ok=true,subject=p,boundary=0x00711D32}}
 post:=loop_dispatch_post_keeper(s,table,p);if !post.ok||post.boundary!=0||post.terminal{return post}
 if s.loop_checkpoint==0x00711F38{return {ok=true,subject=p,boundary=0x00711F38}}
 lane:=loop_dispatch_lane(s,table,p);if !lane.ok||lane.boundary!=0{return lane}
 if s.loop_checkpoint==0x0071217D{return {ok=true,subject=p,boundary=0x0071217D}}
 neighbor:=loop_dispatch_neighbor_entry(s,table,p);if !neighbor.ok||neighbor.boundary!=0{return neighbor}
 if s.loop_checkpoint==0x00712292{return {ok=true,subject=p,boundary=0x00712292}}
 chosen:=loop_dispatch_neighbor(s,table,p);if !chosen.ok||chosen.boundary!=0{return chosen}
 if s.loop_checkpoint==0x007122CB{return {ok=true,subject=p,boundary=0x007122CB}}
 resolved:=loop_dispatch_neighbor_resolve(s,p);if !resolved.ok||resolved.boundary!=0{return resolved}
 if s.loop_checkpoint==0x00712559{return {ok=true,subject=p,boundary=0x00712559}}
 score:=loop_dispatch_random_score(s,table,p);if !score.ok||score.boundary!=0{return score}
 if s.loop_checkpoint==0x007126EE{return {ok=true,subject=p,boundary=0x007126EE}}
 score_gate:=loop_dispatch_score_gate(s,table,p);if !score_gate.ok||score_gate.boundary!=0{return score_gate}
 if !s.loop_score_zero&&s.loop_checkpoint==0x0071294B{return {ok=true,subject=p,boundary=0x0071294B}}
 if !s.loop_score_zero {score_flags:=loop_dispatch_score_flags(s,table,p);if !score_flags.ok||score_flags.boundary!=0{return score_flags}}
 if s.loop_checkpoint==0x00712C91&&(read_u32(a,0xFF324)==0||s.loop_score_zero){return {ok=true,subject=p,boundary=0x00712C91}}
 direction:=loop_dispatch_direction(s,table,p);if !direction.ok||direction.boundary!=0{return direction}
 if s.loop_checkpoint==0x00712D28{return {ok=true,subject=p,boundary=0x00712D28}}
 final_margin:=loop_dispatch_final_margin(s,p);if !final_margin.ok||final_margin.boundary!=0{return final_margin}
 if s.loop_checkpoint==0x00712DDA{return {ok=true,subject=p,boundary=0x00712DDA}}
 late_random:=loop_dispatch_late_random(s,table,p);if !late_random.ok||late_random.boundary!=0{return late_random}
 if s.loop_checkpoint==0x007130A9&&(!s.loop_checkpoint_strong||s.loop_strong_seen){return {ok=true,subject=p,boundary=0x007130A9}}
 rank:=loop_dispatch_rank(s,table,p);if !rank.ok||rank.boundary!=0||rank.terminal{return rank}
 if s.loop_checkpoint==0x00713333{return {ok=true,subject=p,boundary=0x00713333}}
 pick:=loop_dispatch_pick(s,table,p);if !pick.ok||pick.boundary!=0{return pick}
 if s.loop_checkpoint==0x0071345C{return {ok=true,subject=p,boundary=0x0071345C}}
 route:=loop_dispatch_action_route(s,table,p)
 if route.terminal{return route}
 //00713741 forces shot choice3 after action3B, before the case switch.
 if route.boundary==0x00713769&&read_u32(a,0xFF324)>=136&&s.loop_checkpoint!=0x00713769&&u8(s.loop_dispatch_rank)==3{return loop_dispatch_route(s,table,p,3)}
 if route.boundary==0x0071353C&&s.loop_checkpoint!=0x0071353C{return loop_dispatch_direct(s,table,p)}
 if !route.ok||route.boundary!=0{return route}
 if s.loop_checkpoint==0x007137B1{return {ok=true,subject=p,boundary=0x007137B1}}
 return loop_dispatch_action_call(s,table,p)
}
