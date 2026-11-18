package match
import g "../geometry"
import n "../numeric"
import rec "../records"

//006F1AC7: reached primary1F79/secondary-1 and central, far kind6 taker.
loop_carrier_event_phase :: proc(s:^Match_State,table:[]i32,p,q:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];event:=s.loop_carrier_apply
 if i32(event[3])> -1{
  secondary:=loop_carrier_secondary_notice(s,table,p,q)
  if !secondary.ok||secondary.boundary!=0{return secondary}
 }
 if event[2]!=0x1F79{return {ok=true,subject=p,boundary=0x006F1C5F}}
 side:=a[p+0x27]
 best:=-1
 live_kind7:=read_u32(a,0xFF324)>=110&&event[0]==7
 // The shared selector implements close kind 6 as well, including actual
 // captured manager takers. Retain kind-specific commentary below.
 if live_kind7||read_u32(a,0xFF324)>=111 {
  taker,boundary,ok:=loop_kind7_select_taker(s,side)
  if !ok||boundary!=0{return {ok=ok,subject=p,boundary=boundary}}
  if taker!=0{best=taker}
 }else{
  taker,selection:=loop_free_kick_taker(s,p)
  if !selection.ok||selection.boundary!=0{return selection}
  best=taker
 }
 s.loop_carrier_event_taker=best<0?0:FIXTURE_BASE+u32(best)
 if read_u32(a,0xFF324)<88{return {ok=true,subject=p,boundary=0x006F1AF2}}
 if event[0]==7&&!live_kind7{return {ok=true,subject=p,boundary=0x006F1B28}}
 code:=live_kind7&&best>=0?u32(0x21E2):event[2]
 actor:=live_kind7&&best>=0?u32(a[best+0x2E]):u32(255)
 s.loop_action_message={code,FIXTURE_BASE,actor,u32(side),255,255,0,1}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 if read_u32(a,0xFF324)<89{return {ok=true,subject=p,boundary=0x006F1B43}}
 x,py:=i8(a[p+0x102]),i8(a[p+0x103])
 if live_kind7 {
  advanced:=side==1&&py<4||side==0&&py>7
  goal_area:=x>=2&&x<=6&&(side==0&&py>=10&&py<=11||side==1&&py>=0&&py<=1)
  if best>=0&&s.loop_carrier_direction_values[2]==0&&advanced&&!goal_area {
   message=loop_commentary_apply(s,table,p,{0x21E1,FIXTURE_BASE,actor,u32(side),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }
 }else{
  if read_u32(a,0xFF324)<137{
   if s.loop_carrier_direction_values[2]!=0||x<2||x>6{return {ok=true,subject=p,boundary=0x006F1B4E}}
   if side==1&&py<4||side==0&&py>7{return {ok=true,subject=p,boundary=0x006F1C3D}}
  }else{
   if s.loop_carrier_direction_values[2]!=0{return {ok=true,subject=p,boundary=0x006F1B4E}}
   if best>=0&&(side==1&&py<4||side==0&&py>7){
    follow:=x<2||x>6?u32(0x21DF):u32(0x21E0)
    message=loop_commentary_apply(s,table,p,{follow,FIXTURE_BASE,u32(a[best+0x2E]),u32(side),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
   }
  }
 }
 if !g.action_post_special(i8(s.loop_carrier_selected[2])){
  if read_u32(a,0xFF324)<111||s.loop_checkpoint==0x006F1C77{return {ok=true,subject=p,boundary=0x006F1C77}}
  // Same optional foul notices, 006BB8D0 team scaling and 00716E10
  // discipline trials as the established dribble caller. Primary is 1F79,
  // so the extra 1F7A follow-up alternative is not applicable here.
  tail:=loop_dribble_foul_tail(s,table,p,q,u8(s.loop_carrier_direction_values[2]),u8(event[0]),event[1])
  if !tail.ok||tail.boundary!=0{return tail}
 }
 a[0x8EA7]=a[p+0x102];a[0x8EA8]=a[p+0x103];a[0x8EAE]=side;put_u32(a,0xF582,0)
 put_u16(a,q+0x35,read_u16(a,q+0x35)-25)
 s.loop_carrier_event_completed=true
 return {ok=true,subject=p}
}

// 006CEB90 kind 6, central free kick.
loop_free_kick_taker :: proc(s:^Match_State,p:int,allow_close:=false)->(int,Loop_Off_Ball) {
 a:=s.fixture.arena[:]
 side:=a[p+0x27];x,y:=i8(a[0x8EA7]),i8(a[0x8EA8])
 if side>1||a[0x8EB2]!=6||x<2||x>6||((side==0&&y<=1)||(side==1&&y>=10)){return -1,{ok=true,subject=p,boundary=0x006CEB90}}
 distance,valid:=g.pitch_distance(x,y,4,side==0?i8(11):i8(0));if !valid{return -1,{subject=p}}
 d,ok:=n.sb_f32(transmute(u32)distance);if !ok{return -1,{subject=p}}
 close:=n.sb_compare(d,n.sb_f64(0x4010666666666666))<0
 if close {
  if !allow_close{return -1,{ok=true,subject=p,boundary=0x006CF277}}
  meta,valid:=loop_record(a,read_u32(a,0x4792),0x42);if !valid{return -1,{subject=p}}
  query:=s.loop_choice_context.model.external[side]
  query.mode=i32(meta[0x40+side]==0);query.selector=0
  row,found:=rec.external_lookup(query);if !found{return -1,{subject=p}}
  if row.index>=0 {
   takers:=s.loop_choice_context.free_kick_takers
   if int(row.index)>=len(takers){return -1,{ok=true,subject=p,boundary=0x00897990}}
   group:=side==0&&x<4||side==1&&x>4?0:2
   if takers[row.index][group]>=0||takers[row.index][group+1]>=0{return -1,{ok=true,subject=p,boundary=0x00897990}}
  }
 }
 best:=-1;score:=i16(-1);keeper:=read_u32(a,0xF59E+int(side)*4)
 for slot in 0..<20{
  z:=PLAYERS+(int(side)*20+slot)*STRIDE
  if i8(a[z+0x19])<0||FIXTURE_BASE+u32(z)==keeper{continue}
  if i8(a[z+0x19])>10||read_u32(a,z+0x6D)==0{a[z+0x19]=255;continue}
  value:i16
  if close {
   aux,valid:=loop_record(a,read_u32(a,z+0x6D),0x2A);if !valid{return -1,{subject=p}}
   staff,staff_ok:=loop_record(a,read_u32(a,z+0x69),0x19);if !staff_ok{return -1,{subject=p}}
   value=i16(i8(aux[0x29]))*5+i16(i8(a[z+0x109]))*2
   if value>0 {
    pc:=s.model.precision;age:=i8(staff[0x18])
    if age<24 {
     factor:=age<20?n.sb_f64(0x3feb333333333333):n.sb_f64(0x3fee666666666666)
     value=i16(n.sb_ftol(n.sb_mul(n.sb_int(i32(value)),factor,pc)))
    }
    factor:=n.sb_add(n.sb_mul(n.sb_int(i32(i16(read_u16(aux,0xB)))),n.sb_f64(0x3efa36e2eb1c432d),pc),n.sb_f64(0x3fe8000000000000),pc)
    value=i16(n.sb_ftol(n.sb_mul(factor,n.sb_int(i32(value)),pc)))
   }
  }else{
   distance,valid:=g.pitch_distance(i8(a[z+0x102]),i8(a[z+0x103]),x,y);if !valid{return -1,{subject=p}}
   raw,raw_ok:=n.sb_f32(transmute(u32)distance);ability,ability_ok:=n.sb_f32(read_u32(a,z+0xA1));if !raw_ok||!ability_ok{return -1,{subject=p}}
   value=i16(n.sb_ftol(n.sb_sub(ability,n.sb_mul(raw,raw,s.model.precision),s.model.precision)))
  }
  if best<0||value>score{best=z;score=value}
 }
 if best<0{return -1,{ok=true,subject=p,boundary=0x006CF66F}}
 return best,{ok=true,subject=p}
}
