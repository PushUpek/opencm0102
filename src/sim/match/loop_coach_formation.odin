package match
import g "../geometry"
import n "../numeric"
import r "../random"
import l "../../legacy/match"

//006E1AA0/006E0230, full11-player formation comparison without a manager.
//Raw banks/statistics/source rows are bound by the same held-entry134 input.
loop_coach_choose_formation :: proc(s:^Match_State,table:[]i32,side:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];team_at:=0x9032+side*0xD0
 if read_u32(a,0xFF900)!=0x31424D46{return {ok=true,boundary=0x006E0230}}
 has_manager:=read_u32(a,team_at+0x1B)!=0||read_u32(a,team_at+0x1F)!=0
 if has_manager&&(read_u32(a,0xFF324)<157||read_u32(a,0xFF938)!=0x32424D46){return {ok=true,boundary=0x006E0230}}
 manager_bytes:[70]u8
 preferred_ids:[10]u32
 manager_present:=false
 if has_manager {
  if token:=read_u32(a,team_at+0x1F);token!=0 {
   mgr,mgr_ok:=loop_record(a,token,70);if !mgr_ok{return {ok=true,boundary=0x006E0230}}
   copy(manager_bytes[:],mgr);manager_present=true
   for k in 0..<10{preferred_ids[k]=read_u32(a,0xFF93C+k*4)}
  }
 }
 tactic_at:=0x91E2+side*0x18E3
 if read_u32(a,team_at+0x2B)!=FIXTURE_BASE+u32(tactic_at)||read_u32(a,team_at+0x12)!=FIXTURE_BASE{return {}}
 saved:=s.loop_coach;defer{s.loop_coach=saved}
 s.loop_coach={team=FIXTURE_BASE+u32(team_at),positions=1,policy=0x8C1}
 c:=&s.loop_coach
 for j in 0..<20{
  p:=PLAYERS+(side*20+j)*STRIDE
  if i8(a[p+0x19])>=0{c.candidates[c.count]=read_u32(a,p+0x69);c.count+=1}
 }
 if c.count!=11{return {ok=true,boundary=0x006E1AD3}}
 //006DF460 has its own frame. Reuse the port on an own-state copy so its
 //temporary rating fields cannot overwrite the enclosing restart frame.
 style_state:=new(Match_State);style_state^=s^;defer free(style_state)
 style_state.loop_restart_team=FIXTURE_BASE+u32(team_at)
 style_step:=loop_restart_rating_entry(style_state,team_at)
 if !style_step.ok||style_step.boundary!=0x006C56C6{return style_step}
 if style_state.model.random!=s.model.random||style_state.fixture.arena!=s.fixture.arena{return {ok=true,boundary=0x006DF460}}
 style:=style_state.loop_restart_tactical_result
 club,club_ok:=loop_record(a,read_u32(a,team_at+0x2F),581);if !club_ok{return {}}
 denominator:=max(i32(2000),i32(i16(read_u16(club,0x80)))*8)
 ratings:[7][5]i32
 for band in 0..<7{for column in 0..<5{
  if band==0&&column!=2{continue}
  c.roles[0]=u16(1)<<uint(band)
  if band!=0{c.roles[0]|=u16(0x80)<<uint(column)}
  best,second:=i32(-10000),i32(-10000)
  for candidate in 0..<c.count{
   input,valid:=loop_coach_rating_input(s,candidate,0);if !valid{return {ok=true,boundary=0x006E2F20}}
   score,known:=g.coach_domestic_score(input);if !known{return {ok=true,boundary=0x006E2F20}}
   c.ratings[candidate][0]=score.value
   ctx:=Coach_Assignment_Context{state=s}
   if !loop_coach_rating_observer(&ctx,candidate,0){return {ok=true,boundary=0x006E2F20}}
   value:=max(i32(-10000),score.value)
   if value>best{second=best;best=value}else if value>second{second=value}
  }
  ratings[band][column]=best+second
 }}
 defaults,custom:=int(read_u32(a,0xFF904)),int(read_u32(a,0xFF908));total:=defaults+custom
 if defaults<0||custom<0||total<1||total>128{return {}}
 stats,stats_ok:=loop_record(a,read_u32(a,0xFF914),total*40);if !stats_ok{return {}}
 chosen:=-1;best_bits:=u64(0)
 for index in 0..<total{
  template,valid:=loop_coach_formation_template(s,index);if !valid{return {ok=true,boundary=0x00896570}}
  input:=g.Coach_Formation_Template_Input{ratings=ratings,denominator=denominator,style=style,precision=s.model.precision,
   manager_present=manager_present,manager=manager_bytes,tactic_flags=read_u32(template,0x584),formation_id=read_u32(template,0x187B),preferred_ids=preferred_ids,player_count=i8(c.count)}
  for j in 0..<11{
   input.primary[j]=read_u16(template,0x12D+j*2);input.secondary[j]=read_u16(template,0x14E+j*2)
   input.slot_flags[j]=u64(read_u32(template,0x188B+j*8))|u64(read_u32(template,0x188F+j*8))<<32
   input.slot_options[j]=template[0x5B4+j]
  }
  copy(input.statistics[:],stats[index*40:(index+1)*40])
  score,known:=g.coach_formation_template(input);if !known{return {ok=true,boundary=0x006E0A9A}}
  if chosen<0||n.sb_compare(n.sb_f64(score),n.sb_f64(best_bits))>0{chosen=index;best_bits=score}
 }
 refresh_ctx:=s.loop_refresh_context;if refresh_ctx==nil||!refresh_ctx.ready{return {}}
 row,found:=l.source_row_index(refresh_ctx.bundle.clubs[side],a[team_at+0x19]!=0,refresh_ctx.bundle.limits)
 if !found||row<0||row!=read_i32(club,0){return {ok=true,boundary=0x008967D0}}
 count:=int(read_u32(a,0xFF91C));if count<0||count>4{return {}}
 rows,rows_ok:=loop_record(a,read_u32(a,0xFF918),count*149);if !rows_ok{return {}}
 source_row:=-1
 for j in 0..<count{if read_i32(rows,j*149)==row{source_row=j*149+4;break}}
 if source_row<0{return {ok=true,boundary=0x008967D0}}
 put_u16(rows,source_row,u16(i16(chosen)))
 selected,valid:=loop_coach_formation_template(s,int(i16(read_u16(rows,source_row))));if !valid{return {}}
 copy(a[tactic_at:tactic_at+6371],selected)
 //006DDAB0: team and per-player tactical instructions (handles both managerless and explicit manager).
 tactics_step:=loop_coach_build_tactics(s,table,side,club,rows,source_row,manager_bytes[:],manager_present)
 if !tactics_step.ok||tactics_step.boundary!=0{return tactics_step}
 return loop_coach_formation_assign(s,table,side)
}

loop_coach_formation_template :: proc(s:^Match_State,index:int)->([]u8,bool){
 a:=s.fixture.arena[:];defaults,custom:=int(read_u32(a,0xFF904)),int(read_u32(a,0xFF908))
 if index<0||index>=defaults+custom{return nil,false}
 token:=read_u32(a,0xFF90C);offset:=index
 if offset>=defaults{offset-=defaults;token=read_u32(a,0xFF910)}
 return loop_record(a,token+u32(offset*6371),6371)
}

//006E1B11..006E1CC1. Only active outfield players participate. Slot writes
 //and false-refresh calls run immediately in original roster order.
loop_coach_formation_assign :: proc(s:^Match_State,table:[]i32,side:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];team_at:=0x9032+side*0xD0;tactics:=0x91E2+side*0x18E3
 s.loop_coach={team=FIXTURE_BASE+u32(team_at),policy=0x8800,team_options=read_u32(a,tactics+0x584)}
 c:=&s.loop_coach;players:[20]int
 for j in 0..<20{
  p:=PLAYERS+(side*20+j)*STRIDE;slot:=i8(a[p+0x19]);if slot<0||role_query(a,0,p)==1{continue}
  if slot>10||c.count>=20{return {}}
  k:=c.count;players[k]=p;c.candidates[k]=read_u32(a,p+0x69);c.slots[k]=u8(slot)
  c.roles[k]=role_query(a,0,p);c.other_roles[k]=read_u16(a,tactics+0x14E+int(slot)*2)
  c.options[k]=u64(read_u32(a,tactics+0x188B+int(slot)*8))|u64(read_u32(a,tactics+0x188F+int(slot)*8))<<32
  c.slot_options[k]=a[tactics+0x5B4+int(slot)];c.count+=1
 }
 c.positions=c.count
 if c.count!=10{return {ok=true,boundary=0x006E1C54}}
 assigned:=loop_coach_compute_assignment(s,table);if !assigned.ok||assigned.boundary!=0{return assigned}
 for candidate in 0..<c.count{
  p:=players[candidate];column:=-1
  for j in 0..<c.positions{if c.selected[j]==c.candidates[candidate]{column=j;break}}
  if column<0{return {ok=true,boundary=0x006E1CA0}}
  a[p+0x19]=c.slots[column]
  if !loop_refresh_player(s,table,p,false){return {ok=true,boundary=0x006EECB0,subject=p}}
 }
 return {ok=true}
}
