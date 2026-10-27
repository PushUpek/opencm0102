package match
import g "../geometry"

// 0071353C reached shot rejection, then case 4 positioning at 007138EE.
loop_dispatch_direct :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);end:=side==0?i8(11):i8(0)
 gate :: proc(s:^Match_State,table:[]i32,p:int,x,y,end:i8)->(accepted,ok:bool){
  if y==end&&x>=3&&x<=5{return true,true}
  index:=203+(4-int(x))*24+int(end)-int(y);if index<0||index>=407{return false,false}
  a:=s.fixture.arena[:]
  result,valid:=g.angle_gate({corridor={match_side=a[0x8EAE],x=x,y=y,target_x=4,target_y=end},current_angle=i16(read_u16(a,p+0x19A)),target_angle=s.model.angles[index],mode=0,random=s.model.random,precision=s.model.precision},table)
  if !valid{return false,false};s.model.random=result.random;return result.accepted,true
 }
 choice:=u8(s.loop_dispatch_rank)
 if choice==3 {
  accepted,ok:=gate(s,table,p,x,y,end);if !ok{return {subject=p}}
  if accepted{return {ok=true,subject=p,boundary=0x007135DB}}
  if a[0x8EA9]==3{return {ok=true,subject=p,boundary=0x007135A9}}
  choice=a[0x8EA9]==4?u8(1):u8(4)
 }
 if choice!=4{return {ok=true,subject=p,boundary=0x00713769}}
 if a[0x8EA9]==4||a[0x8EA9]==255{return {ok=true,subject=p,boundary=0x00713639}}
 s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|4)
 if f[0x5F]!=0{return {ok=true,subject=p,boundary=0x007137EC}}
 accepted,ok:=gate(s,table,p,x,y,end);if !ok{return {subject=p}}
 if accepted||(f[0x43]!=0&&f[0x2BC]!=4){return {ok=true,subject=p,boundary=0x0071396F}}
 target:=max(i8(0),y-3);if side==0{target=min(i8(11),y+3)}
 if !loop_turn(s,table,p,4,target){return {subject=p}}
 result:=loop_run_direction(s,table,p,x,y,15)
 if !result.ok||result.boundary!=0{return result}
 return {ok=true,subject=p,boundary=0x00713961}
}
