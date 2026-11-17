package match
import r "../random"

//0070C3C9: signed integer ratio, then the ordinary62..71 parry.
//Keeper praise, catching, corner and goal branches retain their boundaries.
loop_own_end_parry :: proc(s:^Match_State,table:[]i32,p,keeper:int,score,rating:i16)->Loop_Off_Ball{
 a:=s.fixture.arena[:]
 sum:=i32(score)+i32(rating);ratio:=i16(0)
 if sum!=0{ratio=i16(i32(score)*100/sum)}
 if ratio>=72{return {ok=true,subject=p,boundary=0x0070C4C3}}
 if rating>260{return {ok=true,subject=p,boundary=0x0070C3F0}}
 if ratio<62{return {ok=true,subject=p,boundary=0x0070CE31}}
 message:=loop_commentary_apply(s,table,p,{0x1FE6,FIXTURE_BASE,u32(a[keeper+0x2E]),u32(a[keeper+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 put_u16(a,keeper+0x35,read_u16(a,keeper+0x35)+140)
 busy,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
 a[keeper+0x2B]+=u8(busy)+1
 input:=Action_Result_Input{x=a[0x8EA7],y=a[0x8EA8],spread=0,target=i8(a[p+0x27]),flag5=0,flag6=1,keeper= -1}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
 placed,valid:=action_result(a,input,s.model.angles[:],nil,&source,203);if !valid{return {subject=p}}
 if placed.boundary==ACTION_RESULT_FOLLOW{follow:=loop_follow_ball(s,table,p,input.target);if !follow.ok||follow.boundary!=0{return follow}}
 notice:=loop_commentary_apply(s,table,p,{0x211B,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 if !notice.ok||notice.boundary!=0{return notice}
 a[0x1CD]=1
 return {ok=true,subject=p}
}
