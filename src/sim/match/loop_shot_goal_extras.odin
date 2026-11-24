package match
import r "../random"
import g "../geometry"

// Ordinary goal, argument4=1, no keeper-error notice. Score/career
// milestones outside the reached first-goal route retain their boundaries.
loop_shot_goal_extras :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 if a[p+0x0C]==3 {
  code:=a[p+0x30]!=0?u32(0x2011):u32(0x1FD5)
  message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 draw,valid:=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
 if draw!=0&&a[0x475A]!=0&&read_u32(a,0x4761)!=0{return {ok=true,subject=p,boundary=0x00707EBB}}
 if shot.distance_class>=20 {
  code:=shot.distance_class>40?u32(0x1FA1):(shot.distance_class>25?u32(0x1FA0):u32(0x1F9F))
  message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,240,1})
  if !message.ok||message.boundary!=0{return message}
 }
 draw,valid=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
 if draw!=0&&a[0x475A]!=0&&read_u32(a,0x4761)!=0{
  if read_u32(a,0xFF324)>=150{return loop_shot_pending_offside(s,table,p)}
  return {ok=true,subject=p,boundary=0x00707FE7}
 }
 player:[446]u8;copy(player[:],a[p:p+STRIDE])
 if a[p+0x30]!=0&&a[p+0x0C]==1 {
  present,step:=loop_shot_actor_value(s,table,p,player,0x21B6)
  if !step.ok||step.boundary!=0{return step}
  if present{return {ok=true,subject=p,boundary=0x0070805B}}
  message:=loop_commentary_apply(s,table,p,{0x2010,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i16(read_u16(a,p+0x3D))),1})
  if !message.ok||message.boundary!=0{return message}
 }else{
  if read_u32(a,0xFF324)<117{return {ok=true,subject=p,boundary=0x0070808B}}
  career:=loop_shot_goal_career(s,table,p);if !career.ok||career.boundary!=0{return career}
 }
 codes:=[7]i16{0x219F,0x21A0,0x21A1,0x21B0,0x21B3,0x21B4,0x21B5}
 for code in codes {
  found,result:=loop_shot_actor_value(s,table,p,player,code)
  if !result.ok||result.boundary!=0{return result}
  if found {
   notice:=loop_commentary_apply(s,table,p,{u32(u16(code)),FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
   if !notice.ok||notice.boundary!=0{return notice}
   break
  }
 }
 if s.loop_checkpoint==0x00708349{return {ok=true,subject=p,boundary=0x00708349}}
 // 00708349 and0070840C repeat the pending-slot trial. The keeper
 // error local at+20 is zero on this path, so1FE1 is not emitted.
 pending_boundaries:=[2]u32{0x00708366,0x00708429}
 for boundary in pending_boundaries {
  trial,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
  if trial!=0&&a[0x475A]!=0&&read_u32(a,0x4761)!=0{return {ok=true,subject=p,boundary=boundary}}
 }
 meta,known:=loop_record(a,read_u32(a,0x4792),0x50);if !known{return {subject=p}}
 score:=g.score_context({side=a[p+0x27],mode=1,home=a[0xF5BD],away=a[0xF5F3],previous_home=meta[0x4B],previous_away=meta[0x4C],fixture_type=i16(read_u16(meta,0x30)),flags=read_u16(meta,0x38),period=i16(read_u16(a,0x8ED4))})
 // Before minute60, ordinary non-aggregate scores cannot reach the
 // late winning/equalising goal notices at007084C0..00708770.
 minute:=i16(read_u16(a,0x8ED0))/11
 if a[0x1A8]!=0||score.values[2]!=0{return {ok=true,subject=p,boundary=0x007084B4}}
 if minute>=60{
  if read_u32(a,0xFF324)<135{return {ok=true,subject=p,boundary=0x007084B4}}
  //0070847E increments the local scorer score before the late notices.
  own,other:=i32(i8(score.values[0]+1)),i32(i8(score.values[1]))
  difference:=own-other;code,factor:=u32(0),u32(0)
  if difference==2&&((minute>=70&&read_u16(a,0x8ED4)==990)||minute>=106){code=0x1FD0;factor=0x3FC66666
  }else if difference==1&&((minute>=80&&read_u16(a,0x8ED4)==990)||minute>=110){code=0x1FD1;factor=0x3FB9999A
  }else if difference<=0{return {ok=true,subject=p,boundary=0x00708569}}
  if code!=0{
   notice:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,255,u32(a[p+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
   //006BB950 applies one binary32 factor to every recorded player of
   //the opposing side, with the same00716450 floor/cap as006BB8D0.
   opposite:=int(a[p+0x27]==0)
   if !loop_team_scale_reserve(s,PLAYERS+opposite*20*STRIDE,factor,uniform=true){return {subject=p}}
  }
 }
 if a[0x475A]!=0&&read_u32(a,0x4761)!=0{return {ok=true,subject=p,boundary=0x00708844}}
 if s.loop_checkpoint==0x007089D3{return {ok=true,subject=p,boundary=0x007089D3}}
 if read_u32(a,0xFF324)>=149&&shot.pending_event==2 {
  // 007089C5 ->00708E39: variant2 leaves the score and team ratings intact.
  side:=a[p+0x27];a[0x8EAE]=u8(side==0);put_u32(a,0xF582,0)
  a[0x8EB2]=8;a[0x1CA]=0
  return loop_dispatch_finish(s,p)
 }
 // 006BB8D0 scales only the scorer's side;006CF710 adds signed16
 // rating deltas to active players, before publishing the score byte.
 if !loop_team_scale_reserve(s,p,0x3CA3D70A){return {subject=p}}
 for index in 0..<40 {
  q:=PLAYERS+index*STRIDE;if i8(a[q+0x19])<0{continue}
  delta:=index/20==int(a[p+0x27])?i16(150):i16(-135)
  put_u16(a,q+0x35,read_u16(a,q+0x35)+u16(delta))
 }
 a[0xF5BD+int(a[p+0x27])*54]+=1
 if s.loop_checkpoint==0x00708A46||read_u32(a,0xFF324)<116{return {ok=true,subject=p,boundary=0x00708A46}}
 return loop_goal_team_comments(s,table,p,score)
}
