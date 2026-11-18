package match
import g "../geometry"
import date "../../legacy/date"

// The match caller drains pending commentary between two match roots.
match_loop_display :: proc(s: ^Match_State, table: []i32, templates: []g.Commentary_Display_Template,
 glyphs: map[u16]g.Commentary_Glyph_Metrics) -> (width_calls: int, ok: bool) {
 a := s.fixture.arena[:]
 queue, valid := loop_record(a,read_u32(a,0x8F7A),0x2D6C)
 if !valid {return 0,false}
 ring: [g.COMMENTARY_RING_BYTES]u8
 copy(ring[:],queue)
 random := s.model.random
 reset := false
 for attempts := 0; ring[5] != 0; attempts += 1 {
  if attempts >= 12*128 {return 0,false}
  taken, valid := g.commentary_display_take(ring[:],templates)
  if !valid {return 0,false}
  reset = reset || taken.reset_period
  if !taken.found {continue}
  at := 0x30+taken.slot*g.COMMENTARY_ENTRY_BYTES
  calls, rendered := g.commentary_display_names(taken.text,ring[at:at+g.COMMENTARY_ENTRY_BYTES],glyphs,
    &random,table,s.model.precision)
  if !rendered {return 0,false}
  width_calls += calls
 }
 copy(queue,ring[:])
 if reset {put_u32(queue,0x2D68,0xFFFFFFFF)}
 s.model.random = random
 return width_calls,true
}

// Execute the actual queued action message from raw paused/live inputs.
loop_commentary_apply :: proc(s:^Match_State,table:[]i32,p:int,v:[8]u32)->Loop_Off_Ball {
 a:=s.fixture.arena[:];ctx:=&s.loop_choice_context
 if !ctx.commentary_present{return {ok=true,subject=p,boundary=0x006D6F70}}
 queue,queue_ok:=loop_record(a,read_u32(a,0x8F7A),0x2D6C);if !queue_ok{return {subject=p}}
 i:=g.Commentary_Run_Input{message={code=i16(v[0]),player=u8(v[2]),side=u8(v[3]),other=u8(v[4]),other_side=u8(v[5]),extra=v[6]},dictionary=&ctx.commentary,
 x=i8(a[read_u32(a,0xFF324)>=137?0x8EA7:0x8EB9]),y=i8(a[read_u32(a,0xFF324)>=137?0x8EA8:0x8EA6]),match_side=a[0x8EAB],weather=read_u32(a,0x4756),pitch=a[1],timed_minute=i16(read_u16(a,0x8D4C)),timed_side=a[0x8D4E],
 queue={match_mode=a[0x8EB3],minute_clock=a[0]!=0,clock=i16(read_u16(a,0x8ED0)),period=i16(read_u16(a,0x8ED4)),random=s.model.random,precision=s.model.precision}}
 copy(i.queue.queue[:],queue)
 if pointer:=read_u32(a,0x4792);pointer!=0 {
  meta,ok:=loop_record(a,pointer,0x1C);if !ok{return {subject=p}}
  competition:=read_u32(meta,0x18)
  i.queue.fixture_filter=competition==0
  if competition!=0 {record,valid:=loop_record(a,competition,0x4D);if !valid{return {subject=p}};i.queue.fixture_filter=record[0x4C]==0}
 }
 replay:g.Commentary_Replay_Input
 if queue[3]!=0 {
  cells:=arena_cells(a);if !cells.ok{return {subject=p}}
  replay.ball={a[0x8EA7],a[0x8EA8]};replay.carrier= -1
  if carrier:=read_u32(a,0xF582);carrier!=0 {
   if carrier<FIXTURE_BASE+PLAYERS||(carrier-FIXTURE_BASE-PLAYERS)%STRIDE!=0||(carrier-FIXTURE_BASE-PLAYERS)/STRIDE>=40{return {subject=p}}
   replay.carrier=i32((carrier-FIXTURE_BASE-PLAYERS)/STRIDE)
  }
  for &player,j in replay.players{copy(player[:],a[PLAYERS+j*STRIDE:PLAYERS+(j+1)*STRIDE])}
  for side in 0..<2 {
   roles,ok:=loop_record(a,read_u32(a,0x8EBC+side*4),22);if !ok{return {subject=p}}
   for &word,j in replay.tactics[side]{word=read_u16(roles,j*2)}
   for cell,j in cells.cells[side]{replay.counts[j][side]=cell.count;replay.cells[j][side]=cell.ids}
  }
  i.replay=&replay
 }
 actor_context:g.Commentary_Actor_Context
 if read_u32(a,0xFF324)>=137&&loop_commentary_actor_inputs(s,&actor_context){i.actor_context=&actor_context}
 result,ok:=g.commentary_run(i,table);if !ok{return {subject=p}}
 defer {delete(result.draws);delete(result.entries);delete(result.marks);delete(result.codes)}
 copy(queue,result.queue[:]);s.model.random=result.random
 for offset in result.marks{if int(offset)+4>len(a){return {subject=p}};put_u32(a,int(offset),1)}
 if result.boundary!=0{return {ok=true,subject=p,boundary=result.boundary}}
 return {ok=true,subject=p}
}

loop_commentary :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 result:=loop_commentary_apply(s,table,p,s.loop_action_message)
 if !result.ok||result.boundary!=0{return result}
 if loop_action_checkpoint(s,0x006FFABC){return {ok=true,subject=p,boundary=0x006FFABC}}
 return loop_action_ball(s,table,p)
}

// Same-held raw staff/date/parent and story input; no supplied actor decision.
loop_commentary_actor_inputs :: proc(s:^Match_State,out:^g.Commentary_Actor_Context)->bool{
 a:=s.fixture.arena[:]
 if read_u32(a,0xFF874)!=0x32525453||read_u32(a,0xFF878)==0{return false}
 current,date_ok:=loop_record(a,read_u32(a,0xFF01C),8)
 limit,limit_ok:=loop_record(a,read_u32(a,0xFF018),4)
 if !date_ok||!limit_ok{return false}
 count:=int(read_u32(a,0xFF880));if count<0||count>len(a)/23{return false}
 registry:[][23]u8
 if count>0{raw,ok:=loop_record(a,read_u32(a,0xFF87C),count*23);if !ok{return false};registry=([^][23]u8)(raw_data(raw))[:count]}
 for side in 0..<2{for code in 0..<677{out.marks[side][code]=read_u32(a,4*(code+0x1F40+1000*side)-0x7AE2)}}
 for j in 0..<40{
  p:=PLAYERS+j*STRIDE;i:=&out.actors[j];copy(i.player[:],a[p:p+STRIDE]);copy(i.current[:],current)
  i.registry=registry;i.staff_count=read_i32(limit,0);i.role=role_query(a,0,p)
  i.assist_self=read_u32(a,0xF5AA)==FIXTURE_BASE+u32(p);i.assist_present=read_u32(a,0xF5A6)!=0
  token:=read_u32(a,p+0x69);if token==0{continue}
  staff,known:=loop_record(a,token,110);if !known{return false}
  parent,parent_ok:=loop_record(a,read_u32(a,p+0xF9),4);if !parent_ok{return false}
  i.staff_present=true;i.staff_id=read_i32(staff,0);i.parent_id=read_i32(parent,0)
  i.staff_date=date.Raw_Date{day=i16(read_u16(staff,0x3E)),year=read_u16(staff,0x40)}
  info,info_ok:=loop_record(a,read_u32(a,p+0x6D),70);if !info_ok{return false};i.info11=i8(info[0x11])
 }
 return true
}
