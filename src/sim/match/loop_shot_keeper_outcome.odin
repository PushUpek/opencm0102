package match
import n "../numeric"
import r "../random"

// On-target 1/14/15 after a clear trajectory and the supported keeper response.
loop_shot_keeper_outcome :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,previous_control:i16=0,value:u8=1,keeper_awarded:bool=false)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;q:=shot.keeper
 raw,valid:=n.shot_keeper_ratio(shot.score,shot.keeper_rating,read_u32(a,p+0x19E)!=0,a[1],pc)
 if !valid{return {subject=p}}
 ratio,known:=n.action_direction_load(raw);if !known{return {subject=p}}
 if n.sb_compare(ratio,n.sb_int(71))>0{return loop_shot_goal_prefix(s,table,p,shot,value)}
 flags:=n.shot_keeper_flags(shot.keeper_rating,shot.keeper_retry)
 if !keeper_awarded&&(flags[0]||flags[1])&&q!=0&&read_u32(a,q+0x19E)!=0&&role_query(a,0,q)==1 {
  bonus,bound:=u16(350),50+20*i32(i8(a[q+0x17]))
  if flags[1]{bonus=600;bound=20*(i32(i8(a[q+0x17]))+1)}
  put_u16(a,q+0x35,read_u16(a,q+0x35)+bonus)
  draw,ok:=r.bounded(&s.model.random,table,bound,pc);if !ok{return {subject=p}}
  if draw==0{return {ok=true,subject=p,boundary=flags[0]?u32(0x00706D6B):u32(0x00706DC9)}}
 }
 if n.sb_compare(ratio,n.sb_int(61))<=0{return loop_shot_keeper_clean(s,table,p,shot,previous_control)}
 if flags[1]{return {ok=true,subject=p,boundary=0x00708F53}}
 if q==0{return {subject=p}}
 code:=flags[0]?u32(0x210F):u32(0x1FE6)
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 // This dispatcher supplies argument4=1 and a non-penalty action.
 put_u16(a,q+0x35,read_u16(a,q+0x35)+140)
 busy,ok:=r.bounded(&s.model.random,table,3,pc);if !ok{return {subject=p}}
 a[q+0x2B]+=u8(busy)+1
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=pc}
 input:=Action_Result_Input{x=a[0x8EA7],y=a[0x8EA8],spread=0,target=i8(a[p+0x27]==0),flag5=0,flag6=1,keeper= -1}
 placed,placed_ok:=action_result(a,input,s.model.angles[:],nil,&source,203);if !placed_ok{return {subject=p}}
 if placed.keeper_branch!=0{return {ok=true,subject=p,boundary=placed.keeper_branch==1?u32(0x0070A910):u32(0x0070C040)}}
 a[0x1CD]=1
 if a[0x8EB2]!=0{return {ok=true,subject=p,boundary=0x00709160}}
 return loop_dispatch_finish(s,p)
}
