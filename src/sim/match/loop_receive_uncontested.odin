package match
import n "../numeric"
import g "../geometry"
import r "../random"

// 006F979B: recovery without an opponent or after beating one in an ordinary phase.
loop_receive_uncontested :: proc(s:^Match_State,table:[]i32,p:int,opponent:int=0)->Loop_Off_Ball {
 a:=s.fixture.arena[:];phase:=i8(s.loop_arrival_values[5]);x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 mid:=s.loop_receive_mid_seen&&phase>=2&&phase<4&&s.loop_receive_selected[0]==0
 needs_message:=phase<2&&s.loop_arrival_previous==FIXTURE_BASE+u32(p)&&((y!=0&&y!=11)||abs(4-int(x))<2)
 clear:=phase>=2&&!mid&&s.loop_receive_clear_seen&&read_u32(a,0xFF324)>=25
 free_phase4:=phase==4&&!clear&&s.loop_receive_selected[0]==0&&read_u32(a,0xFF324)>=38
 if phase>=2&&!mid&&!clear&&!free_phase4&&opponent==0{return {ok=true,subject=p,boundary=0x006F979B}}
 if s.loop_checkpoint==0x006F979B&&s.loop_receive_clear_seen&&read_u32(a,0xFF324)>=24&&read_u32(a,0xFF324)<37{return {ok=true,subject=p,boundary=0x006F979B}}
 if !set_carrier(a,p){return {subject=p}}
 put_u16(a,p+0x35,read_u16(a,p+0x35)+4);put_u16(a,p+0x198,u16(s.loop_arrival_values[3]))
 amount:=n.sb_ftol(n.sb_mul(n.sb_int(i32(i16(s.loop_arrival_values[0]))),n.sb_f64(0xBFC745D1745D1746),s.model.precision))
 put_u32(a,0x4782,read_u32(a,0x4782)-transmute(u32)amount)
 put_u32(a,0x4786,read_u32(a,0x4786)-transmute(u32)amount)
 if opponent!=0 {a[opponent+0x2B]+=u8(s.loop_receive_selected[5])}
 if clear {
  s.loop_action_message={0x216E,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1}
  if read_u32(a,0xFF324)<26||s.loop_checkpoint==0x006F9AED{return {ok=true,subject=p,boundary=0x006F9AED}}
  message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 }
 if needs_message {
 code:=u32(0x21CC)
 if i16(s.loop_arrival_args[0])>= -500 {
  code=0x1F47;selected:=false;side:=a[p+0x27]
  if (side==0&&y<3)||(side==1&&y>8) {
   draw,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
   if draw!=0{code=0x21DB;selected=true}
  }
  if !selected&&((side==1&&y>5)||(side==0&&y<6)) {
   draw,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
   if draw!=0{code=0x21DC}
  }
 }
 s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1}
 if loop_receive_checkpoint(s,0x006D6F70){return {ok=true,subject=p,boundary=0x006D6F70}}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message)
 if !message.ok||message.boundary!=0{return message}
 }
 // 216E returns directly to006F9C70, bypassing the ordinary score delta.
 if !clear {
  delta:=i16(u16(read_u16(a,p+0x19C))+u16(s.loop_arrival_values[0])-u16(s.loop_receive_selected[1])-200)
  put_u16(a,p+0x19C,u16(clamp(delta,-200,200)))
 }
 if free_phase4 {
  // 006F9A81 ->006F9CC9: no margin-vs200 draws; always invoke off-ball.
  if read_u32(a,0xFF324)<39{return {ok=true,subject=p,boundary=0x006F9CC9}}
  reaction:=loop_parent_nested_off_ball(s,table,p);if !reaction.ok||reaction.boundary!=0{return reaction}
 }else{
 first,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+0x19C))),s.model.precision);if !ok{return {subject=p}}
 second,valid:=r.bounded(&s.model.random,table,200,s.model.precision);if !valid{return {subject=p}}
 if first>=second {
  a[0x1A7]=1;put_u32(a,0x4782,read_u32(a,0x4782)+100);put_u32(a,0x4786,read_u32(a,0x4786)+100)
  reaction:=loop_parent_nested_off_ball(s,table,p);if !reaction.ok||reaction.boundary!=0{return reaction}
 }
 }
 return loop_receive_recovery_tail(s,table,p)
}

// Common006F9CD0 after the nested off-ball call returns.
loop_receive_recovery_tail :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 if g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p}}
 if s.loop_checkpoint==0x006F9D13{return {ok=true,subject=p,boundary=0x006F9D13}}
 draw,good:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+0x31))),s.model.precision);if !good{return {subject=p}}
 if draw< -10{
  if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006F9CFB{return {ok=true,subject=p,boundary=0x006F9CFB}}
  staff,known:=loop_record(a,read_u32(a,p+0x69),0x5E);if !known{return {subject=p}}
  reserve,valid:=n.carrier_advantage_reserve(read_u32(a,p+0x1A2),i8(staff[0x5D]),s.model.precision);if !valid{return {subject=p}}
  put_u32(a,p+0x1A2,reserve)
  message:=loop_commentary_apply(s,table,p,{0x211D,FIXTURE_BASE,255,u32(a[p+0x27]==0),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 return {ok=true,subject=p}
}
