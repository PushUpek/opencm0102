package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 00713D90 returns AL only. The two angles use the original table, including
// the match-angle fallback when source and target coordinates coincide.
loop_keeper_covers :: proc(s:^Match_State,q:int,x,y:i8)->(bool,bool){
 a:=s.fixture.arena[:];qx,qy:=i8(a[q+0x102]),i8(a[q+0x103])
 if x==qx&&y==qy{return true,true}
 own_y:=a[q+0x27]==0?i8(0):i8(11)
 angles:[2]i16
 for &angle,j in angles{
  tx,ty:=i8(4),own_y;if j==1{tx=qx;ty=qy}
  if x==tx&&y==ty{angle=i16(read_u16(a,0x8ED8));continue}
  index:=int(ty)-int(y)+(int(tx)-int(x))*24
  if index< -203||index>203{return false,false};angle=s.model.angles[index+203]
 }
 if abs(i32(angles[0])-i32(angles[1]))>=i32(i8(a[q+0x10C]))+10{return false,true}
 source_distance,ok:=g.pitch_distance(x,y,qx,qy);if !ok{return false,false}
 goal_distance,goal_ok:=g.pitch_distance(x,y,4,own_y);if !goal_ok{return false,false}
 return goal_distance>=source_distance,true
}

// Reached keeper adjustment 00711B1A..00711D32, operating on the live frame.
loop_dispatch_keeper :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];frame:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 if s.loop_dispatch_cached<0{return {ok=true,subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if side==1&&y>=6||side==0&&y<6{return {ok=true,subject=p}}
 q:=PLAYERS+s.loop_dispatch_cached*STRIDE
 role:u16;if read_u32(a,q+0x19E)!=0{role=role_query(a,0,q)}
 pc:=s.model.precision
 distance,valid:=n.sb_f32(read_u32(frame,0x18));if !valid{return {subject=p}}
 draw :: proc(s:^Match_State,table:[]i32,value:n.Shot_Binary)->(i32,bool){return r.bounded(&s.model.random,table,n.sb_ftol(value),s.model.precision)}
 if role&1==0{put_u32(frame,0x10,read_u32(frame,0x10)+5000)
 }else if a[q+0x2B]!=0{
  noise,ok:=draw(s,table,n.sb_mul(distance,n.sb_int(20),pc));if !ok{return {subject=p}}
  if noise<i32(i8(a[p+0x10B]))+5{put_u32(frame,0x10,read_u32(frame,0x10)+1500)}
 }
 qx,qy:=i8(a[q+0x102]),i8(a[q+0x103])
 in_box:=g.position_box_target(u8(side==0),qx,qy)
 attr,attr_ok:=n.sb_f32(read_u32(a,p+0x95));if !attr_ok{return {subject=p}}
 subtract:=false;penalty:n.Shot_Binary
 if !in_box{
  noise,ok:=draw(s,table,distance);if !ok{return {subject=p}}
  subtract=noise<i32(i8(a[p+0x10B]))+5
  penalty=n.sb_sub(n.sb_mul(attr,n.sb_int(100),pc),n.sb_int(2500),pc)
 }else if qx==4&&qy==(a[q+0x27]==1?i8(11):i8(0)){
  covers,ok:=loop_keeper_covers(s,q,x,y);if !ok{return {subject=p}}
  if !covers{
   noise,valid:=draw(s,table,n.sb_mul(distance,n.sb_int(10),pc));if !valid{return {subject=p}}
   subtract=noise<i32(i8(a[p+0x10B]))
   penalty=n.sb_sub(n.sb_mul(attr,n.sb_int(40),pc),n.sb_int(1000),pc)
  }
 }else{
  number:=i32(i8(a[p+0x17]));put_u32(frame,0x20,transmute(u32)number)
  noise,ok:=draw(s,table,n.sb_mul(n.sb_mul(distance,distance,pc),n.sb_int(3),pc));if !ok{return {subject=p}}
  subtract=noise<i32(i8(a[p+0x10B]))-10+number
  penalty=n.sb_sub(n.sb_mul(attr,n.sb_int(40),pc),n.sb_int(1500),pc)
  if x==qx&&y==qy{
   value:=n.sb_sub(n.sb_mul(n.sb_add(n.sb_int(number),attr,pc),n.sb_int(100),pc),n.sb_int(3000),pc)
   put_u32(frame,0x14,read_u32(frame,0x14)+transmute(u32)n.sb_ftol(value))
  }
 }
 if subtract{put_u32(frame,0x10,read_u32(frame,0x10)-transmute(u32)n.sb_ftol(penalty))}
 return {ok=true,subject=p}
}
