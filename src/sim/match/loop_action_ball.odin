package match
import r "../random"
import g "../geometry"
import n "../numeric"

// 006FFABC..006FFD85 for the 0x1F/0x3C family, after the real message return.
loop_action_ball :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];args:=s.loop_action_args
 if i16(s.loop_accept_values[2])> -1{
  if read_u32(a,0xFF324)<124||s.loop_checkpoint==0x006FFAC6{return {ok=true,subject=p,boundary=0x006FFAC6}}
  extra:=loop_commentary_apply(s,table,p,{s.loop_accept_values[2],FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(i8(s.loop_accept_values[4])),1})
  if !extra.ok||extra.boundary!=0{return extra}
 }
 wide_pass:=args[2]==8&&read_u32(a,0xFF324)>=110
 lateral:=args[2]==93&&read_u32(a,0xFF324)>=110
 cross:=args[2]==94&&read_u32(a,0xFF324)>=110
 goal_kick:=args[2]==90&&read_u32(a,0xFF324)>=110
 long_ball:=args[2]==9||args[2]==62||goal_kick
 if args[2]!=0x1F && args[2]!=0x3C&&args[2]!=0x3D&&args[2]!=7&&!wide_pass&&!lateral&&!cross&&!long_ball&&args[2]!=11&&args[2]!=92&&args[2]!=91&&args[2]!=54&&args[2]!=55&&args[2]!=52{return {ok=true,subject=p,boundary=0x006FFAE8}}
 if wide_pass{
  a[0x8EA9]=4
  extra,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
  a[0x8EAA]=u8(extra)+1
 }else if args[2]==55||args[2]==52{
  distance,valid:=n.sb_f32(s.loop_accept_values[1]);if !valid{return {subject=p}}
  short:=n.sb_compare(distance,n.sb_int(3))<0&&!g.position_box_target(u8(a[p+0x27]==0),i8(args[5]),i8(args[6]))
  phase:=i32(0)
  if !short{
   draw,ok:=r.bounded(&s.model.random,table,40,s.model.precision);if !ok{return {subject=p}};phase=4
   if draw==0{good:bool;phase,good=r.bounded(&s.model.random,table,3,s.model.precision);if !good{return {subject=p}}}
  }
  a[0x8EA9]=u8(phase)
  extra,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}};a[0x8EAA]=u8(extra)+1
 }else{
 first,ok:=r.bounded(&s.model.random,table,long_ball?i32(35):(args[2]==7||args[2]==11)?i32(7):i32(3),s.model.precision);if !ok{return {subject=p}}
 amount:=i32(0)
 if long_ball{
  if first==0{good:bool;amount,good=r.bounded(&s.model.random,table,2,s.model.precision);if !good{return {subject=p}}}
  a[0x8EA9]=u8(4-amount)
 }else if args[2]==7||args[2]==11{a[0x8EA9]=u8(first==0)
 }else if args[2]==0x3D||args[2]==91||args[2]==92||args[2]==54||lateral||cross {
  valid:bool;amount,valid=r.bounded(&s.model.random,table,first!=0?i32(2):i32(4),s.model.precision);if !valid{return {subject=p}}
  a[0x8EA9]=u8((first!=0?i32(2):i32(4))-amount)
 }else {
  if first!=0 {valid:bool;amount,valid=r.bounded(&s.model.random,table,4,s.model.precision);if !valid{return {subject=p}}}
  a[0x8EA9]=u8(4-amount)
 }
 extra,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return {subject=p}};a[0x8EAA]=u8(extra)+(long_ball?u8(2):u8(args[2]!=0x3D&&args[2]!=7&&args[2]!=11&&args[2]!=92&&args[2]!=91&&args[2]!=54&&!lateral&&!cross))
 }
 phase:=i8(a[0x8EA9]);reduce:=false
 if args[3]!=0 && phase>0 {draw,good:=r.bounded(&s.model.random,table,3,s.model.precision);if !good{return {subject=p}};reduce=draw==0}
 if !reduce && phase<4 {draw,good:=r.bounded(&s.model.random,table,200,s.model.precision);if !good{return {subject=p}};reduce=i32(i16(read_u16(a,p+0x19C)))>draw}
 if reduce {draw,good:=r.bounded(&s.model.random,table,2,s.model.precision);if !good{return {subject=p}};a[0x8EA9]=u8(i32(phase)-draw)}
 sx,sy:=i8(args[0]),i8(args[1]);tx,ty:=i8(args[5]),i8(args[6]);cx,cy:=clamp_ball_cell(tx,ty)
 angle:=i16(read_u16(a,0x8ED8))
 if sx!=cx || sy!=cy {index:=int(cy)-int(sy)+(int(cx)-int(sx))*24+203;if !s.angles_known||index<0||index>=407{return {subject=p}};angle=s.model.angles[index]}
 put_u16(a,0x8ED8,u16(angle))
 side:=a[p+0x27];if side>1{return {subject=p}};a[0x8EAB]=side;a[0x8D46+int(side)]+=1
 if i8(a[0x8D46+int(side==0)])>0 {a[0x8D46+int(side==0)]-=10}
 if args[4]!=0 {q,good:=loop_record(a,args[4],STRIDE);if !good{return {subject=p}};if q[0x102]!=u8(tx)||q[0x103]!=u8(ty){s.loop_action_args[3]=1}}
 // The original reuses EBX/EBP for the source cell after classification.
 s.loop_action_flags=u8(sx);s.loop_selector_values[0]=args[1]
 if loop_action_checkpoint(s,0x006FFD85){return {ok=true,subject=p,boundary=0x006FFD85}}
 return loop_ball_scan(s,table,p)
}
