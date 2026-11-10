package match
import g "../geometry"
import r "../random"

// 00702F35: defender wins the shot contest and retains control without
// the 006CD770 displacement. Contact notices, heading comparison and the
// displaced branch remain explicit boundaries.
loop_shot_defender_win :: proc(s:^Match_State,table:[]i32,p,q:int,shot:Loop_Shot_Contest)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;command:=i8(v[2]);pc:=s.model.precision
 contact:=g.action_post_special(command)||s.loop_receive_direction_values[2]!=0
 if !contact {
  draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,q+0x31))),pc);if !ok{return {subject=p}}
  contact=draw< -10
 }
 if contact&&g.position_box_target(a[q+0x27],i8(a[q+0x102]),i8(a[q+0x103])) {
  draw,ok:=r.bounded(&s.model.random,table,2,pc);if !ok{return {subject=p}}
  if draw==0{return {ok=true,subject=p,boundary=0x00702F8C}}
 }
 code:=u32(0)
 switch command {
 case 1:return {ok=true,subject=p,boundary=0x007031E2}
 case 19,33,45:code=0x1F62
 case 34,44:code=0x2150
 case 41:code=0x1F61
 case 42,43:code=0x1F64
 case 21,46:return {ok=true,subject=p,boundary=0x0070328A}
 }
 if code!=0 {
  message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),u32(a[p+0x2E]),u32(a[p+0x27]),0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 if !set_carrier(a,q){return {subject=p}}
 control:=i16(u16(v[1])-u16(shot.score)-200)
 put_u16(a,q+0x19C,u16(clamp(control,-200,200)))
 limit:=i16(100);if command==19{limit=400}else if command==33||command==45{limit=250}
 phase:=i8(a[0x8EA9])
 if i16(read_u16(a,q+0x19C))<limit&&phase!=4&&phase!= -1{return {ok=true,subject=p,boundary=0x00703352}}
 if phase> -1&&phase<4{a[0x8EA9]=0}
 y:=i8(a[p+0x103]);goal_y:=max(i8(0),y-3)
 if a[q+0x27]==0&&a[0x8EA9]!=255{goal_y=min(i8(11),y+3)}
 info,known:=loop_record(a,read_u32(a,q+0x6D),70);if !known||!s.angles_known{return {subject=p}}
 turn:=g.Action_Carrier_Angle_Input{from={i8(a[p+0x102]),y},to={4,goal_y},info30=i8(info[0x30]),info3b=i8(info[0x3B]),angles=s.model.angles,random=s.model.random,precision=pc}
 copy(turn.player[:],a[q:q+STRIDE]);turned,valid:=g.action_carrier_angle(turn,table);if !valid{return {subject=p}}
 copy(a[q:q+STRIDE],turned.player[:]);s.model.random=turned.random
 a[q+5]+=1
 bonus:=u16(400);if role_query(a,0,q)&6!=0{bonus=200}
 put_u16(a,q+0x35,read_u16(a,q+0x35)+bonus)
 // 007034D2 uses selector argument4 (local4C), final.output1.
 // The separate flag output is argument8 (local84).
 a[p+0x2B]+=u8(v[4])
 if g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103])){a[q+6]+=1}
 return loop_dispatch_finish(s,p)
}
