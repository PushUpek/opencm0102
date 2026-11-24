package match
import g "../geometry"
import r "../random"

//007026C2..00702F1A: shot defender foul and direction continuation.
// Penalty and unsupported disciplinary variants remain explicit boundaries.
loop_shot_direction_apply :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;q:=int(v[0]-FIXTURE_BASE);values:=s.loop_receive_direction_values
 input:=g.Action_Direction_Apply_Input{
  tokens={v[0],FIXTURE_BASE+u32(p)},
  flag=u8(s.loop_receive_direction_result),kind=values[0],score=i8(values[1]),
  special=values[2],extra=0,
  match_present=read_u32(a,0xF5B2)!=0,match_mode=a[0x8EB3],
  clock=i16(read_u16(a,0x8ED0)),counters={a[0xF5C9],a[0xF5FF]},
  random=s.model.random,precision=s.model.precision,
 }
 copy(input.players[0][:],a[q:q+STRIDE]);copy(input.players[1][:],a[p:p+STRIDE])
 result,valid:=g.action_direction_apply(input,table);if !valid{return {subject=p}}
 copy(a[q:q+STRIDE],result.players[0][:]);copy(a[p:p+STRIDE],result.players[1][:])
 a[0xF5C9]=result.counters[0];a[0xF5FF]=result.counters[1];s.model.random=result.random
 code:=u32(0x1FE9)
 switch u8(v[2]) {
 case 1:code=0x1FF1
 case 12:code=0x1FF4
 case 19,33:code=0x1FEE
 case 21:code=0x1FF0
 case 34:code=0x1FF2
 case 41:code=0x1FEF
 case 42:code=0x1FEB
 case 43:code=0x1FEC
 case 44:code=0x1FED
 case 45:code=0x1FEA
 case 46:code=0x1FF3
 }
 s.loop_action_message={code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),u32(a[p+0x2E]),u32(a[p+0x27]),0,1}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 secondary:=u32(0xFFFFFFFF)
 switch result.flag {
 case 2:secondary=0x1FF9
 case 3:secondary=0x1FF7
 case 4:secondary=0x1FF8
 case 5:secondary=0x1FF6
 case:
  draw,ok:=r.bounded(&s.model.random,table,7,s.model.precision);if !ok{return {subject=p}}
  if i32(i8(values[1]))>draw+2{secondary=0x210A}
 }
 if result.flag==7 {a[0x8EB2]=7
 }else{
  
  if g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p,boundary=0x00702ACF}}
  a[0x8EB2]=6
 }
 a[0x8EA7]=a[p+0x102];a[0x8EA8]=a[p+0x103];a[0x8EAE]=a[p+0x27];put_u32(a,0xF582,0)
 if secondary!=0xFFFFFFFF{
  // 006F7E2A: the notice block is fully modelled; the capture-capability
  // clause was conservative and blocked support-111 windows.
  if result.flag!=2{return {ok=true,subject=p,boundary=0x00702A4F}}
  notice:=loop_receive_secondary_notice(s,table,p,q,secondary,false)
  if !notice.ok||notice.boundary!=0{return notice}
 }
 best,boundary,ok:=loop_kind7_select_taker(s,a[p+0x27]);if !ok{return {subject=p}}
 if boundary!=0{return {ok=true,subject=p,boundary=boundary}}
 code2:=u32(0x1F79);actor,side2:=u32(255),u32(a[p+0x27])
 if best!=0&&result.flag==7{code2=0x21E2;actor=u32(a[best+0x2E])}
 s.loop_action_message={code2,FIXTURE_BASE,actor,side2,255,255,0,1}
 queued:=loop_commentary_apply(s,table,p,s.loop_action_message);if !queued.ok||queued.boundary!=0{return queued}
 // 006F810D: the follow-up uses the receiver's location.
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 side:=a[p+0x27]
 advanced:=side==0&&y>7||side==1&&y<4
 goal_area:=x>=2&&x<=6&&(side==0&&y>=10&&y<=11||side==1&&y>=0&&y<=1)
 if best!=0 && i8(values[2])==0 && advanced && !(result.flag==7&&goal_area) {
  follow_code:=result.flag==7?u32(0x21E1):(x<2||x>6?u32(0x21DF):u32(0x21E0))
  s.loop_action_message={follow_code,FIXTURE_BASE,u32(a[best+0x2E]),side2,255,255,0,1}
  follow:=loop_commentary_apply(s,table,p,s.loop_action_message);if !follow.ok||follow.boundary!=0{return follow}
 }
 // 006F8229 classifies the defender's command before the energy write.
 if !g.action_post_special(i8(v[2])){
  if s.loop_checkpoint==0x00702DBF{return {ok=true,subject=p,boundary=0x00702DBF}}
  //00702DEF passes the direction result flag to the discipline tail.
  tail:=loop_dribble_foul_tail(s,table,p,q,values[2],result.flag,result.float_bits)
  if !tail.ok||tail.boundary!=0{return tail}
 }
 put_u16(a,q+0x35,read_u16(a,q+0x35)-25)
 return loop_dispatch_finish(s,p)
}

