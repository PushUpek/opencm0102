package match
import n "../numeric"
import g "../geometry"
import r "../random"

// 006F979B: reached unopposed phase-1 recovery and its 21CC commentary.
loop_receive_uncontested :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];phase:=i8(s.loop_arrival_values[5]);x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if phase>=2 || s.loop_arrival_previous!=FIXTURE_BASE+u32(p) || i16(s.loop_arrival_args[0])>= -500 || !((y!=0&&y!=11)||abs(4-int(x))<2){return {ok=true,subject=p,boundary=0x006F979B}}
 if !set_carrier(a,p){return {subject=p}}
 put_u16(a,p+0x35,read_u16(a,p+0x35)+4);put_u16(a,p+0x198,u16(s.loop_arrival_values[3]))
 amount:=n.sb_ftol(n.sb_mul(n.sb_int(i32(i16(s.loop_arrival_values[0]))),n.sb_f64(0xBFC745D1745D1746),s.model.precision))
 put_u32(a,0x4782,read_u32(a,0x4782)-transmute(u32)amount)
 put_u32(a,0x4786,read_u32(a,0x4786)-transmute(u32)amount)
 s.loop_action_message={0x21CC,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1}
 if s.loop_checkpoint==0x006D6F70{return {ok=true,subject=p,boundary=0x006D6F70}}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message)
 if !message.ok||message.boundary!=0{return message}
 delta:=i16(u16(read_u16(a,p+0x19C))+u16(s.loop_arrival_values[0])-u16(s.loop_receive_selected[1])-200)
 put_u16(a,p+0x19C,u16(clamp(delta,-200,200)))
 first,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+0x19C))),s.model.precision);if !ok{return {subject=p}}
 second,valid:=r.bounded(&s.model.random,table,200,s.model.precision);if !valid{return {subject=p}}
 if first>=second {
  a[0x1A7]=1;put_u32(a,0x4782,read_u32(a,0x4782)+100);put_u32(a,0x4786,read_u32(a,0x4786)+100)
  reaction:=loop_off_ball(s,table,p);if !reaction.ok||reaction.boundary!=0{return reaction}
 }
 if g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p}}
 draw,good:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+0x31))),s.model.precision);if !good{return {subject=p}}
 if draw< -10{return {ok=true,subject=p,boundary=0x006F9CFB}}
 return {ok=true,subject=p}
}
