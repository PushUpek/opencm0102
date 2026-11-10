package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Original 006F5C30 admission and threshold; zero boundary means false return.
loop_ball_intercept :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;args:=s.loop_intercept_args
 side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if read_u32(a,0xF576)==FIXTURE_BASE+u32(p){return {ok=true,subject=p}}
 if a[0x8EAE]!=side {
  draw,ok:=r.bounded(&s.model.random,table,6,pc);if !ok{return {subject=p}}
  if i32(i8(a[p+0x10D]))*2<draw && !g.position_end(u8(side==0),y){return {ok=true,subject=p}}
 }
 mode:=u8(args[2]);bound:=i32(0);extra:=i32(0)
 if role_query(a,0,p)==1 && g.position_box_target(side,x,y) {
  value,ok:=n.sb_f32(read_u32(a,p+0xA5));if !ok{return {subject=p}}
  bound=n.sb_ftol(n.sb_sub(n.sb_int(2000),n.sb_mul(value,n.sb_int(40),pc),pc))
 }else{
  switch mode {case 0:bound=500;case 1:bound=600;case 2:bound=700;case 3:bound=1000;case 4:bound=1800;case 5:bound=500000;extra=200;mode=4;case:return {ok=true,subject=p,boundary=0x006F5CE3}}
 }
 draw,ok:=r.bounded(&s.model.random,table,bound,pc);if !ok{return {subject=p}}
 threshold:=i16(draw+extra)
 distance,valid:=n.sb_f32(args[3]);if !valid{return {subject=p}}
 if n.sb_compare(distance,n.sb_f64(0x3FF8000000000000))<0 && mode>=4{return {ok=true,subject=p}}
 denominator:=n.sb_add(distance,n.sb_int(1),pc)
 if n.sb_compare(denominator,n.sb_int(0))>0{
  numerator:=i32(threshold)*(i32(i8(a[0x8EAA]))+1)
  value,good:=n.sb_div(n.sb_int(numerator),denominator,pc);if !good{return {subject=p}}
  threshold=i16(n.sb_ftol(value))
 }
 s.loop_intercept_values={u32(u16(threshold)),u32(mode),0,0}
 if s.loop_checkpoint==0x006F5E02{return {ok=true,subject=p,boundary=0x006F5E02}}
 if a[0x8EAB]==side {
  draw,valid:=r.bounded(&s.model.random,table,i32(threshold)+100,pc);if !valid{return {subject=p}}
  if draw!=0{return {ok=true,subject=p}}
  if read_u32(a,0xFF324)>=110&&(mode==0||s.loop_checkpoint==0) {
   s.loop_action_message={0x1F5E,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
   return loop_intercept_deflect(s,table,p)
  }
  return {ok=true,subject=p,boundary=0x006F5E2A}
 }
 role:=role_query(a,0,p);box:=g.position_box_target(side,x,y)
 special:=false
 if role!=1 || !box {
  staff,good:=link_pointer(a,p+0x69,0x5D);if !good{return {subject=p}}
  draw,valid:=r.bounded(&s.model.random,table,i32(box)*500+100+i32(i8(a[staff+0x5C]))*200,pc);if !valid{return {subject=p}}
  special=draw==0
 }
 command:=u16(0x24);skill:=0x162
 if special{command=0x25;skill=0x164
 }else if mode==4{if role==1{command=1;skill=0x11C}else{command=0x15;skill=0x144}
 }else if role==1{
  command=0x29;skill=0x16C
  if mode==3{draw,valid:=r.bounded(&s.model.random,table,4,pc);if !valid{return {subject=p}};if draw!=0{command=1;skill=0x11C}}
 }
 draw,valid=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+skill))),pc);if !valid{return {subject=p}}
 score:=i16(draw-i32(i16(args[1]))/2-i32(threshold))
 s.loop_intercept_values[2]=u32(u16(score));s.loop_intercept_values[3]=u32(command)
 if score< -100 {
  draw,good:=r.bounded(&s.model.random,table,2,pc);if !good{return {subject=p}}
  a[p+0x2B]+=u8(draw)
  if s.loop_checkpoint==0x006F6028{return {ok=true,subject=p,boundary=0x006F6028}}
  return {ok=true,subject=p}
 }
 if score<150{return {ok=true,subject=p}}
 if s.loop_checkpoint==0x006F6040{return {ok=true,subject=p,boundary=0x006F6040}}
 event:=loop_event(s,table,p,i16(command));if !event.ok{return {subject=p}};s.loop_intercept_event=event.event
 if s.loop_checkpoint==0x006F605B{return {ok=true,subject=p,boundary=0x006F605B}}
 if event.event{return loop_intercept_foul(s,table,p,event.values)}
 return loop_intercept_outcome(s,table,p)
}
