package match
import r "../random"

// Result 2, clear trajectory, keeper flags zero. Preserve the native guards
// before the low-score pressure-list commentary at 007056D8.
loop_shot_miss_low :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,previous_control:i16,high_pressure:bool)->Loop_Off_Ball {
 a:=s.fixture.arena[:];action:=s.loop_dispatch_frame[0x88]
 if high_pressure{return {ok=true,subject=p,boundary=0x00704C6D}}
 if read_i32(a,0x4782)>1680{return {ok=true,subject=p,boundary=0x00704D17}}
 if i16(read_u16(a,p+0x39))>250{return {ok=true,subject=p,boundary=0x0070540E}}
 if previous_control< -135&&action!=58 {
  count:=i32(i8(shot.caller_flag))
  draw,valid:=r.bounded(&s.model.random,table,count*count+4,s.model.precision);if !valid{return {subject=p}}
  if draw!=0 {
   if count==2{
    if read_u32(a,0xFF324)<157||s.loop_checkpoint==0x0070573F{return {ok=true,subject=p,boundary=0x0070573F}}
    pick,pick_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !pick_ok{return {subject=p}}
    if pick==0{
     message:=loop_commentary_apply(s,table,p,{0x2132,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
     if !message.ok||message.boundary!=0{return message}
    }else{
     if s.loop_pressure.appended_count<2{return {subject=p}}
     first,second:=s.loop_pressure.payloads[0],s.loop_pressure.payloads[1]
     opp:=u32(a[p+0x27]==0)
     message:=loop_commentary_apply(s,table,p,{0x2155,FIXTURE_BASE,u32(first[0x2E]),opp,u32(second[0x2E]),opp,0,1})
     if !message.ok||message.boundary!=0{return message}
     codes:=[6]i16{0x219F,0x21A0,0x21B0,0x21B3,0x21B4,0x21B5}
     emitted:=false
     for target in ([2][446]u8{first,second}) {
      if emitted{break}
      for code in codes {
       value,step:=loop_shot_actor_value(s,table,p,target,code)
       if !step.ok||step.boundary!=0{return step}
       if value{
        event:=loop_commentary_apply(s,table,p,{u32(u16(code)),FIXTURE_BASE,u32(target[0x2E]),opp,255,255,0,1})
        if !event.ok||event.boundary!=0{return event}
        emitted=true
        break
       }
      }
     }
    }
   }else if count!=1{
    message:=loop_commentary_apply(s,table,p,{0x2132,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
   }else{
    if s.loop_pressure.appended_count<1{return {subject=p}}
    player:=s.loop_pressure.payloads[0]
    message:=loop_commentary_apply(s,table,p,{0x2154,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(player[0x2E]),u32(a[p+0x27]==0),0,1})
    if !message.ok||message.boundary!=0{return message}
    codes:=[6]i16{0x219F,0x21A0,0x21B0,0x21B3,0x21B4,0x21B5}
    matched_code:=false
    for code in codes {
     value,step:=loop_shot_actor_value(s,table,p,player,code)
     if !step.ok||step.boundary!=0{return step}
     if value{
      event:=loop_commentary_apply(s,table,p,{u32(u16(code)),FIXTURE_BASE,u32(player[0x2E]),u32(a[p+0x27]==0),255,255,0,1})
      if !event.ok||event.boundary!=0{return event}
      matched_code=true
      break
     }
    }
    if !matched_code&&read_u32(a,0xFF324)>=157 {
     // 00705BDC..00705CB3: marked-shooter pocket notice (0x21C6).
     identities:[]Registry_Identity
     if s.registry_known{identities=s.registry_identities[:]}
     mark_count,marker:=0,0
     start:=PLAYERS+int(a[p+0x27]==0)*20*STRIDE
     for i in 0..<20 {
      q:=start+i*STRIDE;if i8(a[q+0x19])<0{continue}
      bits,known:=role_bits_byte(a,0,q);if !known{return {subject=p}}
      if bits&4!=0&&!s.registry_known{return {ok=true,subject=p,boundary=0x007160F0}}
      marked,found,ok:=find_role_player(a,q,0,identities);if !ok{return {subject=p}}
      if found&&marked==p{mark_count+=1;if marker==0{marker=q}}
     }
     if mark_count!=0&&marker!=0&&action!=0x33&&action!=0x35&&shot.caller_flag==1&&
        a[p+0xC]==0&&a[p+0x10]==0&&a[p+0x3]==0&&a[p+0xA]<5&&a[p+0xB]<2 {
      roll20,ok20:=r.bounded(&s.model.random,table,20,s.model.precision);if !ok20{return {subject=p}}
      minute:=i8(i16(read_u16(a,0x8ED0))/11)
      if minute>i8(u8(roll20)+65)&&i16(read_u16(a,p+0x35))<0x1C52&&i16(read_u16(a,marker+0x35))>0x1A5E {
       emit:=true
       if i8(a[p+0x100])>=1 {
        roll_p,ok_p:=r.bounded(&s.model.random,table,i32(i8(a[p+0x100])),s.model.precision);if !ok_p{return {subject=p}}
        emit=roll_p==0
       }
       if emit&&a[marker+0x2E]==player[0x2E]&&a[marker+0x27]==player[0x27] {
        event:=loop_commentary_apply(s,table,p,{0x21C6,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[marker+0x2E]),u32(a[marker+0x27]),0,1})
        if !event.ok||event.boundary!=0{return event}
       }
      }
     }
    }
   }
  }
 }
 player:[446]u8;copy(player[:],a[p:p+STRIDE])
 codes:=[2]i16{0x21A1,0x21A2}
 for code in codes {
  value,step:=loop_shot_actor_value(s,table,p,player,code)
  if !step.ok||step.boundary!=0{return step}
  if value{
   message:=loop_commentary_apply(s,table,p,{u32(u16(code)),FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }
 }
 a[0x8EA8]=a[p+0x27]==0?u8(12):u8(255)
 follow:=loop_follow_ball(s,table,p,i8(a[p+0x27]));if !follow.ok||follow.boundary!=0{return follow}
 return loop_dispatch_finish(s,p)
}
