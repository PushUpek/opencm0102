package match

import g "../geometry"
import r "../random"

// 006C9CD0 starts with two source-null command-21 selectors.
loop_unclaimed :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];x,y:=i8(a[0x1C6]),i8(a[0x1C7]);s.loop_unclaimed_args={u32(u8(x)),u32(u8(y))}
 bx,by:=i8(a[0x8EA7]),i8(a[0x8EA8])
 if x<0||x>8||y<0||y>11||bx<0||bx>8||by<0||by>11{return {ok=true,subject=p,boundary=0x006C9CD0}}
 if read_u32(a,0xFF324)>=110&&s.loop_checkpoint!=0x006C9CD0{
  home:=loop_receive_selector(s,table,p,loose_side=1)
  if !home.ok||home.boundary!=0{return home}
  first:=s.loop_receive_selected
  away:=loop_receive_selector(s,table,p,loose_side=0)
  if !away.ok||away.boundary!=0{return away}
  second:=s.loop_receive_selected
  if first[0]!=0&&second[0]!=0{return loop_unclaimed_pair(s,table,first,second,x,y)}
  selected:=first[0]!=0?first:second
  if selected[0]!=0 {
   winner:=int(selected[0]-FIXTURE_BASE)
   delta:=abs(i32(i16(read_u16(a,winner+0x19A)))-i32(i16(read_u16(a,0x8ED8))))
   if delta>180{delta=360-delta}
   score:=i16(i32(i16(selected[1]))+2*delta-360)
   // Equal scores select the second result, including when that result is empty.
   if score>0||(first[0]==0&&score==0){
    return loop_unclaimed_single(s,table,winner,i16(i8(selected[2])),score,x,y)
   }
  }
 }else{
  cell:=0x215E+(int(bx)*12+int(by))*90
  for side in 0..<2 {
   count:=int(i8(a[cell+88+side]));if count>11{return {subject=p}}
   for j in 0..<max(0,count){
    q,valid:=link_pointer(a,cell+side*44+j*4,STRIDE);if !valid{return {subject=p}}
    if i8(a[q+0x19])>=0&&i8(a[q+0x2B])<2{return {ok=true,subject=p,boundary=0x006C9CD0}}
   }
  }
 }
 a[0x8EA7]=u8(x);a[0x8EA8]=u8(y);put_u32(a,0xF576,0)
 return {ok=true,subject=p}
}

// Single winner through 006CA777 and 006CB2F6, with no registered event.
loop_unclaimed_single :: proc(s:^Match_State,table:[]i32,p:int,command,score:i16,x,y:i8)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 risk:=loop_pair_risk(s,table,p,{},command);if !risk.ok||risk.boundary!=0{return risk}
 event:=loop_event(s,table,p,command);if !event.ok{return {subject=p}}
 if event.event{
  if read_u32(a,0xFF324)<135||s.loop_checkpoint==0x006CA7A0{return {ok=true,subject=p,boundary=0x006CA7A0}}
  draw,ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !ok{return {subject=p}}
  if draw==0{
   if read_u32(a,0x4761)==0{_=commentary_slot_write(a,u16(command),FIXTURE_BASE+u32(p),0,0,1,u8(x),u8(y),event.values[0],event.values[1])}
  }else{return loop_unclaimed_single_foul(s,table,p,event.values,command,x,y)}
 }
 if command==1&&read_u32(a,0xFF324)>=137{
  caught:=loop_keeper_catch(s,table,p,i16(u16(score)+17));if !caught.ok||caught.boundary!=0||!caught.accepted{return caught}
 }
 return loop_unclaimed_collect(s,table,p,command,score,x,y)
}

// 006CB2F6: common possession continuation after single or paired selection.
loop_unclaimed_collect :: proc(s:^Match_State,table:[]i32,p:int,command,score:i16,x,y:i8,opponent:int=0,busy:u8=0)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 put_u16(a,p+0x198,u16(command))
 draw,ok:=r.bounded(&s.model.random,table,200,s.model.precision);if !ok{return {subject=p}}
 side:=a[p+0x27]
 tx,ty:=i8(4),side==0?min(i8(11),y+3):max(i8(0),y-3)
 if i32(i8(a[p+0x105]))*i32(i8(a[p+0x10C]))<=draw{
  distance,known:=g.pitch_distance(i8(a[p+0x102]),i8(a[p+0x103]),4,side==0?i8(11):i8(0));if !known{return {subject=p}}
  if distance>=2 {
   clear,valid:=loop_dispatch_forward_clear(s,p,0);if !valid{return {subject=p}}
   if !clear{tx,ty=i8(a[0x1C8]),i8(a[0x1C9])}
  }
 }
 if i8(a[p+0x102])!=x||i8(a[p+0x103])!=y{return {ok=true,subject=p,boundary=0x006CB3B5}}
 if !loop_turn(s,table,p,tx,ty)||!set_carrier(a,p){return {subject=p}}
 put_u16(a,p+0x19C,u16(clamp(i32(score)-225,-200,200)))
 if opponent!=0{a[opponent+0x2B]+=busy}
 return loop_off_ball(s,table,p)
}

//006CAD5D..006CB169: supported flag1 / low-severity single event.
loop_unclaimed_single_foul :: proc(s:^Match_State,table:[]i32,p:int,values:[2]u8,command:i16,x,y:i8)->Loop_Off_Ball{
 a:=s.fixture.arena[:];side:=a[p+0x27];pc:=s.model.precision
 applied:=loop_single_foul_low(s,table,p,i8(values[1]));if !applied.ok||applied.boundary!=0{return applied}
 notice:=loop_commentary_apply(s,table,p,{0x1FE8,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
 //Flag1 has no disciplinary secondary code; severity<=2 cannot beat rng7+2.
 _,ok:=r.bounded(&s.model.random,table,7,pc);if !ok{return {subject=p}}
 if g.position_box_target(side,i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p,boundary=0x006CAE3F}}
 a[0x8EB2]=6;a[0x8EA7],a[0x8EA8]=u8(x),u8(y);a[0x8EAE]=u8(side==0);put_u32(a,0xF582,0)
 notice=loop_commentary_apply(s,table,p,{0x1F79,FIXTURE_BASE,255,u32(side==0),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
 //006CB037 selects the immediate NULL epilogue006CB452 for these commands.
 if g.action_post_special(i8(command)){return {ok=true,subject=p}}
 roll,valid:=r.bounded(&s.model.random,table,9,pc);if !valid{return {subject=p}}
 if roll==0{
  notice=loop_commentary_apply(s,table,p,{0x20DF,FIXTURE_BASE,255,u32(side),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
  more,known:=r.bounded(&s.model.random,table,3,pc);if !known{return {subject=p}}
  if more==0{notice=loop_commentary_apply(s,table,p,{0x20E0,FIXTURE_BASE,255,u32(side),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}}
 }
 return loop_foul_scale_team(s,table,p,p,0x3FC00000)
}
