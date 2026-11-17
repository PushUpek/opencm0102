package match
import g "../geometry"
import r "../random"

// 006F8419..006F8CF6. In this direction the original source is the
// offender and the selected player is the recipient of the restart.
loop_receive_second_apply :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];q:=int(s.loop_receive_selected[0]-FIXTURE_BASE)
 if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006F8419{return {ok=true,subject=p,boundary=0x006F8419}}
 roll,valid:=r.bounded(&s.model.random,table,10,s.model.precision);if !valid{return {subject=p}}
 if roll==0{
  if read_u32(a,0xFF324)<117||s.loop_checkpoint!=0||s.loop_receive_direction_values[2]!=0{return {ok=true,subject=p,boundary=0x006F8427}}
  values:=s.loop_receive_direction_values
  _=commentary_slot_write(a,u16(s.loop_arrival_values[6]),FIXTURE_BASE+u32(p),FIXTURE_BASE+u32(q),0,u8(s.loop_receive_direction_result),a[p+0x102],a[p+0x103],values[0],values[1])
  s.loop_receive_direction_result=0;s.loop_arrival_args[1]=0
  return loop_receive_after_direction(s,table,p)
 }
 values:=s.loop_receive_direction_values
 input:=g.Action_Direction_Apply_Input{
  tokens={FIXTURE_BASE+u32(p),FIXTURE_BASE+u32(q)},flag=u8(s.loop_receive_direction_result),
  kind=values[0],score=i8(values[1]),special=0,extra=values[2],
  match_present=read_u32(a,0xF5B2)!=0,match_mode=a[0x8EB3],clock=i16(read_u16(a,0x8ED0)),
  counters={a[0xF5C9],a[0xF5FF]},random=s.model.random,precision=s.model.precision,
 }
 copy(input.players[0][:],a[p:p+STRIDE]);copy(input.players[1][:],a[q:q+STRIDE])
 applied,ok:=g.action_direction_apply(input,table);if !ok{return {subject=p}}
 copy(a[p:p+STRIDE],applied.players[0][:]);copy(a[q:q+STRIDE],applied.players[1][:])
 a[0xF5C9]=applied.counters[0];a[0xF5FF]=applied.counters[1];s.model.random=applied.random
 code:=u32(0x1FE9)
 switch u8(s.loop_arrival_values[6]) {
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
 announced:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),0,1})
 if !announced.ok||announced.boundary!=0{return announced}
 secondary:=u32(0xFFFFFFFF)
 switch applied.flag {
 case 2:secondary=0x1FF9
 case 3:secondary=0x1FF7
 case 4:secondary=0x1FF8
 case 5:secondary=0x1FF6
 case:
  draw,valid:=r.bounded(&s.model.random,table,7,s.model.precision);if !valid{return {subject=p}}
  if i32(i8(values[1]))>draw+2{secondary=0x210A}
 }
 if applied.flag==7{a[0x8EB2]=7}else{
  if g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p,boundary=0x006F8834}}
  a[0x8EB2]=6
 }
 side:=u8(a[p+0x27]==0)
 a[0x8EA7]=a[p+0x102];a[0x8EA8]=a[p+0x103];a[0x8EAE]=side;put_u32(a,0xF582,0)
 if secondary!=0xFFFFFFFF{
  if read_u32(a,0xFF324)<128{return {ok=true,subject=p,boundary=0x006F87BE}}
  //006F87BE..006F89AF: optional country notice, then the actual
  //disciplinary message. Removal is a separate native continuation.
  draw,draw_ok:=r.bounded(&s.model.random,table,4,s.model.precision);if !draw_ok{return {subject=p}}
  if draw==0{
   first,good:=r.bounded(&s.model.random,table,i32(i8(values[1])),s.model.precision);if !good{return {subject=p}}
   second,known:=r.bounded(&s.model.random,table,20,s.model.precision);if !known{return {subject=p}}
   if first>second{
    fixture,valid:=loop_record(a,read_u32(a,0x4792),0x24);if !valid{return {subject=p}}
    club,valid_club:=loop_record(a,read_u32(fixture,a[p+0x27]==0?0x20:0x1C),0x57);if !valid_club{return {subject=p}}
    if token:=read_u32(club,0x53);token!=0{
     country,valid_country:=loop_record(a,token,0x78);if !valid_country{return {ok=true,subject=p,boundary=0x006F8900}}
     if country[0x77]==8{
      announced=loop_commentary_apply(s,table,p,{0x20F5,FIXTURE_BASE,0,0,255,255,0,1})
      if !announced.ok||announced.boundary!=0{return announced}
     }
    }
   }
   announced=loop_commentary_apply(s,table,p,{0x2109,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
   if !announced.ok||announced.boundary!=0{return announced}
  }
  announced=loop_commentary_apply(s,table,p,{secondary,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !announced.ok||announced.boundary!=0{return announced}
  if applied.flag>=3&&applied.flag<=6{return {ok=true,subject=p,boundary=0x006F89A1}}
 }
 best,boundary,found:=loop_kind7_select_taker(s,side);if !found{return {subject=p}};if boundary!=0{return {ok=true,subject=p,boundary=boundary}}
 actor:=u32(255);code=0x1F79
 if best!=0&&applied.flag==7{actor=u32(a[best+0x2E]);code=0x21E2}
 announced=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,actor,u32(side),255,255,0,1})
 if !announced.ok||announced.boundary!=0{return announced}
 if best!=0&&values[2]==0 {
  x,y:=i8(a[p+0x102]),i8(a[best+0x103]);advanced:=a[best+0x27]==1&&y<4||a[best+0x27]==0&&y>7
  if advanced {
   follow:=u32(0x21E0)
   if applied.flag==7 {
    if !g.position_box_target(u8(a[p+0x27]==0),i8(a[best+0x102]),y){follow=0x21E1}else{follow=0}
   }else if x<2||x>6{follow=0x21DF}
   if follow!=0{announced=loop_commentary_apply(s,table,p,{follow,FIXTURE_BASE,u32(a[best+0x2E]),u32(side),255,255,0,1});if !announced.ok||announced.boundary!=0{return announced}}
  }
 }
 if g.action_post_special(i8(s.loop_arrival_values[6])){put_u16(a,p+0x35,read_u16(a,p+0x35)-25);return {ok=true,subject=p}}
 if values[2]!=0{return {ok=true,subject=p,boundary=0x006F8B9E}}
 draw,draw_ok:=r.bounded(&s.model.random,table,9,s.model.precision);if !draw_ok{return {subject=p}}
 if draw==0{
  if read_u32(a,0xFF324)<122{return {ok=true,subject=p,boundary=0x006F8C30}}
  //006F8C30..006F8CD0: team reaction, then the original conditional
  // follow-up. No actor is attached to these three team messages.
  announced=loop_commentary_apply(s,table,p,{0x20DF,FIXTURE_BASE,255,u32(a[p+0x27]),255,255,0,1})
  if !announced.ok||announced.boundary!=0{return announced}
  reaction,good:=r.bounded(&s.model.random,table,3,s.model.precision);if !good{return {subject=p}}
  if reaction==0{
   announced=loop_commentary_apply(s,table,p,{0x20E0,FIXTURE_BASE,255,u32(a[p+0x27]),255,255,0,1})
   if !announced.ok||announced.boundary!=0{return announced}
  }
  if applied.flag>=3&&applied.flag<=6||code==0x1F7A{
   reaction,good=r.bounded(&s.model.random,table,2,s.model.precision);if !good{return {subject=p}}
   if reaction!=0{
    announced=loop_commentary_apply(s,table,p,{0x20D9,FIXTURE_BASE,255,u32(a[p+0x27]),255,255,0,1})
    if !announced.ok||announced.boundary!=0{return announced}
   }
  }
 }
 scaled:=loop_foul_scale_team(s,table,p,p,applied.float_bits);if !scaled.ok||scaled.boundary!=0{return scaled}
 put_u16(a,p+0x35,read_u16(a,p+0x35)-25)
 return {ok=true,subject=p}
}
