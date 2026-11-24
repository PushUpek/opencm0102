package match
import r "../random"

// 00706DFD..00707291: clear trajectory, dispatcher argument4=1,
// non-penalty shot, and the keeper response with zero output flags.
// Goal publication remains an explicit boundary.
loop_shot_goal_prefix :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,value:u8=1)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;q:=shot.keeper
 // This prefix reads the held match/meta/player graph, without the116
 // league-eligibility context. Domestic113 captures carry those same records.
 if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x00706DFD||s.loop_dispatch_frame[0x88]==0x33{return {ok=true,subject=p,boundary=0x00706DFD}}
 delivered:=read_u32(a,0xFF324)<149||shot.pending_event==1
 if !delivered&&shot.pending_event!=2{return {ok=true,subject=p,boundary=0x00706DFD}}
 // 00706DFD distinguishes the actual fourth argument. Variant2 skips
 // the fixture counters and the rating/assist block, while retaining notices.
 if delivered {
 meta,valid:=loop_record(a,read_u32(a,0x4792),0x39);if !valid{return {subject=p}}
 if a[0x475A]!=0&&read_u32(a,0x4761)!=0{
  _,known:=loop_record(a,read_u32(a,0x4761),STRIDE);if !known{return {subject=p}}
  clear_commentary_slot(a)
 }
 kind:=i8(a[0x8EB1]);counter:=0
 if kind==3{counter=0xF5C3}else if kind== -1||kind==7{counter=0xF5C4}else if kind==6{counter=0xF5C5}
 if counter!=0{a[counter+int(i8(a[p+0x27]))*54]+=1}
 period:=read_u16(a,0x8ED4)
 if period!=495&&period!=990&&meta[0x38]&0x80!=0{a[0x1A8]=1}
 }
 offsets:=[5]int{0x3D,0x3F,0x41,0x43,0x45}
 for offset in offsets{put_u16(a,p+offset,read_u16(a,p+offset)+1)}
 a[p+0x0C]+=1
 if delivered {
 put_u16(a,p+0x35,read_u16(a,p+0x35)+650)
 draw,ok:=r.bounded(&s.model.random,table,20*(i32(i8(a[p+0x17]))+1),pc);if !ok{return {subject=p}}
 if draw==0{
  change,known:=r.bounded(&s.model.random,table,8,pc);if !known{return {subject=p}}
  changed,good:=loop_attribute17(s,table,p,i8(change));if !good{return {subject=p}}
  if changed&&!loop_refresh_player(s,table,p,false){return {subject=p}}
 }
 floor:=(i32(a[p+0x0C])+5)*1000
 put_u16(a,p+0x35,u16(max(i32(i16(read_u16(a,p+0x35))),floor)))
 if q==0{return {subject=p}}
 if read_u32(a,q+0x19E)!=0&&role_query(a,0,q)==1{
  staff,known:=loop_record(a,read_u32(a,q+0x69),0x5B);if !known{return {subject=p}}
  a[q+0x0F]+=1
  first,good:=r.bounded(&s.model.random,table,i32(i8(staff[0x58]))+1,pc);if !good{return {subject=p}}
  if first!=0{
   second,valid_draw:=r.bounded(&s.model.random,table,i32(i8(staff[0x5A]))+1,pc);if !valid_draw{return {subject=p}}
   if second!=0{
    value,draw_ok:=r.bounded(&s.model.random,table,i32(a[q+0x0F])*i32(a[q+0x0F]),pc);if !draw_ok{return {subject=p}}
    low:=u8(value);if i32(i8(low))<i32(a[p+0x0F]){low=a[p+0x0F]}
    a[q+0x100]+=low
    if !loop_refresh_player(s,table,q,false){return {subject=p}}
   }
  }
  put_u16(a,q+0x35,read_u16(a,q+0x35)-500)
 }
 if s.loop_checkpoint==0x007070E1{return {ok=true,subject=p,boundary=0x007070E1}}
 if read_u32(a,0xF5AA)==FIXTURE_BASE+u32(p)&&read_u32(a,0xF5A6)!=0{
  helper,known:=loop_record(a,read_u32(a,0xF5A6),STRIDE);if !known{return {subject=p}}
  helper[0x10]+=1;put_u16(helper,0x35,read_u16(helper,0x35)+275)
  previous:=read_u16(helper,0x198)
  if !shot.assist_awarded&&previous!=0x34&&previous!=0x37{
   helper[3]+=1
   put_u16(helper,0x35,read_u16(helper,0x35)+u16(i16(read_u16(a,p+0x29))/3+225))
   put_u32(a,0x4782,read_u32(a,0x4782)+275)
  }
 }
 }
 action:=s.loop_dispatch_frame[0x88]
 if action!=0x3A&&!shot.keeper_retry{
  notice,good:=r.bounded(&s.model.random,table,50,pc);if !good{return {subject=p}}
  if notice==0{
   if read_u32(a,0xFF324)<135||s.loop_checkpoint==0x007071A1{return {ok=true,subject=p,boundary=0x007071A1}}
   //First keeper output is zero on the supported response paths.
   if read_u32(a,q+0x19E)!=0&&role_query(a,0,q)==1{
    blamed:=loop_commentary_apply(s,table,p,{action==0x1A?u32(0x21D2):u32(0x20D6),FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
    if !blamed.ok||blamed.boundary!=0{return blamed}
   }
  }
 }
 message:=loop_commentary_apply(s,table,p,{0x1FFF,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 put_u32(a,0x4782,read_u32(a,0x4782)-read_u32(a,0x4786))
 if read_u32(a,0xFF324)>=150&&a[0x475A]!=0&&read_u32(a,0x4761)!=0 {
  // 0070726D ->00707C86: the pending slot takes precedence over
  // intensity-based goal commentary, even for variant2.
  pending:=loop_commentary_apply(s,table,p,{0x20F9,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !pending.ok||pending.boundary!=0{return pending}
  return loop_shot_goal_after_marking(s,table,p,shot,value)
 }
 if s.loop_checkpoint==0x00707291{return {ok=true,subject=p,boundary=0x00707291}}
 return loop_shot_goal_notice(s,table,p,shot,value)
}

// 00707291, ordinary clear trajectory. More elaborate notices stop before
// their score or actor queries; no story-registry answer is supplied as input.
loop_shot_goal_notice :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,value:u8=1)->Loop_Off_Ball {
 a:=s.fixture.arena[:];code:=u32(0x1FCC);change_bound:=i32(0);boundary:=u32(0x00707582)
 pressure,intensity:=read_i32(a,0x4782),read_i32(a,0x4786)
 if shot.high_pressure{code=0x201A;boundary=0x007072C2
 }else if intensity>1400{
  code=pressure>1680?u32(0x2013):(pressure>1080?u32(0x2015):u32(0x201B))
  change_bound=8;boundary=0x00707399
 }else if intensity>900{
  code=pressure>1080?u32(0x2016):u32(0x2018);change_bound=6;boundary=0x00707CC7
 }else if pressure>1680{code=0x2019;change_bound=4;boundary=0x00707CC7}
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 if change_bound!=0{
  value,known:=r.bounded(&s.model.random,table,change_bound,s.model.precision);if !known{return {subject=p}}
  changed,good:=loop_attribute17(s,table,p,i8(value));if !good{return {subject=p}}
  if changed&&!loop_refresh_player(s,table,p,false){return {subject=p}}
 }else if code==0x1FCC&&a[0x8EBB]!=0{
  draw,good:=r.bounded(&s.model.random,table,3,s.model.precision);if !good{return {subject=p}}
  if draw!=0{boundary=0x00707529}
 }
 if boundary==0x00707529&&s.loop_checkpoint!=boundary {
  equal,known:=loop_shot_goal_name(s,p)
  if known {
   if equal {
    surname_message:=loop_commentary_apply(s,table,p,{0x216C,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
    if !surname_message.ok||surname_message.boundary!=0{return surname_message}
   }
   boundary=0x00707582
  }
 }
 if boundary==0x00707582&&s.loop_checkpoint!=boundary{return loop_shot_goal_marking(s,table,p,shot,value)}
 if boundary==0x00707CC7&&read_u32(a,0xFF324)>=135&&s.loop_checkpoint!=boundary{return loop_shot_goal_after_marking(s,table,p,shot,value)}
 return {ok=true,subject=p,boundary=boundary}
}
