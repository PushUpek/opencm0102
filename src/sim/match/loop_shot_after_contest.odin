package match

import g "../geometry"
import r "../random"

// Reached 007024F9..00703659 path with a defender and no referee event.
loop_shot_after_contest :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,skip_direction:bool=false)->Loop_Off_Ball {
 a:=s.fixture.arena[:];selected:=s.loop_receive_selected
 defender,known:=loop_record(a,selected[0],STRIDE);if !known{return {subject=p}}
 q:=int(selected[0]-FIXTURE_BASE);side:=a[p+0x27]
 special:=g.action_post_special(i8(selected[2]))
 direction_flags:=s.loop_receive_direction_values
 if !skip_direction&&a[0x8EBB]!=0&&g.position_box_target(u8(side==0),i8(defender[0x102]),i8(defender[0x103])) {
  if special||direction_flags[2]!=0{return {ok=true,subject=p,boundary=0x00702608}}
  draw,valid:=r.bounded(&s.model.random,table,i32(i16(read_u16(defender,0x31))),s.model.precision);if !valid{return {subject=p}}
  if draw< -10{return {ok=true,subject=p,boundary=0x00702608}}
 }
 if !skip_direction&&s.loop_receive_direction_result!=0{return {ok=true,subject=p,boundary=0x00702544}}
 if !skip_direction&&direction_flags[2]!=0{return {ok=true,subject=p,boundary=0x00702651}}
 put_u16(defender,0x198,u16(i16(i8(selected[2]))))
 defender[4]+=1
 role:=role_query(a,0,q)
 activity:=u16(70)
 if role&0x30!=0&&role&0x880!=0{activity=59}
 put_u16(defender,0x35,read_u16(defender,0x35)-activity)
 if shot.score<=i16(selected[1]){return {ok=true,subject=p,boundary=0x00702F35}}
 defender[0x2B]+=u8(selected[5])
 return loop_shot_release(s,table,p,shot)
}

// 0070354D: a shot with no selected defender.
loop_shot_without_defender :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 action:=s.loop_dispatch_frame[0x88]
 if action!=0x33&&action!=0x35&&action!=3&&action!=0x39 {
  side:=a[p+0x27]
  x,y:=i8(a[p+0x102]),i8(a[p+0x103])
  in_box:=g.position_box_target(u8(side==0),x,y)
  previous:=read_u16(a,p+0x198)
  if in_box&&(previous==13||previous==12||previous==21||previous==46||previous==59||previous==37) {
   // 00703596 also consults a caller argument for this announcement.
   return {ok=true,subject=p,boundary=0x00703596}
  }
  draw,ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !ok{return {subject=p}}
  if draw==0&&!in_box&&x>2&&x<6 {
   // The optional announcement uses a distance class computed earlier in 00702050.
   return {ok=true,subject=p,boundary=0x007035DA}
  }
 }
 return loop_shot_release(s,table,p,shot)
}

// Shared commentary and trajectory after the defender decision.
loop_shot_release :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 side:=a[p+0x27]
 direction:=shot.direction
 if direction==a[p+0x2C] {
  roll,ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !ok{return {subject=p}}
  if roll!=0{direction=255}
 }
 f:=s.loop_dispatch_frame[:];action:=f[0x88]
 if action==3||action==0x1A||action==0x1B{return {ok=true,subject=p,boundary=0x00703659}}
 code:=u32(read_u16(f,0x64))
 if direction!=255 {
  case_code:=u32(0)
  switch code {
  case 0x1F86:case_code=0x1F87
  case 0x1F8E:case_code=0x1F8F
  case 0x1F93:case_code=0x1F94
  case 0x1F96:case_code=0x1F97
  case 0x1F99:case_code=0x1F9A
  }
  if case_code!=0{code=case_code+u32(direction!=0)}
 }
 s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message)
 if !message.ok||message.boundary!=0{return message}
 put_u16(a,p+0x198,0x6D)
 if action==0x33||action==0x35{return {ok=true,subject=p,boundary=0x00703916}}
 other:=read_u32(a,0xF5B6);attribute:=i8(0)
 if other!=0{record,valid:=loop_record(a,other,0x2A);if !valid{return {subject=p}};attribute=i8(record[0x29])}
 distances:[108]f32
 for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
 result:=player_lookup(a,distances[:],{side=side,cell=i8(a[p+0x103]),lane=side==0?i8(11):i8(0),exclude=u32(p),other_present=other!=0,other_byte=attribute},nil,&source)
 if !result.ok{return {subject=p}}
 if result.found{return {ok=true,subject=p,boundary=0x007038D8}}
 return loop_shot_goal_line(s,table,p,shot)
}
