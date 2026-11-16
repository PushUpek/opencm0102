package match

// 00704588/007045C4, then the shared actor notices and jump-table entry0
// at00704B0F. Results2,3,4 all continue into00704C5D.
loop_shot_miss_close :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,value:u8,previous_control:i16,high_pressure:bool)->Loop_Off_Ball {
 a:=s.fixture.arena[:];action:=s.loop_dispatch_frame[0x88]
 code,style:=u32(0x1FC2),u32(0)
 if value==3 {
  style=6
  if action==57||action==3{style=5;code=0x1FC1}else{code=0x1FC0}
 }
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,style,1})
 if !message.ok||message.boundary!=0{return message}
 player:[446]u8;copy(player[:],a[p:p+STRIDE])
 codes:=[4]i16{0x219E,0x21B1,0x21B2,0x21B7}
 for candidate in codes {
  present,step:=loop_shot_actor_value(s,table,p,player,candidate)
  if !step.ok||step.boundary!=0{return step}
  if present {
   event:=loop_commentary_apply(s,table,p,{u32(u16(candidate)),FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
   if !event.ok||event.boundary!=0{return event}
   break
  }
 }
 if s.loop_checkpoint==0x00704B0F{return {ok=true,subject=p,boundary=0x00704B0F}}
 return loop_shot_miss_low(s,table,p,shot,previous_control,high_pressure)
}
