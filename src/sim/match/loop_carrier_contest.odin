package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Selected opponent after006CFE10 returns at006F0E7A. Reached source state17
// branches to006F124F, then announces the duel unless the opponent is a keeper.
loop_carrier_contest :: proc(s:^Match_State,table:[]i32,p:int) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];selected:=s.loop_carrier_selected;target:=selected[0]
 s.loop_carrier_score_unknown=false
 q:=int(target-FIXTURE_BASE);if q<PLAYERS||q+STRIDE>len(a){return {subject=p}}
 prior:=read_u16(a,p+0x198)
 prior_other:=prior!=15&&prior!=16&&prior!=17&&prior!=18
 if prior_other{
  if read_u32(a,0xFF324)<82{return {ok=true,subject=p,boundary=0x006F0EA9}}
  if role_query(a,0,p)!=1{
   draw,ok:=r.bounded(&s.model.random,table,20,s.model.precision);if !ok{return {subject=p}}
   if draw==0{
    message:=loop_carrier_position_message(s,table,p)
    if !message.ok||message.boundary!=0{return message}
   }
  }
  if read_u32(a,0xFF324)<83{return {ok=true,subject=p,boundary=0x006F124F}}
 }
 if role_query(a,0,q)!=1 {
  s.loop_action_message={0x1F4D,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),0,1}
  message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 }
 if read_u32(a,0xFF324)<75{return {ok=true,subject=p,boundary=0x006F1296}}
 if i16(selected[1])<i16(s.loop_carrier_values[1]){
  draw,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
  if draw!=0{
   if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006F12B4{return {ok=true,subject=p,boundary=0x006F12B4}}
   return loop_carrier_skip_direction(s,table,p,q)
  }
 }
 s.loop_carrier_direction_args={target,FIXTURE_BASE+u32(p),selected[2],0xFFFFFFFF,0}
 input,ok:=loop_pair_direction_input(s,p,s.loop_carrier_direction_args,allow_missing_context=true);if !ok{return {subject=p}}
 // A successful 19/33/34 reaches apply through either carrier route. The
 // optional prelude reads only the common result and special flag.
 defer_score:=read_u32(a,0xFF324)>=111
 result,valid:=g.action_direction_complete(input,table,context_unknown=read_u32(a,0xFF100)!=0x31524944,defer_context_score=defer_score);if !valid{return {subject=p}}
 copy(a[q:q+STRIDE],result.players[0][:]);copy(a[p:p+STRIDE],result.players[1][:])
 copy(a[0x475A:0x476A],result.prefix.phase[:]);put_u16(a,0xF5BA,u16(result.prefix.balance));s.model.random=result.random
 s.loop_carrier_direction_values={u32(result.value),u32(result.outputs[1]),u32(result.outputs[2]),u32(result.outputs[0])}
 s.loop_carrier_score_unknown=result.score_unknown;s.loop_carrier_score_alternative=result.alternative_score
 if result.prefix.boundary!=0{return {ok=true,subject=p,boundary=result.prefix.boundary}}
 if prior_other&&read_u32(a,0xFF324)>=83{
  if read_u32(a,0xFF324)<84{return {ok=true,subject=p,boundary=0x006F131F}}
  return loop_carrier_apply(s,table,p,q)
 }
 if read_u32(a,0xFF324)<76{return {ok=true,subject=p,boundary=0x006F131F}}
 return loop_carrier_return(s,table,p)
}

// 006F12B4 -> 006F1E59. The direction call was skipped and its flag is zero.
loop_carrier_skip_direction :: proc(s:^Match_State,table:[]i32,p,q:int) -> Loop_Off_Ball {

 a:=s.fixture.arena[:]
 selected:=s.loop_carrier_selected
 put_u16(a,q+0x198,u16(i16(i8(selected[2]))))
 a[q+4]+=1
 role:=role_query(a,0,q)
 penalty:=u16(70)
 if role&0x30!=0&&role&0x880!=0{penalty=59}
 put_u16(a,q+0x35,read_u16(a,q+0x35)-penalty)
 if a[p+0x1D]!=0{return {ok=true,subject=p,boundary=0x006F39AF}}
 score:=i16(s.loop_carrier_values[1])
 if score<1&&!(read_u32(a,0xFF324)>=156&&s.loop_carrier_args[5]==4){return {ok=true,subject=p,boundary=0x006F1EB1}}
 return loop_carrier_outscore(s,table,p,q,score)
}

// Both direction outcomes reach 006F283A when the carrier keeps the ball.
loop_carrier_outscore :: proc(s:^Match_State,table:[]i32,p,q:int,score:i16) -> Loop_Off_Ball {

 a:=s.fixture.arena[:]
 shared:=loop_carrier_advantage(s,table,p,score)
 if !shared.ok||shared.boundary!=0{return shared}

 command:=s.loop_carrier_values[2]
 if command==15&&read_u32(a,0xFF324)>=110 {
  a[q+0x2B]+=u8(s.loop_carrier_selected[4])
  a[p+0x11]+=1
  put_u16(a,p+0x35,read_u16(a,p+0x35)+75)
  put_u32(a,0x4782,read_u32(a,0x4782)+300)
  put_u32(a,0x4786,read_u32(a,0x4786)+300)
  a[0x8EA9]=0
  s.loop_action_message={0x1F49,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),0,1}
  message:=loop_commentary_apply(s,table,p,s.loop_action_message)
  if !message.ok||message.boundary!=0{return message}
  return {ok=true,subject=p,boundary=0x006F3A67}
 }
 ordinary_dribble:=read_u32(a,0xFF324)>=110&&command==17&&a[0x8EA9]!=4
 if (command!=18&&!ordinary_dribble)||role_query(a,0,q)==1{return {ok=true,subject=p,boundary=0x006F2A65}}
 a[q+0x2B]+=u8(max(i8(2),i8(s.loop_carrier_selected[4])))
 put_u32(a,0x4782,read_u32(a,0x4782)+400)
 put_u32(a,0x4786,read_u32(a,0x4786)+400)
 put_u16(a,p+0x35,read_u16(a,p+0x35)+100)
 a[p+0x11]+=1
 pc:=s.model.precision
 draw,ok:=r.bounded(&s.model.random,table,(i32(i8(a[p+0x17]))+1)*20,pc)
 if !ok{return {subject=p}}
 if draw==0{return {ok=true,subject=p,boundary=0x006F2B5D}}
 a[0x8EA9]=0

 source,source_ok:=n.sb_f32(read_u32(a,p+0x71))
 opponent,opponent_ok:=n.sb_f32(read_u32(a,q+0x71))
 if !source_ok||!opponent_ok{return {subject=p}}
 code:=u32(0x1F4A)
 if n.sb_compare(source,n.sb_int(15))>0||n.sb_compare(n.sb_sub(source,opponent,pc),n.sb_int(10))>0{
  if ordinary_dribble||read_u32(a,0xFF324)<133{return {ok=true,subject=p,boundary=ordinary_dribble?u32(0x006F3305):u32(0x006F2CD7)}}
  //006F2CD7: compare the source95 FTOL draw with a separate rng30.
  field,known:=n.sb_f32(read_u32(a,p+0x95));if !known{return {subject=p}}
  first,valid:=r.bounded(&s.model.random,table,n.sb_ftol(field),pc);if !valid{return {subject=p}}
  second,valid_second:=r.bounded(&s.model.random,table,30,pc);if !valid_second{return {subject=p}}
  if first<second{code=0x2173}
 }
 side:=a[p+0x27]
 s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),u32(a[q+0x2E]),u32(a[q+0x27]),0,0}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message)
 if !message.ok||message.boundary!=0{return message}
 y:=i8(a[p+0x103]);x:=i8(a[p+0x102])
 if !ordinary_dribble&&s.loop_carrier_args[4]!=0&&!g.position_box_target(u8(side==0),x,y)&&((side==1&&y<3)||(side==0&&y>8)){
  return {ok=true,subject=p,boundary=0x006F2DF0}
 }
 return {ok=true,subject=p,boundary=0x006F3A67}
}
