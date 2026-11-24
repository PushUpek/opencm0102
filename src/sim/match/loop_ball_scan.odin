package match
import g "../geometry"
import r "../random"

// 006CCB60 traversal and 006CD330 admission, before the first real 006F5C30.
loop_ball_scan :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];args:=s.loop_action_args
 sx,sy,tx,ty:=int(i8(args[0])),int(i8(args[1])),int(i8(args[5])),int(i8(args[6]))
 dx,dy:=abs(tx-sx),abs(ty-sy)
 // The equal-cell traversal takes one vertical error step before testing the target.
 mode_flags:=read_u32(a,0xFF324)
 same_cell:=mode_flags>=156||mode_flags>=107&&args[2]==11||mode_flags>=110&&(args[2]==61||args[2]==54)
 if dx==0&&dy==0&&(!same_cell||sx<0||sx>8||sy<0||sy>11){return {ok=true,subject=p,boundary=0x006CCB60}}
 wide_pass:=args[2]==8&&read_u32(a,0xFF324)>=110
 lateral:=args[2]==93&&mode_flags>=110
 cross:=args[2]==94&&mode_flags>=110
 long_ball:=args[2]==9||args[2]==62||(args[2]==90&&mode_flags>=110)
 if args[2]!=0x1F && args[2]!=0x3C&&args[2]!=0x3D&&args[2]!=7&&!wide_pass&&!lateral&&!cross&&!long_ball&&args[2]!=11&&args[2]!=92&&args[2]!=91&&args[2]!=54&&args[2]!=55&&args[2]!=52{return {ok=true,subject=p,boundary=0x006CCB60}}
 mode:=i32(0)
 if args[2]==91||args[2]==92||args[2]==55||args[2]==52||wide_pass||cross{mode=4
 }else if long_ball{
  variant,ok:=r.bounded(&s.model.random,table,i32(quality_for_scan(s))+3000,s.model.precision);if !ok{return {subject=p}};mode=variant==0?4:5
 }else if args[2]!=7&&args[2]!=11&&!lateral{variant,ok:=r.bounded(&s.model.random,table,4,s.model.precision);if !ok{return {subject=p}};mode=variant+1}
 score:=i16(s.loop_accept_values[7]);quality:=i16(-100)
 if score> -100{quality=i16(s.loop_accept_values[0])}
 x,y:=sx,sy;error:=0;step_x:=tx>=sx ? 1 : -1;step_y:=ty>=sy ? 1 : -1
 major:=max(dx,dy)
 for j in 0..=major {
  if dx>=dy{if error>=dx{error-=dx;y+=step_y}}else{if error>=dy{error-=dy;x+=step_x}}
  if x<0||x>8||y<0||y>11{break}
  if x!=tx||y!=ty{
   first,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return {subject=p}}
   distance_index:=abs(y-sy)*9+abs(x-sx);distances:=g.DISTANCE_BITS
   for turn in 0..<2 {
    side:=turn==0 ? int(first) : 1-int(first);cell:=0x215E+(y+x*12)*90
    count:=int(i8(a[cell+0x58+side]));if count<0||count>11{return {subject=p}}
    for k in 0..<count {
     q,valid_pointer:=link_pointer(a,cell+side*44+k*4,STRIDE);if !valid_pointer{return {subject=p}}
     if i8(a[q+0x2B])>=2 || i8(a[q+0x19])<0{continue}
     if s.loop_checkpoint!=0x006F5C30 && read_u32(a,0xF576)==FIXTURE_BASE+u32(q){continue}
     s.loop_intercept_args={FIXTURE_BASE+u32(q),u32(u16(quality)),u32(mode),distances[distance_index],1}
     if loop_action_checkpoint(s,0x006F5C30) || loop_action_checkpoint(s,0x006F5C4E){return {ok=true,subject=q,boundary=s.loop_checkpoint}}
     result:=loop_ball_intercept(s,table,q)
     if !result.ok || result.boundary!=0{return result}
     if result.accepted {
      a[0x1A5]=0;a[0x1A6]=0
      if loop_action_checkpoint(s,0x006FFDBD){return {ok=true,subject=p,boundary=0x006FFDBD}}
      // 006FFDBD: the deflection consumes this action and returns AL=0.
      if a[0x8EB2]==0&&(i8(a[0x8EA7])<0||i8(a[0x8EA7])>=9||i8(a[0x8EA8])<0||i8(a[0x8EA8])>=12){return {ok=true,subject=p,boundary=0x006FFE23}}
      s.loop_action_accepted=false
      return loop_accept_parent(s,table,p)
     }
    }
   }
  }
  if dx>=dy{x+=step_x;error+=dy}else{y+=step_y;error+=dx}
 }
 if loop_action_checkpoint(s,0x006FFDBD){return {ok=true,subject=p,boundary=0x006FFDBD}}
 return loop_action_pending(s,table,p)
}

quality_for_scan :: proc(s:^Match_State)->i16 {
 if i16(s.loop_accept_values[7])> -100{return i16(s.loop_accept_values[0])}
 return -100
}
