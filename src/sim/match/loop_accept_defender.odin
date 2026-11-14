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
  if draw!=0||flagged {return {ok=true,subject=p,boundary=0x006FB66C}}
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
  return {ok=true,subject=p,boundary=0x006FC1DA}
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
