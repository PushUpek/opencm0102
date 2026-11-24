package match
import r "../random"

// 0070FC0A: reached command33/cooldown below threshold, phase neither4 nor255.
loop_contest_ball :: proc(s:^Match_State,table:[]i32,p,q:int,command:u8)->Loop_Off_Ball {
 a:=s.fixture.arena[:];limit:=command==19?i16(400):(command==33||command==45)?i16(250):i16(100)
 if i16(read_u16(a,q+0x19C))>=limit||a[0x8EA9]==4||a[0x8EA9]==255{return {ok=true,subject=p,boundary=0x0070FCFB}}
 side:=a[p+0x27];if side>1{return {subject=p}}
 // Native0070FFA2 adds the caller's stack byte+12 (selector output1).
 // Keep this local across action_result/follow, which can run nested selectors.
 source_increment:=u8(s.loop_dribble_selected[4])
 s.loop_contest_ball_args={u32(a[p+0x102]),u32(a[p+0x103]),1,u32(side==0),0,1,0}
 if read_u32(a,0xFF324)<60{return {ok=true,subject=p,boundary=0x0070FC7B}}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
 input:=Action_Result_Input{x=a[p+0x102],y=a[p+0x103],spread=1,target=i8(side==0),flag5=0,flag6=1,keeper= -1}
 placed,ok:=action_result(a,input,s.model.angles[:],nil,&source,203);if !ok{return {subject=p}}
 if placed.keeper_branch!=0{return {ok=true,subject=p,boundary=placed.keeper_branch==1?0x0070A910:0x0070C040}}
 if placed.boundary==ACTION_RESULT_FOLLOW{follow:=loop_follow_ball(s,table,p,input.target);if !follow.ok||follow.boundary!=0{return follow}}
 if read_u32(a,0xFF324)<61{return {ok=true,subject=p,boundary=0x0070FC80}}
 s.loop_contest_busy_flag=0
 if a[0x8EB2]==0{
  first,first_ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !first_ok{return {subject=p}}
  second,second_ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !second_ok{return {subject=p}}
  bound:=3-i32(i32(i8(a[q+0x10D]))>first)-i32(i32(i8(a[q+0x10C]))>second)
  busy,busy_ok:=r.bounded(&s.model.random,table,bound,s.model.precision);if !busy_ok{return {subject=p}}
  a[q+0x2B]=u8(busy);s.loop_contest_busy_flag=1
 }
 if read_u32(a,0xFF324)<62{return {ok=true,subject=p,boundary=0x0070FF38}}
 a[q+5]+=1;bonus:=u16(s.loop_contest_busy_flag!=0?120:200);if role_query(a,0,q)&6==0{bonus*=2};put_u16(a,q+0x35,read_u16(a,q+0x35)+bonus)
 a[p+0x2B]+=source_increment
 if s.loop_contest_busy_flag!=0{
  draw,draw_ok:=r.bounded(&s.model.random,table,7,s.model.precision);if !draw_ok{return {subject=p}}
  if draw==0{
   s.loop_action_message={0x1F41,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1}
   if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x0070FFE7{return {ok=true,subject=p,boundary=0x0070FFE7}}
   message:=loop_commentary_apply(s,table,p,s.loop_action_message)
   if !message.ok||message.boundary!=0{return message}
   // 0070FFEC returns from0070EC80; its dispatcher caller007139D2
   // still writes command16, including this early commentary return.
   put_u16(a,p+0x198,16)
   return loop_dispatch_finish(s,p)
  }
 }
 put_u16(a,p+0x198,16);return loop_dispatch_finish(s,p)
}
