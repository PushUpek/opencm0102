package match
import g "../geometry"
import n "../numeric"
import r "../random"

loop_receive_contest :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 s.loop_receive_skipped=false
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;put_u32(a,0xF582,0)
 if v[0]==0{return loop_receive_uncontested(s,table,p)}
 if i16(v[1])<i16(s.loop_arrival_values[0]) {
  draw,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
  if draw!=0{
   s.loop_arrival_args[1]=0
   if read_u32(a,0xFF324)<66{return {ok=true,subject=p,boundary=0x006F7A8F}}
   // First comparison was strictly lost, so006F7A99 enters the second call.
   s.loop_receive_skipped=true;s.loop_receive_direction_values={};s.loop_receive_direction_result=0
   return loop_receive_second_direction(s,table,p)
  }
 }
 return loop_receive_direction(s,table,p)
}

// First defender/receiver 006CFC60 call, before its active suffix if reached.
loop_receive_direction :: proc(s:^Match_State,table:[]i32,p:int,after_shot:bool=false)->Loop_Off_Ball {
 a:=s.fixture.arena[:];target:=s.loop_receive_selected[0];q,qok:=loop_record(a,target,STRIDE);if !qok{return {subject=p}}
 i:=g.Action_Direction_Prefix_Input{match_present=read_u32(a,0xF5B2)!=0,balance=i16(read_u16(a,0xF5BA)),x=i8(q[0x102]),y=i8(q[0x103]),command=i8(s.loop_receive_selected[2]),clock=i16(read_u16(a,0x8ED0)),ball_y=i8(a[0x8EA8]),random=s.model.random,precision=s.model.precision}
 copy(i.phase[:],a[0x475A:0x476A]);s.loop_receive_direction_values={u8(s.loop_receive_selected[1]),0,0};s.loop_receive_direction_result=0
 if after_shot{s.loop_receive_direction_values={}}
 if pending:=read_u32(a,0x4761);pending!=0{record,ok:=loop_record(a,pending,STRIDE);if !ok{return {subject=p}};i.phase_player_side=i8(record[0x27])}
 if carrier:=read_u32(a,0xF582);carrier!=0{record,ok:=loop_record(a,carrier,STRIDE);if !ok{return {subject=p}};i.carrier_present=true;i.carrier_side=i8(record[0x27])}
 if pointer:=read_u32(a,0xF5B6);pointer!=0{official,ok:=loop_record(a,pointer,0x29);if !ok{return {subject=p}};i.referee_present=true;i.referee24=i8(official[0x24]);i.referee28=i8(official[0x28])}
 if s.loop_checkpoint==0x006E9B8A||read_u32(a,0xFF100)==0x31524944||read_u32(a,0xFF324)>=110{return loop_receive_direction_power(s,table,p,i,after_shot)}
 result,ok:=g.action_direction_prefix(i,table);if !ok{return {subject=p}}
 copy(a[0x475A:0x476A],result.phase[:]);put_u16(a,0xF5BA,u16(result.balance));s.model.random=result.random
 if result.boundary!=0{return {ok=true,subject=p,boundary=result.boundary}}
 if after_shot{return {ok=true,subject=p,boundary=0x007024F9}}
 if loop_receive_checkpoint(s,0x006F7974){return {ok=true,subject=p,boundary=0x006F7974}}
 return loop_receive_owner(s,table,p)
}

loop_receive_owner :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;q:=int(v[0]-FIXTURE_BASE)
 // 006F797A stores the actual AL from the direction helper in the argument.
 s.loop_arrival_args[1]=u32(s.loop_receive_direction_result)
 x,y:=i8(a[q+0x102]),i8(a[q+0x103]);side:=a[p+0x27]
 if a[0x8EBB]!=0&&x>=2&&x<=6&&((side==0&&y>=10&&y<=11)||(side!=0&&y>=0&&y<=1)){
  if read_u32(a,0xFF324)<18||s.loop_checkpoint==0x006F79CF{return {ok=true,subject=p,boundary=0x006F79CF}}
  possible:=g.action_post_special(i8(v[2]))||s.loop_receive_direction_values[2]!=0
  if !possible{draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,q+0x31))),s.model.precision);if !ok{return {subject=p}};possible=draw< -10}
  if possible{
   draw,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
   if draw!=0{
    s.loop_action_message={0x2168,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1}
    if read_u32(a,0xFF324)<151||s.loop_checkpoint==0x006F7A25{return {ok=true,subject=p,boundary=0x006F7A25}}
    notice:=loop_commentary_apply(s,table,p,s.loop_action_message);if !notice.ok||notice.boundary!=0{return notice}
   }
  }
 }
 if s.loop_receive_direction_result!=0{
  // 006F7A32: a nonzero first direction result consumes RNG(30) before the
  // apply/commentary continuation. A nonzero draw enters 006F7B20; the zero
  // draw still needs the local-10 flag and the slot write.
  draw30,ok:=r.bounded(&s.model.random,table,0x1e,s.model.precision);if !ok{return {subject=p}}
  if draw30!=0{return loop_receive_apply(s,table,p)}
  if read_u32(a,0xFF324)>=146&&s.loop_checkpoint!=0x006F7A32 {
   // 006F7A48 tests selector local3C, not the direction output flag.
   if v[3]!=0{return loop_receive_apply(s,table,p)}
   values:=s.loop_receive_direction_values
   _=commentary_slot_write(a,u16(v[2]),FIXTURE_BASE+u32(q),FIXTURE_BASE+u32(p),0,u8(s.loop_receive_direction_result),a[p+0x102],a[p+0x103],values[0],values[1])
   // 006F7A89 ->006F8458 clears AL before the common receiver tail.
   s.loop_receive_direction_result=0;s.loop_arrival_args[1]=0
   return loop_receive_after_direction(s,table,p)
  }
  return {ok=true,subject=p,boundary=0x006F7A32}
 }
 if i16(s.loop_arrival_values[0])<=i16(v[1]) {
  draw,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
  if draw==0{return loop_receive_second_direction(s,table,p)}
 }else{return loop_receive_second_direction(s,table,p)}
 return loop_receive_after_direction(s,table,p)
}

loop_receive_after_direction :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;q:=int(v[0]-FIXTURE_BASE)
 if s.loop_receive_direction_values[2]!=0&&read_u32(a,0xFF324)<110{return {ok=true,subject=p,boundary=0x006F8469}}
 put_u16(a,q+0x198,u16(i16(i8(v[2]))))
 if i8(s.loop_arrival_values[5])!=4 {
  a[q+4]+=1;role:=role_query(a,0,q);penalty:=u16(70);if role&0x30!=0&&role&0x880!=0{penalty=59};put_u16(a,q+0x35,read_u16(a,q+0x35)-penalty)
 }
 if i16(s.loop_arrival_values[0])>i16(v[1]){
  if read_u32(a,0xFF324)>=21&&i8(s.loop_arrival_values[5])==4{return loop_receive_source_win(s,table,p)}
  if read_u32(a,0xFF324)>=110&&i8(s.loop_arrival_values[5])<4{return loop_receive_uncontested(s,table,p,q)}
  return {ok=true,subject=p,boundary=0x006F979B}
 }
 if read_u32(a,0xFF324)>=110 {
  special:=g.action_post_special(i8(v[2]))||s.loop_receive_direction_values[2]!=0
  if !special {
   draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,q+0x31))),s.model.precision);if !ok{return {subject=p}}
   special=draw< -10
  }
  if special&&g.position_box_target(a[q+0x27],i8(a[q+0x102]),i8(a[q+0x103])){return loop_receive_special_message(s,table,p,q)}
 }else{
  if v[2]!=21{return {ok=true,subject=p,boundary=0x006F8D80}}
  draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,q+0x31))),s.model.precision);if !ok{return {subject=p}}
  if draw< -10{return {ok=true,subject=p,boundary=0x006F8DAE}}
 }
 if loop_receive_checkpoint(s,0x006F8DD1){return {ok=true,subject=p,boundary=0x006F8DD1}}
 return loop_receive_message(s,table,p)
}

loop_receive_message :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;q:=int(v[0]-FIXTURE_BASE);pc:=s.model.precision
 code:=u32(0)
 if v[2]==21||v[2]==46{
  draw,ok:=r.bounded(&s.model.random,table,6,pc);if !ok{return {subject=p}}
  s.loop_arrival_args[0]=u32(draw);s.loop_arrival_values[4]=u32(draw)
  candidate,candidate_ok:=n.sb_f32(read_u32(a,q+0xAD));source,source_ok:=n.sb_f32(read_u32(a,p+0xAD));if !candidate_ok||!source_ok{return {subject=p}}
  value:=n.sb_add(n.sb_add(n.sb_int(draw),candidate,pc),n.sb_int(3),pc)
  code=n.sb_compare(value,source)<0?u32(0x2164):u32(0x1F5D)
 }else{
  switch v[2] {
  case 34,44: code=0x2150
  case 42,43: code=0x1F64
  case 45: code=0x1F62
  case 19,33:
   if read_u32(a,0xFF324)<113{return {ok=true,subject=p,boundary=0x006F8DD1}}
   code=0x1F62
  case 41:
   if read_u32(a,0xFF324)<113{return {ok=true,subject=p,boundary=0x006F8DD1}}
   code=0x1F61
  case:
   if read_u32(a,0xFF324)<113{return {ok=true,subject=p,boundary=0x006F8DD1}}
   if v[2]==1{
    if read_u32(a,0xFF324)<135||loop_receive_checkpoint(s,0x006F8DEF){return {ok=true,subject=p,boundary=0x006F8DEF}}
    //0070D430: successful catch. The failure/placement arm remains explicit.
    gap:=i16(u16(v[1]-s.loop_arrival_values[0]))
    if gap<=1000{
     info,known:=loop_record(a,read_u32(a,q+0x6D),0x22);if !known{return {subject=p}}
     attribute,valid:=n.sb_f32(read_u32(a,q+0xA5));if !valid{return {subject=p}}
     bound:=n.sb_ftol(n.sb_add(n.sb_int(i32(i8(info[0x21]))),attribute,pc))
     first,ok:=r.bounded(&s.model.random,table,bound,pc);if !ok{return {subject=p}}
     second,good:=r.bounded(&s.model.random,table,20,pc);if !good{return {subject=p}}
     if first<second{return {ok=true,subject=p,boundary=0x0070D476}}
    }
    message:=loop_commentary_apply(s,table,p,{0x1FE2,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1});if !message.ok||message.boundary!=0{return message}
    return loop_receive_finish(s,table,p)
   }
   // The remaining entries of 006F9ED0, including out-of-range signed
   // commands, jump directly to the common suffix without a message.
   return loop_receive_finish(s,table,p)
  }
 }
 s.loop_action_message={code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),u32(a[p+0x2E]),u32(a[p+0x27]),0,1}
 queued:=loop_commentary_apply(s,table,p,s.loop_action_message);if !queued.ok||queued.boundary!=0{return queued}
 if loop_receive_checkpoint(s,0x006F9152){return {ok=true,subject=p,boundary=0x006F9152}}
 return loop_receive_finish(s,table,p)
}

// 006F8E20..006F9152: optional command commentary after a special reception.
loop_receive_special_message :: proc(s:^Match_State,table:[]i32,p,q:int)->Loop_Off_Ball {
 if loop_receive_checkpoint(s,0x006F8E20){return {ok=true,subject=p,boundary=0x006F8E20}}
 draw,ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !ok{return {subject=p}}
 if draw!=0{return loop_receive_message(s,table,p)}
 a:=s.fixture.arena[:];code:=u32(0x1FE9)
 switch u8(s.loop_receive_selected[2]) {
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
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),u32(a[p+0x2E]),u32(a[p+0x27]),0,1})
 if !message.ok||message.boundary!=0{return message}
 if i8(s.loop_arrival_values[5])<4 {
  value,valid:=r.bounded(&s.model.random,table,50,s.model.precision);if !valid{return {subject=p}}
  code=0x20E8
  switch value {case 0,2,5,6,9:code=0x20EB;case 1:code=0x20EA}
  message=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,255,u32(a[q+0x27]==0),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 if loop_receive_checkpoint(s,0x006F9152){return {ok=true,subject=p,boundary=0x006F9152}}
 return loop_receive_finish(s,table,p)
}
