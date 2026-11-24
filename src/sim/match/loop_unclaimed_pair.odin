package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 006C9D42..006C9E48: apply angular corrections before choosing actor order.
loop_unclaimed_pair :: proc(s:^Match_State,table:[]i32,home,away:[6]u32,x,y:i8)->Loop_Off_Ball {
 a:=s.fixture.arena[:];first,second:=home,away
 actors := [2]^[6]u32{&first,&second}
 for selected in actors {
  p:=int(selected[0]-FIXTURE_BASE)
  delta:=abs(i32(i16(read_u16(a,p+0x19A)))-i32(i16(read_u16(a,0x8ED8))))
  if i16(delta)>180{delta=360-delta}
  selected[1]=u32(u16(i16(selected[1])+i16(2*delta-360)))
 }
 if i16(first[1])<=i16(second[1]){first,second=second,first}
 p,q:=int(first[0]-FIXTURE_BASE),int(second[0]-FIXTURE_BASE)
 if s.loop_checkpoint==0x006C9E48{return {ok=true,subject=p,boundary=0x006C9E48}}
 risk:=loop_pair_risk(s,table,p,second,i16(i8(first[2])));if !risk.ok||risk.boundary!=0{return risk}
 put_u16(a,p+0x35,read_u16(a,p+0x35)+4)
 direction,step:=loop_unclaimed_direction(s,table,p,q,i16(i8(first[2])),{})
 if !step.ok||step.boundary!=0{return step}
 if a[0x8EBB]!=0&&g.position_box_target(a[p+0x27],i8(a[p+0x102]),i8(a[p+0x103])) {
  // 006C9EEA: 006C9CD0 never initializes [esp+0x16] (outputs[2]), and 006E9820
  // only writes *arg7 when it reaches 006E99CC (suffix_called). On early return,
  // native reads the nonzero stack byte left at [esp+0x16].
  possible:=g.action_post_special(i8(first[2]))||direction.outputs[2]!=0||(read_u32(a,0xFF324)>=157&&!direction.suffix_called)
  if !possible {
   draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+0x31))),s.model.precision);if !ok{return {subject=p}}
   possible=draw< -10
  }
  if possible {
   draw,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
   if draw!=0 {
    message:=loop_commentary_apply(s,table,p,{0x2168,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
   }
  }
 }
 if direction.value!=0{
  if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006C9F51{return {ok=true,subject=p,boundary=0x006C9F51}}
  return loop_unclaimed_first_foul(s,table,first,second,direction,x,y)
 }
 event:=loop_event(s,table,p,i16(i8(first[2])));if !event.ok{return {subject=p}}
 if event.event{return {ok=true,subject=p,boundary=0x006CA0F6}}
 other,step2:=loop_unclaimed_direction(s,table,q,p,i16(i8(second[2])),direction.outputs)
 if !step2.ok||step2.boundary!=0{return step2}
 if other.value!=0{return {ok=true,subject=q,boundary=0x006CA011}}
 event2:=loop_event(s,table,q,i16(i8(second[2])));if !event2.ok{return {subject=q}}
 if event2.event{return {ok=true,subject=q,boundary=0x006CA6F9}}
 return loop_unclaimed_pair_result(s,table,first,second,x,y)
}

// The two 006E9820 calls share output bytes but reverse their player arguments.
loop_unclaimed_direction :: proc(s:^Match_State,table:[]i32,p,q:int,command:i16,outputs:[3]u8)->(g.Action_Direction_Complete_Result,Loop_Off_Ball) {
 a:=s.fixture.arena[:]
 input,ok:=loop_pair_direction_input(s,q,{FIXTURE_BASE+u32(p),FIXTURE_BASE+u32(q),u32(u16(command)),0xFFFFFFFF,u32(outputs[2])})
 if !ok{return {},{subject=p}}
 input.outputs=outputs
 result,valid:=g.action_direction_complete(input,table);if !valid{return {},{subject=p}}
 copy(a[p:p+STRIDE],result.players[0][:]);copy(a[q:q+STRIDE],result.players[1][:])
 copy(a[0x475A:0x476A],result.prefix.phase[:]);put_u16(a,0xF5BA,u16(result.prefix.balance));s.model.random=result.random
 return result,{ok=true,subject=p,boundary=result.prefix.boundary}
}

// 006CB16C..006CB2F6: a successful duel updates both participants before possession.
loop_unclaimed_pair_result :: proc(s:^Match_State,table:[]i32,first,second:[6]u32,x,y:i8)->Loop_Off_Ball {
 a:=s.fixture.arena[:];p,q:=int(first[0]-FIXTURE_BASE),int(second[0]-FIXTURE_BASE)
 if i8(first[2])==1{return {ok=true,subject=p,boundary=0x0070D430}}
 draw,ok:=r.bounded(&s.model.random,table,6,s.model.precision);if !ok{return {subject=p}}
 attr,valid:=n.sb_f32(read_u32(a,p+0xAD));other,good:=n.sb_f32(read_u32(a,q+0xAD));if !valid||!good{return {subject=p}}
 value:=n.sb_add(n.sb_add(n.sb_int(draw),attr,s.model.precision),n.sb_int(3),s.model.precision)
 code:=u32(0x1F5D)
 if n.sb_compare(value,other)<0{code=0x2164
 }else if role_query(a,0,q)==1 {
  trial,known:=r.bounded(&s.model.random,table,5,s.model.precision);if !known{return {subject=p}}
  if trial!=0{code=0x214F}
 }
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),0,1})
 if !message.ok||message.boundary!=0{return message}
 put_u16(a,p+0x35,read_u16(a,p+0x35)+40);a[p+7]+=1;a[p+8]+=1;a[q+7]+=1
 loss:=u16(10);if role_query(a,0,q)==1{loss=600};put_u16(a,q+0x35,read_u16(a,q+0x35)-loss)
 distance,known:=g.pitch_distance(i8(a[p+0x102]),i8(a[p+0x103]),4,a[p+0x27]==0?i8(0):i8(11));if !known{return {subject=p}}
 eligible:=true
 if distance>1{eligible,known=coarse_relation(a,p);if !known{return {subject=p}}}
 if eligible{put_u16(a,p+0x35,read_u16(a,p+0x35)+300);a[p+9]+=1}
 score:=i16(first[1])-i16(second[1])
 return loop_unclaimed_collect(s,table,p,i16(i8(first[2])),score,x,y,q,u8(first[5]))
}
