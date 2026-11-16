package match
import r "../random"

//006F6A4C..006F6B43: goalkeeper parry in his own box.
loop_intercept_keeper_deflect :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision
 message:=loop_commentary_apply(s,table,p,{0x20D4,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 put_u32(a,0x4782,read_u32(a,0x4782)-300)
 trial,ok:=r.bounded(&s.model.random,table,10,pc);if !ok{return {subject=p}}
 flag5:=u8(1);keeper:=-1
 if trial==0{
  rare,valid:=r.bounded(&s.model.random,table,200,pc);if !valid{return {subject=p}}
  flag5=0
  if rare==0{keeper=p}
 }
 spread,valid:=r.bounded(&s.model.random,table,i32(i8(a[0x8EAA])),pc);if !valid{return {subject=p}}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=pc}
 input:=Action_Result_Input{x=a[p+0x102],y=a[p+0x103],spread=i8(spread+1),target=i8(a[p+0x27]),flag5=flag5,flag6=1,keeper=keeper}
 placed,known:=action_result(a,input,s.model.angles[:],nil,&source,203);if !known{return {subject=p}}
 if placed.keeper_branch!=0{return {ok=true,subject=p,boundary=placed.keeper_branch==1?0x0070A910:0x0070C040}}
 follow:=loop_follow_ball(s,table,p,input.target);if !follow.ok||follow.boundary!=0{return follow}
 busy,good:=r.bounded(&s.model.random,table,2,pc);if !good{return {subject=p}}
 a[p+0x2B]+=u8(busy);put_u16(a,p+0x198,u16(s.loop_intercept_values[3]))
 return {ok=true,subject=p,accepted=true}
}
