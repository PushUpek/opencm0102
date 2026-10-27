package match
import g "../geometry"
import r "../random"

// 006CCB60 traversal and 006CD330 admission, before the first real 006F5C30.
loop_ball_scan :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];args:=s.loop_action_args
 sx,sy,tx,ty:=int(i8(args[0])),int(i8(args[1])),int(i8(args[5])),int(i8(args[6]))
 dx,dy:=abs(tx-sx),abs(ty-sy)
 if dx==0&&dy==0{return {ok=true,subject=p,boundary=0x006CCB60}}
 if args[2]!=0x1F && args[2]!=0x3C&&args[2]!=0x3D{return {ok=true,subject=p,boundary=0x006CCB60}}
 variant,ok:=r.bounded(&s.model.random,table,4,s.model.precision);if !ok{return {subject=p}}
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
     s.loop_intercept_args={FIXTURE_BASE+u32(q),u32(u16(quality)),u32(variant+1),distances[distance_index],1}
     if s.loop_checkpoint==0x006F5C30 || s.loop_checkpoint==0x006F5C4E{return {ok=true,subject=q,boundary=s.loop_checkpoint}}
     result:=loop_ball_intercept(s,table,q)
     if !result.ok || result.boundary!=0{return result}
    }
   }
  }
  if dx>=dy{x+=step_x;error+=dy}else{y+=step_y;error+=dx}
 }
 if s.loop_checkpoint==0x006FFDBD{return {ok=true,subject=p,boundary=0x006FFDBD}}
 return loop_action_pending(s,table,p)
}
