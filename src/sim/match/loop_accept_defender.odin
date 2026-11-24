package match

import g "../geometry"
import r "../random"

// 006FB539: the selected opponent beats the source by at least 200.
loop_accept_defender :: proc(s:^Match_State, table:[]i32, p:int) -> Loop_Off_Ball {
 a := s.fixture.arena[:]
 selected := s.loop_receive_selected
 q := int(selected[0]-FIXTURE_BASE)
 defender, known := loop_record(a,selected[0],STRIDE)
 if !known {return {subject=p}}
 command := u8(selected[2])
 input, valid := loop_pair_direction_input(s,p,{selected[0],FIXTURE_BASE+u32(p),selected[2],0x6C,0},allow_missing_context=true)
 if !valid {return {subject=p}}
 input.argument4 = 0x6C
 // The human-club graph only changes the optional adjustment. Stop if a
 // reached success actually needs it; otherwise the complete result is known.
 direction, direction_ok := g.action_direction_complete(input,table,context_unknown=read_u32(a,0xFF100)!=0x31524944)
 if !direction_ok {return {subject=p}}
 copy(defender,direction.players[0][:])
 copy(a[p:p+STRIDE],direction.players[1][:])
 copy(a[0x475A:0x476A],direction.prefix.phase[:])
 put_u16(a,0xF5BA,u16(direction.prefix.balance))
 s.model.random = direction.random
 if direction.prefix.boundary!=0 {return {ok=true,subject=p,boundary=direction.prefix.boundary}}
 side := a[p+0x27]
 special := g.action_post_special(i8(command))
 flagged := direction.outputs[2]!=0
 if a[0x8EBB]!=0 && g.position_box_target(u8(side==0),i8(defender[0x102]),i8(defender[0x103])) {
  notice := special || flagged
  if !notice {
   draw, ok := r.bounded(&s.model.random,table,i32(i16(read_u16(defender,0x31))),s.model.precision)
   if !ok {return {subject=p}}
   notice = draw< -10
  }
  if notice {
   draw, ok := r.bounded(&s.model.random,table,3,s.model.precision)
   if !ok {return {subject=p}}
   if draw!=0 {
    result := loop_commentary_apply(s,table,p,{0x2168,FIXTURE_BASE,u32(defender[0x2E]),u32(defender[0x27]),255,255,0,1})
    if !result.ok || result.boundary!=0 {return result}
   }
  }
 }
 if direction.value!=0 {
  // 006FB61E consumes one rng(10) before the acceptance split.
  draw,draw_ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !draw_ok{return {subject=p}}
  if draw!=0||flagged {
   if read_u32(a,0xFF324)<157||s.loop_checkpoint==0x006FB66C {return {ok=true,subject=p,boundary=0x006FB66C}}
   return loop_accept_defender_foul(s,table,p,q,command,direction)
  }
  // 006FB630: commentary slot from the direction outputs, then 006FC0E5.
  // code = the 006CFC60 third argument (command), player = selected[0],
  // arg3 = the acting player, arg5 = the 006CFC60 status byte.
  _ = commentary_slot_write(a,u16(command),selected[0],FIXTURE_BASE+u32(p),0,1,a[p+0x102],a[p+0x103],direction.outputs[0],direction.outputs[1])
 }
 put_u16(defender,0x198,u16(i16(i8(command))))
 defender[4]+=1
 role := role_query(a,0,q)
 penalty := u16(70)
 if role&0x30!=0 && role&0x880!=0 {penalty=59}
 put_u16(defender,0x35,read_u16(defender,0x35)-penalty)
 escalate := special || flagged
 if !escalate {
  draw, ok := r.bounded(&s.model.random,table,i32(i16(read_u16(defender,0x31))),s.model.precision)
  if !ok {return {subject=p}}
  escalate = draw< -10
 }
 if escalate && g.position_box_target(defender[0x27],i8(defender[0x102]),i8(defender[0x103])) {
  if read_u32(a,0xFF324)<157 {return {ok=true,subject=p,boundary=0x006FC1DA}}
  draw, ok := r.bounded(&s.model.random,table,2,s.model.precision)
  if !ok {return {subject=p}}
  if draw==0 {
   c1 := u32(0x1FE9)
   switch command {
   case 1: c1 = 0x1FF1
   case 12: c1 = 0x1FF4
   case 19, 33: c1 = 0x1FEE
   case 21: c1 = 0x1FF0
   case 34: c1 = 0x1FF2
   case 41: c1 = 0x1FEF
   case 42: c1 = 0x1FEB
   case 43: c1 = 0x1FEC
   case 44: c1 = 0x1FED
   case 45: c1 = 0x1FEA
   case 46: c1 = 0x1FF3
   }
   r1 := loop_commentary_apply(s,table,p,{c1,FIXTURE_BASE,u32(defender[0x2E]),u32(defender[0x27]),u32(a[p+0x2E]),u32(side),0,1})
   if !r1.ok || r1.boundary!=0 {return r1}
   d2, ok2 := r.bounded(&s.model.random,table,50,s.model.precision)
   if !ok2 {return {subject=p}}
   c2 := u32(d2==1 ? 0x20EA : (d2<=5 ? 0x20EB : 0x20E8))
   r2 := loop_commentary_apply(s,table,p,{c2,FIXTURE_BASE,255,u32(defender[0x27]==0),255,255,0,1})
   if !r2.ok || r2.boundary!=0 {return r2}
   return loop_accept_defender_ball(s,table,p,q,command,flagged)
  }
 }
 code:u32
 switch command {
 case 1:return {ok=true,subject=p,boundary=0x006FC19B}
 case 19,33,45:code=0x1F62
 case 21,46:return {ok=true,subject=p,boundary=0x006FC4A6}
 case 34,44:code=0x2150
 case 41:code=0x1F61
 case 42,43:code=0x1F64
 }
 if code!=0 {
  result := loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(defender[0x2E]),u32(defender[0x27]),u32(a[p+0x2E]),u32(side),0,1})
  if !result.ok || result.boundary!=0 {return result}
 }
 return loop_accept_defender_ball(s,table,p,q,command,flagged)
}

// 006FC501..006FC97C: ordinary possession transfer and loose ball.
loop_accept_defender_ball :: proc(s:^Match_State, table:[]i32, p,q:int, command:u8, flagged:bool) -> Loop_Off_Ball {
 a := s.fixture.arena[:]
 if !set_carrier(a,q) {return {subject=p}}
 score := clamp(i16(s.loop_receive_selected[1])-400,-200,200)
 put_u16(a,q+0x19C,u16(score))
 limit := command==19?i16(400):(command==33||command==45)?i16(250):i16(100)
 if score>=limit || a[0x8EA9]==4 || a[0x8EA9]==255 {return {ok=true,subject=p,boundary=0x006FC626}}
 input := Action_Result_Input{x=a[p+0x102],y=a[p+0x103],spread=1,target=i8(a[p+0x27]==0),flag6=1,keeper= -1}
 source := Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
 placed, ok := action_result(a,input,s.model.angles[:],nil,&source,203)
 if !ok {return {subject=p}}
 if placed.keeper_branch!=0 {return {ok=true,subject=p,boundary=placed.keeper_branch==1?0x0070A910:0x0070C040}}
 if placed.boundary==ACTION_RESULT_FOLLOW {
  follow := loop_follow_ball(s,table,p,input.target)
  if !follow.ok || follow.boundary!=0 {return follow}
 }
 busy := a[0x8EB2]==0
 if busy {
  first, first_ok := r.bounded(&s.model.random,table,10,s.model.precision)
  if !first_ok {return {subject=p}}
  second, second_ok := r.bounded(&s.model.random,table,10,s.model.precision)
  if !second_ok {return {subject=p}}
  bound := 3-i32(i32(i8(a[q+0x10D]))>first)-i32(i32(i8(a[q+0x10C]))>second)
  duration, duration_ok := r.bounded(&s.model.random,table,bound,s.model.precision)
  if !duration_ok {return {subject=p}}
  a[q+0x2B]=u8(duration)
 } else if flagged && (s.loop_receive_selected[3]!=0 || g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103]))) {
  return {ok=true,subject=p,boundary=0x006FC61C}
 }
 a[q+5]+=1
 bonus := u16(busy?120:200)
 if role_query(a,0,q)&6==0 {bonus*=2}
 put_u16(a,q+0x35,read_u16(a,q+0x35)+bonus)
 a[p+0x2B]+=u8(s.loop_receive_selected[4])
 distance, valid := g.pitch_distance(i8(a[q+0x102]),i8(a[q+0x103]),4,a[q+0x27]==0?i8(0):i8(11))
 if !valid {return {subject=p}}
 eligible := true
 if distance>1 {
  eligible, valid = coarse_relation(a,q)
  if !valid {return {subject=p}}
 }
 if eligible && i16(read_u16(a,p+0x29))>0 {a[q+6]+=1}
 if busy {
  draw, draw_ok := r.bounded(&s.model.random,table,7,s.model.precision)
  if !draw_ok {return {subject=p}}
  if draw==0 {
   result := loop_commentary_apply(s,table,p,{0x1F41,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
   if !result.ok || result.boundary!=0 {return result}
  }
 }
 if loop_action_checkpoint(s,0x006FA28C) {return {ok=true,subject=p,boundary=0x006FA28C}}
 s.loop_action_accepted=false
 return loop_accept_parent(s,table,p)
}

// 006FB66C..006FC08F: accepted-action defender foul resolution (mirroring 006F7B20).
loop_accept_defender_foul :: proc(s:^Match_State, table:[]i32, p,q:int, command:u8, direction:g.Action_Direction_Complete_Result) -> Loop_Off_Ball {
 a:=s.fixture.arena[:];selected:=s.loop_receive_selected
 input:=g.Action_Direction_Apply_Input{
  tokens={selected[0],FIXTURE_BASE+u32(p)},
  flag=direction.value,kind=direction.outputs[0],score=i8(direction.outputs[1]),
  special=direction.outputs[2],extra=0,
  match_present=read_u32(a,0xF5B2)!=0,match_mode=a[0x8EB3],
  clock=i16(read_u16(a,0x8ED0)),counters={a[0xF5C9],a[0xF5FF]},
  random=s.model.random,precision=s.model.precision,
 }
 copy(input.players[0][:],a[q:q+STRIDE]);copy(input.players[1][:],a[p:p+STRIDE])
 result,valid:=g.action_direction_apply(input,table);if !valid{return {subject=p}}
 copy(a[q:q+STRIDE],result.players[0][:]);copy(a[p:p+STRIDE],result.players[1][:])
 a[0xF5C9]=result.counters[0];a[0xF5FF]=result.counters[1];s.model.random=result.random
 code:=u32(0x1FE9)
 switch command {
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
 case 46,56:code=0x1FF3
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
  if i32(i8(direction.outputs[1]))>draw+2{secondary=0x210A}
 }
 if result.flag==4||result.flag==5{return {ok=true,subject=p,boundary=0x006FB90C}}
 penalty:=false
 if result.flag==7 {a[0x8EB2]=7
 }else{
  if g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103])){
   penalty=true;step:=loop_penalty_area(s,table,p,q,secondary);if !step.ok||step.boundary!=0{return step}
  }else{a[0x8EB2]=6}
 }
 a[0x8EA7]=a[p+0x102];a[0x8EA8]=a[p+0x103];a[0x8EAE]=a[p+0x27];put_u32(a,0xF582,0)
 if penalty{notice:=loop_commentary_apply(s,table,p,{0x1F7A,FIXTURE_BASE,255,u32(a[p+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}}
 if secondary!=0xFFFFFFFF{
  if result.flag!=2&&secondary!=0x210A{return {ok=true,subject=p,boundary=0x006FBB17}}
  if penalty&&(command==44||command==47)&&direction.outputs[2]!=0{a[q+0x16]=1}
  notice:=loop_receive_secondary_notice(s,table,p,q,secondary)
  if !notice.ok||notice.boundary!=0{return notice}
 }
 if !penalty{
  best,boundary,ok:=loop_kind7_select_taker(s,a[p+0x27]);if !ok{return {subject=p}}
  if boundary!=0{return {ok=true,subject=p,boundary=boundary}}
  code2:=u32(0x1F79);actor,side2:=u32(255),u32(a[p+0x27])
  if best!=0&&result.flag==7{code2=0x21E2;actor=u32(a[best+0x2E])}
  s.loop_action_message={code2,FIXTURE_BASE,actor,side2,255,255,0,1}
  queued:=loop_commentary_apply(s,table,p,s.loop_action_message);if !queued.ok||queued.boundary!=0{return queued}
  x,y:=i8(a[p+0x102]),i8(a[p+0x103])
  side:=a[p+0x27]
  advanced:=side==0&&y>7||side==1&&y<4
  goal_area:=x>=2&&x<=6&&(side==0&&y>=10&&y<=11||side==1&&y>=0&&y<=1)
  if best!=0 && i8(direction.outputs[2])==0 && advanced && !(result.flag==7&&goal_area) {
   follow_code:=result.flag==7?u32(0x21E1):(x<2||x>6?u32(0x21DF):u32(0x21E0))
   s.loop_action_message={follow_code,FIXTURE_BASE,u32(a[best+0x2E]),side2,255,255,0,1}
   follow:=loop_commentary_apply(s,table,p,s.loop_action_message);if !follow.ok||follow.boundary!=0{return follow}
  }
 }
 if !g.action_post_special(i8(command)){
  tail:=loop_dribble_foul_tail(s,table,p,q,direction.outputs[2],penalty?result.flag:a[0x8EB2],result.float_bits,penalty)
  if !tail.ok||tail.boundary!=0{return tail}
 }
 put_u16(a,q+0x35,read_u16(a,q+0x35)-25)
 s.loop_action_accepted=false
 return loop_accept_parent(s,table,p)
}
